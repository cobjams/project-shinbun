#!/usr/bin/env python3
"""
Extract and decode built-in graphics and metadata from PS1 RPG Maker (USA)
COMDATA.BIN (8,220,672 B) and RPG3.EXE lookup tables:
  1. Primary Dungeon Tilesets & Template Map Tilesets (Rec[0..248] at file 0x37F8)
     + Secondary Object Sub-Tilesets (idx 1..26 at file 0x4B6C)
  2. All 100 Built-in Monster Graphics (COMDATA[688..787]) + exact palette-matched
     renders for all 46 monsters in Project Shinbun (RMSYSA.dec)
  3. All 69 Built-in Character Sprites (0..68, COMDATA[789..795] + COMDATA[796..799])
     + All Built-in Map Object Sprites (86..136, COMDATA[683..684] + COMDATA[788] + COMDATA[687])
  4. All 10 Built-in Battle / Full-Screen Backgrounds (COMDATA[867..896], 288x208 8bpp)
     + System UI Fonts (COMDATA[802..803])
"""

import json
import os
import shutil
import struct
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
EXE_PATH = ROOT / "input" / "unpacked" / "iso" / "RPG3" / "RPG3.EXE"
COM_PATH = ROOT / "input" / "unpacked" / "iso" / "RPG3" / "COMDATA.BIN"
SYS_PATH = ROOT / "input" / "unpacked" / "saves" / "card3_BASLUS-00640RMSYSA.dec"
ANIME_DIR = ROOT / "input" / "unpacked" / "anime_maker"

OUT_DIR = ROOT / "output" / "assets"
DOCS_ASSETS = ROOT / "docs" / "assets"


def bgr555_to_rgba(val: int, transparent_zero: bool = True) -> tuple[int, int, int, int]:
    if val == 0 and transparent_zero:
        return (0, 0, 0, 0)
    r = (val & 0x1F) << 3
    g = ((val >> 5) & 0x1F) << 3
    b = ((val >> 10) & 0x1F) << 3
    r |= r >> 5
    g |= g >> 5
    b |= b >> 5
    return (r, g, b, 255)


def decode_palette(raw_bytes: bytes, count: int, transparent_zero: bool = True) -> list[tuple[int, int, int, int]]:
    vals = struct.unpack_from(f"<{count}H", raw_bytes, 0)
    return [bgr555_to_rgba(v, transparent_zero and (i == 0)) for i, v in enumerate(vals)]


def get_comdata_entry(exe: bytes, com: bytes, idx: int) -> bytes:
    if idx < 0 or idx >= 899:
        return b""
    off, sz = struct.unpack_from("<II", exe, 0x089C + idx * 8)
    return com[off : off + sz]


def parse_tim(data: bytes) -> dict:
    tim, _ = parse_tim_at(data, 0)
    return tim


def parse_tim_at(data: bytes, offset: int = 0) -> tuple[dict, int]:
    magic, flag = struct.unpack_from("<II", data, offset)
    assert magic == 0x10, f"Invalid TIM magic at 0x{offset:X}: 0x{magic:X}"
    pos = offset + 8
    clut = None
    if flag & 8:
        clen, cx, cy, cw, ch = struct.unpack_from("<IHHHH", data, pos)
        clut_raw = data[pos + 12 : pos + clen]
        clut = {"cx": cx, "cy": cy, "cw": cw, "ch": ch, "raw": clut_raw}
        pos += clen
    pix = None
    if pos + 12 <= len(data):
        plen, px, py, pw, ph = struct.unpack_from("<IHHHH", data, pos)
        pix_raw = data[pos + 12 : pos + plen]
        pix = {"px": px, "py": py, "pw": pw, "ph": ph, "raw": pix_raw}
        pos += plen
    return {"flag": flag, "bpp": flag & 3, "clut": clut, "pix": pix}, pos


def parse_tim_stream(data: bytes) -> list[dict]:
    tims = []
    pos = 0
    while pos + 8 <= len(data):
        magic = struct.unpack_from("<I", data, pos)[0]
        if magic != 0x10:
            break
        tim, pos = parse_tim_at(data, pos)
        tims.append(tim)
    return tims


def clean_ascii(raw: bytes) -> str:
    out = []
    for b in raw:
        if b in (0x00, 0xFF, 0xDB):
            break
        if b == 0xA6:
            out.append("'")
        elif 32 <= b < 127:
            out.append(chr(b))
    return "".join(out).strip()


def render_4bpp_tile(pix_raw: bytes, stride_bytes: int, tx: int, ty: int, tw: int, th: int, pal: list[tuple[int, int, int, int]], transparent_zero: bool = True) -> Image.Image:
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
                c = pal[cidx]
                px[x, y] = (c[0], c[1], c[2], 255)
    return img


