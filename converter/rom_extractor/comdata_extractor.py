"""Extract built-in tilesets, monsters, sprites, map objects, backgrounds, and UI from COMDATA.BIN."""

from __future__ import annotations

import json
import struct
from pathlib import Path
from typing import Any, Dict, Iterable, List, Optional, Tuple

from PIL import Image

from converter.binary_structs import (
    PSX_EXE_HEADER,
    RMSYS_OFFSETS,
    RPG3_COMDATA_ENTRY_COUNT,
    RPG3_COMDATA_TABLE_OFFSET,
    RPG3_GLOBAL_L2_PASS_COUNT,
    RPG3_GLOBAL_L2_PASS_RAM,
    RPG3_MONSTER_GFX_TABLE_OFFSET,
    RPG3_PRIMARY_TILESET_TABLE_OFFSET,
    RPG3_SAMPLE_PAYLOAD_OFFSET,
    RPG3_SAMPLE_SCE_COMDATA_IDX,
    RPG3_SAMPLE_SYS_COMDATA_IDX,
    RPG3_SUB_TILESET_TABLE_OFFSET,
    TIM_BLOCK_HEADER,
    TIM_HEADER,
    RmSysLayout,
    clean_ascii,
    copy_if_changed,
    normalize_anime_name,
    parse_rmsce_header,
    parse_rmsys_layout,
    save_png_if_changed,
    write_text_if_changed,
)
from converter.rom_extractor.exe_tables import extract_tile_animations


def bgr555_to_rgba(val: int, transparent_zero: bool = True) -> Tuple[int, int, int, int]:
    if val == 0 and transparent_zero:
        return (0, 0, 0, 0)
    r = (val & 0x1F) << 3
    g = ((val >> 5) & 0x1F) << 3
    b = ((val >> 10) & 0x1F) << 3
    r |= r >> 5
    g |= g >> 5
    b |= b >> 5
    return (r, g, b, 255)


def decode_palette(raw_bytes: bytes, count: int, transparent_zero: bool = True) -> List[Tuple[int, int, int, int]]:
    vals = struct.unpack_from(f"<{count}H", raw_bytes, 0)
    return [bgr555_to_rgba(v, transparent_zero) for v in vals]


def get_comdata_entry(exe: bytes, com: bytes, idx: int) -> bytes:
    if idx < 0 or idx >= RPG3_COMDATA_ENTRY_COUNT:
        return b""
    off, sz = struct.unpack_from("<II", exe, RPG3_COMDATA_TABLE_OFFSET + idx * 8)
    return com[off : off + sz]


def parse_sample_game_metadata(sys_raw: bytes, sce_raw: bytes) -> Dict[str, Any]:
    """Parse built-in ROM sample game payloads (`COMDATA[801]` RMSYS, `COMDATA[800]` RMSCE)."""
    if len(sys_raw) <= RPG3_SAMPLE_PAYLOAD_OFFSET or len(sce_raw) <= RPG3_SAMPLE_PAYLOAD_OFFSET:
        raise ValueError(
            "Built-in ROM sample game entries are missing or truncated "
            f"(COMDATA[{RPG3_SAMPLE_SCE_COMDATA_IDX}]={len(sce_raw)}B, "
            f"COMDATA[{RPG3_SAMPLE_SYS_COMDATA_IDX}]={len(sys_raw)}B)."
        )
    sys_data = sys_raw[RPG3_SAMPLE_PAYLOAD_OFFSET:]
    sce_data = sce_raw[RPG3_SAMPLE_PAYLOAD_OFFSET:]
    layout = parse_rmsys_layout(sys_data)
    sce_hdr = parse_rmsce_header(sce_data)
    display_title = str(sce_hdr.get("game_title", "")).strip() or layout.game_title
    producer = clean_ascii(sys_data[0x01A5:0x01B7])
    map_to_sys = struct.unpack_from("<100H", sys_data, RMSYS_OFFSETS["map_to_sys"][0])
    active_maps = sum(1 for m in map_to_sys if m > 0)
    return {
        "display_title": display_title,
        "producer": producer,
        "active_maps": active_maps,
        "sys_data": sys_data,
        "sce_data": sce_data,
        "layout": layout,
        "sce_hdr": sce_hdr,
    }


def extract_sample_game_payloads(exe_data: bytes, com_data: bytes) -> Dict[str, Any]:
    """Extract and parse the built-in ROM sample RPG from `COMDATA[800..801]`."""
    sce_raw = get_comdata_entry(exe_data, com_data, RPG3_SAMPLE_SCE_COMDATA_IDX)
    sys_raw = get_comdata_entry(exe_data, com_data, RPG3_SAMPLE_SYS_COMDATA_IDX)
    return parse_sample_game_metadata(sys_raw, sce_raw)


def parse_tim_at(data: bytes, offset: int = 0) -> Tuple[Dict[str, Any], int]:
    hdr = TIM_HEADER.parse(data, offset)
    if hdr["magic"] != 0x10:
        raise ValueError(f"Invalid TIM magic at 0x{offset:X}: 0x{hdr['magic']:X}")
    pos = offset + 8
    clut = None
    if hdr["flag"] & 8:
        cb = TIM_BLOCK_HEADER.parse(data, pos)
        clut = {
            "cx": cb["vram_x"],
            "cy": cb["vram_y"],
            "cw": cb["w"],
            "ch": cb["h"],
            "raw": data[pos + 12 : pos + cb["byte_len"]],
        }
        pos += cb["byte_len"]
    pix = None
    if pos + 12 <= len(data):
        pb = TIM_BLOCK_HEADER.parse(data, pos)
        pix = {
            "px": pb["vram_x"],
            "py": pb["vram_y"],
            "pw": pb["w"],
            "ph": pb["h"],
            "raw": data[pos + 12 : pos + pb["byte_len"]],
        }
        pos += pb["byte_len"]
    return {"flag": hdr["flag"], "bpp": hdr["flag"] & 3, "clut": clut, "pix": pix}, pos


def parse_tim(data: bytes) -> Dict[str, Any]:
    tim, _ = parse_tim_at(data, 0)
    return tim


def parse_tim_stream(data: bytes) -> List[Dict[str, Any]]:
    tims: List[Dict[str, Any]] = []
    pos = 0
    while pos + 8 <= len(data):
        if struct.unpack_from("<I", data, pos)[0] != 0x10:
            break
        tim, pos = parse_tim_at(data, pos)
        tims.append(tim)
    return tims


