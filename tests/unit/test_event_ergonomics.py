"""Unit and headless Godot 4.3 tests for Phase 5 event authoring ergonomics."""

from __future__ import annotations

import hashlib
import os
import re
import shutil
import subprocess
import tempfile
import unittest
import xml.etree.ElementTree as ET
from pathlib import Path
from typing import Dict

from converter.mcr_transcoder.godot_emitter import emit_godot_project

ROOT = Path(__file__).resolve().parent.parent.parent
RUNTIME_DIR = ROOT / "runtime"
ADDON_DIR = RUNTIME_DIR / "addons" / "shinbun_runtime"

EXPECTED_ICON_BINDINGS: Dict[str, str] = {
    "nodes/ShinbunEvent.gd": "res://addons/shinbun_runtime/icons/shinbun_event.svg",
    "scenes/events/WarpDoor.gd": "res://addons/shinbun_runtime/icons/warp_door.svg",
    "scenes/events/TreasureChest.gd": "res://addons/shinbun_runtime/icons/treasure_chest.svg",
    "scenes/events/SimpleNPC.gd": "res://addons/shinbun_runtime/icons/simple_npc.svg",
    "scenes/events/ShopEvent.gd": "res://addons/shinbun_runtime/icons/shop_event.svg",
    "scenes/events/InnEvent.gd": "res://addons/shinbun_runtime/icons/inn_event.svg",
    "scenes/events/SavePoint.gd": "res://addons/shinbun_runtime/icons/save_point.svg",
    "nodes/EncounterZone2D.gd": "res://addons/shinbun_runtime/icons/encounter_zone.svg",
    "nodes/FlagListener.gd": "res://addons/shinbun_runtime/icons/flag_listener.svg",
    "nodes/AnimationCutsceneHook.gd": "res://addons/shinbun_runtime/icons/cutscene_hook.svg",
    "nodes/PhysicsTriggerBridge.gd": "res://addons/shinbun_runtime/icons/physics_bridge.svg",
}


def _tree_hashes(root: Path) -> Dict[str, str]:
    out: Dict[str, str] = {}
    for p in sorted(root.rglob("*")):
        if p.is_dir() or ".godot" in p.parts:
            continue
        rel = p.relative_to(root).as_posix()
        out[rel] = hashlib.sha256(p.read_bytes()).hexdigest()
    return out


