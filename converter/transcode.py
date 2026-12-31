#!/usr/bin/env python3
"""Deterministic end-to-end PS1 RPG Maker ROM + .mcr -> Godot 4 project transcoder.

Usage:
    python3 converter/transcode.py [--rom PATH] [--mcr-dir PATH] [--out PATH] [--game NAME] [--slot SLOT]
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path
from typing import Callable, List, Optional, Sequence

ROOT = Path(__file__).resolve().parent.parent
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from converter.app_paths import (
    get_default_audit_path,
    get_default_build_dir,
    get_default_mcr_dir,
    get_default_rom_dir,
    get_runtime_dir,
)
from converter.binary_structs import parse_rmsys_layout
from converter.inspect.render_maps import render_maps
from converter.inspect_rom import find_rom_image
from converter.mcr_transcoder.anime_extractor import extract_anime_maker_from_mcrs
from converter.mcr_transcoder.data_exporter import export_game_data
from converter.mcr_transcoder.godot_emitter import emit_godot_project
from converter.mcr_transcoder.mcr_reader import (
    catalog_mcr_cards,
    decompress_save_slot,
    select_game_pair,
)
from converter.rom_extractor.audio_extractor import extract_all_audio
from converter.rom_extractor.comdata_extractor import extract_all_comdata_assets, extract_sample_game_payloads
from converter.rom_extractor.exe_tables import extract_exe_tables
from converter.rom_extractor.iso_reader import DiscImageReader, validate_rom_disc

DEFAULT_ROM_DIR = get_default_rom_dir()
DEFAULT_MCR_DIR = get_default_mcr_dir()
DEFAULT_BUILD_DIR = get_default_build_dir()
DEFAULT_RUNTIME = get_runtime_dir()
DEFAULT_AUDIT = get_default_audit_path()


def safe_slug_for_game(name: str, fallback: str = "rpg_maker_game") -> str:
    cleaned = "".join(c if c.isalnum() else "_" for c in name).strip("_")
    while "__" in cleaned:
        cleaned = cleaned.replace("__", "_")
    return cleaned or fallback


def _safe_slug(name: str, fallback: str = "rpg_maker_game") -> str:
    return safe_slug_for_game(name, fallback=fallback)


def run_transcode(
    rom_path: Path,
    mcr_dir: Optional[Path] = DEFAULT_MCR_DIR,
    out_dir: Optional[Path] = None,
    game_name: Optional[str] = None,
    slot: Optional[str] = None,
    audit_path: Path = DEFAULT_AUDIT,
    synthesize_bgm: bool = True,
    render_map_pngs: bool = False,
    renderer: str = "compatibility",
    mcr_paths: Optional[Sequence[Path]] = None,
    progress_callback: Optional[Callable[[float, float, str], None]] = None,
    log_callback: Optional[Callable[[str], None]] = None,
    sample_game: bool = False,
    runtime_dir: Optional[Path] = None,
) -> Path:
    def _log(msg: str) -> None:
        if log_callback is not None:
            log_callback(msg)
        else:
            print(msg)

    def _progress(step: float, total: float, msg: str) -> None:
        _log(msg)
        if progress_callback is not None:
            progress_callback(step, total, msg)

    total_steps = 7 if render_map_pngs else 6
    resolved_mcr_paths: List[Path] = []
    if not sample_game:
        effective_mcr_dir = mcr_dir if mcr_dir is not None else DEFAULT_MCR_DIR
        if mcr_paths is not None and len(mcr_paths) > 0:
            resolved_mcr_paths = sorted(Path(p) for p in mcr_paths)
        else:
            resolved_mcr_paths = sorted(effective_mcr_dir.glob("*.mcr"))
        if not resolved_mcr_paths:
            raise FileNotFoundError(
                f"No .mcr files found in {effective_mcr_dir}. Place your PlayStation memory card images in input/memory_cards/ "
                "or pass --sample-game to transcode the built-in ROM sample RPG."
            )

    _progress(0.15, float(total_steps), f"[1/{total_steps}] Reading and validating ROM image: {rom_path}")
    with DiscImageReader(rom_path) as reader:
        disc_info = validate_rom_disc(reader)
        if not disc_info["exe_hash_matched"]:
            _log(
                f"Warning: RPG3.EXE SHA-256 ({disc_info['exe_sha256']}) differs from reference; "
                "continuing because disc serial matched."
            )
        by_path = disc_info["entries_by_path"]
        exe_data = reader.read_file(by_path["/RPG3/RPG3.EXE"])
        com_data = reader.read_file(by_path["/RPG3/COMDATA.BIN"])
        snd_data = reader.read_file(by_path["/RPG3/SOUND0.BIN"])

    if sample_game:
        _progress(1.0, float(total_steps), f"[2/{total_steps}] Extracting built-in ROM sample game (COMDATA[800..801])...")
        sample = extract_sample_game_payloads(exe_data, com_data)
        sys_data = sample["sys_data"]
        sce_data = sample["sce_data"]
        layout = sample["layout"]
        display_title = str(sample["display_title"])
        target_out = out_dir if out_dir is not None else (DEFAULT_BUILD_DIR / safe_slug_for_game(display_title))
        _log(
            f"Selected built-in sample game {display_title!r} "
            f"(COMDATA[800..801], {sample['active_maps']} maps) -> {target_out}"
        )
    else:
        _progress(1.0, float(total_steps), f"[2/{total_steps}] Discovering and pairing .mcr saves ({len(resolved_mcr_paths)} cards)...")
        catalog = catalog_mcr_cards(resolved_mcr_paths)
        pair = select_game_pair(catalog["pairs"], game_name=game_name, slot=slot)
        sys_data = decompress_save_slot(pair.sys_info)
        sce_data = decompress_save_slot(pair.sce_info)
        layout = parse_rmsys_layout(sys_data)
        target_out = out_dir if out_dir is not None else (DEFAULT_BUILD_DIR / safe_slug_for_game(layout.game_title))

        _log(
            f"Selected game {layout.game_title!r} (slot={pair.slot_letter or '?'}, "
            f"sig={pair.signature_hex[:8]}...) -> {target_out}"
        )

    _progress(2.0, float(total_steps), f"[3/{total_steps}] Extracting RPG3.EXE opcode, overlay, audio, and formula tables...")
    engine_tables = extract_exe_tables(exe_data, out_json=target_out / "data" / "engine_tables.json")

    if sample_game:
        _progress(
            3.0,
            float(total_steps),
            f"[4/{total_steps}] Extracting COMDATA.BIN graphics ({len(layout.used_tileset_rec_ids)} referenced tilesets)...",
        )
        anime_dir: Optional[Path] = None
    else:
        _progress(
            3.0,
            float(total_steps),
            f"[4/{total_steps}] Extracting Anime Maker assets and COMDATA.BIN graphics "
            f"({len(layout.used_tileset_rec_ids)} referenced tilesets)...",
        )
        anime_dir = target_out / "assets" / "anime_maker"
        extract_anime_maker_from_mcrs(resolved_mcr_paths, anime_dir)
    extract_all_comdata_assets(
        exe_data=exe_data,
        com_data=com_data,
        out_assets_dir=target_out / "assets",
        sys_data=sys_data,
        anime_dir=anime_dir,
        layout=layout,
    )

    _progress(4.0, float(total_steps), f"[5/{total_steps}] Extracting SOUND0.BIN SPU ADPCM SFX & pQES MIDI/BGM audio...")

    def _audio_progress(cur: int, tot: int, msg: str) -> None:
        frac = min(0.98, max(0.0, float(cur) / float(max(1, tot))))
        if progress_callback is not None:
            progress_callback(4.0 + frac, float(total_steps), f"[5/{total_steps}] {msg}")
        if log_callback is not None and (msg.startswith("Synthesizing ") or msg.startswith("Extracting ")):
            log_callback(f"  {msg}")

    audio_manifest = extract_all_audio(
        exe_data=exe_data,
        snd_data=snd_data,
        out_audio_dir=target_out / "audio",
        synthesize_bgm=synthesize_bgm,
        progress_callback=_audio_progress if (progress_callback is not None or log_callback is not None) else None,
    )

    _progress(5.0, float(total_steps), f"[6/{total_steps}] Exporting databases/maps/opcodes & emitting Godot 4 project...")
    audit_path = Path(audit_path)
    audit_path.parent.mkdir(parents=True, exist_ok=True)
    exported = export_game_data(
        exe_data=exe_data,
        com_data=com_data,
        sys_data=sys_data,
        sce_data=sce_data,
        out_dir=target_out,
        audit_path=audit_path,
        layout=layout,
    )
    resolved_runtime = Path(runtime_dir) if runtime_dir is not None else get_runtime_dir()
    emit_godot_project(
        out_dir=target_out,
        runtime_dir=resolved_runtime,
        system_json=exported["system"],
        maps_payloads=exported["maps"],
        engine_tables=engine_tables,
        renderer=renderer,
        audio_manifest=audio_manifest,
    )

    if render_map_pngs:
        _progress(6.0, float(total_steps), f"[7/{total_steps}] Rendering composite map PNG previews...")
        rendered = render_maps(target_out)
        _log(f"Rendered {len(rendered)} composite map PNG(s) to {target_out / 'maps_rendered'}")

    done_msg = (
        f"Done! Transcoded {len(exported['maps'])} maps, {len(exported['system']['heroes'])} heroes, "
        f"{len(exported['system']['monsters'])} monsters -> {target_out / 'project.godot'}"
    )
    _log(done_msg)
    if progress_callback is not None:
        progress_callback(float(total_steps), float(total_steps), done_msg)
    return target_out


def main() -> None:
    parser = argparse.ArgumentParser(description="Transcode PS1 RPG Maker ROM + .mcr saves into Godot 4.")
    parser.add_argument("--rom", type=Path, default=None, help="Path to RPG Maker .bin/.iso ROM")
    parser.add_argument("--mcr-dir", type=Path, default=DEFAULT_MCR_DIR, help="Directory containing .mcr files")
    parser.add_argument("--out", type=Path, default=None, help="Target Godot 4 output directory (default: build/<game>)")
    parser.add_argument("--game", type=str, default=None, help="Game title filter when cards hold multiple games")
    parser.add_argument("--slot", type=str, default=None, help="Save slot letter (e.g. A) or index when multiple games exist")
    parser.add_argument("--no-bgm-synth", action="store_true", help="Skip BGM .ogg synthesis and emit .mid only")
    parser.add_argument("--render-maps", action="store_true", help="Render composite map PNGs into <out>/maps_rendered/")
    parser.add_argument(
        "--sample-game",
        action="store_true",
        help="Transcode the built-in ROM sample RPG (COMDATA[800..801]) without needing .mcr memory cards",
    )
    parser.add_argument(
        "--renderer",
        choices=("compatibility", "mobile", "forward_plus"),
        default="compatibility",
        help="Godot 4 rendering method (default: compatibility for Desktop/Web/Mobile export freedom)",
    )
    args = parser.parse_args()

    rom_path = find_rom_image(args.rom, DEFAULT_ROM_DIR)
    run_transcode(
        rom_path=rom_path,
        mcr_dir=args.mcr_dir,
        out_dir=args.out,
        game_name=args.game,
        slot=args.slot,
        synthesize_bgm=not args.no_bgm_synth,
        render_map_pngs=args.render_maps,
        renderer=args.renderer,
        sample_game=args.sample_game,
    )


if __name__ == "__main__":
    main()
