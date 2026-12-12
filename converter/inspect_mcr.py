#!/usr/bin/env python3
"""Inspect PS1 Memory Card (.mcr) images, list paired games, and dump block offsets.

Usage:
    python3 converter/inspect_mcr.py [MCR_PATHS...] [--out PATH]
"""

from __future__ import annotations

import argparse
import struct
import sys
from pathlib import Path
from typing import Iterable, List

ROOT = Path(__file__).resolve().parent.parent
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from converter.binary_structs import (
    RMSYS_OFFSETS,
    RM_SAVE_COMP_HEADER,
    SCE_BLOCK_HEADER,
    SCE_EVENT_HEADER,
    clean_ascii,
    parse_encounter_zones_section,
    parse_rmsce_header,
    parse_rmsys_layout,
)
from converter.mcr_transcoder.mcr_reader import (
    MONSTER_DIMS,
    catalog_mcr_cards,
    decompress_rmlz,
    load_mcr_file,
    lzss_decode,
    reconstruct_save_chain,
)

DEFAULT_MCR_DIR = ROOT / "input" / "memory_cards"


def _count_active_records(data: bytes, remap: tuple, rec_base: int, rec_stride: int, phys_slots: int) -> int:
    count = 0
    for log_id in range(1, len(remap)):
        phys_id = remap[log_id]
        if phys_id <= 0 or phys_id >= phys_slots:
            continue
        off = rec_base + phys_id * rec_stride
        if off + rec_stride <= len(data) and data[off] != 0xDB:
            count += 1
    return count


def inspect_rmsys_payload(dec: bytes) -> List[str]:
    layout = parse_rmsys_layout(dec)
    lines: List[str] = [
        f"  - Game Title (`0x0006`): `{layout.game_title}` (`len={len(dec):,}` B / `0x{len(dec):X}`)",
        f"  - Pairing Signature (`0x0018`): `{layout.signature_bytes.hex()}`",
        f"  - Custom Char Slots (`0x0028`): {[(hex(sid), nm) for sid, nm in layout.custom_char_slots]}",
        f"  - Custom Monster Slots (`0x0094`): {[(hex(sid), nm) for sid, nm in layout.custom_monster_slots]}",
        f"  - Custom Title BG Slot (`0x0157`): `{layout.custom_title_bg_name or '—'}`",
    ]

    n_mag = _count_active_records(dec, layout.magic_remap, layout.mag_off, 40, layout.mag_slots)
    n_itm = _count_active_records(dec, layout.item_remap, layout.itm_off, 24, layout.itm_slots)
    n_her = _count_active_records(dec, layout.hero_remap, layout.her_rec_off, 260, layout.her_slots)
    n_cls = _count_active_records(dec, layout.class_remap, layout.cls_off, 52, layout.cls_slots)
    n_mon = _count_active_records(dec, layout.monster_remap, layout.mon_off, 52, layout.mon_slots)
    map_to_sys = struct.unpack_from("<100H", dec, RMSYS_OFFSETS["map_to_sys"][0])
    active_maps = sum(1 for m in map_to_sys if m > 0)

    lines.append(
        f"  - Database Counts: `Heroes={n_her}/{layout.her_slots}`, `Classes={n_cls}/{layout.cls_slots}`, "
        f"`Items={n_itm}/{layout.itm_slots}`, `Magics={n_mag}/{layout.mag_slots}`, `Monsters={n_mon}/{layout.mon_slots}`, "
        f"`Mapped Logical IDs={active_maps}`"
    )
    lines.append(
        f"  - Table Offsets: `magics=0x{layout.mag_off:04X}`, `items=0x{layout.itm_off:04X}`, "
        f"`heroes=0x{layout.her_rec_off:04X}`, `classes=0x{layout.cls_off:04X}`, `monsters=0x{layout.mon_off:04X}`, "
        f"`map_to_sys=0x0588`, `terminology=0x1530`"
    )

    sys_summaries: List[str] = []
    for sp in layout.sys_map_spans:
        mode_str = "template" if sp["mode"] == 2 else "custom"
        sys_summaries.append(f"`SYS[{sp['sys_index']:02d}]@0x{sp['offset']:05X}`({mode_str}:{sp['name']})")

    end_off = layout.encounter_zones_start
    lines.append(
        f"  - SYS Map Blocks (`0x{layout.sys_maps_start:04X}..0x{end_off:05X}`, "
        f"expected_end=`0x{layout.sys_maps_start + layout.sys_maps_sz:05X}`, "
        f"`{len(sys_summaries)}/{layout.num_sys_blocks}` blocks):"
    )
    if sys_summaries:
        lines.append("    - First 6: " + ", ".join(sys_summaries[:6]))
        lines.append("    - Last 4 : " + ", ".join(sys_summaries[-4:]))
    ez_blocks = parse_encounter_zones_section(dec, end_off, layout.num_sys_blocks)
    total_zones = sum(len(b["zones"]) for b in ez_blocks)
    lines.append(
        f"  - Field Section: `0x{layout.world_off:05X}..0x{layout.sys_maps_start:05X}` "
        f"(`sz=0x{layout.field_sz:X}`, `slots={layout.field_slots}`)"
    )
    lines.append(f"  - Encounter Zones: `{len(ez_blocks)}` map blocks, `{total_zones}` zones starting @ `0x{end_off:05X}`")
    return lines


