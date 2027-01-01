"""Composite PNG map renderer for transcoded PS1 RPG Maker projects."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any, Dict, List, Optional, Set, Tuple

from PIL import Image

from converter.binary_structs import save_png_if_changed

FLIP_LEFT_RIGHT = getattr(Image, "Transpose", Image).FLIP_LEFT_RIGHT


def _eval_initial_conditions(pg: Dict[str, Any], initial_party: Set[int]) -> bool:
    for c in pg.get("conditions", []):
        if not isinstance(c, dict):
            continue
        ctype = c.get("type")
        if ctype == "switch_on":
            return False
        if ctype == "switch_off":
            continue
        if ctype == "hero_in_party":
            if int(c.get("hero_id", 0)) not in initial_party:
                return False
        elif ctype == "hero_not_in_party":
            if int(c.get("hero_id", 0)) in initial_party:
                return False
        elif ctype == "has_item":
            return False
        elif ctype == "not_has_item":
            continue
        elif ctype == "gold_gte":
            if 0 < int(c.get("amount", 0)):
                return False
        elif ctype == "gold_lt":
            if not (0 < int(c.get("amount", 0))):
                return False
    return True


def _safe_slug(name: str, fallback: str) -> str:
    cleaned = "".join(c if c.isalnum() else "_" for c in name).strip("_")
    while "__" in cleaned:
        cleaned = cleaned.replace("__", "_")
    return cleaned or fallback


def render_maps(project_dir: Path, out_dir: Optional[Path] = None) -> List[Path]:
    """Render full-resolution composite PNGs for all maps in a transcoded project."""
    data_dir = project_dir / "data"
    assets_dir = project_dir / "assets"
    system_path = data_dir / "system.json"
    if not system_path.exists():
        raise FileNotFoundError(f"system.json not found in {data_dir}")

    system_json = json.loads(system_path.read_text(encoding="utf-8"))
    target_dir = out_dir if out_dir is not None else (project_dir / "maps_rendered")
    target_dir.mkdir(parents=True, exist_ok=True)

    global_l2_atlas_fname = str(system_json.get("global_l2_atlas", "tileset_global_l2.png"))
    global_l2_coords: List[List[int]] = list(system_json.get("global_l2_coords", []))
    initial_party: Set[int] = set(int(x) for x in system_json.get("startup", {}).get("initial_party_hero_ids", [1]))

    atlas_cache: Dict[str, Optional[Image.Image]] = {}
    sprite_cache: Dict[str, Optional[Image.Image]] = {}

    def get_atlas_img(fname: Optional[str]) -> Optional[Image.Image]:
        if not fname:
            return None
        if fname not in atlas_cache:
            p = assets_dir / "tilesets" / fname
            atlas_cache[fname] = Image.open(p).convert("RGBA") if p.exists() else None
        return atlas_cache[fname]

    def get_sprite_img(fname: Optional[str]) -> Optional[Image.Image]:
        if not fname:
            return None
        if fname not in sprite_cache:
            p = assets_dir / "sprites" / fname
            sprite_cache[fname] = Image.open(p).convert("RGBA") if p.exists() else None
        return sprite_cache[fname]

    global_l2_img = get_atlas_img(global_l2_atlas_fname)
    gl2_slice_cache: Dict[int, Optional[Image.Image]] = {}

    def get_gl2_slice(tid: int) -> Optional[Image.Image]:
        if tid not in gl2_slice_cache:
            if global_l2_img is None:
                gl2_slice_cache[tid] = None
            else:
                if 0 <= tid < len(global_l2_coords):
                    tx = int(global_l2_coords[tid][0]) * 24
                    ty = int(global_l2_coords[tid][1]) * 24
                else:
                    tx = (tid % 10) * 24
                    ty = (tid // 10) * 24
                if ty + 24 <= global_l2_img.height and tx + 24 <= global_l2_img.width:
                    gl2_slice_cache[tid] = global_l2_img.crop((tx, ty, tx + 24, ty + 24))
                else:
                    gl2_slice_cache[tid] = None
        return gl2_slice_cache[tid]

    rendered: List[Path] = []
    dir_to_row = {0: 2, 1: 1, 2: 0, 3: 1}
    maps_dir = data_dir / "maps"

    map_entries = list(system_json.get("map_directory", []))
    map_files: List[Path] = []
    for entry in map_entries:
        jf = entry.get("json_file")
        if jf and (maps_dir / str(jf)).exists():
            map_files.append(maps_dir / str(jf))
    if not map_files:
        map_files = sorted(maps_dir.glob("map_*.json"))

    for mf in map_files:
        mdata = json.loads(mf.read_text(encoding="utf-8"))
        map_id = int(mdata.get("map_id", 1))
        w = int(mdata.get("width", 24))
        h = int(mdata.get("height", 20))
        atlas_fname = mdata.get("tileset_atlas")
        sub_mode = int(mdata.get("sub_mode", 0))
        sub_id = int(mdata.get("sub_id", 0))
        sub_tileset_file = mdata.get("sub_tileset_file")
        sub_tile_map = mdata.get("sub_tile_map")

        atlas_img = get_atlas_img(atlas_fname)
        sub_atlas_img = get_atlas_img(sub_tileset_file)
        tile_slice_cache: Dict[int, Optional[Image.Image]] = {}
        sub_slice_cache: Dict[int, Optional[Image.Image]] = {}

        def get_tile_slice(tid: int, _atlas: Optional[Image.Image] = atlas_img, _cache: Dict[int, Optional[Image.Image]] = tile_slice_cache) -> Optional[Image.Image]:
            if tid not in _cache:
                if _atlas is None:
                    _cache[tid] = None
                else:
                    tx = (tid % 10) * 24
                    ty = (tid // 10) * 24
                    if ty + 24 <= _atlas.height and tx + 24 <= _atlas.width:
                        _cache[tid] = _atlas.crop((tx, ty, tx + 24, ty + 24))
                    else:
                        _cache[tid] = None
            return _cache[tid]

        def get_sub_slice(tid: int, _sub: Optional[Image.Image] = sub_atlas_img, _cache: Dict[int, Optional[Image.Image]] = sub_slice_cache) -> Optional[Image.Image]:
            if tid not in _cache:
                if _sub is None:
                    _cache[tid] = None
                else:
                    tx = (tid % 10) * 24
                    ty = (tid // 10) * 24
                    if ty + 24 <= _sub.height and tx + 24 <= _sub.width:
                        _cache[tid] = _sub.crop((tx, ty, tx + 24, ty + 24))
                    else:
                        _cache[tid] = None
            return _cache[tid]

        map_img = Image.new("RGBA", (w * 24, h * 24), (0, 0, 0, 255))
        l1 = mdata.get("layer1", [])
        l2 = mdata.get("layer2", [])
        l2_above = mdata.get("layer2_above", [])

        for ry in range(h):
            row1 = l1[ry] if ry < len(l1) else []
            row2 = l2[ry] if ry < len(l2) else []
            row2_above = l2_above[ry] if ry < len(l2_above) else []
            for rx in range(w):
                if sub_atlas_img is not None and sub_tile_map:
                    idx_s = (rx % 13) + (ry % 10) * 13
                    if idx_s < len(sub_tile_map):
                        st = get_sub_slice(int(sub_tile_map[idx_s]))
                        if st is not None:
                            map_img.paste(st, (rx * 24, ry * 24), st)
                elif sub_mode == 2 and sub_id > 0:
                    bt = get_tile_slice(sub_id)
                    if bt is not None:
                        map_img.paste(bt, (rx * 24, ry * 24), bt)
                tid1 = int(row1[rx]) if rx < len(row1) else 0
                if (sub_mode not in (1, 2) or (sub_mode == 2 and sub_id <= 0)) or tid1 != 0:
                    t1 = get_tile_slice(tid1)
                    if t1 is not None:
                        map_img.paste(t1, (rx * 24, ry * 24), t1)
                tid2 = int(row2[rx]) if rx < len(row2) else -1
                is_above = (rx < len(row2_above) and int(row2_above[rx]) == 1)
                if tid2 >= 0 and not is_above:
                    t2 = get_gl2_slice(tid2) if tid2 < 200 else get_tile_slice(tid2)
                    if t2 is not None:
                        map_img.paste(t2, (rx * 24, ry * 24), t2)

        sorted_events = sorted(mdata.get("events", []), key=lambda e: (int(e.get("y", 0)), int(e.get("x", 0))))
        for ev in sorted_events:
            pages = ev.get("pages", [])
            if not pages:
                continue
            default_pg = None
            for pg in pages:
                if _eval_initial_conditions(pg, initial_party):
                    default_pg = pg
                    break
            if default_pg is None:
                continue
            sfile = default_pg.get("sprite_file")
            stype = default_pg.get("sprite_type")
            if not sfile or stype == "none":
                continue
            simg = get_sprite_img(str(sfile))
            if simg is None:
                continue
            ex, ey = int(ev.get("x", 0)), int(ev.get("y", 0))
            if stype in ("builtin_char", "custom_char"):
                fdir = int(default_pg.get("initial_facing", 2))
                frow = dir_to_row.get(fdir, 0)
                frame = simg.crop((24, frow * 32, 48, (frow + 1) * 32))
                if fdir == 1:
                    frame = frame.transpose(FLIP_LEFT_RIGHT)
                px = ex * 24
                py = ey * 24 - 8
                if 0 <= px < map_img.width and 0 <= py < map_img.height:
                    map_img.paste(frame, (px, py), frame)
            elif stype == "map_object":
                px = ex * 24
                py = ey * 24 - (simg.height - 24)
                if 0 <= px < map_img.width and 0 <= py < map_img.height:
                    map_img.paste(simg, (px, py), simg)

        for ry in range(h):
            row2 = l2[ry] if ry < len(l2) else []
            row2_above = l2_above[ry] if ry < len(l2_above) else []
            for rx in range(w):
                if rx < len(row2_above) and int(row2_above[rx]) == 1 and rx < len(row2) and int(row2[rx]) >= 0:
                    tid2 = int(row2[rx])
                    t2 = get_gl2_slice(tid2) if tid2 < 200 else get_tile_slice(tid2)
                    if t2 is not None:
                        map_img.paste(t2, (rx * 24, ry * 24), t2)

        slug = _safe_slug(str(mdata.get("name", "")), f"Map_{map_id:02d}")
        out_path = target_dir / f"map_{map_id:02d}_{slug}.png"
        save_png_if_changed(map_img, out_path)
        rendered.append(out_path)

    return rendered
