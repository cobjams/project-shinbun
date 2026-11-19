#!/usr/bin/env python3
"""Inspect PS1 Memory Card (.mcr) images and dump RPG Maker PSX block offsets.

Validates `MC` headers and XOR checksums, lists all 15 directory blocks (active
and recoverable deleted saves), decompresses `RMSYS*` / `RMSCE*` and Anime Maker
`／Ｐ` payloads, and reports internal database, map, and scenario block offsets.

Usage:
    python3 converter/inspect_mcr.py [MCR_PATHS...] [--out PATH]
"""

from __future__ import annotations

import argparse
import struct
import sys
import unicodedata
from pathlib import Path
from typing import Dict, List, Optional

ROOT = Path(__file__).resolve().parent.parent
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from converter.binary_structs import (
    RMSCE_OFFSETS,
    RMSYS_OFFSETS,
    RM_SAVE_COMP_HEADER,
    SCE_BLOCK_HEADER,
    SCE_EVENT_HEADER,
)
from converter.mcr_transcoder.mcr_reader import (
    MONSTER_DIMS,
    clean_ascii,
    decompress_rmlz,
    load_mcr_file,
    lzss_decode,
    reconstruct_save_chain,
)

FIXTURES_DIR = ROOT / "tests" / "fixtures"


def _decode_sjis_slots(data: bytes, start: int, count: int, stride: int = 12) -> List[str]:
    out: List[str] = []
    for i in range(count):
        raw = data[start + i * stride : start + (i + 1) * stride].split(b"\x00")[0]
        if not raw:
            continue
        text = unicodedata.normalize("NFKC", raw.decode("shift_jis", "replace")).strip()
        if text:
            out.append(text)
    return out


def _count_active_records(data: bytes, remap_off: int, slot_count: int, rec_base: int, rec_stride: int) -> int:
    remap = data[remap_off : remap_off + slot_count]
    count = 0
    for log_id in range(1, len(remap)):
        phys_id = remap[log_id]
        off = rec_base + phys_id * rec_stride
        if off + rec_stride <= len(data) and data[off] != 0xDB:
            count += 1
    return count


def inspect_rmsys_payload(dec: bytes) -> List[str]:
    lines: List[str] = []
    title = clean_ascii(dec[0x06:0x18])
    lines.append(f"  - Game Title (`0x0006`): `{title}` (`len={len(dec):,}` B / `0x{len(dec):X}`)")

    char_slots = _decode_sjis_slots(dec, 0x0028, 9, 12)
    mon_slots = _decode_sjis_slots(dec, 0x0094, 4, 12)
    lines.append(f"  - Custom Char Slots (`0x0028`): {char_slots}")
    lines.append(f"  - Custom Monster Slots (`0x0094`): {mon_slots}")

    mag_sz = struct.unpack_from("<I", dec, 0x0224)[0]
    mag_slots = dec[0x0228]
    itm_sz = struct.unpack_from("<I", dec, 0x0318)[0]
    itm_slots = dec[0x031C]
    her_sz = struct.unpack_from("<I", dec, 0x0420)[0]
    her_slots = dec[0x0424]
    cls_sz = struct.unpack_from("<I", dec, 0x043C)[0]
    cls_slots = dec[0x0440]
    mon_sz = struct.unpack_from("<I", dec, 0x0458)[0]
    mon_slots_cnt = dec[0x045C]
    sys_maps_sz = struct.unpack_from("<I", dec, 0x0580)[0]
    num_sys_blocks = struct.unpack_from("<H", dec, 0x0584)[0]

    mag_off = 0x15B4
    itm_off = mag_off + mag_sz
    her_off = itm_off + itm_sz
    her_rec_off = her_off + 0x7C
    cls_off = her_off + her_sz
    mon_off = cls_off + cls_sz
    world_off = mon_off + mon_sz
    sys_start = world_off + 0x113

    n_mag = _count_active_records(dec, RMSYS_OFFSETS["magic_remap"][0], mag_slots, mag_off, 40)
    n_itm = _count_active_records(dec, RMSYS_OFFSETS["item_remap"][0], itm_slots, itm_off, 24)
    n_her = _count_active_records(dec, RMSYS_OFFSETS["hero_remap"][0], her_slots, her_rec_off, 260)
    n_cls = _count_active_records(dec, RMSYS_OFFSETS["class_remap"][0], cls_slots, cls_off, 52)
    n_mon = _count_active_records(dec, RMSYS_OFFSETS["monster_remap"][0], mon_slots_cnt, mon_off, 52)
    map_to_sys = struct.unpack_from("<100H", dec, RMSYS_OFFSETS["map_to_sys"][0])
    active_maps = sum(1 for m in map_to_sys if m > 0)

    lines.append(
        f"  - Database Counts: `Heroes={n_her}/{her_slots}`, `Classes={n_cls}/{cls_slots}`, "
        f"`Items={n_itm}/{itm_slots}`, `Magics={n_mag}/{mag_slots}`, `Monsters={n_mon}/{mon_slots_cnt}`, "
        f"`Mapped Logical IDs={active_maps}`"
    )
    lines.append(
        f"  - Table Offsets: `magics=0x{mag_off:04X}`, `items=0x{itm_off:04X}`, "
        f"`heroes=0x{her_rec_off:04X}`, `classes=0x{cls_off:04X}`, `monsters=0x{mon_off:04X}`, "
        f"`map_to_sys=0x0588`, `terminology=0x1530`"
    )

    pos = sys_start
    sys_summaries: List[str] = []
    for idx in range(num_sys_blocks):
        if pos + 19 > len(dec):
            break
        mname = clean_ascii(dec[pos : pos + 12]) or f"SYS_{idx:02d}"
        mode = dec[pos + 12]
        start_off = pos
        if mode == 2:
            rec_sz = 19
            mode_str = "template"
        else:
            if pos + 32 > len(dec):
                break
            _, _, w1, h1, s1 = struct.unpack_from("<BBBBH", dec, pos + 17)
            _, _, w2, h2, s2 = struct.unpack_from("<BBBBH", dec, pos + 23)
            flags = dec[pos + 31]
            l1_len = s1 * 3 if (flags & 1) else w1 * h1
            l2_len = s2 * 3 if (flags & 2) else w2 * h2
            rec_sz = 32 + l1_len + l2_len
            mode_str = "custom"
        pos += rec_sz
        sys_summaries.append(f"`SYS[{idx:02d}]@0x{start_off:05X}`({mode_str}:{mname})")

    lines.append(
        f"  - SYS Map Blocks (`0x{sys_start:04X}..0x{pos:05X}`, expected_end=`0x{sys_start + sys_maps_sz:05X}`, "
        f"`{len(sys_summaries)}/{num_sys_blocks}` blocks):"
    )
    lines.append("    - First 6: " + ", ".join(sys_summaries[:6]))
    lines.append("    - Last 4 : " + ", ".join(sys_summaries[-4:]))
    if pos + (max(0, num_sys_blocks - 1)) * 58 <= len(dec):
        ez_cnt = max(0, num_sys_blocks - 1)
        lines.append(f"  - Encounter Zones (`{ez_cnt} x 58B`): `0x{pos:05X}..0x{pos + ez_cnt * 58:05X}`")
    return lines


