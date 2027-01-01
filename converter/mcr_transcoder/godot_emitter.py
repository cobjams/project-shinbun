"""Emit a complete, standalone, human-readable Godot 4 project from extracted ROM & .mcr data."""

from __future__ import annotations

import json
import struct
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

from converter.binary_structs import copy_if_changed as _copy_if_changed, write_text_if_changed as _write_text_if_changed
from converter.mcr_transcoder.event_classifier import format_message_cmd, plan_map_events
from converter.mcr_transcoder.semantic_analyzer import CONSTANT_GROUP_ORDER, analyze_semantics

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
        style, windows = format_message_cmd(cmd)
        return [f"{indent}await MenuStack.show_message({_gd_str(win)}, {style})" for win in windows]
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


def _to_tres_typed_array(elem_type: str, values: List[Any], raw_items: bool = False) -> str:
    if raw_items:
        inner = ", ".join(str(v) for v in values)
    else:
        inner = ", ".join(_to_tres_variant(v) for v in values)
    return f"Array[{elem_type}]([{inner}])"


def _emit_hero_data_tres(rec: Dict[str, Any]) -> str:
    lines = [
        '[gd_resource type="Resource" script_class="HeroData" load_steps=2 format=3]',
        "",
        '[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/HeroData.gd" id="1_script"]',
        "",
        "[resource]",
        'script = ExtResource("1_script")',
        f"id = {int(rec.get('id', 0))}",
        f"physical_index = {int(rec.get('physical_index', 0))}",
        f"name = {_to_tres_variant(str(rec.get('name', '')))}",
        f"sprite_id = {int(rec.get('sprite_id', 0))}",
        f"sprite_file = {_to_tres_variant(str(rec.get('sprite_file', '')))}",
        f"palette_var = {int(rec.get('palette_var', 0))}",
        f"initial_level = {int(rec.get('initial_level', 1))}",
        f"class_id = {int(rec.get('class_id', 1))}",
        f"initial_class_name = {_to_tres_variant(str(rec.get('class_name', 'Default')))}",
        f"base_stats = {_to_tres_variant(dict(rec.get('base_stats', {})))}",
        f"growth = {_to_tres_typed_array('int', [int(v) for v in rec.get('growth', [])])}",
        f"initial_equip_ids = {_to_tres_typed_array('int', [int(v) for v in rec.get('initial_equip_ids', [])])}",
        f"initial_equip_slots = {_to_tres_variant(dict(rec.get('initial_equip_slots', {})))}",
        f"initial_equip_names = {_to_tres_typed_array('String', [str(v) for v in rec.get('initial_equip_names', [])])}",
        f"initial_magic_ids = {_to_tres_typed_array('int', [int(v) for v in rec.get('initial_magic_ids', [])])}",
        f"learn_table = {_to_tres_variant(list(rec.get('learn_table', [])))}",
        "",
    ]
    return "\n".join(lines)


def _emit_class_data_tres(rec: Dict[str, Any]) -> str:
    lines = [
        '[gd_resource type="Resource" script_class="ClassData" load_steps=2 format=3]',
        "",
        '[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/ClassData.gd" id="1_script"]',
        "",
        "[resource]",
        'script = ExtResource("1_script")',
        f"id = {int(rec.get('id', 0))}",
        f"physical_index = {int(rec.get('physical_index', 0))}",
        f"name = {_to_tres_variant(str(rec.get('name', '')))}",
        f"ability_id = {int(rec.get('ability_id', 0))}",
        f"stat_mods = {_to_tres_typed_array('int', [int(v) for v in rec.get('stat_mods', [])])}",
        f"s_atk_learns = {_to_tres_typed_array('int', [int(v) for v in rec.get('s_atk_learns', [])])}",
        f"s_atk_learns_by_lv = {_to_tres_typed_array('int', [int(v) for v in rec.get('s_atk_learns_by_lv', [])])}",
        f"req_level = {int(rec.get('req_level', 0))}",
        f"req_stats = {_to_tres_typed_array('int', [int(v) for v in rec.get('req_stats', [])])}",
        f"req_item_id = {int(rec.get('req_item_id', 0))}",
        f"req_prev_skill_id = {int(rec.get('req_prev_skill_id', 0))}",
        f"req_switch_id = {int(rec.get('req_switch_id', 0))}",
        f"eligible_hero_mask = {int(rec.get('eligible_hero_mask', 0))}",
        f"raw_params = {_to_tres_typed_array('int', [int(v) for v in rec.get('raw_params', [])])}",
        "",
    ]
    return "\n".join(lines)


def _emit_item_data_tres(rec: Dict[str, Any]) -> str:
    raw_type_val = int(rec.get("type", rec.get("item_type", 0)))
    lines = [
        '[gd_resource type="Resource" script_class="ItemData" load_steps=2 format=3]',
        "",
        '[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/ItemData.gd" id="1_script"]',
        "",
        "[resource]",
        'script = ExtResource("1_script")',
        f"id = {int(rec.get('id', 0))}",
        f"physical_index = {int(rec.get('physical_index', 0))}",
        f"name = {_to_tres_variant(str(rec.get('name', '')))}",
        f"slot_kind = {_to_tres_variant(str(rec.get('slot_kind', 'misc')))}",
        f"price = {int(rec.get('price', 0))}",
        f"power = {int(rec.get('power', 0))}",
        f"item_type = {int(rec.get('item_type', raw_type_val & 0x0F))}",
        f"sub_type = {int(rec.get('sub_type', 0))}",
        f"raw_type_byte = {raw_type_val}",
        f"break_rate_idx = {int(rec.get('break_rate_idx', 0))}",
        f"break_rate_pct = {int(rec.get('break_rate_pct', 0))}",
        f"equip_mask = {int(rec.get('equip_mask', 0))}",
        f"can_sell = {_to_tres_variant(bool(rec.get('can_sell', True)))}",
        f"can_drop = {_to_tres_variant(bool(rec.get('can_drop', True)))}",
        f"show_stats = {_to_tres_variant(bool(rec.get('show_stats', False)))}",
        f"cursed = {_to_tres_variant(bool(rec.get('cursed', False)))}",
        f"attack_hits = {int(rec.get('attack_hits', 1))}",
        f"attack_range = {int(rec.get('attack_range', 0))}",
        f"magic_class = {int(rec.get('magic_class', 0))}",
        f"attached_magic_id = {int(rec.get('attached_magic_id', 0))}",
        f"raw_params = {_to_tres_typed_array('int', [int(v) for v in rec.get('raw_params', [])])}",
        "",
    ]
    return "\n".join(lines)