def _sample_phase5_data():
    system_json = {
        "game_title": "Phase 5 Ergonomics Test",
        "engine": "PS1 RPG Maker (USA) [SLUS-00640]",
        "terminology": {"currency": "Gold"},
        "startup": {"map_id": 1, "x": 1, "y": 1, "facing": 2, "initial_party_hero_ids": [1]},
        "heroes": [
            {"id": 1, "name": "Hero", "base_stats": {"hp": 50, "mp": 10}},
            {"id": 2, "name": "Ally", "base_stats": {"hp": 40, "mp": 20}},
        ],
        "classes": [
            {"id": 1, "name": "Fighter", "req_switch_id": 0},
        ],
        "items": [
            {"id": 1, "name": "Potion", "price": 10},
            {"id": 2, "name": "Key", "price": 50},
        ],
        "magics": [],
        "monsters": [],
        "field_maps": [
            {
                "field_id": 1,
                "name": "Overworld",
                "towns": [{"town_idx": 0, "name": "Town", "dest_map_id": 1, "dest_x": 1, "dest_y": 1}],
                "paths": [],
            }
        ],
        "map_directory": [
            {"map_id": 1, "name": "Square", "width": 12, "height": 10},
            {"map_id": 2, "name": "Keep", "width": 12, "height": 10},
        ],
    }

    events_m1 = [
        # 0: WarpDoor with condition referencing switch 5
        {
            "event_id": 1,
            "x": 2,
            "y": 2,
            "is_treasure": False,
            "is_overlay": False,
            "is_clone": False,
            "master_index": -1,
            "pages": [
                {
                    "page_index": 0,
                    "sprite_type": "none",
                    "sprite_id": 0,
                    "sprite_file": "",
                    "initial_facing": 2,
                    "move_type": 0,
                    "fixed_facing": False,
                    "is_ghost": False,
                    "trigger_kind": "touch",
                    "trigger_byte": 1,
                    "trigger_dir_mask": 0,
                    "required_item_id": 0,
                    "conditions": [{"type": "switch_on", "switch_id": 5}],
                    "commands": [
                        {"op": "SET_SWITCH", "switch_id": 10},
                        {"op": "CLEAR_SWITCH", "switch_id": 11},
                        {"op": "TELEPORT", "map_id": 2, "x": 3, "y": 4, "transition": 1},
                        {"op": "END"},
                    ],
                }
            ],
        },
        # 1: TreasureChest with closed_conditions (has_item) and opened_extra_conditions (flag_on)
        {
            "event_id": 2,
            "x": 3,
            "y": 2,
            "is_treasure": True,
            "is_overlay": False,
            "is_clone": False,
            "master_index": -1,
            "pages": [
                {
                    "page_index": 0,
                    "sprite_type": "none",
                    "sprite_id": 0,
                    "sprite_file": "",
                    "initial_facing": 2,
                    "move_type": 0,
                    "fixed_facing": False,
                    "is_ghost": False,
                    "trigger_kind": "none",
                    "trigger_byte": 0,
                    "trigger_dir_mask": 0,
                    "required_item_id": 0,
                    "conditions": [
                        {"type": "switch_on", "switch_id": 14},
                        {"type": "flag_on", "flag_key": "quest.chest_seen"},
                    ],
                    "commands": [],
                },
                {
                    "page_index": 1,
                    "sprite_type": "none",
                    "sprite_id": 0,
                    "sprite_file": "",
                    "initial_facing": 2,
                    "move_type": 0,
                    "fixed_facing": False,
                    "is_ghost": False,
                    "trigger_kind": "check",
                    "trigger_byte": 2,
                    "trigger_dir_mask": 0,
                    "required_item_id": 0,
                    "conditions": [{"type": "has_item", "item_id": 2}],
                    "commands": [
                        {"op": "MESSAGE", "style": 0, "lines": ["Found a Potion!"]},
                        {"op": "GIVE_ITEM", "item_id": 1},
                        {"op": "CHANGE_GOLD", "amount": 50},
                        {"op": "SET_SWITCH", "switch_id": 15},
                    ],
                },
            ],
        },
        # 2: SimpleNPC with hero_in_party condition
        {
            "event_id": 3,
            "x": 4,
            "y": 2,
            "is_treasure": False,
            "is_overlay": False,
            "is_clone": False,
            "master_index": -1,
            "pages": [
                {
                    "page_index": 0,
                    "sprite_type": "none",
                    "sprite_id": 0,
                    "sprite_file": "",
                    "initial_facing": 2,
                    "move_type": 0,
                    "fixed_facing": False,
                    "is_ghost": False,
                    "trigger_kind": "check",
                    "trigger_byte": 2,
                    "trigger_dir_mask": 0,
                    "required_item_id": 0,
                    "conditions": [{"type": "hero_in_party", "hero_id": 1}],
                    "commands": [{"op": "MESSAGE", "style": 0, "lines": ["Greetings!", "Safe travels."]}],
                }
            ],
        },
        # 3: ShopEvent
        {
            "event_id": 4,
            "x": 5,
            "y": 2,
            "is_treasure": False,
            "is_overlay": False,
            "is_clone": False,
            "master_index": -1,
            "pages": [
                {
                    "page_index": 0,
                    "sprite_type": "none",
                    "sprite_id": 0,
                    "sprite_file": "",
                    "initial_facing": 2,
                    "move_type": 0,
                    "fixed_facing": False,
                    "is_ghost": False,
                    "trigger_kind": "check",
                    "trigger_byte": 2,
                    "trigger_dir_mask": 0,
                    "required_item_id": 0,
                    "conditions": [{"type": "gold_gte", "amount": 10}],
                    "commands": [{"op": "ITEM_SHOP", "item_ids": [1, 2]}],
                }
            ],
        },
        # 4: InnEvent
        {
            "event_id": 5,
            "x": 6,
            "y": 2,
            "is_treasure": False,
            "is_overlay": False,
            "is_clone": False,
            "master_index": -1,
            "pages": [
                {
                    "page_index": 0,
                    "sprite_type": "none",
                    "sprite_id": 0,
                    "sprite_file": "",
                    "initial_facing": 2,
                    "move_type": 0,
                    "fixed_facing": False,
                    "is_ghost": False,
                    "trigger_kind": "check",
                    "trigger_byte": 2,
                    "trigger_dir_mask": 0,
                    "required_item_id": 0,
                    "conditions": [{"type": "party_size_eq", "count": 1}],
                    "commands": [{"op": "INN", "cost": 25}],
                }
            ],
        },
        # 5: SavePoint
        {
            "event_id": 6,
            "x": 7,
            "y": 2,
            "is_treasure": False,
            "is_overlay": False,
            "is_clone": False,
            "master_index": -1,
            "pages": [
                {
                    "page_index": 0,
                    "sprite_type": "none",
                    "sprite_id": 0,
                    "sprite_file": "",
                    "initial_facing": 2,
                    "move_type": 0,
                    "fixed_facing": False,
                    "is_ghost": False,
                    "trigger_kind": "check",
                    "trigger_byte": 2,
                    "trigger_dir_mask": 0,
                    "required_item_id": 0,
                    "conditions": [{"type": "system_flag_on", "flag": 9}],
                    "commands": [{"op": "SAVE_POINT"}],
                }
            ],
        },
        # 6: Generic event exercising multi-page conditions + script handler + EventDirector signals
        {
            "event_id": 7,
            "x": 8,
            "y": 2,
            "is_treasure": False,
            "is_overlay": False,
            "is_clone": False,
            "master_index": -1,
            "pages": [
                {
                    "page_index": 0,
                    "sprite_type": "none",
                    "sprite_id": 0,
                    "sprite_file": "",
                    "initial_facing": 2,
                    "move_type": 0,
                    "fixed_facing": False,
                    "is_ghost": False,
                    "trigger_kind": "check",
                    "trigger_byte": 2,
                    "trigger_dir_mask": 0,
                    "required_item_id": 0,
                    "conditions": [
                        {"type": "has_item", "item_id": 1},
                        {"type": "hero_in_party", "hero_id": 2},
                    ],
                    "commands": [{"op": "SET_SWITCH", "switch_id": 40}],
                },
                {
                    "page_index": 1,
                    "sprite_type": "none",
                    "sprite_id": 0,
                    "sprite_file": "",
                    "initial_facing": 2,
                    "move_type": 0,
                    "fixed_facing": False,
                    "is_ghost": False,
                    "trigger_kind": "check",
                    "trigger_byte": 2,
                    "trigger_dir_mask": 0,
                    "required_item_id": 0,
                    "conditions": [],
                    "commands": [{"op": "SET_SWITCH", "switch_id": 41}],
                },
            ],
        },
    ]

    maps_payloads = {
        1: {
            "map_id": 1,
            "name": "Square",
            "width": 12,
            "height": 10,
            "layer1": [[0] * 12 for _ in range(10)],
            "layer2": [[-1] * 12 for _ in range(10)],
            "layer2_above": [[0] * 12 for _ in range(10)],
            "events": events_m1,
            "intro": [],
        },
        2: {
            "map_id": 2,
            "name": "Keep",
            "width": 12,
            "height": 10,
            "layer1": [[0] * 12 for _ in range(10)],
            "layer2": [[-1] * 12 for _ in range(10)],
            "layer2_above": [[0] * 12 for _ in range(10)],
            "events": [],
            "intro": [],
        },
    }
    return system_json, maps_payloads


