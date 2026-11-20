#!/usr/bin/env python3
"""Inspect RPG Maker PSX ROM image (.bin/.iso) and generate converter/ROM_INVENTORY.md.

Scans `input/rom/` (or a CLI `--rom` path) for unpacked `.bin` / `.iso` disc
images, validates the PlayStation boot serial (`SLUS_006.40`), and inventories
ISO-9660 files, PS-X EXE headers, `RPG3.EXE` engine tables, `COMDATA.BIN` TIM
textures/subfiles, and `SOUND0.BIN` VAB/SEQ banks.

Usage:
    python3 converter/inspect_rom.py [--rom PATH] [--out PATH]
"""

from __future__ import annotations

import argparse
import collections
import struct
import sys
from pathlib import Path
from typing import Dict, List, Optional, Tuple

ROOT = Path(__file__).resolve().parent.parent
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from converter.binary_structs import (
    BGM_TABLE_ENTRY,
    COMDATA_INDEX_ENTRY,
    PSX_EXE_HEADER,
    RPG3_BGM_COUNT,
    RPG3_BGM_TABLE_OFFSET,
    RPG3_BYTECODE_LEN_COUNT,
    RPG3_BYTECODE_LEN_TABLE_RAM,
    RPG3_COMDATA_ENTRY_COUNT,
    RPG3_COMDATA_TABLE_OFFSET,
    RPG3_GLOBAL_L2_PASS_COUNT,
    RPG3_GLOBAL_L2_PASS_RAM,
    RPG3_PRIMARY_TILESET_COUNT,
    RPG3_PRIMARY_TILESET_TABLE_OFFSET,
    RPG3_SFX_COUNT,
    RPG3_SFX_PITCH_COUNT,
    RPG3_SFX_PITCH_TABLE_OFFSET,
    RPG3_SFX_TABLE_OFFSET,
    RPG3_SOUND0_ENTRY_COUNT,
    RPG3_SOUND0_TABLE_OFFSET,
    RPG3_SUB_TILESET_COUNT,
    RPG3_SUB_TILESET_TABLE_OFFSET,
    SEQ_HEADER,
    SFX_TABLE_ENTRY,
    TILESET_RECORD,
    TIM_BLOCK_HEADER,
    TIM_HEADER,
    VAB_HEADER,
)
from converter.rom_extractor.iso_reader import DiscImageReader, IsoEntry, validate_rom_disc

DEFAULT_ROM_DIR = ROOT / "input" / "rom"
DEFAULT_OUT = ROOT / "converter" / "ROM_INVENTORY.md"


def find_rom_image(explicit: Optional[Path] = None, rom_dir: Path = DEFAULT_ROM_DIR) -> Path:
    if explicit is not None:
        if not explicit.exists():
            raise FileNotFoundError(f"ROM path does not exist: {explicit}")
        if explicit.suffix.lower() == ".7z":
            raise ValueError(
                "Compressed .7z archives are not supported directly. "
                "Extract the .bin/.cue or .iso disc image into input/rom/ first."
            )
        return explicit

    for ext in ("*.bin", "*.iso"):
        matches = sorted(rom_dir.glob(ext))
        if matches:
            return matches[0]

    raise FileNotFoundError(
        f"No .bin or .iso disc image found in {rom_dir}. "
        "Place your unpacked RPG Maker (USA) disc image in input/rom/ or pass --rom PATH."
    )