def _emit_magic_data_tres(rec: Dict[str, Any]) -> str:
    lines = [
        '[gd_resource type="Resource" script_class="MagicData" load_steps=2 format=3]',
        "",
        '[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/MagicData.gd" id="1_script"]',
        "",
        "[resource]",
        'script = ExtResource("1_script")',
        f"id = {int(rec.get('id', 0))}",
        f"physical_index = {int(rec.get('physical_index', 0))}",
        f"name = {_to_tres_variant(str(rec.get('name', '')))}",
        f"magic_mode = {_to_tres_variant(str(rec.get('magic_mode', 'status')))}",
        f"mp_cost = {int(rec.get('mp_cost', 0))}",
        f"power = {int(rec.get('power', 0))}",
        f"effect_id = {int(rec.get('effect_id', 0))}",
        f"effect_name = {_to_tres_variant(str(rec.get('effect_name', '')))}",
        f"effect_type = {int(rec.get('effect_type', 0))}",
        f"target_flags = {int(rec.get('target_flags', 0))}",
        f"target_range = {int(rec.get('range', 0))}",
        f"magic_class = {int(rec.get('magic_class', 0))}",
        f"element = {int(rec.get('element', 0))}",
        f"is_special_attack = {_to_tres_variant(bool(rec.get('is_special_attack', False)))}",
        f"is_heal = {_to_tres_variant(bool(rec.get('is_heal', False)))}",
        f"is_satk = {_to_tres_variant(bool(rec.get('is_satk', False)))}",
        f"verb_id = {int(rec.get('verb_id', 0))}",
        f"verb_template = {_to_tres_variant(str(rec.get('verb_template', 'Cast %s!')))}",
        f"anim_stages = {_to_tres_variant(list(rec.get('anim_stages', [])))}",
        f"anim_stages_hex = {_to_tres_variant(str(rec.get('anim_stages_hex', '')))}",
        f"raw_params = {_to_tres_typed_array('int', [int(v) for v in rec.get('raw_params', [])])}",
        "",
    ]
    return "\n".join(lines)


def _emit_monster_data_tres(rec: Dict[str, Any]) -> str:
    magic_resist = [int(v) for v in rec.get("magic_resist", [0, 0, 0, 0])]
    lines = [
        '[gd_resource type="Resource" script_class="MonsterData" load_steps=2 format=3]',
        "",
        '[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/MonsterData.gd" id="1_script"]',
        "",
        "[resource]",
        'script = ExtResource("1_script")',
        f"id = {int(rec.get('id', 0))}",
        f"physical_index = {int(rec.get('physical_index', 0))}",
        f"name = {_to_tres_variant(str(rec.get('name', '')))}",
        f"gfx_id = {int(rec.get('gfx_id', 0))}",
        f"sprite_file = {_to_tres_variant(str(rec.get('sprite_file', '')))}",
        f"palette_idx = {int(rec.get('palette_idx', 0))}",
        f"width = {int(rec.get('width', 72))}",
        f"height = {int(rec.get('height', 120))}",
        f"is_extra_large = {_to_tres_variant(bool(rec.get('is_extra_large', False)))}",
        f"is_custom = {_to_tres_variant(bool(rec.get('is_custom', False)))}",
        f"is_empty = {_to_tres_variant(bool(rec.get('is_empty', False)))}",
        f"reverse_180 = {_to_tres_variant(bool(rec.get('reverse_180', False)))}",
        f"attack_sub_type = {int(rec.get('attack_sub_type', 10))}",
        f"hp = {int(rec.get('hp', 1))}",
        f"mp = {int(rec.get('mp', 0))}",
        f"atk = {int(rec.get('atk', 1))}",
        f"def = {int(rec.get('def', 0))}",
        f"agi = {int(rec.get('agi', 1))}",
        f"mdef = {int(rec.get('mdef', 0))}",
        f"magic_class = {int(rec.get('magic_class', 0))}",
        f"magic_resist = {_to_tres_typed_array('int', magic_resist)}",
        f"exp_reward = {int(rec.get('exp', 0))}",
        f"gold = {int(rec.get('gold', 0))}",
        f"drop_item_id = {int(rec.get('drop_item_id', 0))}",
        f"drop_item_name = {_to_tres_variant(str(rec.get('drop_item_name', 'None')))}",
        f"drop_rate_idx = {int(rec.get('drop_rate_idx', 0))}",
        f"drop_rate_pct = {int(rec.get('drop_rate_pct', 0))}",
        f"abilities_mask = {int(rec.get('abilities_mask', 0))}",
        f"actions_per_turn = {int(rec.get('actions_per_turn', 1))}",
        f"no_crit = {_to_tres_variant(bool(rec.get('no_crit', False)))}",
        f"crit_up = {_to_tres_variant(bool(rec.get('crit_up', False)))}",
        f"miss_half = {_to_tres_variant(bool(rec.get('miss_half', False)))}",
        f"magic_2x = {_to_tres_variant(bool(rec.get('magic_2x', False)))}",
        f"auto_ai = {_to_tres_variant(bool(rec.get('auto_ai', False)))}",
        f"actions = {_to_tres_typed_array('int', [int(v) for v in rec.get('actions', [])])}",
        f"action_probs = {_to_tres_typed_array('int', [int(v) for v in rec.get('action_probs', [])])}",
        f"action_entries = {_to_tres_variant(list(rec.get('action_entries', [])))}",
        "",
    ]
    return "\n".join(lines)


