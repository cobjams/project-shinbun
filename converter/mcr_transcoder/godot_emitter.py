"""Emit a complete, standalone, human-readable Godot 4 project from extracted ROM & .mcr data."""

from __future__ import annotations

import json
import struct
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

from converter.binary_structs import copy_if_changed as _copy_if_changed, write_text_if_changed as _write_text_if_changed
from converter.mcr_transcoder.semantic_analyzer import CONSTANT_GROUP_ORDER, analyze_semantics
from converter.mcr_transcoder.text_formatter import (
    format_banner_text,
    format_dialogue_windows,
    format_scrolling_text,
)

RENDERER_PRESETS: Dict[str, Tuple[str, str, str]] = {
    "compatibility": ("GL Compatibility", "gl_compatibility", "gl_compatibility"),
    "mobile": ("Mobile", "mobile", "mobile"),
    "forward_plus": ("Forward Plus", "forward_plus", "mobile"),
}

ICON_SVG = """\
<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128">
  <rect width="128" height="128" rx="18" fill="#101828"/>
  <rect x="10" y="10" width="108" height="108" rx="12" fill="none" stroke="#f0c850" stroke-width="5"/>
  <rect x="26" y="30" width="76" height="68" rx="6" fill="#1c2a4a" stroke="#58b8f0" stroke-width="3"/>
  <text x="64" y="68" font-family="monospace" font-size="26" font-weight="bold" fill="#f0c850" text-anchor="middle">RPG4</text>
  <text x="64" y="88" font-family="monospace" font-size="11" fill="#d8e6ff" text-anchor="middle">SHINBUN</text>
</svg>
"""


def _copy_runtime_addon(runtime_dir: Path, out_dir: Path) -> None:
    """Copy `addons/shinbun_runtime/` deterministically into the generated project."""
    addon_src = runtime_dir / "addons" / "shinbun_runtime"
    if not addon_src.exists():
        raise FileNotFoundError(f"Runtime addon not found at {addon_src}")
    addon_dst = out_dir / "addons" / "shinbun_runtime"
    for src_path in sorted(addon_src.rglob("*")):
        if src_path.is_dir():
            continue
        rel = src_path.relative_to(addon_src)
        if any(part in ("__pycache__", ".godot") for part in rel.parts) or src_path.suffix == ".import":
            continue
        _copy_if_changed(src_path, addon_dst / rel)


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


def _format_tile_data_lines(
    ax: int,
    ay: int,
    pass_byte: int,
    is_gl2: bool,
    is_primary_l2: bool,
) -> List[str]:
    """Emit collision polygon and PSX custom_data_0..3 lines for one atlas tile coordinate."""
    lines: List[str] = [f"{ax}:{ay}/0 = 0"]
    blocked = (pass_byte & 0x80) != 0
    passable = not blocked
    overhead = (is_gl2 or is_primary_l2) and (pass_byte & 0x20) != 0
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
        lines.extend(_format_tile_data_lines(ax, ay, pass_byte, is_gl2, is_primary_l2))
    return lines


def _format_animated_atlas_source(
    sub_res_id: str,
    ext_res_id: str,
    anim_tiles: List[Dict[str, Any]],
) -> List[str]:
    """Format a native Godot 4.3 animated TileSetAtlasSource block from horizontal strip rows."""
    lines: List[str] = [
        f'[sub_resource type="TileSetAtlasSource" id="{sub_res_id}"]',
        f'texture = ExtResource("{ext_res_id}")',
        "texture_region_size = Vector2i(24, 24)",
    ]
    for entry in sorted(anim_tiles, key=lambda t: int(t["row"])):
        row = int(entry["row"])
        num_frames = int(entry["num_frames"])
        frame_delay = max(1, int(entry["frame_delay"]))
        dur_str = repr(round(float(frame_delay) / 60.0, 6))
        lines.append(f"0:{row}/animation_columns = {num_frames}")
        for f_idx in range(num_frames):
            lines.append(f"0:{row}/animation_frame_{f_idx}/duration = {dur_str}")
        lines.extend(
            _format_tile_data_lines(
                0,
                row,
                int(entry.get("pass_byte", 0)),
                bool(entry.get("is_gl2", False)),
                bool(entry.get("is_primary_l2", False)),
            )
        )
    return lines