def inspect_rmsce_payload(dec: bytes) -> List[str]:
    lines: List[str] = []
    map_to_sce = struct.unpack_from("<100H", dec, RMSCE_OFFSETS["map_to_sce"][0])
    active_maps = sum(1 for x in map_to_sce if x > 0)
    lines.append(
        f"  - Scenario Data (`len={len(dec):,}` B / `0x{len(dec):X}`), "
        f"`map_to_sce@0x0034` active entries=`{active_maps}`"
    )
    pos = RMSCE_OFFSETS["sce_blocks_start"][0]
    total_events = 0
    total_clones = 0
    total_pages = 0
    sce_summaries: List[str] = []
    for b_idx in range(32):
        if pos + 14 > len(dec):
            break
        bh = SCE_BLOCK_HEADER.parse(dec, pos)
        blen = bh["block_total_size"]
        ep = pos + 7 + bh["placement_table_size"]
        ev_cnt = 0
        cl_cnt = 0
        pg_cnt = bh["num_intro_pages"]
        while ep + 7 <= pos + blen:
            eh = SCE_EVENT_HEADER.parse(dec, ep)
            elen = eh["event_len"]
            if elen < 7:
                break
            if elen == 7:
                cl_cnt += 1
            else:
                ev_cnt += 1
                pg_cnt += eh["num_pages_or_ref_id"]
            ep += elen
        total_events += ev_cnt
        total_clones += cl_cnt
        total_pages += pg_cnt
        sce_summaries.append(f"`SCE[{b_idx:02d}]@0x{pos:05X}`(sz=0x{blen:X},ev={ev_cnt},cl={cl_cnt})")
        pos += blen

    lines.append(
        f"  - SCE Blocks (`0x082C..0x{pos:05X}`, `{len(sce_summaries)}` blocks): "
        f"`unique_events={total_events}`, `cloned_placements={total_clones}`, `pages={total_pages}`"
    )
    lines.append("    - First 5: " + ", ".join(sce_summaries[:5]))
    lines.append("    - Last 4 : " + ", ".join(sce_summaries[-4:]))
    return lines