def _emit_typed_database_resources(
    out_dir: Path,
    system_json: Dict[str, Any],
) -> Dict[str, List[Tuple[int, str]]]:
    """Emit individual typed .tres database files under resources/{heroes,classes,items,magics,monsters}/."""
    specs = [
        ("heroes", "hero", "Hero", _emit_hero_data_tres),
        ("classes", "class", "Class", _emit_class_data_tres),
        ("items", "item", "Item", _emit_item_data_tres),
        ("magics", "magic", "Magic", _emit_magic_data_tres),
        ("monsters", "monster", "Monster", _emit_monster_data_tres),
    ]
    emitted: Dict[str, List[Tuple[int, str]]] = {}
    for category, prefix, fallback_name, emitter_fn in specs:
        cat_dir = out_dir / "resources" / category
        cat_dir.mkdir(parents=True, exist_ok=True)
        recs = [
            r for r in system_json.get(category, [])
            if isinstance(r, dict) and "id" in r
        ]
        recs.sort(key=lambda r: int(r["id"]))
        entries: List[Tuple[int, str]] = []
        for rec in recs:
            rid = int(rec["id"])
            slug = _safe_slug(str(rec.get("name", "")), f"{fallback_name}_{rid}")
            fname = f"{prefix}_{rid:03d}_{slug}.tres"
            _write_text_if_changed(cat_dir / fname, emitter_fn(rec))
            entries.append((rid, f"res://resources/{category}/{fname}"))
        emitted[category] = entries
    return emitted


def _extract_map_encounter_zones(map_data: Dict[str, Any]) -> Tuple[int, List[Dict[str, Any]]]:
    """Normalize a map's encounter_zone dict into (battle_bgm_id, zones_list)."""
    ez = map_data.get("encounter_zone") or {}
    if not isinstance(ez, dict) or not ez:
        return 0, []
    battle_bgm_id = int(ez.get("battle_bgm_id", 0) or 0)
    raw_zones = ez.get("zones")
    if isinstance(raw_zones, list) and len(raw_zones) > 0:
        return battle_bgm_id, [z for z in raw_zones if isinstance(z, dict)]
    if "rate" in ez:
        return battle_bgm_id, [{
            "x": 0,
            "y": 0,
            "w": max(1, int(map_data.get("width", 24))),
            "h": max(1, int(map_data.get("height", 20))),
            "is_auto": True,
            "monster_ids": [int(m) for m in ez.get("monster_ids", [])],
            "enabled": True,
            "prob_level": int(ez.get("rate", 0)),
        }]
    return battle_bgm_id, []


def _to_tres_packed_string_array(values: List[str]) -> str:
    inner = ", ".join(_gd_str(str(v)) for v in values)
    return f"PackedStringArray({inner})"


def _emit_map_script(
    map_data: Dict[str, Any],
    id_lookup: Optional[Dict[str, Dict[int, str]]] = None,
    event_plan: Optional[Dict[str, Any]] = None,
) -> str:
    map_id = int(map_data["map_id"])
    map_name = str(map_data.get("name", f"Map_{map_id}"))
    width = int(map_data.get("width", 24))
    height = int(map_data.get("height", 20))
    bgm_id = int(map_data.get("bgm_id", 0))
    atlas = str(map_data.get("tileset_atlas", ""))

    intro_pages = map_data.get("intro_event", [])
    intro_defs: List[Dict[str, Any]] = []
    for pg in intro_pages:
        pidx = int(pg.get("page_index", 0))
        intro_defs.append({
            "page_index": pidx,
            "conditions": _compact_conditions(pg.get("conditions", [])),
            "func_name": f"run_intro_p{pidx}",
        })

    if event_plan is None:
        event_plan = plan_map_events(map_data)
    event_funcs: List[Tuple[str, List[Dict[str, Any]]]] = list(event_plan.get("event_funcs", []))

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
        "",
        f"const INTRO_DEFS: Array = {_to_tres_variant(intro_defs)}",
        "",
        "func _ready() -> void:",
        "\tGameRegistry.current_map_id = map_id",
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


EVENT_SCENE_PATHS: Dict[str, Tuple[str, str]] = {
    "generic": ("res://addons/shinbun_runtime/scenes/events/ShinbunEvent.tscn", "ev_generic"),
    "warp_door": ("res://addons/shinbun_runtime/scenes/events/WarpDoor.tscn", "ev_warp"),
    "treasure_chest": ("res://addons/shinbun_runtime/scenes/events/TreasureChest.tscn", "ev_treasure"),
    "simple_npc": ("res://addons/shinbun_runtime/scenes/events/SimpleNPC.tscn", "ev_npc"),
    "shop": ("res://addons/shinbun_runtime/scenes/events/ShopEvent.tscn", "ev_shop"),
    "inn": ("res://addons/shinbun_runtime/scenes/events/InnEvent.tscn", "ev_inn"),
    "save_point": ("res://addons/shinbun_runtime/scenes/events/SavePoint.tscn", "ev_save"),
}


def _build_event_condition_sub_block(
    sub_id: str,
    cond: Dict[str, Any],
    ev_item_ext_ids: Dict[int, str],
    ev_hero_ext_ids: Dict[int, str],
) -> str:
    raw_type = str(cond.get("type", "switch_on"))
    ctype = "switch_on" if raw_type == "switch" else raw_type
    blk = [
        f'[sub_resource type="Resource" id="{sub_id}"]',
        'script = ExtResource("ev_cond_cls")',
        f"condition_type = {_to_tres_variant(ctype)}",
    ]
    if ctype in ("switch_on", "switch_off", "treasure_switch"):
        blk.append(f"switch_id = {int(cond.get('switch_id', cond.get('id', 0)))}")
    elif ctype in ("flag_on", "flag_off"):
        blk.append(f"flag_key = {_to_tres_variant(str(cond.get('flag_key', '')))}")
    elif ctype in ("has_item", "not_has_item"):
        iid = int(cond.get("item_id", 0))
        if iid in ev_item_ext_ids:
            blk.append(f'item = ExtResource("{ev_item_ext_ids[iid]}")')
        blk.append(f"item_id = {iid}")
    elif ctype in ("hero_in_party", "hero_not_in_party"):
        hid = int(cond.get("hero_id", 0))
        if hid in ev_hero_ext_ids:
            blk.append(f'hero = ExtResource("{ev_hero_ext_ids[hid]}")')
        blk.append(f"hero_id = {hid}")
    elif ctype in ("gold_gte", "gold_lt"):
        blk.append(f"amount = {int(cond.get('amount', 0))}")
    elif ctype in ("party_size_eq", "party_size_ne"):
        blk.append(f"amount = {int(cond.get('count', cond.get('amount', 1)))}")
    elif ctype in ("system_flag_on", "system_flag_off"):
        blk.append(f"system_flag = {int(cond.get('flag', 0))}")
    return "\n".join(blk)