VERIFY_PHASE5_GD = r'''extends Node

var _failed: bool = false

func _ready() -> void:
	call_deferred("_run")

func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failed = true
		printerr("PHASE5_FAIL: " + msg)

func _run() -> void:
	await get_tree().process_frame
	_assert(GameRegistry.load_system_database("res://resources/system_database.tres"), "load_system_database ok")

	# 1. EventCondition round-trip across all 14 condition types + resource priority
	var ec_scr := ResourceLoader.load("res://addons/shinbun_runtime/resources/EventCondition.gd") as GDScript
	_assert(ec_scr != null, "EventCondition.gd loaded")
	var all_cases := [
		{"type": "switch_on", "switch_id": 12},
		{"type": "switch_off", "switch_id": 13},
		{"type": "flag_on", "flag_key": "quest.alpha"},
		{"type": "flag_off", "flag_key": "quest.beta"},
		{"type": "has_item", "item_id": 2},
		{"type": "not_has_item", "item_id": 3},
		{"type": "hero_in_party", "hero_id": 1},
		{"type": "hero_not_in_party", "hero_id": 2},
		{"type": "gold_gte", "amount": 150},
		{"type": "gold_lt", "amount": 50},
		{"type": "party_size_eq", "count": 2},
		{"type": "party_size_ne", "count": 4},
		{"type": "system_flag_on", "flag": 9},
		{"type": "system_flag_off", "flag": 0},
	]
	for raw_case in all_cases:
		var ec_inst: Resource = ec_scr.call("from_dict", raw_case) as Resource
		var rt: Dictionary = ec_inst.call("to_dict") as Dictionary
		_assert(rt == raw_case, "EventCondition round-trip mismatch: expected %s got %s" % [str(raw_case), str(rt)])

	# Resource priority: item.id / hero.id override fallback item_id / hero_id
	var item_res := ResourceLoader.load("res://resources/items/item_001_Potion.tres") as Resource
	var hero_res := ResourceLoader.load("res://resources/heroes/hero_002_Ally.tres") as Resource
	var ec_item: Resource = ec_scr.new() as Resource
	ec_item.set("condition_type", "has_item")
	ec_item.set("item_id", 99)
	ec_item.set("item", item_res)
	_assert(int((ec_item.call("to_dict") as Dictionary).get("item_id", -1)) == 1, "EventCondition prefers item.id over item_id")
	var ec_hero: Resource = ec_scr.new() as Resource
	ec_hero.set("condition_type", "hero_in_party")
	ec_hero.set("hero_id", 99)
	ec_hero.set("hero", hero_res)
	_assert(int((ec_hero.call("to_dict") as Dictionary).get("hero_id", -1)) == 2, "EventCondition prefers hero.id over hero_id")

	# 2. EventDirector.eval_page_conditions accepts BOTH EventCondition and legacy Dictionary
	GameRegistry.set_switch(12, true)
	GameRegistry.set_switch(13, false)
	GameRegistry.set_flag("quest.alpha", true)
	GameRegistry.set_flag("quest.beta", false)
	GameRegistry.add_item(2, 1)
	GameRegistry.currency = 200
	GameRegistry.party = [{"id": 1, "name": "Hero", "hp": 50, "max_hp": 50, "mp": 10, "max_mp": 10, "equip": {}}]
	GameRegistry.set_game_system_flag(9, true)
	GameRegistry.set_game_system_flag(0, false)
	var typed_conds: Array = []
	var dict_conds: Array = []
	for c in [
		{"type": "switch_on", "switch_id": 12},
		{"type": "switch_off", "switch_id": 13},
		{"type": "flag_on", "flag_key": "quest.alpha"},
		{"type": "flag_off", "flag_key": "quest.beta"},
		{"type": "has_item", "item_id": 2},
		{"type": "not_has_item", "item_id": 99},
		{"type": "hero_in_party", "hero_id": 1},
		{"type": "hero_not_in_party", "hero_id": 2},
		{"type": "gold_gte", "amount": 150},
		{"type": "gold_lt", "amount": 300},
		{"type": "party_size_eq", "count": 1},
		{"type": "party_size_ne", "count": 3},
		{"type": "system_flag_on", "flag": 9},
		{"type": "system_flag_off", "flag": 0},
	]:
		typed_conds.append(ec_scr.call("from_dict", c))
		dict_conds.append(c)
	_assert(EventDirector.eval_page_conditions({"conditions": typed_conds}), "eval_page_conditions true for typed EventCondition[14]")
	_assert(EventDirector.eval_page_conditions({"conditions": dict_conds}), "eval_page_conditions true for legacy Dictionary[14]")
	for i in range(typed_conds.size()):
		var failing_case: Dictionary = (dict_conds[i] as Dictionary).duplicate()
		var ct := String(failing_case["type"])
		if ct == "switch_on":
			failing_case["switch_id"] = 77
		elif ct == "switch_off":
			failing_case["switch_id"] = 12
		elif ct == "flag_on":
			failing_case["flag_key"] = "quest.missing"
		elif ct == "flag_off":
			failing_case["flag_key"] = "quest.alpha"
		elif ct == "has_item":
			failing_case["item_id"] = 88
		elif ct == "not_has_item":
			failing_case["item_id"] = 2
		elif ct == "hero_in_party":
			failing_case["hero_id"] = 2
		elif ct == "hero_not_in_party":
			failing_case["hero_id"] = 1
		elif ct == "gold_gte":
			failing_case["amount"] = 999
		elif ct == "gold_lt":
			failing_case["amount"] = 100
		elif ct == "party_size_eq":
			failing_case["count"] = 3
		elif ct == "party_size_ne":
			failing_case["count"] = 1
		elif ct == "system_flag_on":
			failing_case["flag"] = 0
		elif ct == "system_flag_off":
			failing_case["flag"] = 9
		_assert(not EventDirector.eval_page_conditions({"conditions": [ec_scr.call("from_dict", failing_case)]}), "typed failing condition: " + ct)
		_assert(not EventDirector.eval_page_conditions({"conditions": [failing_case]}), "legacy failing condition: " + ct)

	# 3. EventInspectorDock formats EventCondition + flag_on/flag_off
	var dock_scr := ResourceLoader.load("res://addons/shinbun_runtime/editor/EventInspectorDock.gd") as GDScript
	var dock: Control = dock_scr.new() as Control
	var bb := String(dock.call("_format_conditions_bbcode", [
		ec_scr.call("from_dict", {"type": "flag_on", "flag_key": "quest.alpha"}),
		ec_scr.call("from_dict", {"type": "flag_off", "flag_key": "quest.beta"}),
	], 0, 1))
	_assert(bb.contains('Flag "quest.alpha" == ON') and bb.contains('Flag "quest.beta" == OFF'), "Dock formats EventCondition flag_on/flag_off: " + bb)
	dock.free()

	# 4. Load emitted map scene & verify grid-snap metadata + snap helpers + typed EventConditions
	var map_ps := ResourceLoader.load("res://scenes/maps/Map_01_Square.tscn") as PackedScene
	_assert(map_ps != null, "Map_01_Square.tscn loaded")
	var map_node := map_ps.instantiate() as Node2D
	add_child(map_node)
	_assert(map_node.has_meta("shinbun_grid_step") and map_node.get_meta("shinbun_grid_step") == Vector2i(24, 24), "Map has 24x24 shinbun_grid_step metadata")
	_assert(map_node.has_meta("shinbun_grid_snap") and bool(map_node.get_meta("shinbun_grid_snap")) == true, "Map has shinbun_grid_snap = true metadata")

	var ez_scr := ResourceLoader.load("res://addons/shinbun_runtime/nodes/EncounterZone2D.gd") as GDScript
	_assert(ShinbunEvent.snap_position_to_grid(Vector2(25.0, 47.0)) == Vector2(24.0, 48.0), "ShinbunEvent.snap_position_to_grid snaps to 24x24")
	_assert(ez_scr.call("snap_position_to_grid", Vector2(13.0, 35.0), Vector2i(24, 24)) == Vector2(24.0, 24.0), "EncounterZone2D.snap_position_to_grid snaps to 24x24")

	var warp_node := map_node.get_node("Events/Ev_000_ID001") as Area2D
	var chest_node := map_node.get_node("Events/Ev_001_ID002") as Area2D
	var npc_node := map_node.get_node("Events/Ev_002_ID003") as Area2D
	var shop_node := map_node.get_node("Events/Ev_003_ID004") as Area2D
	var inn_node := map_node.get_node("Events/Ev_004_ID005") as Area2D
	var save_node := map_node.get_node("Events/Ev_005_ID006") as Area2D
	var gen_node := map_node.get_node("Events/Ev_006_ID007") as Area2D

	var chest_closed_c: Array = chest_node.get("closed_conditions")
	_assert(chest_closed_c.size() == 1 and chest_closed_c[0].get("item") != null and int(chest_closed_c[0].get("item").get("id")) == 2, "TreasureChest closed_conditions linked ItemData #2")
	var chest_opened_c: Array = chest_node.get("opened_extra_conditions")
	_assert(chest_opened_c.size() == 1 and String(chest_opened_c[0].get("flag_key")) == "quest.chest_seen", "TreasureChest opened_extra_conditions kept flag_on")
	var npc_c: Array = npc_node.get("conditions")
	_assert(npc_c.size() == 1 and npc_c[0].get("hero") != null and int(npc_c[0].get("hero").get("id")) == 1, "SimpleNPC conditions linked HeroData #1")
	var gen_pages: Array = gen_node.get("pages")
	var gen_p0_c: Array = gen_pages[0].get("conditions")
	_assert(gen_p0_c.size() == 2 and gen_p0_c[0].get("item") != null and gen_p0_c[1].get("hero") != null, "Generic ShinbunEventPage conditions linked ItemData & HeroData")

	# 5. Named flag_key exports, summary lines, and referenced flag reporting
	# Register a synthetic flag definition mapping key -> legacy switch #25 and treasure #33
	var fdef_scr := ResourceLoader.load("res://addons/shinbun_runtime/resources/FlagDefinition.gd") as GDScript
	var fdef_sw: Resource = fdef_scr.new() as Resource
	fdef_sw.set("key", "quest.reg_switch")
	fdef_sw.set("id", 25)
	fdef_sw.set("flag_namespace", "switch")
	var fdef_tr: Resource = fdef_scr.new() as Resource
	fdef_tr.set("key", "treasure.reg_tr")
	fdef_tr.set("id", 33)
	fdef_tr.set("flag_namespace", "treasure")
	var freg: Resource = GameRegistry.flag_registry
	if freg != null:
		var flags_arr: Array = freg.get("flags")
		flags_arr.append(fdef_sw)
		flags_arr.append(fdef_tr)
		freg.set("flags", flags_arr)
		freg.call("invalidate_cache")

	warp_node.set("set_flag_key", "quest.reg_switch")
	warp_node.set("clear_flag_key", "custom.cleared")
	chest_node.set("set_flag_key", "treasure.reg_tr")
	chest_node.set("clear_flag_key", "custom.chest_clear")
	npc_node.set("set_flag_key", "custom.npc_talked")
	npc_node.set("clear_flag_key", "custom.npc_clear")
	shop_node.set("set_flag_key", "custom.shop_visited")
	shop_node.set("clear_flag_key", "custom.shop_clear")
	inn_node.set("set_flag_key", "custom.inn_visited")
	inn_node.set("clear_flag_key", "custom.inn_clear")
	save_node.set("set_flag_key", "custom.save_used")
	save_node.set("clear_flag_key", "custom.save_clear")

	# Clear flags before checking execution
	GameRegistry.set_switch(25, false)
	GameRegistry.set_flag("custom.cleared", true)
	GameRegistry.set_treasure_switch(33, false)
	GameRegistry.set_flag("custom.chest_clear", true)
	GameRegistry.set_flag("custom.npc_talked", false)
	GameRegistry.set_flag("custom.npc_clear", true)
	GameRegistry.set_flag("custom.shop_visited", false)
	GameRegistry.set_flag("custom.shop_clear", true)
	GameRegistry.set_flag("custom.inn_visited", false)
	GameRegistry.set_flag("custom.inn_clear", true)
	GameRegistry.set_flag("custom.save_used", false)
	GameRegistry.set_flag("custom.save_clear", true)

	for pair in [
		[warp_node, 0, "quest.reg_switch", "custom.cleared"],
		[chest_node, 1, "treasure.reg_tr", "custom.chest_clear"],
		[npc_node, 0, "custom.npc_talked", "custom.npc_clear"],
		[shop_node, 0, "custom.shop_visited", "custom.shop_clear"],
		[inn_node, 0, "custom.inn_visited", "custom.inn_clear"],
		[save_node, 0, "custom.save_used", "custom.save_clear"],
	]:
		var lines: Array = (pair[0] as Node).call("get_inspector_summary_lines", int(pair[1]))
		var joined := "\n".join(lines)
		_assert(joined.contains('Flag "%s" = ON' % String(pair[2])), "Summary missing ON flag for " + String((pair[0] as Node).name))
		_assert(joined.contains('Flag "%s" = OFF' % String(pair[3])), "Summary missing OFF flag for " + String((pair[0] as Node).name))

	var warp_refs: Dictionary = warp_node.call("get_referenced_switches")
	_assert((warp_refs.get("flag_keys", []) as Array).has("quest.reg_switch"), "WarpDoor flag_keys includes quest.reg_switch")
	_assert((warp_refs.get("switches", []) as Array).has(25), "WarpDoor resolved quest.reg_switch -> switch #25")
	var chest_refs: Dictionary = chest_node.call("get_referenced_switches")
	_assert((chest_refs.get("treasure_switches", []) as Array).has(33), "TreasureChest resolved treasure.reg_tr -> treasure #33")

	EventDirector.bind_map(map_node)
	var map_refs := EventDirector.get_current_map_referenced_switches(Vector2i(2, 2))
	var map_fks: Array = map_refs.get("flag_keys", [])
	_assert(map_fks.has("quest.reg_switch") and map_fks.has("custom.npc_talked") and map_fks.has("quest.chest_seen"), "EventDirector referenced flag_keys collected: " + str(map_fks))
	_assert((map_refs.get("switches", []) as Array).has(25), "EventDirector resolved registered switch #25 from flag_key")
	_assert((map_refs.get("treasure_switches", []) as Array).has(33), "EventDirector resolved registered treasure #33 from flag_key")

	# 6. Native signals on all 6 reusable events + ShinbunEvent
	var log_events: Array[String] = []

	# 6a. ShinbunEvent via EventDirector.execute_event_index
	gen_node.connect("event_triggered", func(p_idx: int): log_events.append("gen_trig:%d" % p_idx))
	gen_node.connect("event_finished", func(p_idx: int): log_events.append("gen_fin:%d" % p_idx))
	EventDirector.execute_event_index(6)
	for _i in range(10):
		await get_tree().process_frame
		if not EventDirector.is_busy():
			break
	_assert(log_events.has("gen_trig:1") and log_events.has("gen_fin:1"), "ShinbunEvent triggered/finished fired via execute_event_index: " + str(log_events))

	# 6b. ShinbunEvent via EventDirector.call_map_event
	log_events.clear()
	await EventDirector.call_map_event(7, 1)
	_assert(log_events == ["gen_trig:1", "gen_fin:1"], "ShinbunEvent triggered/finished fired via call_map_event: " + str(log_events))

	# 6c. ShinbunEvent unbound node via EventDirector.execute_event_node
	var unbound_npc := (ResourceLoader.load("res://addons/shinbun_runtime/scenes/events/SimpleNPC.tscn") as PackedScene).instantiate() as Area2D
	unbound_npc.set("dialogue_lines", PackedStringArray(["Hello!"]))
	add_child(unbound_npc)
	log_events.clear()
	unbound_npc.connect("event_triggered", func(p_idx: int): log_events.append("ub_trig:%d" % p_idx))
	unbound_npc.connect("event_finished", func(p_idx: int): log_events.append("ub_fin:%d" % p_idx))
	unbound_npc.connect("talked", func(lines: PackedStringArray): log_events.append("ub_talked:%d" % lines.size()))
	var ub_done := [false]
	var _run_ub := func():
		await EventDirector.execute_event_node(unbound_npc)
		ub_done[0] = true
	_run_ub.call()
	for _i in range(20):
		await get_tree().process_frame
		if bool(MenuStack.get("_dialogue_open")):
			MenuStack.message_dismissed.emit()
		if ub_done[0]:
			break
	_assert(log_events == ["ub_trig:0", "ub_talked:1", "ub_fin:0"], "Unbound execute_event_node fired triggered/talked/finished: " + str(log_events))
	unbound_npc.queue_free()

	# 6d. SimpleNPC bound execution + flag_key
	var npc_talked_box: Array = []
	npc_node.connect("talked", func(lines: PackedStringArray): npc_talked_box.append(lines))
	var npc_done := [false]
	var _run_npc := func():
		await npc_node.call("execute_page", 0, map_node)
		npc_done[0] = true
	_run_npc.call()
	for _i in range(20):
		await get_tree().process_frame
		if bool(MenuStack.get("_dialogue_open")):
			MenuStack.message_dismissed.emit()
		if npc_done[0]:
			break
	_assert(
		npc_talked_box.size() == 1
		and (npc_talked_box[0] as PackedStringArray).size() == 1
		and String((npc_talked_box[0] as PackedStringArray)[0]).contains("Greetings!"),
		"SimpleNPC talked signal fired with lines: " + str(npc_talked_box)
	)
	_assert(GameRegistry.get_flag("custom.npc_talked") == true and GameRegistry.get_flag("custom.npc_clear") == false, "SimpleNPC executed set/clear_flag_key")

	# 6e. TreasureChest opened signal + flag_key
	var chest_got := [null, -1]
	chest_node.connect("opened", func(r_item: Resource, r_gold: int):
		chest_got[0] = r_item
		chest_got[1] = r_gold
	)
	var tr_done := [false]
	var _run_tr := func():
		await chest_node.call("execute_page", 1, map_node)
		tr_done[0] = true
	_run_tr.call()
	for _i in range(20):
		await get_tree().process_frame
		if bool(MenuStack.get("_dialogue_open")):
			MenuStack.message_dismissed.emit()
		if tr_done[0]:
			break
	_assert(chest_got[0] != null and int((chest_got[0] as Resource).get("id")) == 1 and int(chest_got[1]) == 50, "TreasureChest opened signal fired with ItemData #1 and 50 gold")
	_assert(GameRegistry.get_treasure_switch(33) == true and GameRegistry.get_flag("custom.chest_clear") == false, "TreasureChest executed set/clear_flag_key")

	# 6f. ShopEvent shop_opened / shop_closed + flag_key
	var shop_log: Array[String] = []
	shop_node.connect("shop_opened", func(mode: String): shop_log.append("open:" + mode))
	shop_node.connect("shop_closed", func(mode: String): shop_log.append("close:" + mode))
	var sh_done := [false]
	var _run_sh := func():
		await shop_node.call("execute_page", 0, map_node)
		sh_done[0] = true
	_run_sh.call()
	for _i in range(10):
		await get_tree().process_frame
		if String(MenuStack.get("_mode")) == "shop":
			MenuStack.modal_closed.emit()
		if sh_done[0]:
			break
	_assert(shop_log == ["open:item", "close:item"], "ShopEvent opened/closed signals fired in order: " + str(shop_log))
	_assert(GameRegistry.get_flag("custom.shop_visited") == true and GameRegistry.get_flag("custom.shop_clear") == false, "ShopEvent executed set/clear_flag_key")

	# 6g. InnEvent rested signal (fires on confirm, NOT on decline) + flag_key
	var inn_costs: Array[int] = []
	inn_node.connect("rested", func(c: int): inn_costs.append(c))
	GameRegistry.currency = 100
	var inn_done := [false]
	var _run_inn_yes := func():
		await inn_node.call("execute_page", 0, map_node)
		inn_done[0] = true
	_run_inn_yes.call()
	for _i in range(10):
		await get_tree().process_frame
		if String(MenuStack.get("_mode")) == "inn":
			var ev_ok := InputEventAction.new()
			ev_ok.action = "ui_accept"
			ev_ok.pressed = true
			MenuStack.call("_handle_inn_input", ev_ok)
		if inn_done[0]:
			break
	_assert(inn_costs == [25], "InnEvent rested signal fired with cost 25 when confirmed: " + str(inn_costs))
	_assert(GameRegistry.get_flag("custom.inn_visited") == true and GameRegistry.get_flag("custom.inn_clear") == false, "InnEvent executed set/clear_flag_key")

	inn_done[0] = false
	var _run_inn_no := func():
		await inn_node.call("execute_page", 0, map_node)
		inn_done[0] = true
	_run_inn_no.call()
	for _i in range(10):
		await get_tree().process_frame
		if String(MenuStack.get("_mode")) == "inn":
			var ev_cancel := InputEventAction.new()
			ev_cancel.action = "ui_cancel"
			ev_cancel.pressed = true
			MenuStack.call("_handle_inn_input", ev_cancel)
		if inn_done[0]:
			break
	_assert(inn_costs == [25], "InnEvent rested signal did NOT fire when cancelled: " + str(inn_costs))

	# 6h. SavePoint save_menu_opened / save_menu_closed + flag_key
	var prev_save_handler: Variant = MenuStack.custom_save_load_handler
	MenuStack.clear_custom_save_load_handler()
	var sp_log: Array[String] = []
	save_node.connect("save_menu_opened", func(): sp_log.append("open"))
	save_node.connect("save_menu_closed", func(): sp_log.append("close"))
	var sp_done := [false]
	var _run_sp := func():
		await save_node.call("execute_page", 0, map_node)
		sp_done[0] = true
	_run_sp.call()
	for _i in range(25):
		await get_tree().process_frame
		if bool(MenuStack.get("_slot_picker_active")):
			MenuStack.set("_slot_picker_active", false)
			MenuStack.modal_closed.emit()
		if sp_done[0]:
			break
	MenuStack.set_custom_save_load_handler(prev_save_handler)
	_assert(sp_log == ["open", "close"], "SavePoint opened/closed signals fired in order: " + str(sp_log))
	_assert(GameRegistry.get_flag("custom.save_used") == true and GameRegistry.get_flag("custom.save_clear") == false, "SavePoint executed set/clear_flag_key")

	# 6i. WarpDoor warped signal (map warp & field warp) + flag_key
	var warp_log: Array = []
	warp_node.connect("warped", func(dest_id: int, tile: Vector2i, is_field: bool):
		warp_log.append([dest_id, tile, is_field])
	)
	await warp_node.call("execute_page", 0, map_node)
	_assert(warp_log.size() == 1 and int(warp_log[0][0]) == 2 and warp_log[0][1] == Vector2i(3, 4) and bool(warp_log[0][2]) == false, "WarpDoor warped signal fired for map warp: " + str(warp_log))
	_assert(GameRegistry.get_switch(25) == true and GameRegistry.get_flag("custom.cleared") == false, "WarpDoor executed set/clear_flag_key")

	var field_warp := (ResourceLoader.load("res://addons/shinbun_runtime/scenes/events/WarpDoor.tscn") as PackedScene).instantiate() as Area2D
	field_warp.set("is_field_warp", true)
	field_warp.set("field_id", 1)
	field_warp.set("town_idx", 0)
	field_warp.set("target_tile", Vector2i(5, 6))
	add_child(field_warp)
	var fw_log: Array = []
	field_warp.connect("warped", func(dest_id: int, tile: Vector2i, is_field: bool):
		fw_log.append([dest_id, tile, is_field])
	)
	await field_warp.call("execute_page", 0, map_node)
	_assert(fw_log.size() == 1 and int(fw_log[0][0]) == 1 and fw_log[0][1] == Vector2i(5, 6) and bool(fw_log[0][2]) == true, "WarpDoor warped signal fired for field warp: " + str(fw_log))

	field_warp.queue_free()
	map_node.queue_free()
	await get_tree().process_frame

	if _failed:
		get_tree().quit(1)
		return
	print("PHASE5_VERIFY_OK")
	get_tree().quit(0)
'''