def inspect_rmsce_payload(dec: bytes) -> List[str]:
    hdr = parse_rmsce_header(dec)
    active_maps = sum(1 for x in hdr["map_to_sce"] if x > 0)
    lines: List[str] = [
        f"  - Scenario Data (`len={len(dec):,}` B / `0x{len(dec):X}`), "
        f"`map_to_sce@0x0034` active entries=`{active_maps}`, `num_sce_blocks={hdr['num_sce_blocks']}`"
    ]
    pos = hdr["sce_blocks_start"]
    max_blocks = int(hdr["num_sce_blocks"])
    total_events = 0
    total_clones = 0
    total_pages = 0
    sce_summaries: List[str] = []
    b_idx = 0
    while pos + 14 <= len(dec) and (max_blocks == 0 or b_idx < max_blocks):
        bh = SCE_BLOCK_HEADER.parse(dec, pos)
        blen = bh["block_total_size"]
        if blen < 14 or pos + blen > len(dec):
            break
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
        b_idx += 1

    lines.append(
        f"  - SCE Blocks (`0x082C..0x{pos:05X}`, `{len(sce_summaries)}` blocks): "
        f"`unique_events={total_events}`, `cloned_placements={total_clones}`, `pages={total_pages}`"
    )
    if sce_summaries:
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


def format_save_catalog_summary(mcr_paths: Iterable[Path], include_deleted: bool = False) -> str:
    """Format a user-friendly summary of paired games and Anime Maker slots across `.mcr` cards."""
    paths = sorted(mcr_paths)
    cat = catalog_mcr_cards(paths, include_deleted=include_deleted)
    lines: List[str] = [f"Scanned {len(paths)} memory card image(s):"]

    pairs = cat["pairs"]
    lines.append(f"\nPaired RPG Maker Games ({len(pairs)}):")
    if not pairs:
        lines.append("  (none)")
    for idx, p in enumerate(pairs, start=1):
        lines.append(
            f"  [{idx}] slot={p.slot_letter or '?'} title={p.game_title!r} producer={p.producer!r} "
            f"sig={p.signature_hex}\n"
            f"      RMSYS: {p.sys_info.card_path.name} blk {p.sys_info.block} ({p.sys_info.filename})\n"
            f"      RMSCE: {p.sce_info.card_path.name} blk {p.sce_info.block} ({p.sce_info.filename})"
        )

    if cat["unpaired_sys"] or cat["unpaired_sce"]:
        lines.append("\nUnpaired / Deleted System & Scenario Saves:")
        for s in cat["unpaired_sys"] + cat["unpaired_sce"]:
            tag = " [DELETED]" if s.is_deleted else ""
            lines.append(
                f"  - {s.kind}{tag}: slot={s.slot_letter or '?'} title={s.game_title!r} "
                f"({s.card_path.name} blk {s.block})"
            )

    anime = cat["anime_saves"]
    lines.append(f"\nAnime Maker Assets ({len(anime)}):")
    for a in anime:
        tag = " [DELETED]" if a.is_deleted else ""
        lines.append(f"  - {a.filename}{tag} ({a.card_path.name} blk {a.block}) — {a.title_sjis}")

    return "\n".join(lines)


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

    targets = args.mcr_files if args.mcr_files else sorted(DEFAULT_MCR_DIR.glob("*.mcr"))
    if not targets:
        print(f"No .mcr files found in {DEFAULT_MCR_DIR}", file=sys.stderr)
        sys.exit(1)

    report = "\n".join(inspect_mcr_card(p) for p in targets)
    print(report)
    if args.out is not None:
        args.out.parent.mkdir(parents=True, exist_ok=True)
        args.out.write_text(report, encoding="utf-8")
        print(f"Wrote MCR inspection report to {args.out}")


if __name__ == "__main__":
    main()