def _append_page_props(
    lines: List[str],
    pg: Dict[str, Any],
    prefix: str = "",
    include_conditions: bool = True,
    cond_sub_ids: Optional[List[str]] = None,
) -> None:
    lines.append(f"{prefix}page_index = {int(pg.get('page_index', 0))}")
    lines.append(f"{prefix}sprite_type = {_to_tres_variant(str(pg.get('sprite_type', 'none')))}")
    lines.append(f"{prefix}sprite_id = {int(pg.get('sprite_id', 0))}")
    lines.append(f"{prefix}sprite_file = {_to_tres_variant(str(pg.get('sprite_file') or ''))}")
    lines.append(f"{prefix}{'facing' if prefix else 'initial_facing'} = {int(pg.get('initial_facing', 2))}")
    lines.append(f"{prefix}move_type = {int(pg.get('move_type', 0))}")
    lines.append(f"{prefix}fixed_facing = {_to_tres_variant(bool(pg.get('fixed_facing', False)))}")
    lines.append(f"{prefix}is_ghost = {_to_tres_variant(bool(pg.get('is_ghost', False)))}")
    lines.append(f"{prefix}trigger_kind = {_to_tres_variant(str(pg.get('trigger_kind', 'none')))}")
    lines.append(f"{prefix}trigger_byte = {int(pg.get('trigger_byte', 0))}")
    lines.append(f"{prefix}trigger_dir_mask = {int(pg.get('trigger_dir_mask', 0))}")
    lines.append(f"{prefix}required_item_id = {int(pg.get('required_item_id', 0))}")
    if include_conditions and cond_sub_ids:
        c_refs = [f'SubResource("{sid}")' for sid in cond_sub_ids]
        lines.append(f'{prefix}conditions = Array[ExtResource("ev_cond_cls")]([{", ".join(c_refs)}])')


