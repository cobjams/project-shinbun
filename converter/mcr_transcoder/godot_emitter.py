"""Emit a complete, standalone, human-readable Godot 4 project from extracted ROM & .mcr data."""

from __future__ import annotations

import json
import struct
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

from converter.binary_structs import copy_if_changed as _copy_if_changed, write_text_if_changed as _write_text_if_changed

TEMPLATES_DIR = Path(__file__).resolve().parent / "templates"

ICON_SVG = """\
<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">
  <rect width="128" height="128" rx="18" fill="#101828"/>
  <rect x="10" y="10" width="108" height="108" rx="12" fill="none" stroke="#f0c850" stroke-width="5"/>
  <rect x="26" y="30" width="76" height="68" rx="6" fill="#1c2a4a" stroke="#58b8f0" stroke-width="3"/>
  <text x="64" y="68" font-family="monospace" font-size="26" font-weight="bold" fill="#f0c850" text-anchor="middle">RPG4</text>
  <text x="64" y="88" font-family="monospace" font-size="11" fill="#d8e6ff" text-anchor="middle">SHINBUN</text>
</svg>
"""

SYSTEM_DB_RESOURCE_GD = """\
@tool
class_name SystemDatabaseResource
extends Resource
## Editable Godot Inspector representation of decoded PS1 RPG Maker databases.

@export var game_title: String = ""
@export var engine_source: String = "PS1 RPG Maker (USA) [SLUS-00640]"
@export var terminology: Dictionary = {}
@export var title_edit: Dictionary = {}
@export var gameplay_edit: Dictionary = {}
@export var engine_formulas: Dictionary = {}
@export var heroes: Array = []
@export var classes: Array = []
@export var items: Array = []
@export var magics: Array = []
@export var monsters: Array = []
@export var encounter_zones: Array = []
"""


def _gd_str(text: str) -> str:
    escaped = (
        text.replace("\\", "\\\\")
        .replace('"', '\\"')
        .replace("\r", "\\r")
        .replace("\n", "\\n")
        .replace("\t", "\\t")
    )
    return f'"{escaped}"'


def _to_tres_variant(val: Any) -> str:
    if val is None:
        return "null"
    if isinstance(val, bool):
        return "true" if val else "false"
    if isinstance(val, int):
        return str(val)
    if isinstance(val, float):
        return repr(val)
    if isinstance(val, str):
        return _gd_str(val)
    if isinstance(val, list):
        inner = ", ".join(_to_tres_variant(v) for v in val)
        return f"[{inner}]"
    if isinstance(val, dict):
        items = ", ".join(f"{_gd_str(str(k))}: {_to_tres_variant(v)}" for k, v in val.items())
        return "{" + items + "}"
    return _gd_str(str(val))


def _safe_slug(name: str, fallback: str) -> str:
    cleaned = "".join(c if c.isalnum() else "_" for c in name).strip("_")
    while "__" in cleaned:
        cleaned = cleaned.replace("__", "_")
    return cleaned or fallback


def _encode_tile_map_data(cells: List[Tuple[int, int, int, int, int, int]]) -> str:
    """Encode TileMapLayer cells into Godot 4.3 format=0 PackedByteArray bytes."""
    buf = bytearray(struct.pack("<H", 0))
    for x, y, src_id, ax, ay, alt in cells:
        buf.extend(struct.pack("<hhHHHH", x, y, src_id, ax, ay, alt))
    return "PackedByteArray(" + ", ".join(str(b) for b in buf) + ")"


def _tile_entries_primary(pinfo: Dict[str, Any]) -> List[Tuple[int, int, int, bool, bool]]:
    """Build deterministic tile definitions for a primary tileset PNG."""
    c1 = int(pinfo.get("c1", 0))
    c2 = int(pinfo.get("c2", 0))
    num_tiles = int(pinfo.get("num_tiles", 0))
    pass_meta = list(pinfo.get("pass_meta", []))
    entries: List[Tuple[int, int, int, bool, bool]] = []
    seen = set()
    for p_i in range(num_tiles):
        tid = p_i if p_i < c1 else (c2 + (p_i - c1))
        ax, ay = tid % 10, tid // 10
        if (ax, ay) in seen:
            continue
        seen.add((ax, ay))
        pass_byte = int(pass_meta[p_i]) if p_i < len(pass_meta) else 0
        entries.append((ax, ay, pass_byte, False, p_i >= c1))
    entries.sort(key=lambda item: (item[1], item[0]))
    return entries


