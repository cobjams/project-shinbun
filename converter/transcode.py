#!/usr/bin/env python3
"""Deterministic end-to-end ROM + .mcr -> Godot 4 project transcoder.

Usage:
    python3 converter/transcode.py [--rom PATH] [--mcr-dir PATH] [--out PATH]
"""

from __future__ import annotations

import argparse
import struct
import sys
from pathlib import Path
from typing import List, Set

ROOT = Path(__file__).resolve().parent.parent
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from converter.binary_structs import RMSYS_OFFSETS
from converter.inspect_rom import find_rom_image
from converter.mcr_transcoder.anime_extractor import extract_anime_maker_from_mcrs
from converter.mcr_transcoder.data_exporter import export_game_data, find_primary_saves
from converter.mcr_transcoder.godot_emitter import emit_godot_project
from converter.rom_extractor.audio_extractor import extract_all_audio
from converter.rom_extractor.comdata_extractor import extract_all_comdata_assets
from converter.rom_extractor.exe_tables import extract_exe_tables
from converter.rom_extractor.iso_reader import DiscImageReader

DEFAULT_FIXTURES = ROOT / "tests" / "fixtures"
DEFAULT_OUT = ROOT / "tests" / "output_project"
DEFAULT_RUNTIME = ROOT / "runtime"
DEFAULT_AUDIT = ROOT / "converter" / "unhandled_opcodes_audit.md"
PREBUILT_BGM_DIR = ROOT / "output" / "audio" / "bgm"


def _collect_used_tileset_rec_ids(sys_data: bytes) -> Set[int]:
    num_sys_blocks = struct.unpack_from("<H", sys_data, 0x0584)[0]
    mag_sz = struct.unpack_from("<I", sys_data, 0x0224)[0]
    itm_sz = struct.unpack_from("<I", sys_data, 0x0318)[0]
    her_sz = struct.unpack_from("<I", sys_data, 0x0420)[0]
    cls_sz = struct.unpack_from("<I", sys_data, 0x043C)[0]
    mon_sz = struct.unpack_from("<I", sys_data, 0x0458)[0]
    pos = 0x15B4 + mag_sz + itm_sz + her_sz + cls_sz + mon_sz + 0x113

    rec_ids: Set[int] = set()
    for _ in range(num_sys_blocks):
        if pos + 19 > len(sys_data):
            break
        mode = sys_data[pos + 12]
        rec_ids.add(sys_data[pos + 16])
        if mode == 2:
            pos += 19
        else:
            _, _, w1, h1, s1 = struct.unpack_from("<BBBBH", sys_data, pos + 17)
            _, _, w2, h2, s2 = struct.unpack_from("<BBBBH", sys_data, pos + 23)
            flags = sys_data[pos + 31]
            l1_len = s1 * 3 if (flags & 1) else w1 * h1
            l2_len = s2 * 3 if (flags & 2) else w2 * h2
            pos += 32 + l1_len + l2_len
    return rec_ids


def run_transcode(rom_path: Path, mcr_dir: Path, out_dir: Path, audit_path: Path = DEFAULT_AUDIT) -> None:
    mcr_paths: List[Path] = sorted(mcr_dir.glob("*.mcr"))
    if not mcr_paths:
        raise FileNotFoundError(f"No .mcr files found in {mcr_dir}")

    print(f"[1/6] Reading ROM image: {rom_path}")
    with DiscImageReader(rom_path) as reader:
        _, entries = reader.walk_iso9660()
        by_path = {e.path.upper(): e for e in entries}
        exe_data = reader.read_file(by_path["/RPG3/RPG3.EXE"])
        com_data = reader.read_file(by_path["/RPG3/COMDATA.BIN"])
        snd_data = reader.read_file(by_path["/RPG3/SOUND0.BIN"])

    print(f"[2/6] Extracting RPG3.EXE opcode, overlay, audio, and formula tables...")
    engine_tables = extract_exe_tables(exe_data, out_json=out_dir / "data" / "engine_tables.json")

    print(f"[3/6] Parsing .mcr saves ({len(mcr_paths)} cards) and Anime Maker assets...")
    anime_dir = out_dir / "assets" / "anime_maker"
    extract_anime_maker_from_mcrs(mcr_paths, anime_dir)
    sys_data, sce_data = find_primary_saves(mcr_paths)
    used_rec_ids = _collect_used_tileset_rec_ids(sys_data)

    print(f"[4/6] Extracting COMDATA.BIN graphics ({len(used_rec_ids)} referenced tilesets)...")
    extract_all_comdata_assets(
        exe_data=exe_data,
        com_data=com_data,
        out_assets_dir=out_dir / "assets",
        sys_data=sys_data,
        anime_dir=anime_dir,
        extra_rec_ids=used_rec_ids,
    )

    print("[5/6] Extracting SOUND0.BIN SPU ADPCM SFX & pQES MIDI/BGM audio...")
    extract_all_audio(
        exe_data=exe_data,
        snd_data=snd_data,
        out_audio_dir=out_dir / "audio",
        prebuilt_bgm_dir=PREBUILT_BGM_DIR if PREBUILT_BGM_DIR.exists() else None,
    )

    print("[6/6] Exporting databases/maps/opcodes & emitting Godot 4 project...")
    exported = export_game_data(
        exe_data=exe_data,
        com_data=com_data,
        sys_data=sys_data,
        sce_data=sce_data,
        out_dir=out_dir,
        audit_path=audit_path,
    )
    emit_godot_project(
        out_dir=out_dir,
        runtime_dir=DEFAULT_RUNTIME,
        system_json=exported["system"],
        maps_payloads=exported["maps"],
        engine_tables=engine_tables,
    )
    print(
        f"Done! Transcoded {len(exported['maps'])} maps, {len(exported['system']['heroes'])} heroes, "
        f"{len(exported['system']['monsters'])} monsters -> {out_dir / 'project.godot'}"
    )


def main() -> None:
    parser = argparse.ArgumentParser(description="Transcode PS1 RPG Maker ROM + .mcr saves into Godot 4.")
    parser.add_argument("--rom", type=Path, default=None, help="Path to RPG Maker .bin/.iso ROM")
    parser.add_argument("--mcr-dir", type=Path, default=DEFAULT_FIXTURES, help="Directory containing .mcr files")
    parser.add_argument("--out", type=Path, default=DEFAULT_OUT, help="Target Godot 4 output directory")
    args = parser.parse_args()

    rom_path = find_rom_image(args.rom)
    run_transcode(rom_path=rom_path, mcr_dir=args.mcr_dir, out_dir=args.out)


if __name__ == "__main__":
    main()