def _emit_map_scene(
    map_data: Dict[str, Any],
    script_res_path: str,
    tileset_res_path: Optional[str] = None,
    global_l2_coords: Optional[List[List[int]]] = None,
    prim_anim_rows: Optional[Dict[int, int]] = None,
    gl2_anim_rows: Optional[Dict[int, int]] = None,
    sub_anim_rows: Optional[Dict[int, int]] = None,
    sub_dims: Optional[Tuple[int, int]] = None,
    monster_tres_paths: Optional[Dict[int, str]] = None,
    item_tres_paths: Optional[Dict[int, str]] = None,
    class_tres_paths: Optional[Dict[int, str]] = None,
    event_plan: Optional[Dict[str, Any]] = None,
    hero_tres_paths: Optional[Dict[int, str]] = None,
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
    sub_id = int(map_data.get("sub_id", 0))
    sub_tile_map = map_data.get("sub_tile_map")
    has_sub_layer = sub_mode == 1 and isinstance(sub_tile_map, list) and len(sub_tile_map) > 0
    has_bg_tile_layer = sub_mode == 2 and sub_id > 0
    if sub_dims is not None:
        sub_w = int(sub_dims[0]) or 13
        sub_h = int(sub_dims[1]) or 10
    else:
        sub_w = int(map_data.get("sub_width", 13)) or 13
        sub_h = int(map_data.get("sub_height", 10)) or 10

    sub_cells: List[Tuple[int, int, int, int, int, int]] = []
    bg_tile_cells: List[Tuple[int, int, int, int, int, int]] = []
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

    if has_bg_tile_layer:
        # RPG3.EXE 0x8001F3B0 / 0x8002856C: sub_mode == 2 fills layer type 4 with repeating
        # primary tileset tile `sub_id` behind Layer 1.
        for y in range(height):
            for x in range(width):
                bg_tile_cells.append(_prim_cell(x, y, sub_id))

    for y in range(height):
        row1 = l1[y] if y < len(l1) else []
        row2 = l2[y] if y < len(l2) else []
        above_row = l2_above[y] if y < len(l2_above) else []
        for x in range(width):
            t1 = int(row1[x]) if x < len(row1) else 0
            # RPG3.EXE 0x80028B8C..0x80028B94: Layer 1 skips tile ID 0 so the sub_mode background shows through.
            if not ((has_sub_layer or has_bg_tile_layer) and t1 == 0):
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

    if event_plan is None:
        event_plan = plan_map_events(map_data)
    planned_events: List[Dict[str, Any]] = list(event_plan.get("events", []))
    used_kinds = sorted({str(pe["kind"]) for pe in planned_events})
    has_generic = "generic" in used_kinds

    # Track typed ItemData / HeroData / ClassData ExtResources and EventCondition usage.
    ref_item_ids = set()
    ref_hero_ids = set()
    ref_class_ids = set()
    has_conditions = False

    def _scan_conds(raw_conds: List[Dict[str, Any]]) -> None:
        nonlocal has_conditions
        for c in _compact_conditions(raw_conds):
            has_conditions = True
            ctype = str(c.get("type", ""))
            if ctype in ("has_item", "not_has_item"):
                ciid = int(c.get("item_id", 0))
                if ciid > 0 and item_tres_paths and ciid in item_tres_paths:
                    ref_item_ids.add(ciid)
            elif ctype in ("hero_in_party", "hero_not_in_party"):
                chid = int(c.get("hero_id", 0))
                if chid > 0 and hero_tres_paths and chid in hero_tres_paths:
                    ref_hero_ids.add(chid)

    for pe in planned_events:
        kind = str(pe["kind"])
        props = pe["props"]
        ev = pe["event"]
        if kind == "generic":
            for pg in ev.get("pages", []):
                _scan_conds(pg.get("conditions", []))
        elif kind == "treasure_chest":
            riid = int(props.get("reward_item_id", 0))
            if riid > 0 and item_tres_paths and riid in item_tres_paths:
                ref_item_ids.add(riid)
            _scan_conds(props["closed_page"].get("conditions", []))
            _scan_conds(props["opened_extra_conditions"])
        else:
            if kind == "shop":
                if props.get("shop_mode") == "skill":
                    for cid in props.get("stock_ids", []):
                        if int(cid) > 0 and class_tres_paths and int(cid) in class_tres_paths:
                            ref_class_ids.add(int(cid))
                else:
                    for iid in props.get("stock_ids", []):
                        if int(iid) > 0 and item_tres_paths and int(iid) in item_tres_paths:
                            ref_item_ids.add(int(iid))
            _scan_conds(ev["pages"][0].get("conditions", []))

    battle_bgm_id, ez_zones = _extract_map_encounter_zones(map_data)
    has_ez = len(ez_zones) > 0

    ext_lines: List[str] = [
        f'[ext_resource type="Script" path="{script_res_path}" id="1_mapev"]',
    ]
    if tileset_res_path:
        ext_lines.append(f'[ext_resource type="TileSet" path="{tileset_res_path}" id="2_tileset"]')

    ez_mon_ext_ids: Dict[int, str] = {}
    if has_ez:
        ext_lines.append('[ext_resource type="Script" path="res://addons/shinbun_runtime/nodes/EncounterZone2D.gd" id="3_ezn"]')
        ext_lines.append('[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/MonsterData.gd" id="4_moncls"]')
        if monster_tres_paths:
            referenced_mids = sorted({
                int(mid)
                for z in ez_zones
                for mid in z.get("monster_ids", [])
                if int(mid) in monster_tres_paths
            })
            for mid in referenced_mids:
                ext_id = f"mon_{mid:03d}"
                ez_mon_ext_ids[mid] = ext_id
                ext_lines.append(
                    f'[ext_resource type="Resource" path="{monster_tres_paths[mid]}" id="{ext_id}"]'
                )

    ev_scene_ext_ids: Dict[str, str] = {}
    for kind in used_kinds:
        spath, ext_id = EVENT_SCENE_PATHS[kind]
        ev_scene_ext_ids[kind] = ext_id
        ext_lines.append(f'[ext_resource type="PackedScene" path="{spath}" id="{ext_id}"]')

    if has_generic:
        ext_lines.append('[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/ShinbunEventPage.gd" id="ev_page_cls"]')

    if has_conditions:
        ext_lines.append('[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/EventCondition.gd" id="ev_cond_cls"]')

    ev_item_ext_ids: Dict[int, str] = {}
    if ref_item_ids and item_tres_paths:
        ext_lines.append('[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/ItemData.gd" id="ev_item_cls"]')
        for iid in sorted(ref_item_ids):
            eid = f"item_{iid:03d}"
            ev_item_ext_ids[iid] = eid
            ext_lines.append(f'[ext_resource type="Resource" path="{item_tres_paths[iid]}" id="{eid}"]')

    ev_hero_ext_ids: Dict[int, str] = {}
    if ref_hero_ids and hero_tres_paths:
        ext_lines.append('[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/HeroData.gd" id="ev_hero_cls"]')
        for hid in sorted(ref_hero_ids):
            eid = f"hero_{hid:03d}"
            ev_hero_ext_ids[hid] = eid
            ext_lines.append(f'[ext_resource type="Resource" path="{hero_tres_paths[hid]}" id="{eid}"]')

    ev_class_ext_ids: Dict[int, str] = {}
    if ref_class_ids and class_tres_paths:
        ext_lines.append('[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/ClassData.gd" id="ev_class_cls"]')
        for cid in sorted(ref_class_ids):
            eid = f"class_{cid:03d}"
            ev_class_ext_ids[cid] = eid
            ext_lines.append(f'[ext_resource type="Resource" path="{class_tres_paths[cid]}" id="{eid}"]')

    # Build EventCondition sub-resources first (Godot 4.3 requires sub-resources to precede references),
    # then ShinbunEventPage sub-resources for generic events.
    cond_sub_blocks: List[str] = []
    page_sub_blocks: List[str] = []
    generic_page_sub_ids: Dict[int, List[str]] = {}
    reusable_cond_sub_ids: Dict[int, List[str]] = {}
    chest_closed_cond_sub_ids: Dict[int, List[str]] = {}
    chest_opened_cond_sub_ids: Dict[int, List[str]] = {}

    for pe in planned_events:
        ev_idx = int(pe["ev_idx"])
        kind = str(pe["kind"])
        ev = pe["event"]
        props = pe["props"]
        if kind == "generic":
            page_methods: Dict[int, str] = pe["page_methods"]
            sub_ids: List[str] = []
            for pg in ev.get("pages", []):
                pidx = int(pg.get("page_index", 0))
                pg_cond_ids: List[str] = []
                for c_idx, cond in enumerate(_compact_conditions(pg.get("conditions", []))):
                    c_sub_id = f"EventCond_{ev_idx:03d}_p{pidx}_c{c_idx}"
                    pg_cond_ids.append(c_sub_id)
                    cond_sub_blocks.append(
                        _build_event_condition_sub_block(c_sub_id, cond, ev_item_ext_ids, ev_hero_ext_ids)
                    )
                sub_id = f"EventPage_{ev_idx:03d}_p{pidx}"
                sub_ids.append(sub_id)
                handler = str(page_methods.get(pidx, ""))
                blk = [
                    f'[sub_resource type="Resource" id="{sub_id}"]',
                    'script = ExtResource("ev_page_cls")',
                    f"page_index = {pidx}",
                    f"sprite_type = {_to_tres_variant(str(pg.get('sprite_type', 'none')))}",
                    f"sprite_id = {int(pg.get('sprite_id', 0))}",
                    f"sprite_file = {_to_tres_variant(str(pg.get('sprite_file') or ''))}",
                    f"initial_facing = {int(pg.get('initial_facing', 2))}",
                    f"move_type = {int(pg.get('move_type', 0))}",
                    f"fixed_facing = {_to_tres_variant(bool(pg.get('fixed_facing', False)))}",
                    f"is_ghost = {_to_tres_variant(bool(pg.get('is_ghost', False)))}",
                    f"trigger_kind = {_to_tres_variant(str(pg.get('trigger_kind', 'none')))}",
                    f"trigger_byte = {int(pg.get('trigger_byte', 0))}",
                    f"trigger_dir_mask = {int(pg.get('trigger_dir_mask', 0))}",
                    f"required_item_id = {int(pg.get('required_item_id', 0))}",
                ]
                if pg_cond_ids:
                    c_refs = [f'SubResource("{cid}")' for cid in pg_cond_ids]
                    blk.append(f'conditions = Array[ExtResource("ev_cond_cls")]([{", ".join(c_refs)}])')
                blk.append(f"handler_method = {_to_tres_variant(handler)}")
                page_sub_blocks.append("\n".join(blk))
            generic_page_sub_ids[ev_idx] = sub_ids
        elif kind == "treasure_chest":
            closed_ids: List[str] = []
            for c_idx, cond in enumerate(_compact_conditions(props["closed_page"].get("conditions", []))):
                c_sub_id = f"EventCond_{ev_idx:03d}_closed_c{c_idx}"
                closed_ids.append(c_sub_id)
                cond_sub_blocks.append(
                    _build_event_condition_sub_block(c_sub_id, cond, ev_item_ext_ids, ev_hero_ext_ids)
                )
            chest_closed_cond_sub_ids[ev_idx] = closed_ids
            opened_ids: List[str] = []
            for c_idx, cond in enumerate(_compact_conditions(props["opened_extra_conditions"])):
                c_sub_id = f"EventCond_{ev_idx:03d}_opened_c{c_idx}"
                opened_ids.append(c_sub_id)
                cond_sub_blocks.append(
                    _build_event_condition_sub_block(c_sub_id, cond, ev_item_ext_ids, ev_hero_ext_ids)
                )
            chest_opened_cond_sub_ids[ev_idx] = opened_ids
        else:
            pg0 = ev["pages"][0]
            pidx = int(pg0.get("page_index", 0))
            r_ids: List[str] = []
            for c_idx, cond in enumerate(_compact_conditions(pg0.get("conditions", []))):
                c_sub_id = f"EventCond_{ev_idx:03d}_p{pidx}_c{c_idx}"
                r_ids.append(c_sub_id)
                cond_sub_blocks.append(
                    _build_event_condition_sub_block(c_sub_id, cond, ev_item_ext_ids, ev_hero_ext_ids)
                )
            reusable_cond_sub_ids[ev_idx] = r_ids

    sub_blocks: List[str] = cond_sub_blocks + page_sub_blocks

    load_steps = 1 + len(ext_lines) + len(sub_blocks)
    lines: List[str] = [f"[gd_scene load_steps={load_steps} format=3]", ""]
    lines.extend(ext_lines)
    if sub_blocks:
        for blk in sub_blocks:
            lines.append("")
            lines.append(blk)
    lines.extend([
        "",
        f'[node name="{node_name}" type="Node2D"]',
        "y_sort_enabled = true",
        'script = ExtResource("1_mapev")',
        "metadata/shinbun_grid_step = Vector2i(24, 24)",
        "metadata/shinbun_grid_snap = true",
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
    elif has_bg_tile_layer:
        lines.append('[node name="SubGroundLayer0" type="TileMapLayer" parent="."]')
        lines.append("collision_enabled = false")
        lines.append(f"tile_map_data = {_encode_tile_map_data(bg_tile_cells)}")
        if tileset_res_path:
            lines.append('tile_set = ExtResource("2_tileset")')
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
    for pe in planned_events:
        idx = int(pe["ev_idx"])
        ev = pe["event"]
        kind = str(pe["kind"])
        props = pe["props"]
        eid = int(ev.get("event_id", idx))
        gx = int(ev.get("x", 0))
        gy = int(ev.get("y", 0))
        px = gx * 24
        py = gy * 24
        ev_node = f"Ev_{idx:03d}_ID{eid:03d}"
        ext_id = ev_scene_ext_ids[kind]
        node_lines = [
            f'[node name="{ev_node}" parent="Events" instance=ExtResource("{ext_id}")]',
            f"position = Vector2({px}, {py})",
            f"event_index = {idx}",
            f"event_id = {eid}",
        ]
        if ev.get("is_treasure") and kind != "treasure_chest":
            node_lines.append("is_treasure = true")
        if ev.get("is_overlay"):
            node_lines.append("is_overlay = true")
        if ev.get("is_clone"):
            node_lines.append("is_clone = true")
            node_lines.append(f"master_index = {int(ev.get('master_index', -1))}")

        if kind == "generic":
            sub_refs = [f'SubResource("{sid}")' for sid in generic_page_sub_ids.get(idx, [])]
            node_lines.append(
                'pages = Array[ExtResource("ev_page_cls")]([' + ", ".join(sub_refs) + "])"
            )
        elif kind == "warp_door":
            pg0 = ev["pages"][0]
            tx, ty = props["target_tile"]
            node_lines.append(f"is_field_warp = {_to_tres_variant(bool(props['is_field_warp']))}")
            node_lines.append(f"target_map_id = {int(props['target_map_id'])}")
            node_lines.append(f"target_tile = Vector2i({int(tx)}, {int(ty)})")
            if bool(props["is_field_warp"]):
                node_lines.append(f"field_id = {int(props['field_id'])}")
                node_lines.append(f"town_idx = {int(props['town_idx'])}")
            node_lines.append(f"transition = {int(props['transition'])}")
            if int(props["warp_sfx_id"]) > 0:
                node_lines.append(f"warp_sfx_id = {int(props['warp_sfx_id'])}")
                node_lines.append(f"warp_sfx_pitch = {int(props['warp_sfx_pitch'])}")
            if int(props["set_switch_id"]) > 0:
                node_lines.append(f"set_switch_id = {int(props['set_switch_id'])}")
            if int(props["clear_switch_id"]) > 0:
                node_lines.append(f"clear_switch_id = {int(props['clear_switch_id'])}")
            _append_page_props(node_lines, pg0, cond_sub_ids=reusable_cond_sub_ids.get(idx))
        elif kind == "treasure_chest":
            riid = int(props["reward_item_id"])
            node_lines.append(f"treasure_switch_id = {int(props['treasure_switch_id'])}")
            if riid in ev_item_ext_ids:
                node_lines.append(f'reward_item = ExtResource("{ev_item_ext_ids[riid]}")')
            node_lines.append(f"reward_item_id = {riid}")
            if int(props["reward_gold"]) != 0:
                node_lines.append(f"reward_gold = {int(props['reward_gold'])}")
            if int(props["set_switch_id"]) > 0:
                node_lines.append(f"set_switch_id = {int(props['set_switch_id'])}")
            if int(props["open_sfx_id"]) > 0:
                node_lines.append(f"open_sfx_id = {int(props['open_sfx_id'])}")
                node_lines.append(f"open_sfx_pitch = {int(props['open_sfx_pitch'])}")
                node_lines.append(f"play_sfx_after_message = {_to_tres_variant(bool(props['play_sfx_after_message']))}")
            if props["open_messages"]:
                node_lines.append(f"open_messages = {_to_tres_packed_string_array(props['open_messages'])}")
                node_lines.append(f"open_message_style = {int(props['open_message_style'])}")
            _append_page_props(
                node_lines,
                props["closed_page"],
                prefix="closed_",
                include_conditions=True,
                cond_sub_ids=chest_closed_cond_sub_ids.get(idx),
            )
            _append_page_props(node_lines, props["opened_page"], prefix="opened_", include_conditions=False)
            opened_c_ids = chest_opened_cond_sub_ids.get(idx, [])
            if opened_c_ids:
                oc_refs = [f'SubResource("{cid}")' for cid in opened_c_ids]
                node_lines.append(f'opened_extra_conditions = Array[ExtResource("ev_cond_cls")]([{", ".join(oc_refs)}])')
        elif kind == "simple_npc":
            pg0 = ev["pages"][0]
            node_lines.append(f"dialogue_lines = {_to_tres_packed_string_array(props['dialogue_lines'])}")
            node_lines.append(f"dialogue_style = {int(props['dialogue_style'])}")
            _append_page_props(node_lines, pg0, cond_sub_ids=reusable_cond_sub_ids.get(idx))
        elif kind == "shop":
            pg0 = ev["pages"][0]
            smode = str(props["shop_mode"])
            sids = [int(x) for x in props["stock_ids"]]
            node_lines.append(f"shop_mode = {_to_tres_variant(smode)}")
            if smode == "skill":
                crefs = [f'ExtResource("{ev_class_ext_ids[cid]}")' for cid in sids if cid in ev_class_ext_ids]
                if crefs:
                    node_lines.append(f'stock_classes = Array[ExtResource("ev_class_cls")]([{", ".join(crefs)}])')
            else:
                irefs = [f'ExtResource("{ev_item_ext_ids[iid]}")' for iid in sids if iid in ev_item_ext_ids]
                if irefs:
                    node_lines.append(f'stock_items = Array[ExtResource("ev_item_cls")]([{", ".join(irefs)}])')
            node_lines.append(f"stock_ids = {_to_tres_typed_array('int', sids)}")
            if props["greeting_messages"]:
                node_lines.append(f"greeting_messages = {_to_tres_packed_string_array(props['greeting_messages'])}")
                node_lines.append(f"greeting_style = {int(props['greeting_style'])}")
            if props["farewell_messages"]:
                node_lines.append(f"farewell_messages = {_to_tres_packed_string_array(props['farewell_messages'])}")
                node_lines.append(f"farewell_style = {int(props['farewell_style'])}")
            if int(props["shop_bgm_id"]) >= 0:
                node_lines.append(f"shop_bgm_id = {int(props['shop_bgm_id'])}")
                node_lines.append(f"play_bgm_before_greeting = {_to_tres_variant(bool(props['play_bgm_before_greeting']))}")
            if props["exit_bgm_mode"] != "none":
                node_lines.append(f"exit_bgm_mode = {_to_tres_variant(str(props['exit_bgm_mode']))}")
                if props["exit_bgm_mode"] == "play_bgm":
                    node_lines.append(f"exit_bgm_id = {int(props['exit_bgm_id'])}")
            _append_page_props(node_lines, pg0, cond_sub_ids=reusable_cond_sub_ids.get(idx))
        elif kind == "inn":
            pg0 = ev["pages"][0]
            node_lines.append(f"inn_cost = {int(props['inn_cost'])}")
            if props["greeting_messages"]:
                node_lines.append(f"greeting_messages = {_to_tres_packed_string_array(props['greeting_messages'])}")
                node_lines.append(f"greeting_style = {int(props['greeting_style'])}")
            if props["farewell_messages"]:
                node_lines.append(f"farewell_messages = {_to_tres_packed_string_array(props['farewell_messages'])}")
                node_lines.append(f"farewell_style = {int(props['farewell_style'])}")
            if int(props["inn_bgm_id"]) >= 0:
                node_lines.append(f"inn_bgm_id = {int(props['inn_bgm_id'])}")
                node_lines.append(f"play_bgm_before_greeting = {_to_tres_variant(bool(props['play_bgm_before_greeting']))}")
            if props["exit_bgm_mode"] != "none":
                node_lines.append(f"exit_bgm_mode = {_to_tres_variant(str(props['exit_bgm_mode']))}")
                if props["exit_bgm_mode"] == "play_bgm":
                    node_lines.append(f"exit_bgm_id = {int(props['exit_bgm_id'])}")
            _append_page_props(node_lines, pg0, cond_sub_ids=reusable_cond_sub_ids.get(idx))
        elif kind == "save_point":
            pg0 = ev["pages"][0]
            if props["prompt_messages"]:
                node_lines.append(f"prompt_messages = {_to_tres_packed_string_array(props['prompt_messages'])}")
                node_lines.append(f"prompt_style = {int(props['prompt_style'])}")
            node_lines.append(f"confirm_yes_no = {_to_tres_variant(bool(props['confirm_yes_no']))}")
            if int(props["save_sfx_id"]) > 0:
                node_lines.append(f"save_sfx_id = {int(props['save_sfx_id'])}")
                node_lines.append(f"save_sfx_pitch = {int(props['save_sfx_pitch'])}")
            _append_page_props(node_lines, pg0, cond_sub_ids=reusable_cond_sub_ids.get(idx))

        node_lines.append("")
        lines.extend(node_lines)

    if has_ez:
        lines.extend([
            '[node name="EncounterZones" type="Node2D" parent="."]',
            "",
        ])
        for z_idx, z in enumerate(ez_zones):
            is_auto = bool(z.get("is_auto", False))
            enabled = bool(z.get("enabled", True))
            zx = 0 if is_auto else int(z.get("x", 0))
            zy = 0 if is_auto else int(z.get("y", 0))
            zw = max(1, width if is_auto else int(z.get("w", 1)))
            zh = max(1, height if is_auto else int(z.get("h", 1)))
            prob_lv = int(z.get("prob_level", 0))
            z_mids = [int(m) for m in z.get("monster_ids", [])]
            mon_refs = [
                f'ExtResource("{ez_mon_ext_ids[m]}")'
                for m in z_mids
                if m in ez_mon_ext_ids
            ]
            mon_cls_expr = 'ExtResource("4_moncls")'
            lines.extend([
                f'[node name="EncounterZone_{z_idx:02d}" type="Node2D" parent="EncounterZones"]',
                f"position = Vector2({zx * 24}, {zy * 24})",
                'script = ExtResource("3_ezn")',
                f"enabled = {_to_tres_variant(enabled)}",
                f"is_auto = {_to_tres_variant(is_auto)}",
                f"zone_tiles = Vector2i({zw}, {zh})",
                f"prob_level = {prob_lv}",
                f"battle_bgm_id = {battle_bgm_id}",
                f"monsters = {_to_tres_typed_array(mon_cls_expr, mon_refs, raw_items=True)}",
                f"monster_ids = {_to_tres_typed_array('int', z_mids)}",
                "",
            ])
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

    # 3. Emit individual typed database resources & SystemDatabaseResource (.tres)
    typed_db_paths = _emit_typed_database_resources(out_dir, system_json)
    hero_tres_paths: Dict[int, str] = {
        hid: hpath for hid, hpath in typed_db_paths.get("heroes", [])
    }
    monster_tres_paths: Dict[int, str] = {
        mid: mpath for mid, mpath in typed_db_paths.get("monsters", [])
    }
    item_tres_paths: Dict[int, str] = {
        iid: ipath for iid, ipath in typed_db_paths.get("items", [])
    }
    class_tres_paths: Dict[int, str] = {
        cid: cpath for cid, cpath in typed_db_paths.get("classes", [])
    }

    ext_resources: List[str] = [
        '[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/SystemDatabaseResource.gd" id="1_sysres"]',
        '[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/HeroData.gd" id="2_hero_cls"]',
        '[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/ClassData.gd" id="3_class_cls"]',
        '[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/ItemData.gd" id="4_item_cls"]',
        '[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/MagicData.gd" id="5_magic_cls"]',
        '[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/MonsterData.gd" id="6_monster_cls"]',
    ]
    cat_script_ids = {
        "heroes": "2_hero_cls",
        "classes": "3_class_cls",
        "items": "4_item_cls",
        "magics": "5_magic_cls",
        "monsters": "6_monster_cls",
    }
    typed_array_exprs: Dict[str, str] = {}
    ext_seq = 7
    for category in ("heroes", "classes", "items", "magics", "monsters"):
        refs: List[str] = []
        for rid, rpath in typed_db_paths.get(category, []):
            eid = f"{ext_seq}_{category}_{rid:03d}"
            ext_seq += 1
            ext_resources.append(f'[ext_resource type="Resource" path="{rpath}" id="{eid}"]')
            refs.append(f'ExtResource("{eid}")')
        script_ref = f'ExtResource("{cat_script_ids[category]}")'
        typed_array_exprs[category] = _to_tres_typed_array(script_ref, refs, raw_items=True)

    load_steps = 1 + len(ext_resources)
    tres_lines = [
        f'[gd_resource type="Resource" script_class="SystemDatabaseResource" load_steps={load_steps} format=3]',
        "",
    ]
    tres_lines.extend(ext_resources)
    tres_lines.extend([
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
        f"heroes = {typed_array_exprs['heroes']}",
        f"classes = {typed_array_exprs['classes']}",
        f"items = {typed_array_exprs['items']}",
        f"magics = {typed_array_exprs['magics']}",
        f"monsters = {typed_array_exprs['monsters']}",
        f"field_maps = {_to_tres_variant(system_json.get('field_maps', []))}",
        f"encounter_zones = {_to_tres_variant(system_json.get('encounter_zones', []))}",
        "",
    ])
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
        event_plan = plan_map_events(map_data)
        _write_text_if_changed(
            out_dir / "scripts" / "maps" / script_name,
            _emit_map_script(map_data, id_lookup, event_plan),
        )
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
                monster_tres_paths,
                item_tres_paths,
                class_tres_paths,
                event_plan,
                hero_tres_paths,
            ),
        )