def _tile_entries_gl2(gl2_info: Dict[str, Any]) -> List[Tuple[int, int, int, bool, bool]]:
    """Build deterministic tile definitions for tileset_global_l2.png."""
    coords = gl2_info.get("tile_coords", [])
    pass_meta = list(gl2_info.get("pass_meta", []))
    entries: List[Tuple[int, int, int, bool, bool]] = []
    seen = set()
    for tid, coord in enumerate(coords):
        if not isinstance(coord, (list, tuple)) or len(coord) < 2:
            continue
        ax, ay = int(coord[0]), int(coord[1])
        if (ax, ay) in seen:
            continue
        seen.add((ax, ay))
        pass_byte = int(pass_meta[tid]) if tid < len(pass_meta) else 0
        entries.append((ax, ay, pass_byte, True, False))
    entries.sort(key=lambda item: (item[1], item[0]))
    return entries


def _tile_entries_grid(
    num_tiles: int,
    pass_meta: Optional[List[int]] = None,
    max_tiles: Optional[int] = None,
) -> List[Tuple[int, int, int, bool, bool]]:
    """Build deterministic 10-column tile definitions for sub-tilesets and field_tileset."""
    count = min(num_tiles, max_tiles) if max_tiles is not None else num_tiles
    entries: List[Tuple[int, int, int, bool, bool]] = []
    for tid in range(max(0, count)):
        pass_byte = int(pass_meta[tid]) if (pass_meta is not None and tid < len(pass_meta)) else 0
        entries.append((tid % 10, tid // 10, pass_byte, False, False))
    entries.sort(key=lambda item: (item[1], item[0]))
    return entries


def _format_atlas_source(
    sub_res_id: str,
    ext_res_id: str,
    tiles: List[Tuple[int, int, int, bool, bool]],
) -> List[str]:
    """Format a TileSetAtlasSource sub-resource block with collision & PSX custom data."""
    lines: List[str] = [
        f'[sub_resource type="TileSetAtlasSource" id="{sub_res_id}"]',
        f'texture = ExtResource("{ext_res_id}")',
        "texture_region_size = Vector2i(24, 24)",
    ]
    for ax, ay, pass_byte, is_gl2, is_primary_l2 in tiles:
        lines.append(f"{ax}:{ay}/0 = 0")
        blocked = (pass_byte & 0x80) != 0
        passable = not blocked
        overhead = passable and (
            (pass_byte & 0x10) != 0 if is_gl2 else (is_primary_l2 and (pass_byte & 0x20) != 0)
        )
        bridge = passable and ((pass_byte & 0x40) != 0)
        if blocked:
            lines.append(
                f"{ax}:{ay}/0/physics_layer_0/polygon_0/points = PackedVector2Array(-12, -12, 12, -12, 12, 12, -12, 12)"
            )
        if passable:
            lines.append(f"{ax}:{ay}/0/custom_data_0 = true")
        if pass_byte != 0:
            lines.append(f"{ax}:{ay}/0/custom_data_1 = {pass_byte}")
        if overhead:
            lines.append(f"{ax}:{ay}/0/custom_data_2 = true")
        if bridge:
            lines.append(f"{ax}:{ay}/0/custom_data_3 = true")
    return lines


def _emit_tileset_tres(
    sources: List[Tuple[int, str, List[Tuple[int, int, int, bool, bool]]]],
) -> str:
    """Emit a Godot 4.3 TileSet .tres resource uniting one or more atlas sources."""
    load_steps = 1 + 2 * len(sources)
    lines: List[str] = [f'[gd_resource type="TileSet" load_steps={load_steps} format=3]', ""]
    for step_idx, (src_id, tex_path, _tiles) in enumerate(sources, start=1):
        lines.append(f'[ext_resource type="Texture2D" path="{tex_path}" id="{step_idx}_src{src_id}"]')
    lines.append("")
    for step_idx, (src_id, _tex_path, tiles) in enumerate(sources, start=1):
        lines.extend(_format_atlas_source(f"TileSetAtlasSource_{src_id}", f"{step_idx}_src{src_id}", tiles))
        lines.append("")
    lines.extend([
        "[resource]",
        "tile_size = Vector2i(24, 24)",
        "physics_layer_0/collision_layer = 1",
        "physics_layer_0/collision_mask = 1",
        'custom_data_layer_0/name = "passable"',
        "custom_data_layer_0/type = 1",
        'custom_data_layer_1/name = "pass_byte"',
        "custom_data_layer_1/type = 2",
        'custom_data_layer_2/name = "overhead"',
        "custom_data_layer_2/type = 1",
        'custom_data_layer_3/name = "bridge_override"',
        "custom_data_layer_3/type = 1",
    ])
    for src_id, _tex_path, _tiles in sources:
        lines.append(f'sources/{src_id} = SubResource("TileSetAtlasSource_{src_id}")')
    lines.append("")
    return "\n".join(lines)


def _emit_all_tileset_resources(
    out_dir: Path,
    ts_manifest: Dict[str, Any],
    maps_payloads: Dict[int, Dict[str, Any]],
) -> Dict[Tuple[int, int], str]:
    """Emit Godot 4.3 .tres TileSet resources for all extracted tilesets and map variants."""
    ts_assets_dir = out_dir / "assets" / "tilesets"
    ts_res_dir = out_dir / "resources" / "tilesets"
    ts_res_dir.mkdir(parents=True, exist_ok=True)

    gl2_info = ts_manifest.get("global_l2", {})
    gl2_file = str(gl2_info.get("atlas_file", "tileset_global_l2.png"))
    gl2_entries = _tile_entries_gl2(gl2_info) if gl2_info else []
    gl2_exists = bool(gl2_entries and (ts_assets_dir / gl2_file).exists())
    if gl2_exists:
        _write_text_if_changed(
            ts_res_dir / "tileset_global_l2.tres",
            _emit_tileset_tres([(0, f"res://assets/tilesets/{gl2_file}", gl2_entries)]),
        )

    field_info = ts_manifest.get("field_tileset", {})
    field_file = str(field_info.get("atlas_file", "field_tileset.png"))
    if field_info and (ts_assets_dir / field_file).exists():
        f_entries = _tile_entries_grid(
            int(field_info.get("num_tiles", 0)),
            list(field_info.get("pass_meta", [])),
            max_tiles=300,
        )
        _write_text_if_changed(
            ts_res_dir / "field_tileset.tres",
            _emit_tileset_tres([(0, f"res://assets/tilesets/{field_file}", f_entries)]),
        )

    sub_tilesets = ts_manifest.get("sub_tilesets", {})
    sub_entries_by_id: Dict[int, Tuple[str, List[Tuple[int, int, int, bool, bool]]]] = {}
    for sub_key, sinfo in sorted(sub_tilesets.items(), key=lambda kv: int(kv[0])):
        s_file = sinfo.get("atlas_file")
        if not s_file or not (ts_assets_dir / str(s_file)).exists():
            continue
        sub_id = int(sinfo.get("sub_id", int(sub_key)))
        s_entries = _tile_entries_grid(int(sinfo.get("num_tiles", 0)))
        sub_entries_by_id[sub_id] = (str(s_file), s_entries)
        _write_text_if_changed(
            ts_res_dir / f"sub_tileset_{sub_id:02d}.tres",
            _emit_tileset_tres([(0, f"res://assets/tilesets/{s_file}", s_entries)]),
        )

    sub_pairs: set = set()
    for map_data in maps_payloads.values():
        if int(map_data.get("sub_mode", 0)) == 1 and map_data.get("sub_tileset_file"):
            sub_pairs.add((int(map_data["tileset_rec_id"]), int(map_data.get("sub_id", 0))))

    tileset_paths: Dict[Tuple[int, int], str] = {}
    prim_tilesets = ts_manifest.get("primary_tilesets", {})
    for rec_key, pinfo in sorted(prim_tilesets.items(), key=lambda kv: int(kv[0])):
        rec_id = int(pinfo.get("rec_id", int(rec_key)))
        p_file = pinfo.get("atlas_file")
        if not p_file or not (ts_assets_dir / str(p_file)).exists():
            continue
        p_entries = _tile_entries_primary(pinfo)
        base_sources: List[Tuple[int, str, List[Tuple[int, int, int, bool, bool]]]] = [
            (0, f"res://assets/tilesets/{p_file}", p_entries)
        ]
        if gl2_exists:
            base_sources.append((1, f"res://assets/tilesets/{gl2_file}", gl2_entries))
        base_name = f"tileset_rec_{rec_id:03d}.tres"
        _write_text_if_changed(ts_res_dir / base_name, _emit_tileset_tres(base_sources))
        tileset_paths[(rec_id, 0)] = f"res://resources/tilesets/{base_name}"

        for p_rec, p_sub in sorted(sub_pairs):
            if p_rec == rec_id and p_sub in sub_entries_by_id:
                s_file, s_entries = sub_entries_by_id[p_sub]
                sub_sources = list(base_sources) + [
                    (2, f"res://assets/tilesets/{s_file}", s_entries),
                ]
                var_name = f"tileset_rec_{rec_id:03d}_sub_{p_sub:02d}.tres"
                _write_text_if_changed(ts_res_dir / var_name, _emit_tileset_tres(sub_sources))
                tileset_paths[(rec_id, p_sub)] = f"res://resources/tilesets/{var_name}"

    return tileset_paths


def _emit_cmd_gdscript(cmd: Dict[str, Any], indent: str = "\t") -> List[str]:
    op = str(cmd.get("op", ""))
    opcode = int(cmd.get("opcode", -1))
    if cmd.get("unhandled") or op.startswith("OP_0x"):
        return [
            f"{indent}# TODO [UNHANDLED OPCODE: 0x{opcode:02X}] offset={cmd.get('offset', 0)} args={cmd.get('args', [])}",
            f"{indent}EventDirector.unhandled_opcode_encountered.emit(0x{opcode:02X}, {int(cmd.get('offset', 0))})",
        ]
    if op == "END" or op == "EXIT_EVENT":
        return [f"{indent}return"]
    if op == "WAIT":
        return [f"{indent}await ScreenFX.wait_psx_frames({int(cmd.get('frames', 0))})"]
    if op == "SET_SWITCH":
        return [f"{indent}GameRegistry.set_switch({int(cmd.get('switch_id', 0))}, true)"]
    if op == "CLEAR_SWITCH":
        return [f"{indent}GameRegistry.set_switch({int(cmd.get('switch_id', 0))}, false)"]
    if op == "SET_SWITCH_RANGE":
        return [
            f"{indent}GameRegistry.set_switch_range({int(cmd.get('start_id', 0))}, {int(cmd.get('end_id', 0))}, true)"
        ]
    if op == "CLEAR_SWITCH_RANGE":
        return [
            f"{indent}GameRegistry.set_switch_range({int(cmd.get('start_id', 0))}, {int(cmd.get('end_id', 0))}, false)"
        ]
    if op == "GIVE_ITEM":
        return [f"{indent}GameRegistry.add_item({int(cmd.get('item_id', 0))}, 1)"]
    if op == "TAKE_ITEM":
        return [f"{indent}GameRegistry.add_item({int(cmd.get('item_id', 0))}, -1)"]
    if op == "CHANGE_GOLD":
        return [f"{indent}GameRegistry.change_currency({int(cmd.get('amount', 0))})"]
    if op == "PLAY_BGM":
        return [f"{indent}AudioDirector.play_bgm({int(cmd.get('bgm_id', 0))})"]
    if op == "PLAY_SFX":
        return [f"{indent}AudioDirector.play_sfx({int(cmd.get('sfx_id', 0))}, {int(cmd.get('param', 10))})"]
    if op == "SFX_TRIGGER":
        return [f"{indent}AudioDirector.play_sfx({int(cmd.get('sfx_id', 0))}, 10)"]
    if op == "SET_BGM_VOLUME":
        return [f"{indent}AudioDirector.set_bgm_volume_level({int(cmd.get('level', 9))})"]
    if op == "SET_BGM_TEMPO":
        return [f"{indent}AudioDirector.set_bgm_tempo_index({int(cmd.get('tempo_idx', 10))})"]
    if op == "FADE_OUT":
        return [f"{indent}await ScreenFX.fade_to_black()"]
    if op == "RESTORE_SCREEN":
        return [f"{indent}await ScreenFX.restore_screen()"]
    if op == "FADE_SCREEN_TINT":
        return [
            f"{indent}await ScreenFX.fade_screen_tint({int(cmd.get('speed', 4))}, "
            f"{int(cmd.get('r', 0))}, {int(cmd.get('g', 0))}, {int(cmd.get('b', 0))})"
        ]
    if op == "SCREEN_FLASH":
        return [f"{indent}await ScreenFX.flash_screen()"]
    if op == "MESSAGE":
        return [f"{indent}await MenuStack.show_message({_gd_str(str(cmd.get('text', '')))}, {int(cmd.get('style', 0))})"]
    if op in ("CHOICE", "CHOICE_CONT"):
        opts = ", ".join(_gd_str(str(c)) for c in cmd.get("choices", []))
        return [f"{indent}await MenuStack.show_choices([{opts}])"]
    if op == "CHOICE_YES_NO":
        return [f'{indent}await MenuStack.show_choices(["Yes", "No"])']
    if op == "CHANGE_CLASS":
        return [
            f"{indent}# TODO [UNHANDLED OPCODE: 0x17] CHANGE_CLASS (stubbed safe fallback)",
            f"{indent}EventDirector.stub_change_class({int(cmd.get('hero_id', 1))}, {int(cmd.get('class_id', 1))})",
        ]
    if op == "INFLICT_PARALYSIS":
        return [
            f"{indent}# TODO [UNHANDLED OPCODE: 0x28] INFLICT_PARALYSIS (stubbed safe fallback)",
            f"{indent}EventDirector.stub_inflict_status(0x02)",
        ]
    if op == "INFLICT_KO":
        return [
            f"{indent}# TODO [UNHANDLED OPCODE: 0x29] INFLICT_KO (stubbed safe fallback)",
            f"{indent}EventDirector.stub_inflict_status(0x04)",
        ]
    if op == "SELL_SHOP":
        item_ids = ", ".join(str(int(x)) for x in cmd.get("item_ids", []))
        return [
            f"{indent}# TODO [UNHANDLED OPCODE: 0x2F] SELL_SHOP (stubbed safe fallback)",
            f"{indent}await EventDirector.stub_sell_shop([{item_ids}])",
        ]
    if op == "RESTORE_MAP_BGM":
        return [
            f"{indent}# TODO [UNHANDLED OPCODE: 0x3B] RESTORE_MAP_BGM (stubbed safe fallback)",
            f"{indent}EventDirector.stub_restore_map_bgm()",
        ]
    if op == "RECALL_BGM":
        return [
            f"{indent}# TODO [UNHANDLED OPCODE: 0x3D] RECALL_BGM (stubbed safe fallback)",
            f"{indent}EventDirector.stub_recall_bgm()",
        ]
    if op == "SNAP_CAMERA_TO_HERO":
        return [
            f"{indent}# TODO [UNHANDLED OPCODE: 0x3E] SNAP_CAMERA_TO_HERO (stubbed safe fallback)",
            f"{indent}EventDirector.stub_snap_camera_to_hero()",
        ]
    if op == "REMOVE_EQUIP":
        return [
            f"{indent}# TODO [UNHANDLED OPCODE: 0x4D] REMOVE_EQUIP (stubbed safe fallback)",
            f"{indent}EventDirector.stub_remove_equip({int(cmd.get('hero_id', 1))})",
        ]
    if op == "DISPLAY_TEXT_CARD":
        return [
            f"{indent}# TODO [UNHANDLED OPCODE: 0x59] DISPLAY_TEXT_CARD (stubbed safe fallback)",
            f"{indent}await EventDirector.stub_display_text_card({_gd_str(str(cmd.get('text', '')))})",
        ]
    if op == "STEP_HERO":
        return [
            f"{indent}await PartyCaterpillar.step_sequence({int(cmd.get('dir', 2))}, {int(cmd.get('steps', 1))})"
        ]
    return [f"{indent}# {op} (opcode 0x{opcode:02X})"]


def _emit_command_body(cmds: List[Dict[str, Any]]) -> List[str]:
    body_lines: List[str] = []
    for cmd in cmds:
        body_lines.extend(_emit_cmd_gdscript(cmd, "\t"))
    if not any(ln.strip() and not ln.strip().startswith("#") for ln in body_lines):
        body_lines.append("\tpass")
    return body_lines


def _emit_map_script(map_data: Dict[str, Any]) -> str:
    map_id = int(map_data["map_id"])
    map_name = str(map_data.get("name", f"Map_{map_id}"))
    bgm_id = int(map_data.get("bgm_id", 0))
    atlas = str(map_data.get("tileset_atlas", ""))
    lines: List[str] = [
        "extends Node2D",
        f"## Generated PS1 RPG Maker map script for Map {map_id:02d}: {map_name}",
        "",
        f"@export var map_id: int = {map_id}",
        f"@export var map_name: String = {_gd_str(map_name)}",
        f"@export var bgm_id: int = {bgm_id}",
        f"@export var tileset_atlas: String = {_gd_str(atlas)}",
        "",
        "func _ready() -> void:",
        "\tGameRegistry.current_map_id = map_id",
        "",
    ]

    intro_pages = map_data.get("intro_event", [])
    lines.append("func run_intro() -> void:")
    if not intro_pages:
        lines.append("\tpass")
    else:
        pg = intro_pages[0]
        pidx = int(pg.get("page_index", 0))
        lines.append(f"\t# Intro Page {pidx}")
        lines.extend(_emit_command_body(pg.get("commands", [])))
    lines.append("")

    seen_funcs = set()
    for ev_idx, ev in enumerate(map_data.get("events", [])):
        eid = int(ev.get("event_id", ev_idx))
        for pg in ev.get("pages", []):
            pidx = int(pg.get("page_index", 0))
            fname = f"run_event_{ev_idx:03d}_id_{eid:03d}_p{pidx}"
            if fname in seen_funcs:
                continue
            seen_funcs.add(fname)
            lines.append(f"func {fname}() -> void:")
            lines.extend(_emit_command_body(pg.get("commands", [])))
            lines.append("")

    return "\n".join(lines)


def _emit_map_scene(
    map_data: Dict[str, Any],
    script_res_path: str,
    tileset_res_path: Optional[str] = None,
    global_l2_coords: Optional[List[List[int]]] = None,
) -> str:
    map_id = int(map_data["map_id"])
    slug = _safe_slug(str(map_data.get("name", "")), f"Map_{map_id:02d}")
    node_name = f"Map_{map_id:02d}_{slug}"
    width = int(map_data.get("width", 24))
    height = int(map_data.get("height", 20))
    l1 = map_data.get("layer1", [])
    l2 = map_data.get("layer2", [])
    l2_above = map_data.get("layer2_above", [])
    sub_mode = int(map_data.get("sub_mode", 0))
    sub_tile_map = map_data.get("sub_tile_map")
    has_sub_layer = sub_mode == 1 and isinstance(sub_tile_map, list) and len(sub_tile_map) > 0

    sub_cells: List[Tuple[int, int, int, int, int, int]] = []
    l1_cells: List[Tuple[int, int, int, int, int, int]] = []
    obj_cells: List[Tuple[int, int, int, int, int, int]] = []
    overhead_cells: List[Tuple[int, int, int, int, int, int]] = []

    for y in range(height):
        row1 = l1[y] if y < len(l1) else []
        row2 = l2[y] if y < len(l2) else []
        above_row = l2_above[y] if y < len(l2_above) else []
        for x in range(width):
            if has_sub_layer:
                idx_s = (x % 13) + (y % 10) * 13
                stid = int(sub_tile_map[idx_s]) if idx_s < len(sub_tile_map) else 0
                sub_cells.append((x, y, 2, stid % 10, stid // 10, 0))
            t1 = int(row1[x]) if x < len(row1) else 0
            if has_sub_layer and t1 == 0:
                idx_s = (x % 13) + (y % 10) * 13
                stid = int(sub_tile_map[idx_s]) if idx_s < len(sub_tile_map) else 0
                l1_cells.append((x, y, 2, stid % 10, stid // 10, 0))
            else:
                l1_cells.append((x, y, 0, t1 % 10, t1 // 10, 0))

            t2 = int(row2[x]) if x < len(row2) else -1
            if t2 < 0:
                continue
            is_above = x < len(above_row) and int(above_row[x]) == 1
            if t2 < 200:
                if global_l2_coords and 0 <= t2 < len(global_l2_coords):
                    ax, ay = int(global_l2_coords[t2][0]), int(global_l2_coords[t2][1])
                else:
                    ax, ay = t2 % 10, t2 // 10
                cell = (x, y, 1, ax, ay, 0)
            else:
                cell = (x, y, 0, t2 % 10, t2 // 10, 0)
            if is_above:
                overhead_cells.append(cell)
            else:
                obj_cells.append(cell)

    load_steps = 3 if tileset_res_path else 2
    lines: List[str] = [
        f"[gd_scene load_steps={load_steps} format=3]",
        "",
        f'[ext_resource type="Script" path="{script_res_path}" id="1_mapev"]',
    ]
    if tileset_res_path:
        lines.append(f'[ext_resource type="TileSet" path="{tileset_res_path}" id="2_tileset"]')
    lines.extend([
        "",
        f'[node name="{node_name}" type="Node2D"]',
        'script = ExtResource("1_mapev")',
        "",
    ])

    if has_sub_layer:
        lines.append('[node name="SubGroundLayer0" type="TileMapLayer" parent="."]')
        lines.append("z_index = -1")
        lines.append(f"tile_map_data = {_encode_tile_map_data(sub_cells)}")
        if tileset_res_path:
            lines.append('tile_set = ExtResource("2_tileset")')
        lines.append("")

    for layer_name, layer_cells, extra_props in [
        ("GroundLayer1", l1_cells, []),
        ("ObjectLayer2", obj_cells, []),
        ("OverheadLayer2", overhead_cells, ["z_index = 10"]),
    ]:
        lines.append(f'[node name="{layer_name}" type="TileMapLayer" parent="."]')
        lines.extend(extra_props)
        lines.append(f"tile_map_data = {_encode_tile_map_data(layer_cells)}")
        if tileset_res_path:
            lines.append('tile_set = ExtResource("2_tileset")')
        lines.append("")

    lines.extend([
        '[node name="Events" type="Node2D" parent="."]',
        "",
    ])
    for idx, ev in enumerate(map_data.get("events", [])):
        eid = int(ev.get("event_id", idx))
        px = int(ev.get("x", 0)) * 24
        py = int(ev.get("y", 0)) * 24
        lines.extend([
            f'[node name="Ev_{idx:03d}_ID{eid:03d}" type="Node2D" parent="Events"]',
            f"position = Vector2({px}, {py})",
            "",
        ])
    return "\n".join(lines)


def emit_godot_project(
    out_dir: Path,
    runtime_dir: Path,
    system_json: Dict[str, Any],
    maps_payloads: Dict[int, Dict[str, Any]],
    engine_tables: Dict[str, Any],
) -> None:
    """Emit a standalone, directly openable Godot 4.3 project in `out_dir`."""
    out_dir.mkdir(parents=True, exist_ok=True)
    for sub in ("autoloads", "scenes", "scenes/maps", "scripts", "scripts/maps", "resources", "data"):
        (out_dir / sub).mkdir(parents=True, exist_ok=True)

    # 1. Copy runtime autoload singletons & bootstrap scene into the generated project
    for gd_file in sorted((runtime_dir / "autoloads").glob("*.gd")):
        _copy_if_changed(gd_file, out_dir / "autoloads" / gd_file.name)
    bootstrap_tscn = runtime_dir / "scenes" / "RuntimeBootstrap.tscn"
    if bootstrap_tscn.exists():
        _copy_if_changed(bootstrap_tscn, out_dir / "scenes" / "RuntimeBootstrap.tscn")

    # 2. Write icon.svg & project.godot with [autoload] entries wired to res://autoloads/*.gd
    _write_text_if_changed(out_dir / "icon.svg", ICON_SVG)
    game_title = str(system_json.get("game_title", "Project Shinbun"))
    design = str(system_json.get("credits", {}).get("game_design", "PS1 RPG Maker"))
    project_godot = f"""\
; Engine configuration file.
config_version=5

[application]

config/name={_gd_str(f"{game_title} [Project Shinbun]")}
config/description={_gd_str(f"Transcoded PS1 RPG Maker (SLUS-00640) project by {design}")}
run/main_scene="res://scenes/Main.tscn"
config/features=PackedStringArray("4.3", "Forward Plus")
config/icon="res://icon.svg"

[autoload]

GameRegistry="*res://autoloads/GameRegistry.gd"
ScreenFX="*res://autoloads/ScreenFX.gd"
AudioDirector="*res://autoloads/AudioDirector.gd"
PartyCaterpillar="*res://autoloads/PartyCaterpillar.gd"
MenuStack="*res://autoloads/MenuStack.gd"
EventDirector="*res://autoloads/EventDirector.gd"

[display]

window/size/viewport_width=1280
window/size/viewport_height=760
window/stretch/mode="canvas_items"

[rendering]

textures/canvas_textures/default_texture_filter=0
"""
    _write_text_if_changed(out_dir / "project.godot", project_godot)

    # 3. Write Main.tscn & Godot 4.3 verified GameMain.gd
    main_tscn = """\
[gd_scene load_steps=2 format=3 uid="uid://cshinbunmain"]

[ext_resource type="Script" path="res://scripts/GameMain.gd" id="1_main"]

[node name="Main" type="Node2D"]
script = ExtResource("1_main")
"""
    _write_text_if_changed(out_dir / "scenes" / "Main.tscn", main_tscn)
    _copy_if_changed(TEMPLATES_DIR / "GameMain.gd", out_dir / "scripts" / "GameMain.gd")

    # 4. Write editable SystemDatabaseResource (.gd + .tres) exposing PSX formulas & DB arrays
    _write_text_if_changed(out_dir / "scripts" / "SystemDatabaseResource.gd", SYSTEM_DB_RESOURCE_GD)
    tres_lines = [
        '[gd_resource type="Resource" script_class="SystemDatabaseResource" load_steps=2 format=3]',
        "",
        '[ext_resource type="Script" path="res://scripts/SystemDatabaseResource.gd" id="1_sysres"]',
        "",
        "[resource]",
        'script = ExtResource("1_sysres")',
        f"game_title = {_to_tres_variant(game_title)}",
        f"engine_source = {_to_tres_variant(str(system_json.get('engine', '')))}",
        f"terminology = {_to_tres_variant(system_json.get('terminology', {}))}",
        f"title_edit = {_to_tres_variant(system_json.get('title_edit', {}))}",
        f"gameplay_edit = {_to_tres_variant(system_json.get('gameplay_edit', {}))}",
        f"engine_formulas = {_to_tres_variant(engine_tables.get('formulas_and_timings', {}))}",
        f"heroes = {_to_tres_variant(system_json.get('heroes', []))}",
        f"classes = {_to_tres_variant(system_json.get('classes', []))}",
        f"items = {_to_tres_variant(system_json.get('items', []))}",
        f"magics = {_to_tres_variant(system_json.get('magics', []))}",
        f"monsters = {_to_tres_variant(system_json.get('monsters', []))}",
        f"encounter_zones = {_to_tres_variant(system_json.get('encounter_zones', []))}",
        "",
    ]
    _write_text_if_changed(out_dir / "resources" / "system_database.tres", "\n".join(tres_lines))

    # 4b. Write TileSet .tres resources under res://resources/tilesets/
    ts_manifest_path = out_dir / "assets" / "tilesets" / "manifest.json"
    tileset_paths: Dict[Tuple[int, int], str] = {}
    gl2_coords: List[List[int]] = list(system_json.get("global_l2_coords", []))
    if ts_manifest_path.exists():
        ts_manifest = json.loads(ts_manifest_path.read_text(encoding="utf-8"))
        tileset_paths = _emit_all_tileset_resources(out_dir, ts_manifest, maps_payloads)
        if not gl2_coords:
            gl2_coords = list(ts_manifest.get("global_l2", {}).get("tile_coords", []))

    # 5. Write per-map Godot 4 scenes (.tscn) and typed GDScript 2.0 event scripts
    for map_id, map_data in sorted(maps_payloads.items()):
        slug = _safe_slug(str(map_data.get("name", "")), f"Map_{map_id:02d}")
        script_name = f"map_{map_id:02d}_{slug}_events.gd"
        scene_name = f"Map_{map_id:02d}_{slug}.tscn"
        script_res_path = f"res://scripts/maps/{script_name}"
        rec_id = int(map_data.get("tileset_rec_id", 0))
        sub_id = int(map_data.get("sub_id", 0)) if int(map_data.get("sub_mode", 0)) == 1 else 0
        tileset_res_path = tileset_paths.get((rec_id, sub_id)) or tileset_paths.get((rec_id, 0))
        _write_text_if_changed(out_dir / "scripts" / "maps" / script_name, _emit_map_script(map_data))
        _write_text_if_changed(
            out_dir / "scenes" / "maps" / scene_name,
            _emit_map_scene(map_data, script_res_path, tileset_res_path, gl2_coords),
        )
