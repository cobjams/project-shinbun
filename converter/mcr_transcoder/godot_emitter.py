"""Emit a complete, standalone, human-readable Godot 4 project from extracted ROM & .mcr data."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any, Dict, List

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


def _emit_map_scene(map_data: Dict[str, Any], script_res_path: str) -> str:
    map_id = int(map_data["map_id"])
    slug = _safe_slug(str(map_data.get("name", "")), f"Map_{map_id:02d}")
    node_name = f"Map_{map_id:02d}_{slug}"
    lines: List[str] = [
        "[gd_scene load_steps=2 format=3]",
        "",
        f'[ext_resource type="Script" path="{script_res_path}" id="1_mapev"]',
        "",
        f'[node name="{node_name}" type="Node2D"]',
        'script = ExtResource("1_mapev")',
        "",
        '[node name="GroundLayer1" type="TileMapLayer" parent="."]',
        "",
        '[node name="ObjectLayer2" type="TileMapLayer" parent="."]',
        "",
        '[node name="OverheadLayer2" type="TileMapLayer" parent="."]',
        "z_index = 10",
        "",
        '[node name="Events" type="Node2D" parent="."]',
        "",
    ]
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

    # 5. Write per-map Godot 4 scenes (.tscn) and typed GDScript 2.0 event scripts
    for map_id, map_data in sorted(maps_payloads.items()):
        slug = _safe_slug(str(map_data.get("name", "")), f"Map_{map_id:02d}")
        script_name = f"map_{map_id:02d}_{slug}_events.gd"
        scene_name = f"Map_{map_id:02d}_{slug}.tscn"
        script_res_path = f"res://scripts/maps/{script_name}"
        _write_text_if_changed(out_dir / "scripts" / "maps" / script_name, _emit_map_script(map_data))
        _write_text_if_changed(out_dir / "scenes" / "maps" / scene_name, _emit_map_scene(map_data, script_res_path))