def validate_tim_at(data: bytes, off: int) -> Optional[Dict[str, int]]:
    if off + 20 > len(data):
        return None
    hdr = TIM_HEADER.parse(data, off)
    if hdr["magic"] != 0x10 or hdr["flag"] not in (0, 1, 2, 3, 8, 9):
        return None
    bpp_map = {0: 4, 1: 8, 2: 16, 3: 24, 8: 4, 9: 8}
    bpp = bpp_map[hdr["flag"]]
    pos = off + 8
    clut_colors = 0
    if hdr["flag"] & 8:
        if pos + 12 > len(data):
            return None
        cb = TIM_BLOCK_HEADER.parse(data, pos)
        if cb["byte_len"] != 12 + cb["w"] * cb["h"] * 2 or cb["w"] == 0 or cb["h"] == 0:
            return None
        if cb["w"] > 1024 or cb["h"] > 512:
            return None
        clut_colors = cb["w"] * cb["h"]
        pos += cb["byte_len"]
    if pos + 12 > len(data):
        return None
    pb = TIM_BLOCK_HEADER.parse(data, pos)
    if pb["byte_len"] != 12 + pb["w"] * pb["h"] * 2 or pb["w"] == 0 or pb["h"] == 0:
        return None
    if pb["w"] > 1024 or pb["h"] > 512:
        return None
    px_w = {4: pb["w"] * 4, 8: pb["w"] * 2, 16: pb["w"], 24: (pb["w"] * 2) // 3}[bpp]
    return {
        "offset": off,
        "end": pos + pb["byte_len"],
        "bpp": bpp,
        "has_clut": 1 if (hdr["flag"] & 8) else 0,
        "clut_colors": clut_colors,
        "px_w": px_w,
        "px_h": pb["h"],
        "vram_x": pb["vram_x"],
        "vram_y": pb["vram_y"],
    }


def scan_tims(data: bytes) -> List[Dict[str, int]]:
    tims: List[Dict[str, int]] = []
    pos = 0
    while True:
        pos = data.find(b"\x10\x00\x00\x00", pos)
        if pos < 0:
            break
        info = validate_tim_at(data, pos)
        if info is not None:
            tims.append(info)
            pos = info["end"]
        else:
            pos += 4
    return tims


def parse_psx_exe(data: bytes) -> Optional[Dict[str, int]]:
    if len(data) < 0x800 or not data.startswith(b"PS-X EXE"):
        return None
    return PSX_EXE_HEADER.parse(data, 0)


def inspect_comdata(exe_data: bytes, com_data: bytes) -> Tuple[List[Dict[str, object]], List[Dict[str, int]]]:
    entries: List[Dict[str, object]] = []
    for idx in range(RPG3_COMDATA_ENTRY_COUNT):
        rec = COMDATA_INDEX_ENTRY.parse(exe_data, RPG3_COMDATA_TABLE_OFFSET + idx * 8)
        off, sz = rec["offset"], rec["size"]
        chunk = com_data[off : off + sz]
        kind = "empty" if sz == 0 else "raw_table"
        if sz >= 20 and chunk[:4] == b"\x10\x00\x00\x00" and validate_tim_at(chunk, 0) is not None:
            tims = scan_tims(chunk)
            kind = "tim_stream" if len(tims) > 1 else "tim"
        entries.append({"idx": idx, "offset": off, "size": sz, "kind": kind})
    all_tims = scan_tims(com_data)
    return entries, all_tims


def inspect_sound0(exe_data: bytes, snd_data: bytes) -> Tuple[List[Dict[str, object]], List[Dict[str, int]], List[Dict[str, int]], List[int]]:
    entries: List[Dict[str, object]] = []
    for idx in range(RPG3_SOUND0_ENTRY_COUNT):
        rec = COMDATA_INDEX_ENTRY.parse(exe_data, RPG3_SOUND0_TABLE_OFFSET + idx * 8)
        off, sz = rec["offset"], rec["size"]
        chunk = snd_data[off : off + sz]
        kind = "empty" if sz == 0 else "raw_adpcm_or_data"
        detail = ""
        if chunk.startswith(b"pBAV"):
            vh = VAB_HEADER.parse(chunk, 0)
            kind = "VAB_header"
            detail = f"progs={vh['programs_count']}, tones={vh['tones_count']}, vags={vh['vags_count']}, wave_sz={vh['waveform_size']}"
        elif chunk.startswith(b"pQES"):
            sh = SEQ_HEADER.parse(chunk, 0)
            tempo_us = int.from_bytes(sh["tempo_24bit_be"], "big")
            bpm = round(60_000_000 / tempo_us, 1) if tempo_us > 0 else 0.0
            kind = "SEQ_midi"
            detail = f"ppqn={sh['resolution_ppqn']}, bpm={bpm}"
        elif sz > 0 and idx == 1:
            kind = "VAB_waveform_master"
            detail = f"SPU ADPCM ({sz // 16} blocks)"
        entries.append({"idx": idx, "offset": off, "size": sz, "kind": kind, "detail": detail})

    bgm_records = [
        BGM_TABLE_ENTRY.parse(exe_data, RPG3_BGM_TABLE_OFFSET + i * 10)
        for i in range(RPG3_BGM_COUNT)
    ]
    sfx_records = [
        SFX_TABLE_ENTRY.parse(exe_data, RPG3_SFX_TABLE_OFFSET + i * 6)
        for i in range(RPG3_SFX_COUNT)
    ]
    pitch_table = list(struct.unpack_from(f"<{RPG3_SFX_PITCH_COUNT}b", exe_data, RPG3_SFX_PITCH_TABLE_OFFSET))
    return entries, bgm_records, sfx_records, pitch_table


def classify_file(path: str, entry: IsoEntry, reader: DiscImageReader) -> str:
    upper = path.upper()
    if entry.is_dir:
        return "Directory"
    if upper == "/SYSTEM.CNF":
        return "PSX Boot Config"
    if upper.startswith("/SLUS") or upper.startswith("/SLPS") or upper.endswith(".EXE"):
        return "PS-X Executable"
    if "COMDATA" in upper:
        return "Master Graphics/Map Data Archive"
    if "SOUND" in upper:
        return "Master VAB/SEQ Audio Bank"
    if upper.endswith(".STR"):
        mode, submode = reader.read_raw_sector_meta(entry.lba)
        form = 2 if (submode & 0x20) else 1
        return f"XA/STR Video Stream (Mode {mode} Form {form}, submode=0x{submode:02X})"
    if upper == "/DUMMY.DAT":
        return "Disc Padding"
    return "Data File"


def build_inventory_markdown(rom_path: Path, reader: DiscImageReader) -> str:
    disc_info = validate_rom_disc(reader)
    if not disc_info["exe_hash_matched"]:
        print(
            f"Warning: RPG3.EXE SHA-256 ({disc_info['exe_sha256']}) differs from reference dump; "
            "continuing because serial matched."
        )

    vol_id, entries = reader.walk_iso9660()
    files = [e for e in entries if not e.is_dir]
    dirs = [e for e in entries if e.is_dir]

    lines: List[str] = [
        "# PS1 RPG Maker ROM Inventory (`ROM_INVENTORY.md`)",
        "",
        f"- **Image File**: `{rom_path.name}`",
        f"- **Disc Serial**: `{disc_info['serial']}` ({disc_info['title']}, `RPG3.EXE` SHA-256 match=`{disc_info['exe_hash_matched']}`)",
        f"- **Image Size**: `{reader.file_size:,}` bytes (`{reader.total_sectors:,}` sectors)",
        f"- **Sector Format**: `{reader.disc_format}` (`{reader.sector_size}` B/sector, payload offset `+{reader.data_offset}`)",
        f"- **ISO-9660 Volume ID**: `{vol_id}`",
        f"- **Catalog Count**: `{len(dirs)}` directories, `{len(files)}` files",
        "",
        "## 1. ISO-9660 Directory Tree",
        "",
        "| Path | LBA | Size (Bytes) | Classification |",
        "| :--- | ---: | ---: | :--- |",
    ]

    file_blobs: Dict[str, bytes] = {}
    for entry in entries:
        kind = classify_file(entry.path, entry, reader)
        lines.append(f"| `{entry.path}` | `{entry.lba}` | `{entry.size:,}` | `{kind}` |")
        if not entry.is_dir and not entry.path.upper().endswith(".STR") and entry.path.upper() != "/DUMMY.DAT":
            file_blobs[entry.path.upper()] = reader.read_file(entry)

    if "/SYSTEM.CNF" in file_blobs:
        lines.extend([
            "",
            "## 2. Boot Configuration (`/SYSTEM.CNF`)",
            "",
            "```ini",
            file_blobs["/SYSTEM.CNF"].decode("ascii", "replace").replace("\r\n", "\n").strip(),
            "```",
        ])

    lines.extend([
        "",
        "## 3. PS-X Executables (`SLUS`/`SLPS` & `/RPG3/*.EXE`)",
        "",
        "| Path | Size | Initial PC | Initial GP | RAM Base (`t_addr`) | Text Size | Stack Base |",
        "| :--- | ---: | :---: | :---: | :---: | ---: | :---: |",
    ])
    for path in sorted(file_blobs.keys()):
        hdr = parse_psx_exe(file_blobs[path])
        if hdr is None:
            continue
        lines.append(
            f"| `{path}` | `{len(file_blobs[path]):,}` | "
            f"`0x{hdr['initial_pc']:08X}` | `0x{hdr['initial_gp']:08X}` | "
            f"`0x{hdr['t_addr']:08X}` | `{hdr['t_size']:,}` | `0x{hdr['s_addr']:08X}` |"
        )

    exe_data = file_blobs.get("/RPG3/RPG3.EXE", b"")
    com_data = file_blobs.get("/RPG3/COMDATA.BIN", b"")
    snd_data = file_blobs.get("/RPG3/SOUND0.BIN", b"")

    if exe_data:
        exe_hdr = parse_psx_exe(exe_data)
        t_addr = exe_hdr["t_addr"] if exe_hdr else 0x80010000
        bytecode_len_off = (RPG3_BYTECODE_LEN_TABLE_RAM - t_addr) + 0x800
        gl2_pass_off = (RPG3_GLOBAL_L2_PASS_RAM - t_addr) + 0x800
        sample_ts = TILESET_RECORD.parse(exe_data, RPG3_PRIMARY_TILESET_TABLE_OFFSET)
        lines.extend([
            "",
            "## 4. `RPG3.EXE` Engine Lookup Tables",
            "",
            "| Table | File Offset | RAM Address | Entries | Record Size | Notes |",
            "| :--- | :---: | :---: | ---: | ---: | :--- |",
            f"| `COMDATA.BIN` Directory | `0x{RPG3_COMDATA_TABLE_OFFSET:05X}` | `0x{t_addr + RPG3_COMDATA_TABLE_OFFSET - 0x800:08X}` | `{RPG3_COMDATA_ENTRY_COUNT}` | `8 B` | `<II (offset, size)` |",
            f"| `SOUND0.BIN` Directory | `0x{RPG3_SOUND0_TABLE_OFFSET:05X}` | `0x{t_addr + RPG3_SOUND0_TABLE_OFFSET - 0x800:08X}` | `{RPG3_SOUND0_ENTRY_COUNT}` | `8 B` | `<II (offset, size)` |",
            f"| Primary/Template Tilesets | `0x{RPG3_PRIMARY_TILESET_TABLE_OFFSET:05X}` | `0x{t_addr + RPG3_PRIMARY_TILESET_TABLE_OFFSET - 0x800:08X}` | `{RPG3_PRIMARY_TILESET_COUNT}` | `20 B` | `Rec[0]: c1={sample_ts['c1']}, c2={sample_ts['c2']}, l1={sample_ts['l1_comdata']}` |",
            f"| Secondary Sub-Tilesets | `0x{RPG3_SUB_TILESET_TABLE_OFFSET:05X}` | `0x{t_addr + RPG3_SUB_TILESET_TABLE_OFFSET - 0x800:08X}` | `{RPG3_SUB_TILESET_COUNT}` | `10 B` | Object sub-tilesets |",
            f"| Event Bytecode Length Table | `0x{bytecode_len_off:05X}` | `0x{RPG3_BYTECODE_LEN_TABLE_RAM:08X}` | `{RPG3_BYTECODE_LEN_COUNT}` | `1 B` | Op `0x00..0x5B` fixed lengths |",
            f"| Global L2 Passability Table | `0x{gl2_pass_off:05X}` | `0x{RPG3_GLOBAL_L2_PASS_RAM:08X}` | `{RPG3_GLOBAL_L2_PASS_COUNT}` | `1 B` | Shared L2 flags (`tid < 200`) |",
            f"| SFX Pitch Semitone Table | `0x{RPG3_SFX_PITCH_TABLE_OFFSET:05X}` | `0x{t_addr + RPG3_SFX_PITCH_TABLE_OFFSET - 0x800:08X}` | `{RPG3_SFX_PITCH_COUNT}` | `1 B` | Signed int8 semitones |",
            f"| BGM Track Table | `0x{RPG3_BGM_TABLE_OFFSET:05X}` | `0x{t_addr + RPG3_BGM_TABLE_OFFSET - 0x800:08X}` | `{RPG3_BGM_COUNT}` | `10 B` | `<5H (vh, vb, seq, ...)` |",
            f"| SFX Definition Table | `0x{RPG3_SFX_TABLE_OFFSET:05X}` | `0x{t_addr + RPG3_SFX_TABLE_OFFSET - 0x800:08X}` | `{RPG3_SFX_COUNT}` | `6 B` | `prog, tone, base_note, unk, vol, max_pitch` |",
        ])

    if exe_data and com_data:
        com_entries, all_tims = inspect_comdata(exe_data, com_data)
        kind_counts = collections.Counter(e["kind"] for e in com_entries)
        tim_shapes = collections.Counter((t["bpp"], t["px_w"], t["px_h"]) for t in all_tims)
        lines.extend([
            "",
            "## 5. `/RPG3/COMDATA.BIN` Inventory",
            "",
            f"- **Total Size**: `{len(com_data):,}` bytes",
            f"- **Indexed Entries**: `{len(com_entries)}` (`" + ", ".join(f"{k}: {v}" for k, v in sorted(kind_counts.items())) + "`)",
            f"- **Embedded Sony TIM Images Detected**: `{len(all_tims)}`",
            "",
            "| BPP | Dimensions | Count | Sample Offset |",
            "| ---: | :---: | ---: | :---: |",
        ])
        first_off: Dict[Tuple[int, int, int], int] = {}
        for t in all_tims:
            first_off.setdefault((t["bpp"], t["px_w"], t["px_h"]), t["offset"])
        for (bpp, w, h), count in sorted(tim_shapes.items(), key=lambda kv: (-kv[1], kv[0])):
            lines.append(f"| `{bpp}-bit` | `{w}x{h}` | `{count}` | `0x{first_off[(bpp, w, h)]:07X}` |")

    if exe_data and snd_data:
        snd_entries, bgm_records, sfx_records, pitch_table = inspect_sound0(exe_data, snd_data)
        snd_counts = collections.Counter(e["kind"] for e in snd_entries)
        lines.extend([
            "",
            "## 6. `/RPG3/SOUND0.BIN` Audio Bank Inventory",
            "",
            f"- **Total Size**: `{len(snd_data):,}` bytes",
            f"- **Indexed Entries**: `{len(snd_entries)}` (`" + ", ".join(f"{k}: {v}" for k, v in sorted(snd_counts.items())) + "`)",
            f"- **BGM Tracks**: `{len(bgm_records)}` (`0x01..0x{len(bgm_records):02X}`)",
            f"- **SFX Definitions**: `{len(sfx_records)}` (`1..{len(sfx_records)}`)",
            f"- **Pitch Semitone Table (`24` steps)**: `{pitch_table}`",
            "",
            "| `SND[idx]` | Offset | Size | Type | Details |",
            "| ---: | :---: | ---: | :--- | :--- |",
        ])
        for entry in snd_entries:
            if entry["size"] == 0:
                continue
            if entry["kind"] in ("VAB_header", "VAB_waveform_master", "SEQ_midi") or entry["idx"] < 10:
                lines.append(
                    f"| `{entry['idx']:3d}` | `0x{entry['offset']:06X}` | `{entry['size']:,}` | "
                    f"`{entry['kind']}` | {entry['detail'] or '—'} |"
                )

    lines.append("")
    return "\n".join(lines)


def run_inspect_rom(rom_path: Optional[Path] = None, out_path: Path = DEFAULT_OUT) -> Path:
    resolved = find_rom_image(rom_path)
    with DiscImageReader(resolved) as reader:
        md = build_inventory_markdown(resolved, reader)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(md, encoding="utf-8")
    print(f"Wrote ROM inventory to {out_path} ({len(md.splitlines())} lines)")
    return out_path


def main() -> None:
    parser = argparse.ArgumentParser(description="Inspect PS1 RPG Maker ROM and emit ROM_INVENTORY.md.")
    parser.add_argument("--rom", type=Path, default=None, help="Path to .bin or .iso disc image")
    parser.add_argument("--out", type=Path, default=DEFAULT_OUT, help="Output markdown path")
    args = parser.parse_args()
    run_inspect_rom(rom_path=args.rom, out_path=args.out)


if __name__ == "__main__":
    main()