def render_4bpp_tile(
    pix_raw: bytes,
    stride_bytes: int,
    tx: int,
    ty: int,
    tw: int,
    th: int,
    pal: List[Tuple[int, int, int, int]],
    transparent_zero: bool = True,
) -> Image.Image:
    img = Image.new("RGBA", (tw, th), (0, 0, 0, 0))
    px = img.load()
    for y in range(th):
        row_off = (ty + y) * stride_bytes
        for x in range(tw):
            sx = tx + x
            b = pix_raw[row_off + (sx // 2)]
            cidx = (b & 0x0F) if (sx % 2 == 0) else (b >> 4)
            if cidx == 0 and transparent_zero:
                px[x, y] = (0, 0, 0, 0)
            else:
                px[x, y] = pal[cidx]
    return img


def _render_8bpp_with_palette(
    pix: Dict[str, Any],
    pal: List[Tuple[int, int, int, int]],
    transparent_zero: bool = True,
) -> Image.Image:
    w, h = pix["pw"] * 2, pix["ph"]
    raw = pix["raw"]
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = img.load()
    for y in range(h):
        row_off = y * w
        for x in range(w):
            if row_off + x >= len(raw):
                break
            cidx = raw[row_off + x]
            if cidx == 0 and transparent_zero:
                px[x, y] = (0, 0, 0, 0)
            else:
                px[x, y] = pal[cidx]
    return img


def _decode_8bpp_palette(clut_raw: bytes, transparent_zero: bool = True) -> List[Tuple[int, int, int, int]]:
    pal = decode_palette(clut_raw[:512], min(256, len(clut_raw) // 2), transparent_zero=transparent_zero)
    while len(pal) < 256:
        pal.append((0, 0, 0, 0))
    return pal


def render_8bpp_tim(
    pix: Dict[str, Any],
    clut_raw: bytes,
    transparent_zero: bool = True,
) -> Image.Image:
    pal = _decode_8bpp_palette(clut_raw, transparent_zero=transparent_zero)
    return _render_8bpp_with_palette(pix, pal, transparent_zero=transparent_zero)


def _build_gl2_aligned_coords(num_tiles: int) -> Tuple[List[Tuple[int, int]], int]:
    coords: List[Tuple[int, int]] = [(0, 0)] * num_tiles
    for tid in range(min(87, num_tiles)):
        coords[tid] = (tid % 10, tid // 10)
    if num_tiles > 144:
        coords[143] = (8, 8)
        coords[144] = (9, 8)
    for i in range(28):
        f0 = 87 + i * 2
        col = i % 10
        row_top = 9 + (i // 10) * 2
        if f0 + 1 < num_tiles:
            coords[f0 + 1] = (col, row_top)
        if f0 < num_tiles:
            coords[f0] = (col, row_top + 1)
    for j in range(12):
        f0 = 145 + j * 4
        col = (j % 5) * 2
        row_top = 15 + (j // 5) * 2
        if f0 + 2 < num_tiles:
            coords[f0 + 2] = (col, row_top)
        if f0 + 3 < num_tiles:
            coords[f0 + 3] = (col + 1, row_top)
        if f0 < num_tiles:
            coords[f0] = (col, row_top + 1)
        if f0 + 1 < num_tiles:
            coords[f0 + 1] = (col + 1, row_top + 1)
    rem_idx = 0
    for tid in range(193, num_tiles):
        coords[tid] = (4 + (rem_idx % 6), 20 + (rem_idx // 6))
        rem_idx += 1
    max_row = max((r for _, r in coords), default=0) + 1
    return coords, max_row


def _load_anime_lookup(anime_dir: Optional[Path], section: str) -> Dict[str, Path]:
    """Build normalized slot_key -> PNG path lookup from `anime_maker/manifest.json`."""
    if anime_dir is None or not anime_dir.exists():
        return {}
    manifest_path = anime_dir / "manifest.json"
    if not manifest_path.exists():
        return {}
    data = json.loads(manifest_path.read_text(encoding="utf-8"))
    entries = list(data.get(section, []))
    # Process deleted entries first so active saves overwrite them deterministically.
    ordered = sorted(entries, key=lambda e: (not bool(e.get("deleted", False)), str(e.get("file", ""))))
    lookup: Dict[str, Path] = {}
    for entry in ordered:
        fname = entry.get("file")
        if not fname:
            continue
        p = anime_dir / str(fname)
        if not p.exists():
            continue
        for raw_key in (entry.get("slot_key", ""), entry.get("name", "")):
            norm = normalize_anime_name(str(raw_key)).lower()
            if norm:
                lookup[norm] = p
                lookup[norm.replace("_", " ")] = p
                lookup[norm.replace(" ", "")] = p
    return lookup


def _resolve_anime_entry(lookup: Dict[str, Path], slot_name: str) -> Optional[Path]:
    norm = normalize_anime_name(slot_name).lower()
    for candidate in (norm, norm.replace("_", " "), norm.replace(" ", "")):
        if candidate in lookup:
            return lookup[candidate]
    return None


def rotate_clut_palette(
    pal: List[Tuple[int, int, int, int]],
    start_color: int,
    num_colors: int,
    step: int,
    direction: int = -1,
) -> List[Tuple[int, int, int, int]]:
    """Rotate a contiguous CLUT color slice matching `RPG3.EXE` `0x80046A98`."""
    if num_colors < 2 or start_color < 0 or start_color + num_colors > len(pal):
        return list(pal)
    seg = pal[start_color : start_color + num_colors]
    k = step % num_colors
    if k == 0:
        rot = list(seg)
    elif direction != 0:
        # MIPS direction != 0 (all ROM entries = -1): memmove down 1, pal[end] = old pal[start]
        rot = seg[k:] + seg[:k]
    else:
        # MIPS direction == 0: memmove up 1, pal[start] = old pal[end]
        rot = seg[-k:] + seg[:-k]
    return pal[:start_color] + rot + pal[start_color + num_colors :]


def _tile_uses_color_range(
    pix_raw: bytes,
    stride_bytes: int,
    tx: int,
    ty: int,
    start_color: int,
    num_colors: int,
    tw: int = 24,
    th: int = 24,
) -> bool:
    """Return True if any 4bpp pixel in the tile indexes into `[start_color, start_color + num_colors)`."""
    end_color = start_color + num_colors
    for y in range(th):
        row_off = (ty + y) * stride_bytes
        for x in range(tw):
            sx = tx + x
            b = pix_raw[row_off + (sx // 2)]
            cidx = (b & 0x0F) if (sx % 2 == 0) else (b >> 4)
            if start_color <= cidx < end_color:
                return True
    return False


def _build_animated_strip_atlas(
    candidates: List[Dict[str, Any]],
    out_path: Optional[Path],
) -> Tuple[Optional[str], List[Dict[str, Any]]]:
    """Render horizontal animation strips (1 tile row x num_frames cols) for genuinely animated tiles."""
    active: List[Tuple[Dict[str, Any], List[Image.Image]]] = []
    for cand in sorted(candidates, key=lambda c: int(c["tid"])):
        anim = cand["anim"]
        start = int(anim["start_color"])
        num_colors = int(anim["num_colors"])
        direction = int(anim["direction"])
        if num_colors < 2:
            continue
        if not _tile_uses_color_range(
            cand["pix_raw"],
            int(cand["stride_bytes"]),
            int(cand["tx"]),
            int(cand["ty"]),
            start,
            num_colors,
        ):
            continue
        frames: List[Image.Image] = []
        for step in range(num_colors):
            pal_step = rotate_clut_palette(cand["pal"], start, num_colors, step, direction)
            frames.append(
                render_4bpp_tile(
                    cand["pix_raw"],
                    int(cand["stride_bytes"]),
                    int(cand["tx"]),
                    int(cand["ty"]),
                    24,
                    24,
                    pal_step,
                    transparent_zero=True,
                )
            )
        base_bytes = frames[0].tobytes()
        if all(f.tobytes() == base_bytes for f in frames[1:]):
            continue
        active.append((cand, frames))

    if not active:
        return None, []

    meta_list: List[Dict[str, Any]] = []
    for row, (cand, frames) in enumerate(active):
        anim = cand["anim"]
        meta_list.append({
            "tid": int(cand["tid"]),
            "row": row,
            "num_frames": len(frames),
            "frame_delay": int(anim["frame_delay"]),
            "direction": int(anim["direction"]),
            "pal_idx": int(anim["pal_idx"]),
            "start_color": int(anim["start_color"]),
            "pass_byte": int(cand["pass_byte"]),
            "is_gl2": bool(cand["is_gl2"]),
            "is_primary_l2": bool(cand["is_primary_l2"]),
        })

    if out_path is None:
        return None, meta_list

    max_frames = max(len(frames) for _, frames in active)
    atlas = Image.new("RGBA", (max_frames * 24, len(active) * 24), (0, 0, 0, 0))
    for row, (_cand, frames) in enumerate(active):
        for col, fimg in enumerate(frames):
            atlas.paste(fimg, (col * 24, row * 24))
    save_png_if_changed(atlas, out_path)
    return out_path.name, meta_list


def extract_tilesets(
    exe: bytes,
    com: bytes,
    out_assets_dir: Path,
    extra_rec_ids: Optional[Iterable[int]] = None,
    extra_sub_ids: Optional[Iterable[int]] = None,
) -> Dict[str, Any]:
    out_ts_dir = out_assets_dir / "tilesets"
    out_ts_dir.mkdir(parents=True, exist_ok=True)
    tile_anims = extract_tile_animations(exe)

    rec_ids = set(int(x) for x in extra_rec_ids if 0 <= int(x) < 249) if extra_rec_ids is not None else {0}
    if not rec_ids:
        rec_ids = {0}

    used_sub_ids = (
        set(int(x) for x in extra_sub_ids if 1 <= int(x) <= 26)
        if extra_sub_ids is not None
        else set(range(1, 27))
    )

    manifest: Dict[str, Any] = {"primary_tilesets": {}, "sub_tilesets": {}}
    rendered_cache: Dict[Tuple[int, int, int, int], str] = {}
    anim_rendered_cache: Dict[Tuple[Any, ...], Tuple[Optional[str], List[Dict[str, Any]]]] = {}
    tim_cache: Dict[Tuple[int, int, int], Tuple[List[List[Tuple[int, int, int, int]]], Dict[int, Any]]] = {}

    def _get_primary_tim_pages(
        t0: int, t1: int, t2: int
    ) -> Tuple[List[List[Tuple[int, int, int, int]]], Dict[int, Any]]:
        tkey = (t0, t1, t2)
        if tkey not in tim_cache:
            tim0 = parse_tim(get_comdata_entry(exe, com, t0))
            clut_raw = tim0["clut"]["raw"]
            subpals = [
                decode_palette(clut_raw[i * 32 : (i + 1) * 32], 16, transparent_zero=True)
                for i in range(len(clut_raw) // 32)
            ]
            pages = {0: tim0["pix"]}
            if t1 != 0xFFFF:
                pages[1] = parse_tim(get_comdata_entry(exe, com, t1))["pix"]
            if t2 != 0xFFFF:
                pages[2] = parse_tim(get_comdata_entry(exe, com, t2))["pix"]
            tim_cache[tkey] = (subpals, pages)
        return tim_cache[tkey]

    for rec_id in sorted(rec_ids):
        off = RPG3_PRIMARY_TILESET_TABLE_OFFSET + rec_id * 20
        dims, c1, c2, t0, t1, t2, pal_idx, l1_idx, l2_idx, pass_idx = struct.unpack_from("<10H", exe, off)
        w = (dims & 0xFF) if dims else 65
        h = (dims >> 8) if dims else 65

        pal_meta = list(get_comdata_entry(exe, com, pal_idx))
        pass_meta = list(get_comdata_entry(exe, com, pass_idx))
        num_tiles = len(pal_meta)

        key = (t0, t1, t2, pal_idx)
        if key not in rendered_cache:
            subpals, pages = _get_primary_tim_pages(t0, t1, t2)
            max_tid = (c2 + (num_tiles - c1) - 1) if num_tiles > c1 else (num_tiles - 1)
            rows = (max_tid + 10) // 10
            atlas = Image.new("RGBA", (240, max(1, rows) * 24), (0, 0, 0, 0))
            for p_i in range(num_tiles):
                tid = p_i if p_i < c1 else (c2 + (p_i - c1))
                page_idx = tid // 100
                pinfo = pages.get(page_idx)
                if pinfo is None:
                    continue
                local_id = tid % 100
                t_row, t_col = local_id // 10, local_id % 10
                if (t_row + 1) * 24 > pinfo["ph"]:
                    continue
                sub_idx = pal_meta[p_i]
                pal = subpals[sub_idx] if sub_idx < len(subpals) else subpals[0]
                timg = render_4bpp_tile(
                    pinfo["raw"], pinfo["pw"] * 2, t_col * 24, t_row * 24, 24, 24, pal, transparent_zero=True
                )
                atlas.paste(timg, (t_col * 24, (tid // 10) * 24))

            fname = f"tileset_rec_{rec_id:03d}.png"
            save_png_if_changed(atlas, out_ts_dir / fname)
            rendered_cache[key] = fname

        rec_anim_entries = tile_anims.get("primary", {}).get(str(rec_id), [])
        anim_by_pal = {int(e["pal_idx"]): e for e in rec_anim_entries}
        anim_sig = tuple(
            (e["pal_idx"], e["frame_delay"], e["direction"], e["start_color"], e["num_colors"])
            for e in rec_anim_entries
        )
        anim_key = (t0, t1, t2, pal_idx, c1, c2, anim_sig)
        if not anim_by_pal:
            anim_fname, anim_meta = None, []
        else:
            if anim_key not in anim_rendered_cache:
                subpals, pages = _get_primary_tim_pages(t0, t1, t2)
                candidates: List[Dict[str, Any]] = []
                for p_i in range(num_tiles):
                    sub_idx = pal_meta[p_i]
                    if sub_idx not in anim_by_pal:
                        continue
                    tid = p_i if p_i < c1 else (c2 + (p_i - c1))
                    pinfo = pages.get(tid // 100)
                    if pinfo is None:
                        continue
                    local_id = tid % 100
                    t_row, t_col = local_id // 10, local_id % 10
                    if (t_row + 1) * 24 > pinfo["ph"]:
                        continue
                    pal = subpals[sub_idx] if sub_idx < len(subpals) else subpals[0]
                    pass_byte = pass_meta[p_i] if p_i < len(pass_meta) else 0
                    candidates.append({
                        "tid": tid,
                        "pass_byte": pass_byte,
                        "is_gl2": False,
                        "is_primary_l2": p_i >= c1,
                        "pix_raw": pinfo["raw"],
                        "stride_bytes": pinfo["pw"] * 2,
                        "tx": t_col * 24,
                        "ty": t_row * 24,
                        "pal": pal,
                        "anim": anim_by_pal[sub_idx],
                    })
                anim_rendered_cache[anim_key] = _build_animated_strip_atlas(
                    candidates, out_ts_dir / f"tileset_rec_{rec_id:03d}_anim.png"
                )
            anim_fname, anim_meta = anim_rendered_cache[anim_key]

        manifest["primary_tilesets"][str(rec_id)] = {
            "rec_id": rec_id,
            "default_width": w,
            "default_height": h,
            "c1": c1,
            "c2": c2,
            "tim_pages": [t0, t1 if t1 != 0xFFFF else None, t2 if t2 != 0xFFFF else None],
            "pal_meta_comdata": pal_idx,
            "l1_comdata": l1_idx if l1_idx != 0xFFFF else None,
            "l2_comdata": l2_idx if l2_idx != 0xFFFF else None,
            "pass_meta_comdata": pass_idx,
            "num_tiles": num_tiles,
            "atlas_file": rendered_cache[key],
            "anim_atlas_file": anim_fname,
            "animated_tiles": anim_meta,
            "pal_meta": pal_meta,
            "pass_meta": pass_meta,
        }

    for sub_id in range(1, 27):
        off = RPG3_SUB_TILESET_TABLE_OFFSET + sub_id * 8
        dims, tim_idx, pal_idx, map_idx = struct.unpack_from("<4H", exe, off)
        pal_meta = list(get_comdata_entry(exe, com, pal_idx))
        tile_map = list(get_comdata_entry(exe, com, map_idx))
        tim_data = parse_tim(get_comdata_entry(exe, com, tim_idx))
        clut_raw = tim_data["clut"]["raw"]
        subpals = [
            decode_palette(clut_raw[i * 32 : (i + 1) * 32], 16, transparent_zero=True)
            for i in range(len(clut_raw) // 32)
        ]
        pinfo = tim_data["pix"]
        num_tiles = len(pal_meta)
        rows = (num_tiles + 9) // 10
        atlas = Image.new("RGBA", (240, max(1, rows) * 24), (0, 0, 0, 0))
        sub_anim_entries = tile_anims.get("sub", {}).get(str(sub_id), [])
        sub_anim_by_pal = {int(e["pal_idx"]): e for e in sub_anim_entries}
        sub_candidates: List[Dict[str, Any]] = []
        for tid in range(num_tiles):
            t_row, t_col = tid // 10, tid % 10
            if (t_row + 1) * 24 > pinfo["ph"]:
                continue
            sub_idx = pal_meta[tid]
            pal = subpals[sub_idx] if sub_idx < len(subpals) else subpals[0]
            timg = render_4bpp_tile(
                pinfo["raw"], pinfo["pw"] * 2, t_col * 24, t_row * 24, 24, 24, pal, transparent_zero=True
            )
            atlas.paste(timg, (t_col * 24, t_row * 24))
            if sub_idx in sub_anim_by_pal:
                sub_candidates.append({
                    "tid": tid,
                    "pass_byte": 0,
                    "is_gl2": False,
                    "is_primary_l2": False,
                    "pix_raw": pinfo["raw"],
                    "stride_bytes": pinfo["pw"] * 2,
                    "tx": t_col * 24,
                    "ty": t_row * 24,
                    "pal": pal,
                    "anim": sub_anim_by_pal[sub_idx],
                })

        fname = f"sub_tileset_{sub_id:02d}.png"
        if sub_id in used_sub_ids:
            save_png_if_changed(atlas, out_ts_dir / fname)
        sub_anim_out = (out_ts_dir / f"sub_tileset_{sub_id:02d}_anim.png") if sub_id in used_sub_ids else None
        sub_anim_fname, sub_anim_meta = _build_animated_strip_atlas(sub_candidates, sub_anim_out)
        manifest["sub_tilesets"][str(sub_id)] = {
            "sub_id": sub_id,
            "dims": dims,
            "tim_comdata": tim_idx,
            "pal_meta_comdata": pal_idx,
            "tile_map_comdata": map_idx,
            "num_tiles": num_tiles,
            "atlas_file": fname if sub_id in used_sub_ids else None,
            "anim_atlas_file": sub_anim_fname,
            "animated_tiles": sub_anim_meta,
            "pal_meta": pal_meta,
            "tile_map": tile_map,
        }

    tim_f0 = parse_tim(get_comdata_entry(exe, com, 674))["pix"]
    tim_f1 = parse_tim(get_comdata_entry(exe, com, 675))["pix"]
    tim_f2 = parse_tim(get_comdata_entry(exe, com, 676))["pix"]
    tim_f3 = parse_tim(get_comdata_entry(exe, com, 677))["pix"]
    clut_f = parse_tim(get_comdata_entry(exe, com, 678))["clut"]["raw"]
    f_subpals = [
        decode_palette(clut_f[i * 32 : (i + 1) * 32], 16, transparent_zero=True)
        for i in range(len(clut_f) // 32)
    ]
    f_pal_meta = list(get_comdata_entry(exe, com, 672))
    f_pass_meta = list(get_comdata_entry(exe, com, 673))
    f_pages = {0: tim_f0, 1: tim_f1, 2: tim_f2, 3: tim_f3}
    total_field_tiles = len(f_pal_meta)
    f_atlas = Image.new("RGBA", (240, max(1, (total_field_tiles + 9) // 10) * 24), (0, 0, 0, 0))
    for tid in range(total_field_tiles):
        pinfo = f_pages.get(tid // 100)
        if pinfo is None:
            continue
        lid = tid % 100
        tr, tc = lid // 10, lid % 10
        if (tr + 1) * 24 > pinfo["ph"]:
            continue
        sub_idx = f_pal_meta[tid]
        pal = f_subpals[sub_idx] if sub_idx < len(f_subpals) else f_subpals[0]
        timg = render_4bpp_tile(
            pinfo["raw"], pinfo["pw"] * 2, tc * 24, tr * 24, 24, 24, pal, transparent_zero=True
        )
        f_atlas.paste(timg, ((tid % 10) * 24, (tid // 10) * 24))
    save_png_if_changed(f_atlas, out_ts_dir / "field_tileset.png")
    manifest["field_tileset"] = {
        "atlas_file": "field_tileset.png",
        "num_tiles": len(f_pal_meta),
        "pal_meta": f_pal_meta,
        "pass_meta": f_pass_meta,
    }

    gl2_p0 = parse_tim(get_comdata_entry(exe, com, 683))["pix"]
    gl2_p1 = parse_tim(get_comdata_entry(exe, com, 684))["pix"]
    gl2_clut = parse_tim(get_comdata_entry(exe, com, 687))["clut"]["raw"]
    gl2_pal_meta = list(get_comdata_entry(exe, com, 682))
    t_addr = PSX_EXE_HEADER.parse(exe, 0)["t_addr"]
    gl2_pass_off = (RPG3_GLOBAL_L2_PASS_RAM - t_addr) + 0x800
    gl2_pass_meta = list(exe[gl2_pass_off : gl2_pass_off + RPG3_GLOBAL_L2_PASS_COUNT])
    gl2_coords, gl2_rows = _build_gl2_aligned_coords(len(gl2_pal_meta))
    gl2_atlas = Image.new("RGBA", (240, gl2_rows * 24), (0, 0, 0, 0))
    gl2_anim_entries = tile_anims.get("global_l2", [])
    gl2_anim_by_pal = {int(e["pal_idx"]): e for e in gl2_anim_entries}
    gl2_candidates: List[Dict[str, Any]] = []
    for tid in range(len(gl2_pal_meta)):
        pinfo = gl2_p0 if tid < 100 else gl2_p1
        lid = tid % 100
        tr, tc = lid // 10, lid % 10
        if (tr + 1) * 24 > pinfo["ph"]:
            continue
        pal_id = gl2_pal_meta[tid]
        prow, pcol = pal_id // 28, pal_id % 28
        poff = (prow * 448 + pcol * 16) * 2
        pal = decode_palette(gl2_clut[poff : poff + 32], 16, transparent_zero=True)
        timg = render_4bpp_tile(
            pinfo["raw"], pinfo["pw"] * 2, tc * 24, tr * 24, 24, 24, pal, transparent_zero=True
        )
        dc, dr = gl2_coords[tid]
        gl2_atlas.paste(timg, (dc * 24, dr * 24))
        if pal_id in gl2_anim_by_pal:
            gl2_candidates.append({
                "tid": tid,
                "pass_byte": gl2_pass_meta[tid] if tid < len(gl2_pass_meta) else 0,
                "is_gl2": True,
                "is_primary_l2": False,
                "pix_raw": pinfo["raw"],
                "stride_bytes": pinfo["pw"] * 2,
                "tx": tc * 24,
                "ty": tr * 24,
                "pal": pal,
                "anim": gl2_anim_by_pal[pal_id],
            })
    save_png_if_changed(gl2_atlas, out_ts_dir / "tileset_global_l2.png")
    gl2_anim_fname, gl2_anim_meta = _build_animated_strip_atlas(
        gl2_candidates, out_ts_dir / "tileset_global_l2_anim.png"
    )
    manifest["global_l2"] = {
        "atlas_file": "tileset_global_l2.png",
        "anim_atlas_file": gl2_anim_fname,
        "animated_tiles": gl2_anim_meta,
        "num_tiles": len(gl2_pal_meta),
        "pal_meta": gl2_pal_meta,
        "pass_meta": gl2_pass_meta,
        "tile_coords": [[c, r] for c, r in gl2_coords],
    }

    write_text_if_changed(out_ts_dir / "manifest.json", json.dumps(manifest, indent=2))
    return manifest


def decode_builtin_monster(exe: bytes, com: bytes, gfx_id: int, pal_idx: int = 0) -> Tuple[Image.Image, bool]:
    if gfx_id <= 0 or gfx_id >= 100:
        return Image.new("RGBA", (48, 48), (0, 0, 0, 0)), True
    _, com_idx = struct.unpack_from("<HH", exe, RPG3_MONSTER_GFX_TABLE_OFFSET + gfx_id * 4)
    if com_idx == 0:
        return Image.new("RGBA", (48, 48), (0, 0, 0, 0)), True
    data = get_comdata_entry(exe, com, com_idx)
    if len(data) < 0x880 + 20:
        return Image.new("RGBA", (48, 48), (0, 0, 0, 0)), True
    pal_off = (pal_idx & 3) * 0x220 + 20
    pal = decode_palette(data[pal_off : pal_off + 128], 64, transparent_zero=True)
    _, _, _, pw, ph = struct.unpack_from("<IHHHH", data, 0x880 + 8)
    width, height = pw * 2, ph
    pix_raw = data[0x880 + 20 : 0x880 + 20 + width * height]
    img = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    px_access = img.load()
    for y in range(height):
        row_off = y * width
        for x in range(width):
            cidx = pix_raw[row_off + x]
            px_access[x, y] = (0, 0, 0, 0) if (cidx == 0 or cidx >= 64) else pal[cidx]
    return img, False


def extract_monsters(
    exe: bytes,
    com: bytes,
    out_assets_dir: Path,
    sys_data: Optional[bytes] = None,
    anime_monsters_dir: Optional[Path] = None,
    layout: Optional[RmSysLayout] = None,
) -> List[Dict[str, Any]]:
    out_mon_dir = out_assets_dir / "monsters"
    out_mon_dir.mkdir(parents=True, exist_ok=True)

    resolved_layout = layout or (parse_rmsys_layout(sys_data) if sys_data is not None else None)
    custom_monster_files: Dict[int, Path] = {}
    if resolved_layout is not None:
        anime_lookup = _load_anime_lookup(anime_monsters_dir, "monsters")
        for gid, slot_name in resolved_layout.custom_monster_slots:
            matched = _resolve_anime_entry(anime_lookup, slot_name)
            if matched is not None:
                custom_monster_files[gid] = matched

    monsters_meta: List[Dict[str, Any]] = []
    if sys_data is not None and resolved_layout is not None:
        mon_off = resolved_layout.mon_off
        mon_count = resolved_layout.mon_sz // 52
    else:
        mon_off = 0
        mon_count = 0

    for m_id in range(mon_count):
        rec = sys_data[mon_off + m_id * 52 : mon_off + (m_id + 1) * 52]  # type: ignore[index]
        if rec[0] == 0xDB:
            continue
        name = clean_ascii(rec[:12])
        gfx_id = rec[12]
        pal_idx = (rec[32] >> 1) & 3
        hp, mp, atk, df, agi, mdef, exp, gold = struct.unpack_from("<8H", rec, 14)

        is_empty = False
        if gfx_id in custom_monster_files:
            img = Image.open(custom_monster_files[gfx_id]).convert("RGBA")
            px = img.load()
            bg = px[0, 0]
            for y in range(img.height):
                for x in range(img.width):
                    if px[x, y][:3] == bg[:3]:
                        px[x, y] = (0, 0, 0, 0)
            is_custom = True
        else:
            img, is_empty = decode_builtin_monster(exe, com, gfx_id, pal_idx)
            is_custom = False

        safe_name = "".join(c if c.isalnum() else "_" for c in name).strip("_")
        fname = f"monster_{m_id + 1:02d}_{safe_name}.png"
        save_png_if_changed(img, out_mon_dir / fname)
        monsters_meta.append({
            "id": m_id + 1,
            "physical_index": m_id,
            "name": name,
            "gfx_id": gfx_id,
            "palette_idx": pal_idx,
            "is_custom": is_custom,
            "is_empty": is_empty,
            "width": img.width,
            "height": img.height,
            "sprite_file": fname,
            "hp": hp,
            "mp": mp,
            "atk": atk,
            "def": df,
            "agi": agi,
            "mdef": mdef,
            "exp": exp,
            "gold": gold,
        })

    write_text_if_changed(out_mon_dir / "manifest.json", json.dumps(monsters_meta, indent=2))
    return monsters_meta


def extract_sprites(
    exe: bytes,
    com: bytes,
    out_assets_dir: Path,
    anime_dir: Optional[Path] = None,
    layout: Optional[RmSysLayout] = None,
) -> Dict[str, Any]:
    out_spr_dir = out_assets_dir / "sprites"
    out_spr_dir.mkdir(parents=True, exist_ok=True)
    manifest: Dict[str, Any] = {"custom_characters": {}, "builtin_characters": {}, "map_objects": {}}

    if layout is not None:
        char_lookup = _load_anime_lookup(anime_dir, "characters")
        for spr_id, slot_name in layout.custom_char_slots:
            src = _resolve_anime_entry(char_lookup, slot_name)
            if src is None or not src.exists():
                continue
            safe_slot = "".join(c if c.isalnum() else "_" for c in slot_name).strip("_") or f"slot_{spr_id:02X}"
            dst_name = f"char_custom_{spr_id:02X}_{safe_slot}.png"
            save_png_if_changed(Image.open(src).convert("RGBA"), out_spr_dir / dst_name)
            manifest["custom_characters"][str(spr_id)] = {
                "sprite_id": spr_id,
                "name": slot_name,
                "file": dst_name,
                "width": 72,
                "height": 96,
            }

    sheets_pix = [parse_tim(get_comdata_entry(exe, com, 789 + i))["pix"]["raw"] for i in range(7)]
    clut_vars = [parse_tim(get_comdata_entry(exe, com, 796 + v))["clut"]["raw"] for v in range(4)]

    def get_char_pal(c_idx: int, pal_var: int = 0) -> List[Tuple[int, int, int, int]]:
        row, col = c_idx // 17, c_idx % 17
        off = (row * 272 + col * 16) * 2
        return decode_palette(clut_vars[pal_var & 3][off : off + 32], 16, transparent_zero=True)

    for c_idx in range(68):
        spr_id = c_idx + 1
        variant_files: List[str] = []
        for pvar in range(4):
            pal = get_char_pal(c_idx, pvar)
            char_sheet = Image.new("RGBA", (72, 96), (0, 0, 0, 0))
            for f in range(9):
                k = c_idx * 9 + f
                global_row, col = k // 11, k % 11
                sheet_idx, row_in_sheet = global_row // 8, global_row % 8
                frame_img = render_4bpp_tile(
                    sheets_pix[sheet_idx], 128, col * 23, row_in_sheet * 32, 23, 32, pal, transparent_zero=True
                )
                char_sheet.paste(frame_img, ((f % 3) * 24, (f // 3) * 32))
            vname = f"char_builtin_{spr_id:02X}.png" if pvar == 0 else f"char_builtin_{spr_id:02X}_p{pvar}.png"
            save_png_if_changed(char_sheet, out_spr_dir / vname)
            variant_files.append(vname)
        manifest["builtin_characters"][str(spr_id)] = {
            "sprite_id": spr_id,
            "file": variant_files[0],
            "variant_files": variant_files,
            "width": 72,
            "height": 96,
        }

    pix_683 = parse_tim(get_comdata_entry(exe, com, 683))["pix"]["raw"]
    pix_684 = parse_tim(get_comdata_entry(exe, com, 684))["pix"]["raw"]
    pal_map_682 = list(get_comdata_entry(exe, com, 682))
    t_addr = PSX_EXE_HEADER.parse(exe, 0)["t_addr"] if len(exe) >= PSX_EXE_HEADER.size else 0x80010080
    gl2_pass_off = (RPG3_GLOBAL_L2_PASS_RAM - t_addr) + 0x800
    if 0 <= gl2_pass_off and gl2_pass_off + RPG3_GLOBAL_L2_PASS_COUNT <= len(exe):
        gl2_pass_tbl = list(exe[gl2_pass_off : gl2_pass_off + RPG3_GLOBAL_L2_PASS_COUNT])
    else:
        gl2_pass_tbl = list(get_comdata_entry(exe, com, 685))
    tims_687 = parse_tim_stream(get_comdata_entry(exe, com, 687))
    clut_vars_687 = [t["clut"]["raw"] for t in tims_687 if t.get("clut")]
    tile_anims = extract_tile_animations(exe)
    gl2_anim_by_pal = {int(e["pal_idx"]): e for e in tile_anims.get("global_l2", [])}

    def render_obj_frame(obj_frame_idx: int, pal_var: int = 0, clut_step: int = 0) -> Image.Image:
        idx = max(0, min(199, obj_frame_idx))
        raw = pix_683 if idx < 100 else pix_684
        local = idx if idx < 100 else (idx - 100)
        row, col = local // 10, local % 10
        pal_id = pal_map_682[idx] if idx < len(pal_map_682) else 0
        prow, pcol = pal_id // 28, pal_id % 28
        poff = (prow * 448 + pcol * 16) * 2
        craw = clut_vars_687[pal_var % len(clut_vars_687)]
        pal = decode_palette(craw[poff : poff + 32], 16, transparent_zero=True)
        if clut_step > 0 and pal_id in gl2_anim_by_pal:
            anim = gl2_anim_by_pal[pal_id]
            pal = rotate_clut_palette(
                pal,
                int(anim["start_color"]),
                int(anim["num_colors"]),
                clut_step,
                int(anim["direction"]),
            )
        return render_4bpp_tile(raw, 120, col * 24, row * 24, 24, 24, pal, transparent_zero=True)

    def _compose_obj_image(
        frames: List[int],
        w_cells: int,
        h_cells: int,
        pvar: int,
        clut_step: int = 0,
    ) -> Image.Image:
        obj_img = Image.new("RGBA", (24 * w_cells, 24 * h_cells), (0, 0, 0, 0))
        if w_cells == 1 and h_cells == 1:
            if frames[0] < 200:
                obj_img.paste(render_obj_frame(frames[0], pvar, clut_step), (0, 0))
        elif w_cells == 1 and h_cells == 2:
            if frames[1] < 200:
                obj_img.paste(render_obj_frame(frames[1], pvar, clut_step), (0, 0))
            if frames[0] < 200:
                obj_img.paste(render_obj_frame(frames[0], pvar, clut_step), (0, 24))
        elif w_cells == 2 and h_cells == 1:
            for cx in range(2):
                if frames[cx] < 200:
                    obj_img.paste(render_obj_frame(frames[cx], pvar, clut_step), (cx * 24, 0))
        else:
            for idx_f, (cx, ry) in zip(frames, [(0, 24), (24, 24), (0, 0), (24, 0)]):
                if idx_f < 200:
                    obj_img.paste(render_obj_frame(idx_f, pvar, clut_step), (cx, ry))
        return obj_img

    obj_coords, obj_rows = _build_gl2_aligned_coords(200)
    obj_atlas = Image.new("RGBA", (240, obj_rows * 24), (0, 0, 0, 0))
    for idx in range(200):
        dc, dr = obj_coords[idx]
        obj_atlas.paste(render_obj_frame(idx, 0), (dc * 24, dr * 24))
    save_png_if_changed(obj_atlas, out_spr_dir / "map_objects_atlas.png")

    for spr_id in range(0x00, 0x7F):
        if spr_id < 0x56:
            frames, w_cells, h_cells = [spr_id + 1], 1, 1
        elif spr_id < 0x72:
            f0 = (spr_id - 0x56) * 2 + 87
            frames, w_cells, h_cells = [f0, f0 + 1], 1, 2
        elif spr_id == 0x72:
            frames, w_cells, h_cells = [143, 144], 2, 1
        else:
            f0 = (spr_id - 0x73) * 4 + 145
            frames, w_cells, h_cells = [f0, f0 + 1, f0 + 2, f0 + 3], 2, 2

        variant_files = []
        for pvar in range(len(clut_vars_687)):
            obj_img = _compose_obj_image(frames, w_cells, h_cells, pvar, 0)
            vname = f"obj_{spr_id:02X}.png" if pvar == 0 else f"obj_{spr_id:02X}_p{pvar}.png"
            save_png_if_changed(obj_img, out_spr_dir / vname)
            variant_files.append(vname)

        first_anim: Optional[Dict[str, Any]] = None
        for fidx in frames:
            if fidx >= len(pal_map_682):
                continue
            pal_id = pal_map_682[fidx]
            if pal_id not in gl2_anim_by_pal:
                continue
            anim_cand = gl2_anim_by_pal[pal_id]
            raw_f = pix_683 if fidx < 100 else pix_684
            local_f = fidx if fidx < 100 else (fidx - 100)
            tr_f, tc_f = local_f // 10, local_f % 10
            if _tile_uses_color_range(
                raw_f,
                120,
                tc_f * 24,
                tr_f * 24,
                int(anim_cand["start_color"]),
                int(anim_cand["num_colors"]),
            ):
                first_anim = anim_cand
                break

        variant_anims: List[Optional[Dict[str, Any]]] = []
        if first_anim is not None:
            num_frames = int(first_anim["num_colors"])
            frame_delay = max(1, int(first_anim["frame_delay"]))
            fw_px, fh_px = 24 * w_cells, 24 * h_cells
            for pvar in range(len(clut_vars_687)):
                if num_frames < 2:
                    variant_anims.append(None)
                    continue
                frame_imgs = [_compose_obj_image(frames, w_cells, h_cells, pvar, step) for step in range(num_frames)]
                base_bytes = frame_imgs[0].tobytes()
                if all(f.tobytes() == base_bytes for f in frame_imgs[1:]):
                    variant_anims.append(None)
                    continue
                strip = Image.new("RGBA", (fw_px * num_frames, fh_px), (0, 0, 0, 0))
                for step_i, fimg in enumerate(frame_imgs):
                    strip.paste(fimg, (step_i * fw_px, 0))
                anim_vname = f"obj_{spr_id:02X}_anim.png" if pvar == 0 else f"obj_{spr_id:02X}_p{pvar}_anim.png"
                save_png_if_changed(strip, out_spr_dir / anim_vname)
                variant_anims.append({
                    "file": anim_vname,
                    "frames": num_frames,
                    "frame_delay": frame_delay,
                })

        if w_cells == 1 and h_cells == 1:
            cell_spec = [(0, 0, frames[0])]
        elif w_cells == 1 and h_cells == 2:
            cell_spec = [(0, 0, frames[0]), (0, -1, frames[1])]
        elif w_cells == 2 and h_cells == 1:
            cell_spec = [(0, 0, frames[0]), (1, 0, frames[1])]
        else:
            cell_spec = [(0, 0, frames[0]), (1, 0, frames[1]), (0, -1, frames[2]), (1, -1, frames[3])]

        cells: List[Dict[str, Any]] = []
        cell_pass: Dict[Tuple[int, int], bool] = {}
        p_bl = 0x80
        for dx, dy, fidx in cell_spec:
            pb = gl2_pass_tbl[fidx] if fidx < len(gl2_pass_tbl) else 0x80
            is_pass = (pb & 0x80) == 0
            if dx == 0 and dy == 0:
                p_bl = pb
            cells.append({"dx": dx, "dy": dy, "passable": is_pass, "pass_byte": pb})
            cell_pass[(dx, dy)] = is_pass

        passable_left = cell_pass.get((0, 0), False)
        passable_right = cell_pass.get((1, 0), passable_left)
        passable_top = cell_pass.get((0, -1), True)
        passable_top_right = cell_pass.get((1, -1), passable_top)

        obj_entry: Dict[str, Any] = {
            "sprite_id": spr_id,
            "frames": frames,
            "file": variant_files[0],
            "variant_files": variant_files,
            "width": 24 * w_cells,
            "height": 24 * h_cells,
            "passable": passable_left,
            "passable_right": passable_right,
            "passable_top": passable_top,
            "passable_top_right": passable_top_right,
            "pass_byte": p_bl,
            "cells": cells,
        }
        if any(va is not None for va in variant_anims):
            obj_entry["variant_anims"] = variant_anims
        manifest["map_objects"][str(spr_id)] = obj_entry

    write_text_if_changed(out_spr_dir / "manifest.json", json.dumps(manifest, indent=2))
    return manifest


def compose_psx_window_frame(fill_img: Image.Image, border_tiles: List[Image.Image]) -> Image.Image:
    """Compose a 40x40 9-slice PSX window frame from a 32x32 tiled fill and 8 4x4 borders [TL, T, TR, R, BR, B, BL, L]."""
    frame = Image.new("RGBA", (40, 40), (0, 0, 0, 0))
    fill_32 = fill_img.crop((0, 0, 32, 32)).convert("RGBA")
    frame.paste(fill_32, (4, 4))
    if len(border_tiles) < 8:
        return frame
    tl, t_edge, tr, r_edge, br, b_edge, bl, l_edge = (bt.crop((0, 0, 4, 4)).convert("RGBA") for bt in border_tiles[:8])
    frame.paste(tl, (0, 0))
    frame.paste(tr, (36, 0))
    frame.paste(br, (36, 36))
    frame.paste(bl, (0, 36))
    for i in range(8):
        pos = 4 + i * 4
        frame.paste(t_edge, (pos, 0))
        frame.paste(b_edge, (pos, 36))
        frame.paste(l_edge, (0, pos))
        frame.paste(r_edge, (36, pos))
    return frame


def extract_backgrounds_and_ui(
    exe: bytes,
    com: bytes,
    out_assets_dir: Path,
    anime_dir: Optional[Path] = None,
    layout: Optional[RmSysLayout] = None,
) -> List[Dict[str, Any]]:
    out_bg_dir = out_assets_dir / "backgrounds"
    out_ui_dir = out_assets_dir / "ui"
    out_fx_dir = out_assets_dir / "effects"
    for d in (out_bg_dir, out_ui_dir, out_fx_dir):
        d.mkdir(parents=True, exist_ok=True)

    bgs_meta: List[Dict[str, Any]] = []
    if layout is not None and layout.custom_title_bg_name:
        bg_lookup = _load_anime_lookup(anime_dir, "backgrounds")
        custom_title = _resolve_anime_entry(bg_lookup, layout.custom_title_bg_name)
        if custom_title is not None and custom_title.exists():
            copy_if_changed(custom_title, out_bg_dir / "background_00_custom_title.png")
            bgs_meta.append({
                "id": 0,
                "name": f"Custom Title ({layout.custom_title_bg_name})",
                "file": "background_00_custom_title.png",
                "width": 288,
                "height": 208,
            })

    for b in range(10):
        base = 867 + b * 3
        clut_raw = get_comdata_entry(exe, com, base)
        pix = get_comdata_entry(exe, com, base + 1) + get_comdata_entry(exe, com, base + 2)
        pal = decode_palette(clut_raw[:512], 256, transparent_zero=False)
        img = Image.new("RGBA", (288, 208))
        px = img.load()
        for y in range(208):
            row_off = y * 288
            for x in range(288):
                px[x, y] = pal[pix[row_off + x]]
        fname = f"background_{b + 1:02d}.png"
        save_png_if_changed(img, out_bg_dir / fname)
        bgs_meta.append({
            "id": b + 1,
            "name": f"Built-in Background {b + 1}",
            "comdata_entries": [base, base + 1, base + 2],
            "file": fname,
            "width": 288,
            "height": 208,
        })

    for idx, name in [(802, "font_large"), (803, "font_small")]:
        tim = parse_tim(get_comdata_entry(exe, com, idx))
        pinfo = tim["pix"]
        craw = tim["clut"]["raw"]
        for p_idx in range(max(1, len(craw) // 32)):
            pal = decode_palette(craw[p_idx * 32 : (p_idx + 1) * 32], 16, transparent_zero=True)
            img = render_4bpp_tile(
                pinfo["raw"], pinfo["pw"] * 2, 0, 0, pinfo["pw"] * 4, pinfo["ph"], pal, transparent_zero=True
            )
            if p_idx == 0:
                save_png_if_changed(img, out_ui_dir / f"{name}.png")
            save_png_if_changed(img, out_ui_dir / f"{name}_p{p_idx}.png")

    ui_tims = parse_tim_stream(get_comdata_entry(exe, com, 866))
    ui_names = [
        "ui_digits",
        "ui_badges",
        "ui_speech_balloon",
        "ui_window_blue",
        "ui_window_green",
        "ui_window_grey",
        "ui_bg_tex0",
        "ui_bg_tex1",
        "ui_buttons",
    ]
    for tidx, tim in enumerate(ui_tims):
        pinfo = tim["pix"]
        pal = decode_palette(tim["clut"]["raw"][:32], 16, transparent_zero=True)
        img = render_4bpp_tile(
            pinfo["raw"], pinfo["pw"] * 2, 0, 0, pinfo["pw"] * 4, pinfo["ph"], pal, transparent_zero=True
        )
        uname = ui_names[tidx] if tidx < len(ui_names) else f"ui_extra_{tidx}"
        save_png_if_changed(img, out_ui_dir / f"{uname}.png")
        if tidx == 2 and img.width >= 8 and img.height >= 77:
            # COM[866] TIM[2] (8x80) layout per RPG3.EXE 0x800236A4/0x80023848/0x80023990:
            # y=0..20 left cap, y=24..44 tiled body strip, y=48..55 tail, y=56..76 right cap.
            balloon_body = Image.new("RGBA", (24, 21), (0, 0, 0, 0))
            balloon_body.paste(img.crop((0, 0, 8, 21)), (0, 0))
            balloon_body.paste(img.crop((0, 24, 8, 45)), (8, 0))
            balloon_body.paste(img.crop((0, 56, 8, 77)), (16, 0))
            save_png_if_changed(balloon_body, out_ui_dir / "ui_speech_balloon_body.png")
            save_png_if_changed(img.crop((0, 48, 8, 56)), out_ui_dir / "ui_speech_balloon_tail.png")

    # COM[681]: 256x240 4bpp UI bitmap font (CLUT[5] low-plane standard, CLUT[13] high-plane compact; RPG3.EXE 0x80027718 / 0x80074420)
    raw_681 = get_comdata_entry(exe, com, 681)
    if len(raw_681) >= 20 and raw_681[:4] == b"\x10\x00\x00\x00":
        t681 = parse_tim(raw_681)
        p681 = t681["pix"]
        c681 = t681["clut"]["raw"] if t681["clut"] is not None else b""
        for font_fname, clut_idx in (("font_psx_ui.png", 5), ("font_psx_ui_compact.png", 13)):
            if len(c681) >= (clut_idx + 1) * 32:
                pal_font = decode_palette(c681[clut_idx * 32 : (clut_idx + 1) * 32], 16, transparent_zero=True)
                fimg = render_4bpp_tile(
                    p681["raw"], p681["pw"] * 2, 0, 0, p681["pw"] * 4, p681["ph"], pal_font, transparent_zero=True
                )
                save_png_if_changed(fimg, out_ui_dir / font_fname)

    # Compose 40x40 9-slice PSX window frames from COM[866] TIM[3..5] fills + COM[804..827] 4x4 borders
    for frame_fname, fill_tidx, border_base in (
        ("ui_window_frame_blue.png", 3, 804),
        ("ui_window_frame_silver.png", 4, 820),
        ("ui_window_frame_dark.png", 5, 812),
    ):
        if fill_tidx >= len(ui_tims) or ui_tims[fill_tidx]["clut"] is None:
            continue
        fill_tim = ui_tims[fill_tidx]
        fill_clut = fill_tim["clut"]["raw"][:32]
        fill_pal = decode_palette(fill_clut, 16, transparent_zero=True)
        fpix = fill_tim["pix"]
        fill_img = render_4bpp_tile(
            fpix["raw"], fpix["pw"] * 2, 0, 0, fpix["pw"] * 4, fpix["ph"], fill_pal, transparent_zero=True
        )
        border_imgs: List[Image.Image] = []
        for k in range(8):
            raw_b = get_comdata_entry(exe, com, border_base + k)
            if len(raw_b) < 20 or raw_b[:4] != b"\x10\x00\x00\x00":
                break
            btim = parse_tim(raw_b)
            bp = btim["pix"]
            border_imgs.append(
                render_4bpp_tile(bp["raw"], bp["pw"] * 2, 0, 0, bp["pw"] * 4, bp["ph"], fill_pal, transparent_zero=True)
            )
        if len(border_imgs) == 8:
            composed = compose_psx_window_frame(fill_img, border_imgs)
            save_png_if_changed(composed, out_ui_dir / frame_fname)

    fx853_tims = parse_tim_stream(get_comdata_entry(exe, com, 853))
    fx_manifest: Dict[str, Any] = {"magic_patterns": [], "battle_slashes": None, "event_effects": []}

    if len(fx853_tims) >= 1:
        t0 = fx853_tims[0]
        p0, c0 = t0["pix"], t0["clut"]["raw"]
        w0, h0 = p0["pw"] * 4, p0["ph"]
        magic_sheet = Image.new("RGBA", (w0, h0), (0, 0, 0, 0))
        for cell_idx in range(min(len(c0) // 32, (w0 // 32) * (h0 // 32))):
            cx, cy = (cell_idx % (w0 // 32)) * 32, (cell_idx // (w0 // 32)) * 32
            pal = decode_palette(c0[cell_idx * 32 : (cell_idx + 1) * 32], 16, transparent_zero=True)
            cell_img = render_4bpp_tile(p0["raw"], p0["pw"] * 2, cx, cy, 32, 32, pal, transparent_zero=True)
            magic_sheet.paste(cell_img, (cx, cy))
            fx_manifest["magic_patterns"].append({"id": cell_idx, "x": cx, "y": cy, "w": 32, "h": 32})
        save_png_if_changed(magic_sheet, out_fx_dir / "magic_patterns.png")

    if len(fx853_tims) >= 2:
        t1 = fx853_tims[1]
        p1, c1 = t1["pix"], t1["clut"]["raw"]
        w1, h1 = p1["pw"] * 4, p1["ph"]
        slash_sheet = Image.new("RGBA", (w1, h1), (0, 0, 0, 0))
        stride_c = t1["clut"]["cw"]
        # RPG3.EXE 0x80067F48..0x80067FA4 & 0x80098568: 24-entry per-cell CLUT index table
        # for COMDATA[853] TIM[1] cells 0..23 (pattern_id 32..55), mapping to VRAM (832+grp*16, 480+row).
        battle_slash_cell_cluts = (
            0, 0, 0, 0, 0, 0, 1, 1,
            2, 2, 2, 3, 3, 3, 4, 5,
            6, 7, 7, 7, 8, 8, 8, 0,
        )
        cols_w = w1 // 32
        rows_h = h1 // 32
        for cell_idx in range(min(len(battle_slash_cell_cluts), cols_w * rows_h)):
            cx, cy = (cell_idx % cols_w) * 32, (cell_idx // cols_w) * 32
            clut_idx = battle_slash_cell_cluts[cell_idx]
            pal_off = ((clut_idx >> 2) * stride_c + (clut_idx & 3) * 16) * 2
            if pal_off + 32 > len(c1):
                pal_off = 0
            pal = decode_palette(c1[pal_off : pal_off + 32], 16, transparent_zero=True)
            cell_img = render_4bpp_tile(
                p1["raw"], p1["pw"] * 2, cx, cy, 32, 32, pal, transparent_zero=True
            )
            slash_sheet.paste(cell_img, (cx, cy))
        save_png_if_changed(slash_sheet, out_fx_dir / "battle_slashes.png")
        fx_manifest["battle_slashes"] = {
            "file": "battle_slashes.png",
            "width": w1,
            "height": h1,
            "cell_w": 32,
            "cell_h": 32,
            "cell_cluts": list(battle_slash_cell_cluts),
        }

    # RPG3.EXE 0x8006B594 & 0x800985A4: CLUT-cycling params (start_color, num_colors)
    # for COMDATA[852] event effects, stepping every 2 frames @ 60Hz with direction=-1.
    fx852_cycle_specs: Dict[int, Tuple[int, int]] = {
        4: (4, 9),   # Explosion frame 1 (CLUT y=485)
        5: (4, 9),   # Explosion frame 2 (inherits CLUT y=485)
        6: (1, 15),  # Big Explosion (CLUT y=491)
        7: (1, 12),  # Light Ball (CLUT y=486)
        8: (1, 14),  # Light Pillar (CLUT y=487)
    }

    fx852_tims = parse_tim_stream(get_comdata_entry(exe, com, 852))
    base_clut_raw = fx852_tims[0]["clut"]["raw"] if (fx852_tims and fx852_tims[0]["clut"] is not None) else b""
    last_clut_raw = base_clut_raw
    for fidx, tim in enumerate(fx852_tims):
        if tim["clut"] is not None:
            last_clut_raw = tim["clut"]["raw"]
        # CLUT-less TIMs in COMDATA[852] inherit the preceding TIM's VRAM CLUT
        # (including tim[16] 144x48 large Gas cloud sharing tim[15]'s y=489 Gas CLUT).
        clut_raw = last_clut_raw
        img = render_8bpp_tim(tim["pix"], clut_raw, transparent_zero=True)
        fname = f"event_fx_{fidx:02d}.png"
        save_png_if_changed(img, out_fx_dir / fname)
        fx_entry: Dict[str, Any] = {"index": fidx, "file": fname, "width": img.width, "height": img.height}
        if fidx in fx852_cycle_specs:
            start_c, num_c = fx852_cycle_specs[fidx]
            base_pal = _decode_8bpp_palette(clut_raw, transparent_zero=True)
            strip = Image.new("RGBA", (img.width * num_c, img.height), (0, 0, 0, 0))
            for step in range(num_c):
                rot_pal = rotate_clut_palette(base_pal, start_c, num_c, step, direction=-1)
                frame_img = _render_8bpp_with_palette(tim["pix"], rot_pal, transparent_zero=True)
                strip.paste(frame_img, (step * img.width, 0))
            cycle_fname = f"event_fx_{fidx:02d}_cycle.png"
            save_png_if_changed(strip, out_fx_dir / cycle_fname)
            fx_entry["cycle_file"] = cycle_fname
            fx_entry["cycle_frames"] = num_c
            fx_entry["cycle_delay"] = 2
        fx_manifest["event_effects"].append(fx_entry)

    write_text_if_changed(out_fx_dir / "manifest.json", json.dumps(fx_manifest, indent=2))
    write_text_if_changed(out_bg_dir / "manifest.json", json.dumps(bgs_meta, indent=2))
    return bgs_meta


def extract_all_comdata_assets(
    exe_data: bytes,
    com_data: bytes,
    out_assets_dir: Path,
    sys_data: Optional[bytes] = None,
    anime_dir: Optional[Path] = None,
    extra_rec_ids: Optional[Iterable[int]] = None,
    layout: Optional[RmSysLayout] = None,
) -> Dict[str, Any]:
    resolved_layout = layout or (parse_rmsys_layout(sys_data) if sys_data is not None else None)
    rec_ids = extra_rec_ids if extra_rec_ids is not None else (
        resolved_layout.used_tileset_rec_ids if resolved_layout is not None else None
    )
    sub_ids = resolved_layout.used_sub_tileset_ids if resolved_layout is not None else None

    ts_manifest = extract_tilesets(
        exe_data,
        com_data,
        out_assets_dir,
        extra_rec_ids=rec_ids,
        extra_sub_ids=sub_ids,
    )
    mon_manifest = extract_monsters(
        exe_data,
        com_data,
        out_assets_dir,
        sys_data=sys_data,
        anime_monsters_dir=anime_dir,
        layout=resolved_layout,
    )
    spr_manifest = extract_sprites(
        exe_data,
        com_data,
        out_assets_dir,
        anime_dir=anime_dir,
        layout=resolved_layout,
    )
    bg_manifest = extract_backgrounds_and_ui(
        exe_data,
        com_data,
        out_assets_dir,
        anime_dir=anime_dir,
        layout=resolved_layout,
    )
    return {
        "tilesets": ts_manifest,
        "monsters": mon_manifest,
        "sprites": spr_manifest,
        "backgrounds": bg_manifest,
    }