def _emit_tileset_tres(
    sources: List[Tuple[int, str, List[Tuple[int, int, int, bool, bool]]]],
    anim_sources: Optional[List[Tuple[int, str, List[Dict[str, Any]]]]] = None,
) -> str:
    """Emit a Godot 4.3 TileSet .tres resource uniting one or more static and animated atlas sources."""
    combined: List[Tuple[int, str, bool, Any]] = [
        (src_id, tex_path, False, tiles) for src_id, tex_path, tiles in sources
    ]
    for src_id, tex_path, anim_tiles in (anim_sources or []):
        combined.append((src_id, tex_path, True, anim_tiles))
    combined.sort(key=lambda item: item[0])

    load_steps = 1 + 2 * len(combined)
    lines: List[str] = [f'[gd_resource type="TileSet" load_steps={load_steps} format=3]', ""]
    for step_idx, (src_id, tex_path, _is_anim, _payload) in enumerate(combined, start=1):
        lines.append(f'[ext_resource type="Texture2D" path="{tex_path}" id="{step_idx}_src{src_id}"]')
    lines.append("")
    for step_idx, (src_id, _tex_path, is_anim, payload) in enumerate(combined, start=1):
        if is_anim:
            lines.extend(
                _format_animated_atlas_source(f"TileSetAtlasSource_{src_id}", f"{step_idx}_src{src_id}", payload)
            )
        else:
            lines.extend(_format_atlas_source(f"TileSetAtlasSource_{src_id}", f"{step_idx}_src{src_id}", payload))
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
    for src_id, _tex_path, _is_anim, _payload in combined:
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
    gl2_anim_file = gl2_info.get("anim_atlas_file") if gl2_info else None
    gl2_anim_tiles = list(gl2_info.get("animated_tiles", [])) if gl2_info else []
    gl2_anim_exists = bool(gl2_anim_file and gl2_anim_tiles and (ts_assets_dir / str(gl2_anim_file)).exists())
    if gl2_exists:
        gl2_standalone_anim = (
            [(1, f"res://assets/tilesets/{gl2_anim_file}", gl2_anim_tiles)] if gl2_anim_exists else []
        )
        _write_text_if_changed(
            ts_res_dir / "tileset_global_l2.tres",
            _emit_tileset_tres([(0, f"res://assets/tilesets/{gl2_file}", gl2_entries)], gl2_standalone_anim),
        )

    field_info = ts_manifest.get("field_tileset", {})
    field_file = str(field_info.get("atlas_file", "field_tileset.png"))
    if field_info and (ts_assets_dir / field_file).exists():
        f_entries = _tile_entries_grid(
            int(field_info.get("num_tiles", 0)),
            list(field_info.get("pass_meta", [])),
        )
        _write_text_if_changed(
            ts_res_dir / "field_tileset.tres",
            _emit_tileset_tres([(0, f"res://assets/tilesets/{field_file}", f_entries)]),
        )

    sub_tilesets = ts_manifest.get("sub_tilesets", {})
    sub_entries_by_id: Dict[int, Tuple[str, List[Tuple[int, int, int, bool, bool]], Optional[Tuple[str, List[Dict[str, Any]]]]]] = {}
    for sub_key, sinfo in sorted(sub_tilesets.items(), key=lambda kv: int(kv[0])):
        s_file = sinfo.get("atlas_file")
        if not s_file or not (ts_assets_dir / str(s_file)).exists():
            continue
        sub_id = int(sinfo.get("sub_id", int(sub_key)))
        s_entries = _tile_entries_grid(int(sinfo.get("num_tiles", 0)))
        s_anim_file = sinfo.get("anim_atlas_file")
        s_anim_tiles = list(sinfo.get("animated_tiles", []))
        s_anim = (
            (str(s_anim_file), s_anim_tiles)
            if (s_anim_file and s_anim_tiles and (ts_assets_dir / str(s_anim_file)).exists())
            else None
        )
        sub_entries_by_id[sub_id] = (str(s_file), s_entries, s_anim)
        sub_standalone_anim = (
            [(1, f"res://assets/tilesets/{s_anim[0]}", s_anim[1])] if s_anim is not None else []
        )
        _write_text_if_changed(
            ts_res_dir / f"sub_tileset_{sub_id:02d}.tres",
            _emit_tileset_tres([(0, f"res://assets/tilesets/{s_file}", s_entries)], sub_standalone_anim),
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

        base_anim_sources: List[Tuple[int, str, List[Dict[str, Any]]]] = []
        p_anim_file = pinfo.get("anim_atlas_file")
        p_anim_tiles = list(pinfo.get("animated_tiles", []))
        if p_anim_file and p_anim_tiles and (ts_assets_dir / str(p_anim_file)).exists():
            base_anim_sources.append((3, f"res://assets/tilesets/{p_anim_file}", p_anim_tiles))
        if gl2_exists and gl2_anim_exists:
            base_anim_sources.append((4, f"res://assets/tilesets/{gl2_anim_file}", gl2_anim_tiles))

        base_name = f"tileset_rec_{rec_id:03d}.tres"
        _write_text_if_changed(ts_res_dir / base_name, _emit_tileset_tres(base_sources, base_anim_sources))
        tileset_paths[(rec_id, 0)] = f"res://resources/tilesets/{base_name}"

        for p_rec, p_sub in sorted(sub_pairs):
            if p_rec == rec_id and p_sub in sub_entries_by_id:
                s_file, s_entries, s_anim = sub_entries_by_id[p_sub]
                sub_sources = list(base_sources) + [
                    (2, f"res://assets/tilesets/{s_file}", s_entries),
                ]
                sub_anim_sources = list(base_anim_sources)
                if s_anim is not None:
                    sub_anim_sources.append((5, f"res://assets/tilesets/{s_anim[0]}", s_anim[1]))
                var_name = f"tileset_rec_{rec_id:03d}_sub_{p_sub:02d}.tres"
                _write_text_if_changed(ts_res_dir / var_name, _emit_tileset_tres(sub_sources, sub_anim_sources))
                tileset_paths[(rec_id, p_sub)] = f"res://resources/tilesets/{var_name}"

    return tileset_paths


def _fmt_id(
    id_lookup: Optional[Dict[str, Dict[int, str]]],
    category: str,
    value: int,
) -> str:
    """Return a qualified GameIds.* constant when available, otherwise the integer literal."""
    if id_lookup is not None:
        cat_map = id_lookup.get(category)
        if cat_map and value in cat_map:
            return cat_map[value]
    return str(value)


def _emit_flag_registry_tres(flags: List[Dict[str, Any]]) -> str:
    """Emit a deterministic Godot 4.3 FlagRegistryResource .tres file."""
    load_steps = 3 + len(flags)
    lines: List[str] = [
        f'[gd_resource type="Resource" script_class="FlagRegistryResource" load_steps={load_steps} format=3]',
        "",
        '[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/FlagRegistryResource.gd" id="1_flagreg"]',
        '[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/FlagDefinition.gd" id="2_flagdef"]',
        "",
    ]
    sub_refs: List[str] = []
    for flag in flags:
        ns = str(flag.get("namespace", "switch"))
        fid = int(flag.get("id", -1))
        sub_id = f"FlagDefinition_{ns}_{fid:03d}"
        sub_refs.append(f'SubResource("{sub_id}")')
        lines.extend([
            f'[sub_resource type="Resource" id="{sub_id}"]',
            'script = ExtResource("2_flagdef")',
            f"id = {fid}",
            f"flag_namespace = {_to_tres_variant(ns)}",
            f"key = {_to_tres_variant(str(flag.get('key', '')))}",
            f"scope = {_to_tres_variant(str(flag.get('scope', 'global')))}",
            f"owner_map_id = {int(flag.get('owner_map_id', -1))}",
            f"owner_event_id = {int(flag.get('owner_event_id', -1))}",
            f"description = {_to_tres_variant(str(flag.get('description', '')))}",
            f"references = {_to_tres_variant(list(flag.get('references', [])))}",
            "",
        ])
    lines.extend([
        "[resource]",
        'script = ExtResource("1_flagreg")',
        'flags = Array[ExtResource("2_flagdef")]([' + ", ".join(sub_refs) + "])",
        "",
    ])
    return "\n".join(lines)


def _emit_game_ids_gd(constants: Dict[str, List[Tuple[str, int]]]) -> str:
    """Emit typed GDScript 2.0 GameIds constants for databases and semantic flags."""
    lines: List[str] = [
        "class_name GameIds",
        "extends RefCounted",
        "## Generated named constants for PS1 RPG Maker database and flag IDs.",
        "",
    ]
    for group in CONSTANT_GROUP_ORDER:
        lines.append(f"class {group}:")
        pairs = constants.get(group, [])
        if not pairs:
            lines.append("\tpass")
        else:
            for const_name, const_val in pairs:
                lines.append(f"\tconst {const_name}: int = {int(const_val)}")
        lines.append("")
    return "\n".join(lines)


def _emit_cmd_gdscript(
    cmd: Dict[str, Any],
    indent: str = "\t",
    id_lookup: Optional[Dict[str, Dict[int, str]]] = None,
) -> List[str]:
    op = str(cmd.get("op", ""))
    opcode = int(cmd.get("opcode", -1))
    if cmd.get("unhandled") or op.startswith("OP_0x"):
        return [
            f"{indent}# TODO [UNHANDLED OPCODE: 0x{opcode:02X}] offset={cmd.get('offset', 0)} args={cmd.get('args', [])}",
            f"{indent}EventDirector.unhandled_opcode_encountered.emit(0x{opcode:02X}, {int(cmd.get('offset', 0))})",
        ]
    if op == "END" or op == "END_BRANCH" or op == "ELSE_BRANCH":
        return [f"{indent}return"]
    if op == "UNABLE_TO_EXECUTE":
        return [
            f"{indent}EventDirector.disable_current_event()",
            f"{indent}return",
        ]
    if op == "PROHIBIT_ESCAPE":
        return [f"{indent}GameRegistry.set_prohibit_escape(true)"]
    if op == "LOOP_EVENT":
        return [
            f"{indent}EventDirector.request_page_loop()",
            f"{indent}return",
        ]
    if op == "GAME_OVER":
        return [
            f"{indent}await EventDirector.trigger_game_over()",
            f"{indent}return",
        ]
    if op == "TELEPORT":
        trans = int(cmd.get("transition", cmd.get("dir", 0)))
        if bool(cmd.get("is_field", False)):
            fid = int(cmd.get("field_id", 1))
            tidx = int(cmd.get("town_idx", 0))
            fid_expr = _fmt_id(id_lookup, "FieldMaps", fid)
            return [
                f"{indent}await MapDirector.enter_field_map({fid_expr}, {tidx}, {trans})",
                f"{indent}return",
            ]
        map_id = int(cmd.get("map_id", 1))
        tx = int(cmd.get("x", 0))
        ty = int(cmd.get("y", 0))
        map_expr = _fmt_id(id_lookup, "Maps", map_id)
        return [
            f"{indent}await MapDirector.change_map({map_expr}, Vector2i({tx}, {ty}), {trans})",
            f"{indent}return",
        ]
    if op == "WAIT":
        return [f"{indent}await ScreenFX.wait_psx_frames({int(cmd.get('frames', 0))})"]
    if op == "SET_SWITCH":
        sw_expr = _fmt_id(id_lookup, "Flags", int(cmd.get("switch_id", 0)))
        return [f"{indent}GameRegistry.set_switch({sw_expr}, true)"]
    if op == "CLEAR_SWITCH":
        sw_expr = _fmt_id(id_lookup, "Flags", int(cmd.get("switch_id", 0)))
        return [f"{indent}GameRegistry.set_switch({sw_expr}, false)"]
    if op == "SET_SWITCH_RANGE":
        s_expr = _fmt_id(id_lookup, "Flags", int(cmd.get("start_id", 0)))
        e_expr = _fmt_id(id_lookup, "Flags", int(cmd.get("end_id", 0)))
        return [f"{indent}GameRegistry.set_switch_range({s_expr}, {e_expr}, true)"]
    if op == "CLEAR_SWITCH_RANGE":
        s_expr = _fmt_id(id_lookup, "Flags", int(cmd.get("start_id", 0)))
        e_expr = _fmt_id(id_lookup, "Flags", int(cmd.get("end_id", 0)))
        return [f"{indent}GameRegistry.set_switch_range({s_expr}, {e_expr}, false)"]
    if op == "GAME_SYSTEM_ON":
        return [f"{indent}GameRegistry.set_game_system_flag({int(cmd.get('flag', 0))}, true)"]
    if op == "GAME_SYSTEM_OFF":
        return [f"{indent}GameRegistry.set_game_system_flag({int(cmd.get('flag', 0))}, false)"]
    if op == "GIVE_ITEM":
        item_expr = _fmt_id(id_lookup, "Items", int(cmd.get("item_id", 0)))
        return [f"{indent}GameRegistry.add_item({item_expr}, 1)"]
    if op == "TAKE_ITEM":
        item_expr = _fmt_id(id_lookup, "Items", int(cmd.get("item_id", 0)))
        return [f"{indent}GameRegistry.take_item({item_expr}, 1)"]
    if op == "CHANGE_GOLD":
        return [f"{indent}GameRegistry.change_currency({int(cmd.get('amount', 0))})"]
    if op == "CHANGE_STAT":
        return [
            f"{indent}GameRegistry.change_hero_stat({int(cmd.get('hero_id', 1))}, "
            f"{_gd_str(str(cmd.get('stat', 'str')))}, {int(cmd.get('amount', 0))})"
        ]
    if op == "CHANGE_HP":
        return [f"{indent}GameRegistry.change_party_hp({int(cmd.get('amount', 0))})"]
    if op == "CHANGE_MP":
        return [f"{indent}GameRegistry.change_party_mp({int(cmd.get('amount', 0))})"]
    if op == "GIVE_EXP":
        return [f"{indent}GameRegistry.give_party_exp({int(cmd.get('amount', 0))})"]
    if op == "INFLICT_POISON":
        return [f'{indent}GameRegistry.inflict_party_status("poison")']
    if op == "INFLICT_PARALYSIS":
        return [f'{indent}GameRegistry.inflict_party_status("paralyze")']
    if op == "INFLICT_PETRIFY":
        return [f'{indent}GameRegistry.inflict_party_status("petrify")']
    if op == "RESTORE_STATUS":
        return [f"{indent}GameRegistry.cure_party_status()"]
    if op == "LEARN_MAGIC":
        h_expr = _fmt_id(id_lookup, "Heroes", int(cmd.get("hero_id", 1)))
        m_expr = _fmt_id(id_lookup, "Magics", int(cmd.get("magic_id", 0)))
        return [f"{indent}GameRegistry.learn_magic({h_expr}, {m_expr})"]
    if op == "CHANGE_SKILL":
        h_expr = _fmt_id(id_lookup, "Heroes", int(cmd.get("hero_id", 1)))
        c_expr = _fmt_id(id_lookup, "Classes", int(cmd.get("skill_id", 1)))
        return [f"{indent}GameRegistry.change_hero_skill({h_expr}, {c_expr})"]
    if op == "ADD_PARTY":
        h_expr = _fmt_id(id_lookup, "Heroes", int(cmd.get("hero_id", 1)))
        return [f"{indent}GameRegistry.add_hero_by_id({h_expr})"]
    if op == "REMOVE_PARTY":
        h_expr = _fmt_id(id_lookup, "Heroes", int(cmd.get("hero_id", 1)))
        return [f"{indent}GameRegistry.remove_party_member({h_expr})"]
    if op == "SET_PARTY":
        hids = ", ".join(str(int(h)) for h in cmd.get("hero_ids", []))
        return [f"{indent}GameRegistry.set_party_by_ids([{hids}])"]
    if op == "SET_LEADER":
        return [f"{indent}GameRegistry.set_leader({int(cmd.get('hero_id', 1))})"]
    if op == "PLAY_BGM":
        return [f"{indent}AudioDirector.play_bgm({int(cmd.get('bgm_id', 0))})"]
    if op == "PLAY_SFX":
        return [f"{indent}await EventDirector.pace_sfx_command({int(cmd.get('sfx_id', 0))}, {int(cmd.get('pitch_idx', cmd.get('param', 10)))})"]
    if op == "PLAY_SFX_DEFAULT":
        return [f"{indent}await EventDirector.pace_sfx_command({int(cmd.get('sfx_id', 0))}, 10)"]
    if op == "RESTORE_MAP_BGM":
        return [f"{indent}AudioDirector.restore_map_bgm()"]
    if op == "RECALL_BGM":
        return [f"{indent}AudioDirector.recall_bgm()"]
    if op == "SET_BGM_VOLUME":
        return [f"{indent}await AudioDirector.set_bgm_volume_level({int(cmd.get('level', 9))})"]
    if op == "SET_BGM_TEMPO":
        return [f"{indent}AudioDirector.set_bgm_tempo_index({int(cmd.get('tempo_idx', 10))})"]
    if op == "SET_BGM_REVERB":
        return [
            f"{indent}AudioDirector.set_bgm_reverb({int(cmd.get('reverb_type', 0))}, "
            f"{int(cmd.get('reverb_depth', 0))})"
        ]
    if op == "SHIFT_SCREEN":
        return [f"{indent}await ScreenFX.shift_camera({int(cmd.get('dir', 0))}, {int(cmd.get('spaces', 0))})"]
    if op == "DEFAULT_SCREEN":
        return [f"{indent}await ScreenFX.reset_camera_shift()"]
    if op == "FLASH_SCREEN":
        return [f"{indent}await ScreenFX.flash_screen()"]
    if op == "SWING_SCREEN":
        return [f"{indent}await ScreenFX.swing_screen()"]
    if op == "FADE_SCREEN":
        return [f"{indent}await ScreenFX.fade_to_black(80.0 / 60.0)"]
    if op == "CHANGE_COLOR_FADE":
        return [
            f"{indent}await ScreenFX.change_color({int(cmd.get('target_mask', 7))}, "
            f"{int(cmd.get('r', 128))}, {int(cmd.get('g', 128))}, {int(cmd.get('b', 128))}, true)"
        ]
    if op == "CHANGE_COLOR_INSTANT":
        return [
            f"{indent}await ScreenFX.change_color({int(cmd.get('target_mask', 7))}, "
            f"{int(cmd.get('r', 128))}, {int(cmd.get('g', 128))}, {int(cmd.get('b', 128))}, false)"
        ]
    if op == "DEFAULT_COLOR_FADE":
        return [f"{indent}await ScreenFX.default_color(true)"]
    if op == "DEFAULT_COLOR_INSTANT":
        return [f"{indent}await ScreenFX.default_color(false)"]
    if op == "SCREEN_EFFECT":
        return [
            f"{indent}await ScreenFX.play_screen_effect({int(cmd.get('sub', 0))}, "
            f"{int(cmd.get('sfx_id', 0))}, {int(cmd.get('target', 0))}, {int(cmd.get('target2', 0))})"
        ]
    if op == "CALL_EVENT":
        return [
            f"{indent}await EventDirector.call_map_event({int(cmd.get('event_id', 0))}, "
            f"{int(cmd.get('page_num', 1))})"
        ]
    if op == "MESSAGE":
        style = int(cmd.get("style", 0))
        raw_lines = cmd.get("lines") if isinstance(cmd.get("lines"), list) else str(cmd.get("text", "")).split("\n")
        str_lines = [str(ln) for ln in raw_lines]
        if style == 0:
            windows = format_dialogue_windows(str_lines)
            return [f"{indent}await MenuStack.show_message({_gd_str(win)}, 0)" for win in windows]
        if style == 3:
            formatted = format_scrolling_text(str_lines)
            return [f"{indent}await MenuStack.show_message({_gd_str(formatted)}, 3)"]
        if style == 4:
            formatted = format_banner_text(str_lines)
            return [f"{indent}await MenuStack.show_message({_gd_str(formatted)}, 4)"]
        if style in (1, 2):
            clean_lines = [ln.strip() for ln in str_lines if ln.strip()]
            balloon_txt = "\n".join(clean_lines) if clean_lines else str(cmd.get("text", "")).strip()
            return [f"{indent}await MenuStack.show_message({_gd_str(balloon_txt)}, {style})"]
        return [f"{indent}await MenuStack.show_message({_gd_str(str(cmd.get('text', '')))}, {style})"]
    if op in ("CHOICE", "CHOICE_CONT"):
        opts = ", ".join(_gd_str(str(c)) for c in cmd.get("choices", []))
        return [f"{indent}await MenuStack.show_choices([{opts}])"]
    if op == "CHOICE_YES_NO":
        return [f'{indent}await MenuStack.show_choices(["Yes", "No"])']
    if op == "INN":
        return [f"{indent}await MenuStack.open_inn({int(cmd.get('cost', 0))})"]
    if op == "ITEM_SHOP":
        item_ids = ", ".join(str(int(x)) for x in cmd.get("item_ids", []))
        return [f'{indent}await MenuStack.open_shop([{item_ids}], "item")']
    if op == "SKILL_SHOP":
        skill_ids = ", ".join(str(int(x)) for x in cmd.get("skill_ids", []))
        return [f'{indent}await MenuStack.open_shop([{skill_ids}], "skill")']
    if op == "TRADE_SHOP":
        item_ids = ", ".join(str(int(x)) for x in cmd.get("item_ids", []))
        return [f'{indent}await MenuStack.open_shop([{item_ids}], "trade")']
    if op in ("BATTLE", "TURN_LIMIT_BATTLE"):
        mids = ", ".join(str(int(m)) for m in cmd.get("monster_ids", []))
        bgm_id = int(cmd.get("battle_bgm_id", 0))
        tlimit = int(cmd.get("turn_limit", 0))
        return [f"{indent}var _won: bool = await BattleSystem.run_battle([{mids}], {bgm_id}, true, {tlimit}, false)"]
    if op == "SAVE_POINT":
        return [f"{indent}await MenuStack.open_save_menu()"]
    if op == "DISPLAY_TITLE":
        return [f"{indent}await EventDirector.display_title_screen()"]
    if op == "NEXT_SCENARIO":
        return [f"{indent}await EventDirector.transition_next_scenario({_gd_str(str(cmd.get('scenario_name', '')))})"]
    if op == "ENDING":
        return [f"{indent}await MenuStack.show_credits({int(cmd.get('bgm_id', 255))})"]
    if op == "SNAPSHOT":
        return [f"{indent}await GameRegistry.capture_snapshot()"]
    if op == "PARTY_DISAPPEAR":
        return [f"{indent}await EventDirector.pace_party_display_mode(1)"]
    if op == "PARTY_DEFAULT":
        return [f"{indent}await EventDirector.pace_party_display_mode(0)"]
    if op == "PARTY_GHOST":
        return [f"{indent}await EventDirector.pace_party_display_mode(2)"]
    if op == "FLASH_PARTY":
        return [f"{indent}await PartyCaterpillar.flash_party({int(cmd.get('duration_tenths', 10))})"]
    if op == "SET_HERO_GFX":
        return [
            f"{indent}await EventDirector.pace_hero_gfx({int(cmd.get('hero_id', 1))}, "
            f"{int(cmd.get('gfx_id', 0))}, {int(cmd.get('pal_var', 0))})"
        ]
    if op == "SET_HERO_FACING":
        return [f"{indent}await EventDirector.pace_hero_facing({int(cmd.get('facing', 2))})"]
    if op == "STEP_HERO":
        return [
            f"{indent}await PartyCaterpillar.step_sequence({int(cmd.get('dir', 2))}, {int(cmd.get('steps', 1))})"
        ]
    if op == "MOVE_PARTY_TO":
        return [
            f"{indent}await PartyCaterpillar.move_party_to(Vector2i({int(cmd.get('x', 0))}, {int(cmd.get('y', 0))}))"
        ]
    if op == "GATHER_PARTY":
        return [f"{indent}await PartyCaterpillar.gather_party()"]
    if op == "REMOVE_EQUIP":
        return [f"{indent}GameRegistry.remove_hero_equip({int(cmd.get('hero_id', 1))})"]
    if op == "SET_EVENT_DIR":
        return [f"{indent}await EventDirector.set_active_event_dir({int(cmd.get('dir', 2))})"]
    if op == "TURN_RIGHT":
        return [f"{indent}await EventDirector.turn_active_event(1)"]
    if op == "TURN_LEFT":
        return [f"{indent}await EventDirector.turn_active_event(-1)"]
    if op == "MOVE_SELF":
        return [
            f"{indent}await EventDirector.move_active_event({int(cmd.get('dir', 2))}, "
            f"{int(cmd.get('steps', 1))}, {int(cmd.get('speed', 0))})"
        ]
    if op == "MOVE_EVENT_TO":
        return [
            f"{indent}await EventDirector.move_active_event_to(Vector2i({int(cmd.get('x', 0))}, "
            f"{int(cmd.get('y', 0))}), {int(cmd.get('speed', 0))})"
        ]
    if op == "FLASH_EVENT":
        return [f"{indent}await EventDirector.flash_active_event({int(cmd.get('frames', 10))})"]
    if op == "SET_EVENT_GFX":
        return [
            f"{indent}await EventDirector.set_active_event_gfx({_gd_str(str(cmd.get('sprite_type', 'none')))}, "
            f"{int(cmd.get('sprite_id', 0))}, {_gd_str(str(cmd.get('sprite_file') or ''))}, "
            f"{int(cmd.get('facing', cmd.get('pal', -1)))})"
        ]
    return [f"{indent}# {op} (opcode 0x{opcode:02X})"]


def _emit_cmd_range(
    cmds: List[Dict[str, Any]],
    start: int,
    end: int,
    indent: str,
    branch_seq: List[int],
    id_lookup: Optional[Dict[str, Dict[int, str]]] = None,
) -> List[str]:
    lines: List[str] = []
    idx = start
    while idx < end:
        cmd = cmds[idx]
        op = str(cmd.get("op", ""))
        bi = cmd.get("branch_indices")
        if isinstance(bi, list) and len(bi) >= 2 and op in (
            "CHOICE",
            "CHOICE_CONT",
            "CHOICE_YES_NO",
            "CHOICE_WIN_LOSS",
            "RAND_BRANCH_2",
            "RAND_BRANCH_3",
        ):
            bvar = f"_branch_{branch_seq[0]}"
            branch_seq[0] += 1
            if op in ("CHOICE", "CHOICE_CONT"):
                opts = ", ".join(_gd_str(str(c)) for c in cmd.get("choices", []))
                lines.append(f"{indent}var {bvar}: int = await MenuStack.show_choices([{opts}])")
            elif op == "CHOICE_YES_NO":
                lines.append(f'{indent}var {bvar}: int = await MenuStack.show_choices(["Yes", "No"])')
            elif op == "CHOICE_WIN_LOSS":
                lines.append(f"{indent}var {bvar}: int = EventDirector.eval_choice_win_loss()")
            elif op == "RAND_BRANCH_2":
                lines.append(
                    f"{indent}var {bvar}: int = EventDirector.eval_rand_branch_2({int(cmd.get('chance', 50))})"
                )
            elif op == "RAND_BRANCH_3":
                lines.append(
                    f"{indent}var {bvar}: int = EventDirector.eval_rand_branch_3({int(cmd.get('chance1', 33))}, "
                    f"{int(cmd.get('chance2', 33))})"
                )
            lines.append(f"{indent}match {bvar}:")
            for k in range(len(bi)):
                arm_start = int(bi[k])
                arm_end = int(bi[k + 1]) if k + 1 < len(bi) else end
                arm_label = f"{k}:" if k + 1 < len(bi) else "_:"
                lines.append(f"{indent}\t{arm_label}")
                arm_lines = _emit_cmd_range(cmds, arm_start, arm_end, indent + "\t\t", branch_seq, id_lookup)
                if not any(ln.strip() and not ln.strip().startswith("#") for ln in arm_lines):
                    arm_lines.append(f"{indent}\t\tpass")
                lines.extend(arm_lines)
            return lines

        if op in ("BATTLE", "TURN_LIMIT_BATTLE"):
            mids = ", ".join(str(int(m)) for m in cmd.get("monster_ids", []))
            bgm_id = int(cmd.get("battle_bgm_id", 0))
            tlimit = int(cmd.get("turn_limit", 0))
            allow_loss = idx + 1 < end and str(cmds[idx + 1].get("op", "")) == "CHOICE_WIN_LOSS"
            lines.append(
                f"{indent}var _won: bool = await BattleSystem.run_battle([{mids}], {bgm_id}, true, {tlimit}, {'true' if allow_loss else 'false'})"
            )
            if not allow_loss:
                lines.append(f"{indent}if not _won:")
                lines.append(f"{indent}\treturn")
            idx += 1
            continue

        lines.extend(_emit_cmd_gdscript(cmd, indent, id_lookup))
        if op in ("END", "END_BRANCH", "ELSE_BRANCH", "UNABLE_TO_EXECUTE", "LOOP_EVENT", "GAME_OVER", "TELEPORT", "CALL_EVENT"):
            return lines
        idx += 1
    return lines


def _emit_command_body(
    cmds: List[Dict[str, Any]],
    id_lookup: Optional[Dict[str, Dict[int, str]]] = None,
) -> List[str]:
    body_lines = _emit_cmd_range(cmds, 0, len(cmds), "\t", [0], id_lookup)
    if not any(ln.strip() and not ln.strip().startswith("#") for ln in body_lines):
        body_lines.append("\tpass")
    return body_lines


def _compact_conditions(conds: List[Dict[str, Any]]) -> List[Dict[str, Any]]:
    return [{k: v for k, v in c.items() if k != "desc"} for c in conds if isinstance(c, dict)]


def _emit_map_script(
    map_data: Dict[str, Any],
    id_lookup: Optional[Dict[str, Dict[int, str]]] = None,
) -> str:
    map_id = int(map_data["map_id"])
    map_name = str(map_data.get("name", f"Map_{map_id}"))
    width = int(map_data.get("width", 24))
    height = int(map_data.get("height", 20))
    bgm_id = int(map_data.get("bgm_id", 0))
    atlas = str(map_data.get("tileset_atlas", ""))
    enc_zone = map_data.get("encounter_zone") or {}

    intro_pages = map_data.get("intro_event", [])
    intro_defs: List[Dict[str, Any]] = []
    for pg in intro_pages:
        pidx = int(pg.get("page_index", 0))
        intro_defs.append({
            "page_index": pidx,
            "conditions": _compact_conditions(pg.get("conditions", [])),
            "func_name": f"run_intro_p{pidx}",
        })

    event_defs: List[Dict[str, Any]] = []
    seen_funcs = set()
    event_funcs: List[Tuple[str, List[Dict[str, Any]]]] = []
    for ev_idx, ev in enumerate(map_data.get("events", [])):
        eid = int(ev.get("event_id", ev_idx))
        pages_meta: List[Dict[str, Any]] = []
        for pg in ev.get("pages", []):
            pidx = int(pg.get("page_index", 0))
            fname = f"run_event_{ev_idx:03d}_id_{eid:03d}_p{pidx}"
            pages_meta.append({
                "page_index": pidx,
                "sprite_type": str(pg.get("sprite_type", "none")),
                "sprite_id": int(pg.get("sprite_id", 0)),
                "sprite_file": str(pg.get("sprite_file") or ""),
                "initial_facing": int(pg.get("initial_facing", 2)),
                "move_type": int(pg.get("move_type", 0)),
                "fixed_facing": bool(pg.get("fixed_facing", False)),
                "trigger_kind": str(pg.get("trigger_kind", "none")),
                "trigger_byte": int(pg.get("trigger_byte", 0)),
                "trigger_dir_mask": int(pg.get("trigger_dir_mask", 0)),
                "is_ghost": bool(pg.get("is_ghost", False)),
                "required_item_id": int(pg.get("required_item_id", 0)),
                "conditions": _compact_conditions(pg.get("conditions", [])),
                "func_name": fname,
            })
            if fname not in seen_funcs:
                seen_funcs.add(fname)
                event_funcs.append((fname, pg.get("commands", [])))
        event_defs.append({
            "event_index": ev_idx,
            "event_id": eid,
            "x": int(ev.get("x", 0)),
            "y": int(ev.get("y", 0)),
            "is_treasure": bool(ev.get("is_treasure", False)),
            "is_overlay": bool(ev.get("is_overlay", False)),
            "is_clone": bool(ev.get("is_clone", False)),
            "master_index": int(ev.get("master_index", -1)),
            "pages": pages_meta,
        })

    lines: List[str] = [
        "extends Node2D",
        f"## Generated PS1 RPG Maker map script for Map {map_id:02d}: {map_name}",
        "",
        f"@export var map_id: int = {map_id}",
        f"@export var map_name: String = {_gd_str(map_name)}",
        f"@export var map_width: int = {width}",
        f"@export var map_height: int = {height}",
        f"@export var bgm_id: int = {bgm_id}",
        f"@export var tileset_atlas: String = {_gd_str(atlas)}",
        f"@export var encounter_zone: Dictionary = {_to_tres_variant(enc_zone)}",
        "",
        f"const INTRO_DEFS: Array = {_to_tres_variant(intro_defs)}",
        f"const EVENT_DEFS: Array = {_to_tres_variant(event_defs)}",
        "",
        "func _ready() -> void:",
        "\tGameRegistry.current_map_id = map_id",
        "",
        "func get_event_defs() -> Array:",
        "\treturn EVENT_DEFS",
        "",
        "func run_intro() -> void:",
        "\tfor i in range(INTRO_DEFS.size()):",
        "\t\tvar pg: Dictionary = INTRO_DEFS[i]",
        '\t\tvar conds: Variant = pg.get("conditions", [])',
        "\t\tif i < INTRO_DEFS.size() - 1 and (typeof(conds) != TYPE_ARRAY or (conds as Array).is_empty()):",
        "\t\t\tcontinue",
        "\t\tif EventDirector.eval_page_conditions(pg):",
        '\t\t\tvar fname := String(pg.get("func_name", ""))',
        '\t\t\tif fname != "" and has_method(fname):',
        "\t\t\t\tawait call(fname)",
        "\t\t\treturn",
        "",
    ]

    for pg in intro_pages:
        pidx = int(pg.get("page_index", 0))
        lines.append(f"func run_intro_p{pidx}() -> void:")
        lines.extend(_emit_command_body(pg.get("commands", []), id_lookup))
        lines.append("")

    for fname, cmds in event_funcs:
        lines.append(f"func {fname}() -> void:")
        lines.extend(_emit_command_body(cmds, id_lookup))
        lines.append("")

    return "\n".join(lines)


def _emit_map_scene(
    map_data: Dict[str, Any],
    script_res_path: str,
    tileset_res_path: Optional[str] = None,
    global_l2_coords: Optional[List[List[int]]] = None,
    prim_anim_rows: Optional[Dict[int, int]] = None,
    gl2_anim_rows: Optional[Dict[int, int]] = None,
    sub_anim_rows: Optional[Dict[int, int]] = None,
    sub_dims: Optional[Tuple[int, int]] = None,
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
    if sub_dims is not None:
        sub_w = int(sub_dims[0]) or 13
        sub_h = int(sub_dims[1]) or 10
    else:
        sub_w = int(map_data.get("sub_width", 13)) or 13
        sub_h = int(map_data.get("sub_height", 10)) or 10

    sub_cells: List[Tuple[int, int, int, int, int, int]] = []
    l1_cells: List[Tuple[int, int, int, int, int, int]] = []
    obj_cells: List[Tuple[int, int, int, int, int, int]] = []
    ysort_cells: List[Tuple[int, int, int, int, int, int]] = []
    overhead_cells: List[Tuple[int, int, int, int, int, int]] = []

    def _sub_cell(x: int, y: int, stid: int) -> Tuple[int, int, int, int, int, int]:
        if sub_anim_rows and stid in sub_anim_rows:
            return (x, y, 5, 0, sub_anim_rows[stid], 0)
        return (x, y, 2, stid % 10, stid // 10, 0)

    def _prim_cell(x: int, y: int, tid: int) -> Tuple[int, int, int, int, int, int]:
        if prim_anim_rows and tid in prim_anim_rows:
            return (x, y, 3, 0, prim_anim_rows[tid], 0)
        return (x, y, 0, tid % 10, tid // 10, 0)

    if has_sub_layer:
        # RPG3.EXE 0x8002A60C..0x8002AC48: sub_mode == 1 renders the sub_w x sub_h grid
        # once in fixed screen space without camera scrolling or world-space tiling.
        for sy in range(sub_h):
            for sx in range(sub_w):
                idx_s = sx + sy * sub_w
                if idx_s >= len(sub_tile_map):
                    break
                stid = int(sub_tile_map[idx_s])
                sub_cells.append(_sub_cell(sx, sy, stid))

    for y in range(height):
        row1 = l1[y] if y < len(l1) else []
        row2 = l2[y] if y < len(l2) else []
        above_row = l2_above[y] if y < len(l2_above) else []
        for x in range(width):
            t1 = int(row1[x]) if x < len(row1) else 0
            # RPG3.EXE 0x80028B8C..0x80028B94: Layer 1 skips tile ID 0 so the fixed wallpaper shows through.
            if not (has_sub_layer and t1 == 0):
                l1_cells.append(_prim_cell(x, y, t1))

            t2 = int(row2[x]) if x < len(row2) else -1
            if t2 < 0:
                continue
            layer_kind = int(above_row[x]) if x < len(above_row) else 0
            if t2 < 200:
                if gl2_anim_rows and t2 in gl2_anim_rows:
                    cell = (x, y, 4, 0, gl2_anim_rows[t2], 0)
                else:
                    if global_l2_coords and 0 <= t2 < len(global_l2_coords):
                        ax, ay = int(global_l2_coords[t2][0]), int(global_l2_coords[t2][1])
                    else:
                        ax, ay = t2 % 10, t2 // 10
                    cell = (x, y, 1, ax, ay, 0)
            else:
                cell = _prim_cell(x, y, t2)
            if layer_kind == 1:
                overhead_cells.append(cell)
            elif layer_kind == 2:
                ysort_cells.append(cell)
            else:
                obj_cells.append(cell)

    events = map_data.get("events", [])
    has_events = len(events) > 0
    load_steps = (3 if tileset_res_path else 2) + (1 if has_events else 0)
    lines: List[str] = [
        f"[gd_scene load_steps={load_steps} format=3]",
        "",
        f'[ext_resource type="Script" path="{script_res_path}" id="1_mapev"]',
    ]
    if tileset_res_path:
        lines.append(f'[ext_resource type="TileSet" path="{tileset_res_path}" id="2_tileset"]')
    if has_events:
        lines.extend([
            "",
            '[sub_resource type="RectangleShape2D" id="RectangleShape2D_ev24"]',
            "size = Vector2(16, 16)",
        ])
    lines.extend([
        "",
        f'[node name="{node_name}" type="Node2D"]',
        "y_sort_enabled = true",
        'script = ExtResource("1_mapev")',
        "",
    ])

    if has_sub_layer:
        lines.append('[node name="WallpaperLayer" type="CanvasLayer" parent="."]')
        lines.append("layer = -1")
        lines.append("")
        lines.append('[node name="SubGroundLayer0" type="TileMapLayer" parent="WallpaperLayer"]')
        lines.append("collision_enabled = false")
        lines.append(f"tile_map_data = {_encode_tile_map_data(sub_cells)}")
        if tileset_res_path:
            lines.append('tile_set = ExtResource("2_tileset")')
        lines.append(f"metadata/wallpaper_size = Vector2i({sub_w * 24}, {sub_h * 24})")
        lines.append("")

    for layer_name, layer_cells, extra_props in [
        ("GroundLayer1", l1_cells, []),
        ("ObjectLayer2", obj_cells, []),
        # RPG3.EXE 0x800298E8 & 0x80021544: Layer 2 pass=0x10 tiles and sprites insert into the same OT
        # entry; tiles precede sprites so AddPrim prepends sprites IN FRONT only when char_y > tile_y * 24.
        # In Godot 4.3 TileMapLayer (24px center +12), y_sort_origin = -11 places row y at y*24 + 1.
        ("YSortLayer2", ysort_cells, ["z_index = 2", "y_sort_enabled = true", "y_sort_origin = -11"]),
        ("OverheadLayer2", overhead_cells, ["z_index = 10"]),
    ]:
        lines.append(f'[node name="{layer_name}" type="TileMapLayer" parent="."]')
        lines.extend(extra_props)
        lines.append("collision_enabled = false")
        lines.append(f"tile_map_data = {_encode_tile_map_data(layer_cells)}")
        if tileset_res_path:
            lines.append('tile_set = ExtResource("2_tileset")')
        lines.append("")

    lines.extend([
        '[node name="Events" type="Node2D" parent="."]',
        "z_index = 2",
        "y_sort_enabled = true",
        "",
    ])
    for idx, ev in enumerate(events):
        eid = int(ev.get("event_id", idx))
        gx = int(ev.get("x", 0))
        gy = int(ev.get("y", 0))
        px = gx * 24
        py = gy * 24
        ev_node = f"Ev_{idx:03d}_ID{eid:03d}"
        is_treasure = "true" if ev.get("is_treasure") else "false"
        node_lines = [
            f'[node name="{ev_node}" type="Area2D" parent="Events"]',
            f"position = Vector2({px}, {py})",
            "collision_layer = 2",
            "collision_mask = 4",
            "monitoring = false",
            "monitorable = false",
            f"metadata/event_index = {idx}",
            f"metadata/event_id = {eid}",
            f"metadata/grid_pos = Vector2i({gx}, {gy})",
            f"metadata/is_treasure = {is_treasure}",
        ]
        if ev.get("is_clone"):
            node_lines.append("metadata/is_clone = true")
            node_lines.append(f"metadata/master_index = {int(ev.get('master_index', -1))}")
        node_lines.extend([
            "",
            f'[node name="CollisionShape2D" type="CollisionShape2D" parent="Events/{ev_node}"]',
            "position = Vector2(12, 12)",
            'shape = SubResource("RectangleShape2D_ev24")',
            "",
            f'[node name="EventSprite" type="Sprite2D" parent="Events/{ev_node}"]',
            "centered = false",
            "",
        ])
        lines.extend(node_lines)
    return "\n".join(lines)


def emit_godot_project(
    out_dir: Path,
    runtime_dir: Path,
    system_json: Dict[str, Any],
    maps_payloads: Dict[int, Dict[str, Any]],
    engine_tables: Dict[str, Any],
    renderer: str = "compatibility",
    audio_manifest: Optional[Dict[str, Any]] = None,
) -> None:
    """Emit a standalone, directly openable Godot 4.3 project in `out_dir`."""
    if renderer not in RENDERER_PRESETS:
        raise ValueError(
            f"Unsupported renderer {renderer!r}; expected one of {sorted(RENDERER_PRESETS)}"
        )
    feature_tag, render_method, mobile_method = RENDERER_PRESETS[renderer]

    out_dir.mkdir(parents=True, exist_ok=True)
    for sub in ("addons", "scenes", "scenes/maps", "scripts", "scripts/maps", "resources", "data"):
        (out_dir / sub).mkdir(parents=True, exist_ok=True)

    # 1. Copy the self-contained shinbun_runtime Godot 4 addon
    _copy_runtime_addon(runtime_dir, out_dir)

    # 2. Write icon.svg & project.godot wired to addons/shinbun_runtime/
    _write_text_if_changed(out_dir / "icon.svg", ICON_SVG)
    game_title = str(system_json.get("game_title", "Project Shinbun"))
    design = str(system_json.get("credits", {}).get("game_design", "PS1 RPG Maker"))
    project_godot = f"""\
; Engine configuration file.
config_version=5

[application]

config/name={_gd_str(f"{game_title} [Project Shinbun]")}
config/description={_gd_str(f"Transcoded PS1 RPG Maker (SLUS-00640) project by {design}")}
run/main_scene="res://addons/shinbun_runtime/scenes/Main.tscn"
run/max_fps=60
config/features=PackedStringArray("4.3", {json.dumps(feature_tag)})
config/icon="res://icon.svg"

[autoload]

GameRegistry="*res://addons/shinbun_runtime/autoloads/GameRegistry.gd"
ScreenFX="*res://addons/shinbun_runtime/autoloads/ScreenFX.gd"
AudioDirector="*res://addons/shinbun_runtime/autoloads/AudioDirector.gd"
PartyCaterpillar="*res://addons/shinbun_runtime/autoloads/PartyCaterpillar.gd"
BattleSystem="*res://addons/shinbun_runtime/autoloads/BattleSystem.gd"
MenuStack="*res://addons/shinbun_runtime/autoloads/MenuStack.gd"
EventDirector="*res://addons/shinbun_runtime/autoloads/EventDirector.gd"
MapDirector="*res://addons/shinbun_runtime/autoloads/MapDirector.gd"
TouchControls="*res://addons/shinbun_runtime/autoloads/TouchControls.gd"
TitleSaveMenu="*res://addons/shinbun_runtime/autoloads/TitleSaveMenu.gd"

[display]

window/size/viewport_width=312
window/size/viewport_height=204
window/size/window_width_override=936
window/size/window_height_override=612
window/stretch/mode="canvas_items"
window/stretch/aspect="keep"

[editor_plugins]

enabled=PackedStringArray("res://addons/shinbun_runtime/plugin.cfg")

[rendering]

renderer/rendering_method={json.dumps(render_method)}
renderer/rendering_method.mobile={json.dumps(mobile_method)}
textures/canvas_textures/default_texture_filter=0
2d/snap/snap_2d_transforms_to_pixel=true
2d/snap/snap_2d_vertices_to_pixel=true
environment/defaults/default_clear_color=Color(0, 0, 0, 1)
"""
    _write_text_if_changed(out_dir / "project.godot", project_godot)

    # 3. Write editable SystemDatabaseResource (.tres) referencing addon's resource class
    enriched_map_dir: List[Dict[str, Any]] = []
    for entry in system_json.get("map_directory", []):
        mid = int(entry["map_id"])
        slug = _safe_slug(str(entry.get("name", "")), f"Map_{mid:02d}")
        enriched_map_dir.append({
            **entry,
            "scene_path": f"res://scenes/maps/Map_{mid:02d}_{slug}.tscn",
            "script_path": f"res://scripts/maps/map_{mid:02d}_{slug}_events.gd",
        })

    if audio_manifest is None:
        audio_manifest_path = out_dir / "audio" / "manifest.json"
        if audio_manifest_path.exists():
            audio_manifest = json.loads(audio_manifest_path.read_text(encoding="utf-8"))

    audio_tables = engine_tables.get("audio_tables", {})
    sfx_min_pitch = {
        str(int(entry["sfx_id"])): int(entry.get("min_pitch", entry.get("max_pitch", 0)))
        for entry in audio_tables.get("sfx_definitions", [])
        if "sfx_id" in entry
    }
    bgm_loop_offsets = {
        str(int(tr["bgm_id"])): float(tr["loop_start_sec"])
        for tr in (audio_manifest or {}).get("bgm_tracks", [])
        if "bgm_id" in tr and tr.get("loop_start_sec") is not None
    }
    audio_config = {
        "pitch_table_semitones": list(audio_tables.get("pitch_table_semitones", [])),
        "sfx_min_pitch": sfx_min_pitch,
        "bgm_loop_offsets": bgm_loop_offsets,
    }

    tres_lines = [
        '[gd_resource type="Resource" script_class="SystemDatabaseResource" load_steps=2 format=3]',
        "",
        '[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/SystemDatabaseResource.gd" id="1_sysres"]',
        "",
        "[resource]",
        'script = ExtResource("1_sysres")',
        f"game_title = {_to_tres_variant(game_title)}",
        f"engine_source = {_to_tres_variant(str(system_json.get('engine', '')))}",
        f"terminology = {_to_tres_variant(system_json.get('terminology', {}))}",
        f"title_edit = {_to_tres_variant(system_json.get('title_edit', {}))}",
        f"gameplay_edit = {_to_tres_variant(system_json.get('gameplay_edit', {}))}",
        f"engine_formulas = {_to_tres_variant(engine_tables.get('formulas_and_timings', {}))}",
        f"audio_config = {_to_tres_variant(audio_config)}",
        f"startup = {_to_tres_variant(system_json.get('startup', {}))}",
        f"credits = {_to_tres_variant(system_json.get('credits', {}))}",
        f"config = {_to_tres_variant(system_json.get('config', {}))}",
        f"map_objects = {_to_tres_variant(system_json.get('map_objects', {}))}",
        f"custom_characters = {_to_tres_variant(system_json.get('custom_characters', {}))}",
        f"global_l2_coords = {_to_tres_variant(system_json.get('global_l2_coords', []))}",
        f"map_directory = {_to_tres_variant(enriched_map_dir)}",
        f"heroes = {_to_tres_variant(system_json.get('heroes', []))}",
        f"classes = {_to_tres_variant(system_json.get('classes', []))}",
        f"items = {_to_tres_variant(system_json.get('items', []))}",
        f"magics = {_to_tres_variant(system_json.get('magics', []))}",
        f"monsters = {_to_tres_variant(system_json.get('monsters', []))}",
        f"field_maps = {_to_tres_variant(system_json.get('field_maps', []))}",
        f"encounter_zones = {_to_tres_variant(system_json.get('encounter_zones', []))}",
        "",
    ]
    _write_text_if_changed(out_dir / "resources" / "system_database.tres", "\n".join(tres_lines))

    # 3b. Run semantic analysis & emit FlagRegistryResource (.tres) and GameIds constants
    semantics = analyze_semantics(system_json, maps_payloads)
    id_lookup = semantics["id_to_const"]
    _write_text_if_changed(
        out_dir / "resources" / "flag_registry.tres",
        _emit_flag_registry_tres(semantics["flags"]),
    )
    _write_text_if_changed(
        out_dir / "scripts" / "game_ids.gd",
        _emit_game_ids_gd(semantics["constants"]),
    )

    # 4b. Write TileSet .tres resources under res://resources/tilesets/
    ts_assets_dir = out_dir / "assets" / "tilesets"
    ts_manifest_path = ts_assets_dir / "manifest.json"
    tileset_paths: Dict[Tuple[int, int], str] = {}
    gl2_coords: List[List[int]] = list(system_json.get("global_l2_coords", []))
    prim_anim_lookup: Dict[int, Dict[int, int]] = {}
    gl2_anim_lookup: Dict[int, int] = {}
    sub_anim_lookup: Dict[int, Dict[int, int]] = {}
    sub_dims_lookup: Dict[int, Tuple[int, int]] = {}
    if ts_manifest_path.exists():
        ts_manifest = json.loads(ts_manifest_path.read_text(encoding="utf-8"))
        tileset_paths = _emit_all_tileset_resources(out_dir, ts_manifest, maps_payloads)
        if not gl2_coords:
            gl2_coords = list(ts_manifest.get("global_l2", {}).get("tile_coords", []))

        def _anim_row_map(info: Dict[str, Any]) -> Dict[int, int]:
            afile = info.get("anim_atlas_file")
            if not afile or not (ts_assets_dir / str(afile)).exists():
                return {}
            return {int(entry["tid"]): int(entry["row"]) for entry in info.get("animated_tiles", [])}

        gl2_anim_lookup = _anim_row_map(ts_manifest.get("global_l2", {}))
        for rkey, pinfo in ts_manifest.get("primary_tilesets", {}).items():
            rmap = _anim_row_map(pinfo)
            if rmap:
                prim_anim_lookup[int(pinfo.get("rec_id", int(rkey)))] = rmap
        for skey, sinfo in ts_manifest.get("sub_tilesets", {}).items():
            sid = int(sinfo.get("sub_id", int(skey)))
            dims = int(sinfo.get("dims", 0x0A0D))
            sub_dims_lookup[sid] = ((dims & 0xFF) or 13, ((dims >> 8) & 0xFF) or 10)
            smap = _anim_row_map(sinfo)
            if smap:
                sub_anim_lookup[sid] = smap

    # 5. Write per-map Godot 4 scenes (.tscn) and typed GDScript 2.0 event scripts
    for map_id, map_data in sorted(maps_payloads.items()):
        slug = _safe_slug(str(map_data.get("name", "")), f"Map_{map_id:02d}")
        script_name = f"map_{map_id:02d}_{slug}_events.gd"
        scene_name = f"Map_{map_id:02d}_{slug}.tscn"
        script_res_path = f"res://scripts/maps/{script_name}"
        rec_id = int(map_data.get("tileset_rec_id", 0))
        sub_id = int(map_data.get("sub_id", 0)) if int(map_data.get("sub_mode", 0)) == 1 else 0
        tileset_res_path = tileset_paths.get((rec_id, sub_id)) or tileset_paths.get((rec_id, 0))
        _write_text_if_changed(out_dir / "scripts" / "maps" / script_name, _emit_map_script(map_data, id_lookup))
        _write_text_if_changed(
            out_dir / "scenes" / "maps" / scene_name,
            _emit_map_scene(
                map_data,
                script_res_path,
                tileset_res_path,
                gl2_coords,
                prim_anim_lookup.get(rec_id),
                gl2_anim_lookup or None,
                sub_anim_lookup.get(sub_id) if sub_id > 0 else None,
                sub_dims_lookup.get(sub_id) if sub_id > 0 else None,
            ),
        )