class TestEventErgonomics(unittest.TestCase):
    def test_all_11_icons_valid_and_attached(self) -> None:
        self.assertEqual(len(EXPECTED_ICON_BINDINGS), 11)
        icon_rx = re.compile(r'^@icon\("([^"]+)"\)', re.MULTILINE)
        for rel_script, expected_res in sorted(EXPECTED_ICON_BINDINGS.items()):
            script_path = ADDON_DIR / rel_script
            self.assertTrue(script_path.exists(), f"Missing script: {script_path}")
            text = script_path.read_text(encoding="utf-8")
            m = icon_rx.search(text)
            self.assertIsNotNone(m, f"Missing @icon annotation in {rel_script}")
            self.assertEqual(m.group(1), expected_res, f"Unexpected @icon path in {rel_script}")

            svg_rel = expected_res.replace("res://addons/shinbun_runtime/", "")
            svg_path = ADDON_DIR / svg_rel
            self.assertTrue(svg_path.exists(), f"Missing SVG icon: {svg_path}")
            tree = ET.fromstring(svg_path.read_text(encoding="utf-8"))
            self.assertTrue(tree.tag.endswith("svg"), f"Root tag is not svg in {svg_rel}")
            self.assertEqual(tree.attrib.get("width"), "16", f"Expected width=16 in {svg_rel}")
            self.assertEqual(tree.attrib.get("height"), "16", f"Expected height=16 in {svg_rel}")

    def test_emit_event_conditions_grid_snap_icons_and_determinism(self) -> None:
        system_json, maps_payloads = _sample_phase5_data()
        with tempfile.TemporaryDirectory() as tmp:
            out1 = Path(tmp) / "run1"
            out2 = Path(tmp) / "run2"
            emit_godot_project(out1, RUNTIME_DIR, system_json, maps_payloads, {})
            emit_godot_project(out2, RUNTIME_DIR, system_json, maps_payloads, {})

            self.assertEqual(_tree_hashes(out1), _tree_hashes(out2))

            for expected_res in EXPECTED_ICON_BINDINGS.values():
                svg_rel = expected_res.replace("res://", "")
                self.assertTrue((out1 / svg_rel).exists(), f"Emitted project missing {svg_rel}")

            map_tscn = (out1 / "scenes" / "maps" / "Map_01_Square.tscn").read_text(encoding="utf-8")
            self.assertIn("metadata/shinbun_grid_step = Vector2i(24, 24)", map_tscn)
            self.assertIn("metadata/shinbun_grid_snap = true", map_tscn)
            self.assertIn('path="res://addons/shinbun_runtime/resources/EventCondition.gd" id="ev_cond_cls"', map_tscn)
            self.assertIn('id="EventCond_000_p0_c0"', map_tscn)
            self.assertIn('id="EventCond_001_closed_c0"', map_tscn)
            self.assertIn('id="EventCond_001_opened_c0"', map_tscn)
            self.assertIn('id="EventCond_006_p0_c0"', map_tscn)
            self.assertIn('item = ExtResource("item_002")', map_tscn)
            self.assertIn('hero = ExtResource("hero_001")', map_tscn)
            self.assertIn('hero = ExtResource("hero_002")', map_tscn)

            # EventCondition sub-resources must precede ShinbunEventPage sub-resources
            self.assertLess(map_tscn.index('id="EventCond_006_p0_c0"'), map_tscn.index('id="EventPage_006_p0"'))

    def test_headless_phase5_runtime_and_signals(self) -> None:
        godot_bin = shutil.which("godot")
        if not godot_bin:
            self.skipTest("godot executable not found in PATH")
        system_json, maps_payloads = _sample_phase5_data()
        with tempfile.TemporaryDirectory() as tmp:
            out_dir = Path(tmp) / "proj"
            emit_godot_project(out_dir, RUNTIME_DIR, system_json, maps_payloads, {})

            verify_gd = out_dir / "_verify_phase5.gd"
            verify_gd.write_text(VERIFY_PHASE5_GD, encoding="utf-8")
            verify_tscn = out_dir / "_verify_phase5.tscn"
            verify_tscn.write_text(
                '[gd_scene load_steps=2 format=3]\n\n'
                '[ext_resource type="Script" path="res://_verify_phase5.gd" id="1_v"]\n\n'
                '[node name="VerifyPhase5" type="Node"]\n'
                'script = ExtResource("1_v")\n',
                encoding="utf-8",
            )

            env = os.environ.copy()
            env.setdefault("DISPLAY", "")
            imp = subprocess.run(
                [godot_bin, "--headless", "--path", str(out_dir), "--import", "--quit"],
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True,
                timeout=120,
                env=env,
            )
            self.assertEqual(imp.returncode, 0, f"Godot import failed:\n{imp.stdout}\n{imp.stderr}")

            res = subprocess.run(
                [godot_bin, "--headless", "--path", str(out_dir), "res://_verify_phase5.tscn", "--quit-after", "300"],
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True,
                timeout=60,
                env=env,
            )
            combined = f"{res.stdout}\n{res.stderr}"
            self.assertEqual(res.returncode, 0, f"Godot verification failed:\n{combined}")
            self.assertIn("PHASE5_VERIFY_OK", res.stdout, f"Missing ok marker:\n{combined}")
            self.assertNotIn("PHASE5_FAIL:", combined, f"Assertion failure detected:\n{combined}")
            self.assertNotIn("SCRIPT ERROR", combined, f"Script error detected:\n{combined}")
            self.assertNotIn("Parse Error", combined, f"Parse error detected:\n{combined}")


if __name__ == "__main__":
    unittest.main()