def inspect_anime_maker_payload(filename: str, title_sjis: str, payload: bytes) -> List[str]:
    is_packed = title_sjis.endswith("／Ｐ")
    csize = struct.unpack_from("<I", payload, 0x100)[0] if is_packed else 0
    data = payload[:0x100] + lzss_decode(payload, 0x104, in_size=csize) if is_packed else payload
    lz_note = f"LZSS(`0x104`, csize=`{csize}` -> `{len(data) - 0x100}` B)" if is_packed else "Uncompressed"

    if "BASLUS-00640C_" in filename:
        return [f"  - Anime Maker Character (`72x96` 4bpp): `{lz_note}`, `CLUT@0x100 (32B)`, `Pixels@0x120 (3456B)`"]
    if "BASLUS-00640M_" in filename:
        size_cls = data[0x60]
        w, h = MONSTER_DIMS.get(size_cls, (0, 120))
        return [
            f"  - Anime Maker Monster (`{w}x{h}` 8bpp, class=`{size_cls}`): "
            f"`{lz_note}`, `CLUT@0x100 (128B)`, `Pixels@0x180 ({w * h}B)`"
        ]
    if "BASLUS-00640B_" in filename:
        return [f"  - Anime Maker Background (`288x208` 8bpp): `{lz_note}`, `CLUT@0x100 (512B)`, `Pixels@0x300 (59904B)`"]
    if "BASLUS-00640P_" in filename:
        return [f"  - Anime Maker Palette (`16 colors` BGR555): `{lz_note}`, `CLUT@0x100 (32B)`"]
    return [f"  - Anime Maker Asset: `{lz_note}`, `len={len(data)}` B"]


def inspect_mcr_card(mcr_path: Path) -> str:
    card = load_mcr_file(mcr_path)
    hdr = card["header"]
    slots = card["slots"]
    raw: bytes = card["raw"]  # type: ignore[assignment]

    lines: List[str] = [
        f"## Memory Card: `{mcr_path.name}`",
        f"- **Header**: magic=`{hdr['magic']}` (`valid={hdr['valid_mc']}`), "
        f"Block 0 XOR=`0x{hdr['xor_expected']:02X}` (computed `0x{hdr['xor_actual']:02X}`, `ok={hdr['checksum_ok']}`)",
        "",
        "| Blk | State | Next | Size | Filename | XOR | SC | Frames | Shift-JIS Title |",
        "| --: | :--- | --: | ---: | :--- | :---: | :-: | --: | :--- |",
    ]
    for s in slots:
        nxt_str = "END" if s.next_block == 0xFFFF else str(s.next_block + 1)
        xor_str = "OK" if s.checksum_ok else f"BAD({s.xor_expected:02X}!={s.xor_actual:02X})"
        fname = s.filename or "—"
        title = s.title_sjis or "—"
        lines.append(
            f"| `{s.block:2d}` | `{s.state_name}` | `{nxt_str}` | `{s.save_size:,}` | "
            f"`{fname}` | `{xor_str}` | `{s.sc_magic}` | `{s.icon_frames}` | `{title}` |"
        )

    lines.append("")
    lines.append("### Save Payloads & Internal Block Offsets")
    for s in slots:
        if s.state not in (0x51, 0xA1):
            continue
        chain, payload = reconstruct_save_chain(raw, slots, s.block)
        tag = " [DELETED]" if s.state == 0xA1 else ""
        lines.append(f"- **Block {s.block} (`{s.filename}`{tag})** — chain=`{chain}` (`{len(payload):,}` B)")
        if "RMSYS" in s.filename or "RMSCE" in s.filename:
            comp = RM_SAVE_COMP_HEADER.parse(payload, 0x180)
            dec, consumed = decompress_rmlz(payload, 0x200, comp["usize"])
            producer = clean_ascii(comp["producer"])
            game_title = clean_ascii(comp["game_title"])
            lines.append(
                f"  - Compression Header (`0x180`): magic=`0x{comp['magic']:08X}`, "
                f"csize=`0x{comp['csize']:X}` (consumed=`0x{consumed:X}`), "
                f"usize=`0x{comp['usize']:X}` (actual=`0x{len(dec):X}`), "
                f"producer=`{producer}`, title=`{game_title}`"
            )
            if len(dec) != comp["usize"]:
                lines.append(f"  - WARNING: Decompressed size mismatch ({len(dec)} != {comp['usize']})")
            if "RMSYS" in s.filename:
                lines.extend(inspect_rmsys_payload(dec))
            else:
                lines.extend(inspect_rmsce_payload(dec))
        elif "BASLUS-00640" in s.filename and any(tok in s.filename for tok in ("C_", "M_", "B_", "P_")):
            lines.extend(inspect_anime_maker_payload(s.filename, s.title_sjis, payload))
        else:
            lines.append(f"  - In-game save or auxiliary block (`0x180..0x18F`: `{payload[0x180:0x190].hex(' ')}`)")
    lines.append("")
    return "\n".join(lines)


def main() -> None:
    parser = argparse.ArgumentParser(description="Inspect PS1 Memory Card (.mcr) images.")
    parser.add_argument("mcr_files", nargs="*", type=Path, help="Optional .mcr file paths")
    parser.add_argument("--out", type=Path, default=None, help="Optional markdown report output path")
    args = parser.parse_args()

    targets = args.mcr_files if args.mcr_files else sorted(FIXTURES_DIR.glob("*.mcr"))
    if not targets:
        print(f"No .mcr files found in {FIXTURES_DIR}", file=sys.stderr)
        sys.exit(1)

    report = "\n".join(inspect_mcr_card(p) for p in targets)
    print(report)
    if args.out is not None:
        args.out.parent.mkdir(parents=True, exist_ok=True)
        args.out.write_text(report, encoding="utf-8")
        print(f"Wrote MCR inspection report to {args.out}")


if __name__ == "__main__":
    main()