def render_8bpp_tim(pix: dict, clut_raw: bytes, pal_offset: int = 0, transparent_zero: bool = True) -> Image.Image:
    pw, ph = pix["pw"], pix["ph"]
    w, h = pw * 2, ph
    pal = decode_palette(clut_raw[pal_offset : pal_offset + 512], min(256, (len(clut_raw) - pal_offset) // 2), transparent_zero=transparent_zero)
    while len(pal) < 256:
        pal.append((0, 0, 0, 0))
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
                c = pal[cidx]
                px[x, y] = (c[0], c[1], c[2], 255)
    return img


def extract_tilesets(exe: bytes, com: bytes) -> dict:
    """
    Extract primary dungeon tilesets (Rec[0..248] at 0x37F8) and secondary object
    sub-tilesets (idx 1..26 at 0x4B6C) used by Project Shinbun maps.
    """
    out_ts_dir = OUT_DIR / "tilesets"
    out_ts_dir.mkdir(parents=True, exist_ok=True)

    # All primary Rec IDs used across RMSYSA.dec (0, 1 for custom maps; 5..241 for templates)
    used_rec_ids = [0, 1, 5, 12, 14, 15, 16, 17, 24, 25, 154, 163, 179, 188, 191, 204, 241]
    manifest = {"primary_tilesets": {}, "sub_tilesets": {}}

    # Notice that several template maps share identical TIM pages & pal_meta!
    # We cache by (t0, t1, t2, pal_idx) so we don't duplicate identical PNGs, or we save per rec_id.
    rendered_cache = {}

    for rec_id in used_rec_ids:
        off = 0x37F8 + rec_id * 20
        dims, c1, c2, t0, t1, t2, pal_idx, l1_idx, l2_idx, pass_idx = struct.unpack_from("<10H", exe, off)
        w = (dims & 0xFF) if dims else 65
        h = (dims >> 8) if dims else 65

        pal_meta = list(get_comdata_entry(exe, com, pal_idx))
        pass_meta = list(get_comdata_entry(exe, com, pass_idx))
        num_tiles = len(pal_meta)

        key = (t0, t1, t2, pal_idx)
        if key not in rendered_cache:
            # Parse Page 0 TIM (also holds the master CLUT at (832, 240))
            tim0 = parse_tim(get_comdata_entry(exe, com, t0))
            clut_raw = tim0["clut"]["raw"]
            num_subpals = len(clut_raw) // 32
            subpals = [
                decode_palette(clut_raw[i * 32 : (i + 1) * 32], 16, transparent_zero=True)
                for i in range(num_subpals)
            ]

            pages = {0: tim0["pix"]}
            if t1 != 0xFFFF:
                pages[1] = parse_tim(get_comdata_entry(exe, com, t1))["pix"]
            if t2 != 0xFFFF:
                pages[2] = parse_tim(get_comdata_entry(exe, com, t2))["pix"]

            # Render a 10-column atlas of 24x24 tiles indexed by actual tile ID `tid`
            max_tid = (c2 + (num_tiles - c1) - 1) if num_tiles > c1 else (num_tiles - 1)
            rows = (max_tid + 10) // 10
            atlas = Image.new("RGBA", (240, rows * 24), (0, 0, 0, 0))
            for p_i in range(num_tiles):
                tid = p_i if p_i < c1 else (c2 + (p_i - c1))
                page_idx = tid // 100
                if page_idx not in pages or pages[page_idx] is None:
                    continue
                pinfo = pages[page_idx]
                local_id = tid % 100
                t_row = local_id // 10
                t_col = local_id % 10
                if (t_row + 1) * 24 > pinfo["ph"]:
                    continue
                sub_idx = pal_meta[p_i]
                pal = subpals[sub_idx] if sub_idx < len(subpals) else subpals[0]
                tile_img = render_4bpp_tile(
                    pinfo["raw"], pinfo["pw"] * 2, t_col * 24, t_row * 24, 24, 24, pal, transparent_zero=True
                )
                atlas.paste(tile_img, (t_col * 24, (tid // 10) * 24))

            fname = f"tileset_rec_{rec_id:03d}.png"
            atlas.save(out_ts_dir / fname)
            rendered_cache[key] = fname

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
            "pal_meta": pal_meta,
            "pass_meta": pass_meta,
        }

    # Secondary Object Sub-Tilesets (1..26 at file 0x4B6C; 1-indexed so idx*8 from 0x4B6C)
    used_sub_ids = [6, 17, 23]
    for sub_id in range(1, 27):
        off = 0x4B6C + sub_id * 8
        dims, tim_idx, pal_idx, map_idx = struct.unpack_from("<4H", exe, off)
        pal_meta = list(get_comdata_entry(exe, com, pal_idx))
        tile_map = list(get_comdata_entry(exe, com, map_idx))
        tim_data = parse_tim(get_comdata_entry(exe, com, tim_idx))
        clut_raw = tim_data["clut"]["raw"]
        num_subpals = len(clut_raw) // 32
        subpals = [
            decode_palette(clut_raw[i * 32 : (i + 1) * 32], 16, transparent_zero=True)
            for i in range(num_subpals)
        ]
        pinfo = tim_data["pix"]
        num_tiles = len(pal_meta)
        rows = (num_tiles + 9) // 10
        atlas = Image.new("RGBA", (240, rows * 24), (0, 0, 0, 0))
        for tid in range(num_tiles):
            t_row = tid // 10
            t_col = tid % 10
            if (t_row + 1) * 24 > pinfo["ph"]:
                continue
            sub_idx = pal_meta[tid]
            pal = subpals[sub_idx] if sub_idx < len(subpals) else subpals[0]
            tile_img = render_4bpp_tile(
                pinfo["raw"], pinfo["pw"] * 2, t_col * 24, t_row * 24, 24, 24, pal, transparent_zero=True
            )
            atlas.paste(tile_img, (t_col * 24, t_row * 24))

        fname = f"sub_tileset_{sub_id:02d}.png"
        if sub_id in used_sub_ids or sub_id == 1:
            atlas.save(out_ts_dir / fname)
        manifest["sub_tilesets"][str(sub_id)] = {
            "sub_id": sub_id,
            "dims": dims,
            "tim_comdata": tim_idx,
            "pal_meta_comdata": pal_idx,
            "tile_map_comdata": map_idx,
            "num_tiles": num_tiles,
            "atlas_file": fname if (sub_id in used_sub_ids or sub_id == 1) else None,
            "pal_meta": pal_meta,
            "tile_map": tile_map,
        }

    # Also extract World/Field Map Tileset (COMDATA[674..679])
    tim_f0 = parse_tim(get_comdata_entry(exe, com, 674))["pix"]
    tim_f1 = parse_tim(get_comdata_entry(exe, com, 675))["pix"]
    tim_f2 = parse_tim(get_comdata_entry(exe, com, 676))["pix"]
    clut_f = parse_tim(get_comdata_entry(exe, com, 678))["clut"]["raw"]
    f_subpals = [decode_palette(clut_f[i * 32 : (i + 1) * 32], 16, transparent_zero=True) for i in range(len(clut_f) // 32)]
    f_pal_meta = list(get_comdata_entry(exe, com, 672))
    f_pass_meta = list(get_comdata_entry(exe, com, 673))
    f_pages = {0: tim_f0, 1: tim_f1, 2: tim_f2}
    f_rows = (300 + 9) // 10
    f_atlas = Image.new("RGBA", (240, f_rows * 24), (0, 0, 0, 0))
    for tid in range(min(300, len(f_pal_meta))):
        pinfo = f_pages[tid // 100]
        lid = tid % 100
        sub_idx = f_pal_meta[tid]
        pal = f_subpals[sub_idx] if sub_idx < len(f_subpals) else f_subpals[0]
        timg = render_4bpp_tile(pinfo["raw"], pinfo["pw"] * 2, (lid % 10) * 24, (lid // 10) * 24, 24, 24, pal, transparent_zero=True)
        f_atlas.paste(timg, ((tid % 10) * 24, (tid // 10) * 24))
    f_atlas.save(out_ts_dir / "field_tileset.png")
    manifest["field_tileset"] = {
        "atlas_file": "field_tileset.png",
        "num_tiles": len(f_pal_meta),
        "pal_meta": f_pal_meta,
        "pass_meta": f_pass_meta,
    }

    # Global Layer 2 Shared Object Tileset (tiles 0..193 used when map layer2 raw byte < 200)
    # Pixels: COMDATA[683] (0..99) + COMDATA[684] (100..193); CLUT: COMDATA[687] (448x4)
    # Palettes: COMDATA[682] (194B); Passability flags: RPG3.EXE 0x800944BC (194B)
    # Multi-tile objects (24x48, 48x24, 48x48) are arranged visually aligned (top above bottom, no row wrap)
    # while keeping `tid` (0..193) unchanged via `tile_coords`.
    def build_gl2_aligned_coords(num_tiles: int) -> tuple[list[tuple[int, int]], int]:
        coords: list[tuple[int, int]] = [(0, 0)] * num_tiles
        # 1x1 tiles: 0..86 -> rows 0..8 cols 0..9 (row 8 uses cols 0..6)
        for tid in range(min(87, num_tiles)):
            coords[tid] = (tid % 10, tid // 10)
        # 2x1 bridge: 143..144 -> row 8 cols 8..9
        if num_tiles > 144:
            coords[143] = (8, 8)
            coords[144] = (9, 8)
        # 1x2 tall objects (28 objects: 87..142, pairs [bottom, top]) -> rows 9..14
        for i in range(28):
            f0 = 87 + i * 2
            f1 = f0 + 1
            col = i % 10
            row_top = 9 + (i // 10) * 2
            if f1 < num_tiles:
                coords[f1] = (col, row_top)      # Top tile
            if f0 < num_tiles:
                coords[f0] = (col, row_top + 1)  # Bottom tile
        # 2x2 large objects (12 objects: 145..192, quads [BL, BR, TL, TR]) -> rows 15..20
        for j in range(12):
            f0 = 145 + j * 4
            col = (j % 5) * 2
            row_top = 15 + (j // 5) * 2
            if f0 + 2 < num_tiles:
                coords[f0 + 2] = (col, row_top)          # TL
            if f0 + 3 < num_tiles:
                coords[f0 + 3] = (col + 1, row_top)      # TR
            if f0 < num_tiles:
                coords[f0] = (col, row_top + 1)          # BL
            if f0 + 1 < num_tiles:
                coords[f0 + 1] = (col + 1, row_top + 1)  # BR
        # Remaining marker tile(s) (193+)
        rem_idx = 0
        for tid in range(193, num_tiles):
            coords[tid] = (4 + (rem_idx % 6), 20 + (rem_idx // 6))
            rem_idx += 1
        max_row = max((r for _, r in coords), default=0) + 1
        return coords, max_row

    gl2_p0 = parse_tim(get_comdata_entry(exe, com, 683))["pix"]
    gl2_p1 = parse_tim(get_comdata_entry(exe, com, 684))["pix"]
    gl2_clut = parse_tim(get_comdata_entry(exe, com, 687))["clut"]["raw"]
    gl2_pal_meta = list(get_comdata_entry(exe, com, 682))
    t_addr = struct.unpack_from("<I", exe, 0x18)[0]
    gl2_pass_off = (0x800944BC - t_addr) + 0x800
    gl2_pass_meta = list(exe[gl2_pass_off : gl2_pass_off + 194])
    gl2_coords, gl2_rows = build_gl2_aligned_coords(len(gl2_pal_meta))
    gl2_atlas = Image.new("RGBA", (240, gl2_rows * 24), (0, 0, 0, 0))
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
    gl2_atlas.save(out_ts_dir / "tileset_global_l2.png")
    manifest["global_l2"] = {
        "atlas_file": "tileset_global_l2.png",
        "num_tiles": len(gl2_pal_meta),
        "pal_meta": gl2_pal_meta,
        "pass_meta": gl2_pass_meta,
        "tile_coords": [[c, r] for c, r in gl2_coords],
    }

    # Build a showcase image of Rec[0] (Modern/Factory NSK) + Rec[1] (Fantasy/Dungeon) side by side for docs/assets
    ts0 = Image.open(out_ts_dir / "tileset_rec_000.png")
    ts1 = Image.open(out_ts_dir / "tileset_rec_001.png")
    overview = Image.new("RGBA", (ts0.width + ts1.width + 24, max(ts0.height, ts1.height) + 32), (20, 22, 28, 255))
    draw = ImageDraw.Draw(overview)
    draw.text((8, 8), "Rec[0]: Modern / Factory (NSK)", fill=(255, 230, 150, 255))
    draw.text((ts0.width + 32, 8), "Rec[1]: Fantasy / Castle (AntiFriction)", fill=(150, 220, 255, 255))
    overview.paste(ts0, (0, 28), ts0)
    overview.paste(ts1, (ts0.width + 24, 28), ts1)
    DOCS_ASSETS.mkdir(parents=True, exist_ok=True)
    overview.save(DOCS_ASSETS / "tilesets_overview.png")

    with open(out_ts_dir / "manifest.json", "w") as f:
        json.dump(manifest, f, indent=2)

    return manifest


def decode_builtin_monster(exe: bytes, com: bytes, gfx_id: int, pal_idx: int = 0) -> tuple[Image.Image, bool]:
    """
    Decode built-in monster graphic `gfx_id` (0..99) via RPG3.EXE table at `0x89788`
    (`<HH flags_size, comdata_idx`). `gfx_id == 0` maps to `com_idx == 0` (None/invisible).
    Uses 64-color palette `pal_idx` (0..3) at offset `pal_idx * 0x220 + 20`,
    and 8bpp pixel TIM at offset `0x880`.
    """
    if gfx_id <= 0 or gfx_id >= 100:
        return Image.new("RGBA", (48, 48), (0, 0, 0, 0)), True
    flags_size, com_idx = struct.unpack_from("<HH", exe, 0x89788 + gfx_id * 4)
    if com_idx == 0:
        return Image.new("RGBA", (48, 48), (0, 0, 0, 0)), True
    data = get_comdata_entry(exe, com, com_idx)
    if len(data) < 0x880 + 20:
        return Image.new("RGBA", (48, 48), (0, 0, 0, 0)), True
    pal_off = (pal_idx & 3) * 0x220 + 20
    pal = decode_palette(data[pal_off : pal_off + 128], 64, transparent_zero=True)
    plen, px, py, pw, ph = struct.unpack_from("<IHHHH", data, 0x880 + 8)
    width = pw * 2
    height = ph
    pix_raw = data[0x880 + 20 : 0x880 + 20 + width * height]
    img = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    px_access = img.load()
    for y in range(height):
        row_off = y * width
        for x in range(width):
            cidx = pix_raw[row_off + x]
            if cidx == 0 or cidx >= 64:
                px_access[x, y] = (0, 0, 0, 0)
            else:
                px_access[x, y] = pal[cidx]
    return img, False


def extract_monsters(exe: bytes, com: bytes, sys_data: bytes) -> list[dict]:
    """
    Extract all 46 monsters defined in Project Shinbun (RMSYSA.dec at 0x3880)
    with their exact RPG3.EXE 0x89788 COMDATA graphic & palette variant,
    plus build a labeled contact sheet.
    """
    out_mon_dir = OUT_DIR / "monsters"
    out_mon_dir.mkdir(parents=True, exist_ok=True)

    custom_monster_files = {
        0x64: ANIME_DIR / "card2_BASLUS-00640M_M_Cut_72x120.png",
        0x65: ANIME_DIR / "card2_BASLUS-00640M_S_P-3_48x120.png",
        0x66: ANIME_DIR / "card2_BASLUS-00640M_L_Dean_144x120.png",
        0x67: ANIME_DIR / "card2_BASLUS-00640M_LLHord_240x120.png",
    }

    monsters_meta = []
    rendered_cards = []

    for m_id in range(46):
        off = 0x3880 + m_id * 52
        rec = sys_data[off : off + 52]
        if rec[0] == 0xDB:
            continue
        name = clean_ascii(rec[:12])
        gfx_id = rec[12]
        pal_idx = (rec[32] >> 1) & 3
        hp, mp, atk, df, agi, mdef, exp, gold = struct.unpack_from("<8H", rec, 14)

        is_empty = False
        if gfx_id in custom_monster_files and custom_monster_files[gfx_id].exists():
            img = Image.open(custom_monster_files[gfx_id]).convert("RGBA")
            # Make black background (palette index 0 in custom monsters) transparent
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
        img.save(out_mon_dir / fname)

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
        rendered_cards.append((m_id + 1, name, img, is_custom, is_empty, pal_idx))

    # Build a contact sheet of all 46 monsters in Project Shinbun (6 columns x 8 rows)
    cols = 6
    rows = (len(rendered_cards) + cols - 1) // cols
    cell_w, cell_h = 160, 152
    sheet = Image.new("RGBA", (cols * cell_w, rows * cell_h), (20, 22, 28, 255))
    draw = ImageDraw.Draw(sheet)

    for idx, (m_num, name, img, is_custom, is_empty, pal_idx) in enumerate(rendered_cards):
        cx = (idx % cols) * cell_w
        cy = (idx // cols) * cell_h
        draw.rectangle([cx + 2, cy + 2, cx + cell_w - 3, cy + cell_h - 3], outline=(55, 60, 75, 255))
        if is_empty:
            draw.text((cx + 48, cy + 56), "(invisible)", fill=(130, 140, 160, 255))
        else:
            disp = img
            if disp.width > cell_w - 8:
                scale = (cell_w - 8) / disp.width
                disp = disp.resize((int(disp.width * scale), int(disp.height * scale)), Image.Resampling.NEAREST)
            ox = cx + (cell_w - disp.width) // 2
            oy = cy + 6 + (120 - disp.height) // 2
            sheet.paste(disp, (ox, oy), disp)
        tag = "[C]" if is_custom else ("[NONE]" if is_empty else f"[P{pal_idx}]")
        label = f"#{m_num:02d} {name} {tag}"
        draw.text((cx + 6, cy + cell_h - 20), label, fill=(240, 240, 240, 255))

    sheet.save(DOCS_ASSETS / "all_monsters.png")
    sheet.save(out_mon_dir / "all_monsters.png")

    with open(out_mon_dir / "manifest.json", "w") as f:
        json.dump(monsters_meta, f, indent=2)

    return monsters_meta


def extract_sprites(exe: bytes, com: bytes) -> dict:
    """
    Extract:
      - All 9 Custom Anime Maker Character Sprite Sheets (0x45..0x4D = 69..77)
      - All 69 Built-in Character Sprites (0x00..0x44 = 0..68) from COMDATA[789..795] + COMDATA[796..799]
      - All Built-in Map Object Sprites (0x56..0x88 = 86..136) from COMDATA[683..684] + COMDATA[788] + COMDATA[687]
    """
    out_spr_dir = OUT_DIR / "sprites"
    out_spr_dir.mkdir(parents=True, exist_ok=True)

    manifest = {"custom_characters": {}, "builtin_characters": {}, "map_objects": {}}

    # 1. Copy the 9 custom character sprite sheets (IDs 0x45..0x4D = 69..77)
    # Exact slot order from RMSYSA.dec at 0x0028..0x0093:
    custom_slots = [
        (0x45, "Tim", "card2_BASLUS-00640C_Tim_72x96.png"),
        (0x46, "James", "card2_BASLUS-00640C_James_72x96.png"),
        (0x47, "Vend", "card2_BASLUS-00640C_Vend_72x96.png"),
        (0x48, "740", "card2_BASLUS-00640C_740_72x96.png"),
        (0x49, "Jim", "card2_BASLUS-00640C_Jim_72x96.png"),
        (0x4A, "Colby", "card2_BASLUS-00640C_Colby_72x96.png"),
        (0x4B, "Craig", "card2_BASLUS-00640C_Craig_72x96.png"),
        (0x4C, "Cart", "card2_BASLUS-00640C_Cart_72x96.png"),
        (0x4D, "840", "card2_BASLUS-00640C_840_72x96.png"),
    ]
    for spr_id, name, src_name in custom_slots:
        src = ANIME_DIR / src_name
        dst_name = f"char_custom_{spr_id:02X}_{name}.png"
        if src.exists():
            img = Image.open(src).convert("RGBA")
            img.save(out_spr_dir / dst_name)
            manifest["custom_characters"][str(spr_id)] = {
                "sprite_id": spr_id,
                "name": name,
                "file": dst_name,
                "width": 72,
                "height": 96,
            }

    # 2. Decode all 68 Built-in Character Sprites (0..67 -> 0x01..0x44) across all 4 palette variants COM[796..799]
    sheets_pix = [parse_tim(get_comdata_entry(exe, com, 789 + i))["pix"]["raw"] for i in range(7)]
    clut_vars = [parse_tim(get_comdata_entry(exe, com, 796 + v))["clut"]["raw"] for v in range(4)]

    def get_char_pal(c_idx: int, pal_var: int = 0) -> list[tuple[int, int, int, int]]:
        row = c_idx // 17
        col = c_idx % 17
        off = (row * 272 + col * 16) * 2
        craw = clut_vars[pal_var & 3]
        return decode_palette(craw[off : off + 32], 16, transparent_zero=True)

    builtin_overview = Image.new("RGBA", (12 * 76, 6 * 108), (20, 22, 28, 255))
    b_draw = ImageDraw.Draw(builtin_overview)

    for c_idx in range(68):
        spr_id = c_idx + 1  # 0x01..0x44 (0x00 is None)
        variant_files = []
        primary_sheet = None
        for pvar in range(4):
            pal = get_char_pal(c_idx, pvar)
            # Reassemble into a 72x96 sheet (3 cols of 24px x 3 rows of 32px: Down, Left, Up)
            char_sheet = Image.new("RGBA", (72, 96), (0, 0, 0, 0))
            for f in range(9):
                k = c_idx * 9 + f
                global_row = k // 11
                col = k % 11
                sheet_idx = global_row // 8
                row_in_sheet = global_row % 8
                frame_img = render_4bpp_tile(
                    sheets_pix[sheet_idx], 128, col * 23, row_in_sheet * 32, 23, 32, pal, transparent_zero=True
                )
                char_sheet.paste(frame_img, ((f % 3) * 24, (f // 3) * 32))
            vname = f"char_builtin_{spr_id:02X}.png" if pvar == 0 else f"char_builtin_{spr_id:02X}_p{pvar}.png"
            char_sheet.save(out_spr_dir / vname)
            variant_files.append(vname)
            if pvar == 0:
                primary_sheet = char_sheet

        manifest["builtin_characters"][str(spr_id)] = {
            "sprite_id": spr_id,
            "file": variant_files[0],
            "variant_files": variant_files,
            "width": 72,
            "height": 96,
        }

        gx = (c_idx % 12) * 76
        gy = (c_idx // 12) * 108
        if gy + 108 <= builtin_overview.height and primary_sheet is not None:
            builtin_overview.paste(primary_sheet, (gx + 2, gy + 10), primary_sheet)
            b_draw.text((gx + 4, gy), f"0x{spr_id:02X}", fill=(220, 220, 220, 255))

    builtin_overview.save(DOCS_ASSETS / "builtin_sprites.png")

    # 3. Decode Built-in Map Object Sprites (0x00..0x7E)
    # Stored as 200 frames of 24x24 in COM[683] (frames 0..99) and COM[684] (frames 100..199),
    # sharing the exact GL2 palette index table COM[682], passability table COM[685], and 4-TIM CLUT stream COM[687].
    pix_683 = parse_tim(get_comdata_entry(exe, com, 683))["pix"]["raw"]
    pix_684 = parse_tim(get_comdata_entry(exe, com, 684))["pix"]["raw"]
    pal_map_682 = list(get_comdata_entry(exe, com, 682))  # 194 bytes matching tileset_global_l2.png
    pass_tbl_685 = list(get_comdata_entry(exe, com, 685))  # 194 bytes: bit 0x80 = blocked
    tims_687 = parse_tim_stream(get_comdata_entry(exe, com, 687))
    clut_vars_687 = [t["clut"]["raw"] for t in tims_687 if t.get("clut")]  # 4 color option TIMs

    def render_obj_frame(obj_frame_idx: int, pal_var: int = 0) -> Image.Image:
        idx = max(0, min(199, obj_frame_idx))
        raw = pix_683 if idx < 100 else pix_684
        local = idx if idx < 100 else (idx - 100)
        row = local // 10
        col = local % 10
        pal_id = pal_map_682[idx] if idx < len(pal_map_682) else 0
        # In COM[687], width is 448 colors = 28 palettes per row
        prow = pal_id // 28
        pcol = pal_id % 28
        poff = (prow * 448 + pcol * 16) * 2
        craw = clut_vars_687[pal_var % len(clut_vars_687)]
        pal = decode_palette(craw[poff : poff + 32], 16, transparent_zero=True)
        return render_4bpp_tile(raw, 120, col * 24, row * 24, 24, 24, pal, transparent_zero=True)

    # Render an aligned atlas of all map object frames (multi-tile objects assembled top-above-bottom, no row wrap)
    obj_coords = [(0, 0)] * 200
    for idx in range(87):
        obj_coords[idx] = (idx % 10, idx // 10)
    obj_coords[143] = (8, 8)
    obj_coords[144] = (9, 8)
    for i in range(28):
        f0 = 87 + i * 2
        col = i % 10
        row_top = 9 + (i // 10) * 2
        obj_coords[f0 + 1] = (col, row_top)
        obj_coords[f0] = (col, row_top + 1)
    for j in range(12):
        f0 = 145 + j * 4
        col = (j % 5) * 2
        row_top = 15 + (j // 5) * 2
        obj_coords[f0 + 2] = (col, row_top)
        obj_coords[f0 + 3] = (col + 1, row_top)
        obj_coords[f0] = (col, row_top + 1)
        obj_coords[f0 + 1] = (col + 1, row_top + 1)
    for idx in range(193, 200):
        ri = idx - 193
        obj_coords[idx] = (4 + (ri % 6), 20 + (ri // 6))
    obj_rows = max((r for _, r in obj_coords), default=0) + 1
    obj_atlas = Image.new("RGBA", (240, obj_rows * 24), (0, 0, 0, 0))
    for idx in range(200):
        fimg = render_obj_frame(idx, 0)
        dc, dr = obj_coords[idx]
        obj_atlas.paste(fimg, (dc * 24, dr * 24))
    obj_atlas.save(out_spr_dir / "map_objects_atlas.png")

    for spr_id in range(0x00, 0x7F):
        if spr_id < 0x56:
            f0 = spr_id + 1
            frames = [f0]
            w_cells, h_cells = 1, 1
        elif spr_id < 0x72:
            f0 = (spr_id - 0x56) * 2 + 87
            frames = [f0, f0 + 1]
            w_cells, h_cells = 1, 2
        elif spr_id == 0x72:
            frames = [143, 144]
            w_cells, h_cells = 2, 1
        else:
            f0 = (spr_id - 0x73) * 4 + 145
            frames = [f0, f0 + 1, f0 + 2, f0 + 3]
            w_cells, h_cells = 2, 2

        variant_files = []
        for pvar in range(len(clut_vars_687)):
            obj_img = Image.new("RGBA", (24 * w_cells, 24 * h_cells), (0, 0, 0, 0))
            if w_cells == 1 and h_cells == 1:
                if frames[0] < 200:
                    obj_img.paste(render_obj_frame(frames[0], pvar), (0, 0))
            elif w_cells == 1 and h_cells == 2:
                # PS1 stores bottom tile first (frames[0] at y=24) and top tile second (frames[1] at y=0)
                if frames[1] < 200:
                    obj_img.paste(render_obj_frame(frames[1], pvar), (0, 0))
                if frames[0] < 200:
                    obj_img.paste(render_obj_frame(frames[0], pvar), (0, 24))
            elif w_cells == 2 and h_cells == 1:
                for cx in range(2):
                    if frames[cx] < 200:
                        obj_img.paste(render_obj_frame(frames[cx], pvar), (cx * 24, 0))
            else:
                # PS1 stores bottom row first (frames[0]=BL, frames[1]=BR) then top row (frames[2]=TL, frames[3]=TR)
                coords = [(0, 24), (24, 24), (0, 0), (24, 0)]
                for idx_f, (cx, ry) in zip(frames, coords):
                    if idx_f < 200:
                        obj_img.paste(render_obj_frame(idx_f, pvar), (cx, ry))

            vname = f"obj_{spr_id:02X}.png" if pvar == 0 else f"obj_{spr_id:02X}_p{pvar}.png"
            obj_img.save(out_spr_dir / vname)
            variant_files.append(vname)

        p_left = pass_tbl_685[frames[0]] if frames[0] < len(pass_tbl_685) else 0x80
        passable_left = (p_left & 0x80) == 0
        if w_cells == 2 and len(frames) >= 2:
            p_right = pass_tbl_685[frames[1]] if frames[1] < len(pass_tbl_685) else 0x80
            passable_right = (p_right & 0x80) == 0
        else:
            passable_right = passable_left

        manifest["map_objects"][str(spr_id)] = {
            "sprite_id": spr_id,
            "frames": frames,
            "file": variant_files[0],
            "variant_files": variant_files,
            "width": 24 * w_cells,
            "height": 24 * h_cells,
            "passable": passable_left,
            "passable_right": passable_right,
            "pass_byte": p_left,
        }

    with open(out_spr_dir / "manifest.json", "w") as f:
        json.dump(manifest, f, indent=2)

    return manifest


def extract_backgrounds_and_ui(exe: bytes, com: bytes) -> list[dict]:
    """
    Extract:
      - Custom Title Screen & 10 Built-in Battle/Full-Screen Backgrounds (COMDATA[867..896])
      - Authentic PS1 System UI Fonts (COMDATA[802, 803], all 4 palettes each)
      - Authentic PS1 Window Borders, Digits, Cursors, Badges, Backdrops, PS1 Buttons (COMDATA[866])
      - Battle Magic Animations & Weapon Slashes (COMDATA[853])
      - Event Visual Effects (COMDATA[852], 18 TIM sprites)
    """
    out_bg_dir = OUT_DIR / "backgrounds"
    out_bg_dir.mkdir(parents=True, exist_ok=True)
    out_ui_dir = OUT_DIR / "ui"
    out_ui_dir.mkdir(parents=True, exist_ok=True)
    out_fx_dir = OUT_DIR / "effects"
    out_fx_dir.mkdir(parents=True, exist_ok=True)

    bgs_meta = []
    # Copy Custom Title Screen (B_Title) as background_00_custom_title.png
    custom_title = ANIME_DIR / "card2_BASLUS-00640B_Title_288x208.png"
    if custom_title.exists():
        shutil.copyfile(custom_title, out_bg_dir / "background_00_custom_title.png")
        bgs_meta.append({
            "id": 0,
            "name": "Custom Title (NSK)",
            "file": "background_00_custom_title.png",
            "width": 288,
            "height": 208,
        })

    # 10 Built-in Battle / Full-screen Backgrounds (b = 0..9 -> COMDATA[867 + b*3 .. 867 + b*3 + 2])
    sheet = Image.new("RGBA", (5 * 296, 2 * 228), (20, 22, 28, 255))
    draw = ImageDraw.Draw(sheet)

    for b in range(10):
        base = 867 + b * 3
        clut_raw = get_comdata_entry(exe, com, base)
        top_raw = get_comdata_entry(exe, com, base + 1)
        bot_raw = get_comdata_entry(exe, com, base + 2)
        pal = decode_palette(clut_raw[:512], 256, transparent_zero=False)
        pix = top_raw + bot_raw  # 288 * 208 = 59,904 bytes

        img = Image.new("RGBA", (288, 208))
        px = img.load()
        for y in range(208):
            row_off = y * 288
            for x in range(288):
                px[x, y] = pal[pix[row_off + x]]

        fname = f"background_{b + 1:02d}.png"
        img.save(out_bg_dir / fname)
        bgs_meta.append({
            "id": b + 1,
            "name": f"Built-in Background {b + 1}",
            "comdata_entries": [base, base + 1, base + 2],
            "file": fname,
            "width": 288,
            "height": 208,
        })

        gx = (b % 5) * 296
        gy = (b // 5) * 228
        sheet.paste(img, (gx + 4, gy + 18))
        draw.text((gx + 6, gy + 2), f"Background {b + 1} (COM[{base}..{base+2}])", fill=(240, 240, 240, 255))

    sheet.save(DOCS_ASSETS / "battle_backgrounds.png")

    # 2. System UI Fonts (COMDATA[802, 803], 4 palettes of 16 colors each)
    for idx, name in [(802, "font_large"), (803, "font_small")]:
        tim = parse_tim(get_comdata_entry(exe, com, idx))
        pinfo = tim["pix"]
        craw = tim["clut"]["raw"]
        num_pals = max(1, len(craw) // 32)
        for p_idx in range(num_pals):
            pal = decode_palette(craw[p_idx * 32 : (p_idx + 1) * 32], 16, transparent_zero=True)
            img = render_4bpp_tile(pinfo["raw"], pinfo["pw"] * 2, 0, 0, pinfo["pw"] * 4, pinfo["ph"], pal, transparent_zero=True)
            if p_idx == 0:
                img.save(out_ui_dir / f"{name}.png")
            img.save(out_ui_dir / f"{name}_p{p_idx}.png")

    # 3. Authentic PS1 Window Borders, Digits, Cursors & Buttons (COMDATA[866], 9 TIMs)
    ui_tims = parse_tim_stream(get_comdata_entry(exe, com, 866))
    ui_names = [
        "ui_digits",
        "ui_badges",
        "ui_cursors",
        "ui_window_blue",
        "ui_window_green",
        "ui_window_grey",
        "ui_bg_tex0",
        "ui_bg_tex1",
        "ui_buttons",
    ]
    ui_imgs = []
    for tidx, tim in enumerate(ui_tims):
        pinfo = tim["pix"]
        craw = tim["clut"]["raw"]
        pal = decode_palette(craw[:32], 16, transparent_zero=True)
        img = render_4bpp_tile(pinfo["raw"], pinfo["pw"] * 2, 0, 0, pinfo["pw"] * 4, pinfo["ph"], pal, transparent_zero=True)
        uname = ui_names[tidx] if tidx < len(ui_names) else f"ui_extra_{tidx}"
        img.save(out_ui_dir / f"{uname}.png")
        ui_imgs.append((uname, img))

    # Build true ui_windows.png showing all COM[866] UI frames/icons
    ui_sheet = Image.new("RGBA", (320, 200), (16, 20, 32, 255))
    ui_draw = ImageDraw.Draw(ui_sheet)
    ux, uy, row_h = 8, 8, 0
    for uname, uimg in ui_imgs:
        if ux + uimg.width + 8 > ui_sheet.width:
            ux = 8
            uy += row_h + 18
            row_h = 0
        if uy + uimg.height + 16 <= ui_sheet.height:
            ui_draw.text((ux, uy), uname.replace("ui_", ""), fill=(200, 215, 255, 255))
            ui_sheet.paste(uimg, (ux, uy + 12), uimg)
            ux += max(uimg.width + 10, 48)
            row_h = max(row_h, uimg.height)
    ui_sheet.save(out_ui_dir / "ui_windows.png")

    # 4. Battle Magic Patterns & Weapon Slashes (COMDATA[853], 2 TIMs with per-sprite palettes)
    fx853_tims = parse_tim_stream(get_comdata_entry(exe, com, 853))
    fx_manifest = {"magic_patterns": [], "battle_slashes": None, "event_effects": []}

    if len(fx853_tims) >= 1:
        t0 = fx853_tims[0]
        p0 = t0["pix"]
        c0 = t0["clut"]["raw"]
        w0, h0 = p0["pw"] * 4, p0["ph"]  # 256 x 128 -> 8 cols x 4 rows of 32x32
        magic_sheet = Image.new("RGBA", (w0, h0), (0, 0, 0, 0))
        num_pals = len(c0) // 32
        for cell_idx in range(min(num_pals, (w0 // 32) * (h0 // 32))):
            cx = (cell_idx % (w0 // 32)) * 32
            cy = (cell_idx // (w0 // 32)) * 32
            pal = decode_palette(c0[cell_idx * 32 : (cell_idx + 1) * 32], 16, transparent_zero=True)
            cell_img = render_4bpp_tile(p0["raw"], p0["pw"] * 2, cx, cy, 32, 32, pal, transparent_zero=True)
            magic_sheet.paste(cell_img, (cx, cy))
            fx_manifest["magic_patterns"].append({"id": cell_idx, "x": cx, "y": cy, "w": 32, "h": 32})
        magic_sheet.save(out_fx_dir / "magic_patterns.png")

    if len(fx853_tims) >= 2:
        t1 = fx853_tims[1]
        p1 = t1["pix"]
        c1 = t1["clut"]["raw"]  # (64, 3): 4 sub-palettes of 16 colors per row? Combine rows cleanly!
        # Inspect TIM[1] (256x96 = 8x3 cells of 32x32, 3 palette rows x 4 palettes of 16 colors)
        w1, h1 = p1["pw"] * 4, p1["ph"]
        slash_sheet = Image.new("RGBA", (w1, h1), (0, 0, 0, 0))
        # Each 64-color CLUT row holds 4x 16-color palettes; default palette 0 for general slashes, row palettes for hits
        stride_c = t1["clut"]["cw"]
        for cy_row in range(h1 // 32):
            pal_off = (cy_row % max(1, t1["clut"]["ch"])) * stride_c * 2
            pal = decode_palette(c1[pal_off : pal_off + 32], 16, transparent_zero=True)
            strip = render_4bpp_tile(p1["raw"], p1["pw"] * 2, 0, cy_row * 32, w1, 32, pal, transparent_zero=True)
            slash_sheet.paste(strip, (0, cy_row * 32))
        slash_sheet.save(out_fx_dir / "battle_slashes.png")
        fx_manifest["battle_slashes"] = {"file": "battle_slashes.png", "width": w1, "height": h1, "cell_w": 32, "cell_h": 32}

    # 5. Event Visual Effects (COMDATA[852], 18 x 8bpp TIMs; reuse preceding CLUT when omitted)
    fx852_tims = parse_tim_stream(get_comdata_entry(exe, com, 852))
    last_clut_raw = b""
    fx_cards = []
    for fidx, tim in enumerate(fx852_tims):
        if tim["clut"] is not None:
            last_clut_raw = tim["clut"]["raw"]
        pix = tim["pix"]
        img = render_8bpp_tim(pix, last_clut_raw, 0, transparent_zero=True)
        fname = f"event_fx_{fidx:02d}.png"
        img.save(out_fx_dir / fname)
        fx_manifest["event_effects"].append({
            "index": fidx,
            "file": fname,
            "width": img.width,
            "height": img.height,
        })
        fx_cards.append((fidx, img))

    if fx_cards:
        cols = 6
        rows = (len(fx_cards) + cols - 1) // cols
        cw, ch = 152, 92
        ev_sheet = Image.new("RGBA", (cols * cw, rows * ch), (18, 20, 26, 255))
        edraw = ImageDraw.Draw(ev_sheet)
        for idx_f, (fidx, fimg) in enumerate(fx_cards):
            gx = (idx_f % cols) * cw
            gy = (idx_f // cols) * ch
            edraw.rectangle([gx + 2, gy + 2, gx + cw - 3, gy + ch - 3], outline=(55, 65, 85, 255))
            disp = fimg.copy()
            disp.thumbnail((cw - 12, ch - 22), Image.Resampling.NEAREST)
            ev_sheet.paste(disp, (gx + (cw - disp.width) // 2, gy + 16), disp)
            edraw.text((gx + 6, gy + 3), f"FX#{fidx:02d} ({fimg.width}x{fimg.height})", fill=(220, 230, 255, 255))
        ev_sheet.save(out_fx_dir / "event_effects_sheet.png")

    with open(out_fx_dir / "manifest.json", "w") as f:
        json.dump(fx_manifest, f, indent=2)

    with open(out_bg_dir / "manifest.json", "w") as f:
        json.dump(bgs_meta, f, indent=2)

    return bgs_meta


def main() -> None:
    print("Loading RPG3.EXE, COMDATA.BIN, and RMSYSA.dec...")
    exe = EXE_PATH.read_bytes()
    com = COM_PATH.read_bytes()
    sys_data = SYS_PATH.read_bytes()

    print("1. Extracting Dungeon Tilesets, Sub-Tilesets, and Field Tileset...")
    ts_manifest = extract_tilesets(exe, com)
    print(f"   Extracted {len(ts_manifest['primary_tilesets'])} primary tilesets and {len(ts_manifest['sub_tilesets'])} sub-tilesets.")

    print("2. Extracting all 46 Project Shinbun Monsters (Built-in + Custom)...")
    mon_manifest = extract_monsters(exe, com, sys_data)
    print(f"   Extracted {len(mon_manifest)} monsters and saved contact sheet to docs/assets/all_monsters.png.")

    print("3. Extracting Character Sprites (9 Custom + 69 Built-in) & Map Objects (51 Objects)...")
    spr_manifest = extract_sprites(exe, com)
    print(
        f"   Extracted {len(spr_manifest['custom_characters'])} custom chars, "
        f"{len(spr_manifest['builtin_characters'])} built-in chars, "
        f"{len(spr_manifest['map_objects'])} map objects."
    )

    print("4. Extracting Battle Backgrounds & System UI Fonts...")
    bg_manifest = extract_backgrounds_and_ui(exe, com)
    print(f"   Extracted {len(bg_manifest)} full-screen backgrounds and UI fonts.")
    print("Done!")


if __name__ == "__main__":
    main()
