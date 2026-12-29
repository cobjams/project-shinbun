"""Unit and headless Godot 4.3 tests for Phase 1 semantic flag registry and named constants."""

from __future__ import annotations

import hashlib
import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path
from typing import Dict

from converter.mcr_transcoder.godot_emitter import emit_godot_project
from converter.mcr_transcoder.semantic_analyzer import (
    analyze_semantics,
    build_constant_table,
    sanitize_const_name,
)

ROOT = Path(__file__).resolve().parent.parent.parent
RUNTIME_DIR = ROOT / "runtime"


def _tree_hashes(root: Path) -> Dict[str, str]:
    out: Dict[str, str] = {}
    for p in sorted(root.rglob("*")):
        if p.is_dir() or ".godot" in p.parts:
            continue
        rel = p.relative_to(root).as_posix()
        out[rel] = hashlib.sha256(p.read_bytes()).hexdigest()
    return out


def _sample_system_and_maps():
    system_json = {
        "game_title": "Synthetic Test RPG",
        "engine": "PS1 RPG Maker (USA) [SLUS-00640]",
        "terminology": {"currency": "Coins"},
        "startup": {"map_id": 1, "x": 1, "y": 1, "facing": 2, "initial_party_hero_ids": [1]},
        "heroes": [
            {"id": 1, "name": "Knight", "base_stats": {"hp": 40, "mp": 10}},
            {"id": 2, "name": "1st Scout", "base_stats": {"hp": 30, "mp": 15}},
        ],
        "items": [
            {"id": 1, "name": "Potion"},
            {"id": 2, "name": "Potion"},
            {"id": 3, "name": "Potion 2"},
            {"id": 4, "name": "match"},
            {"id": 5, "name": "Iron Key"},
            {"id": 6, "name": "!!!"},
        ],
        "monsters": [
            {"id": 1, "name": "Slime"},
        ],
        "magics": [
            {"id": 1, "name": "Spark"},
        ],
        "classes": [
            {"id": 1, "name": "Vanguard", "req_switch_id": 0},
            {"id": 2, "name": "Paladin", "req_switch_id": 40},
        ],
        "field_maps": [
            {
                "field_id": 1,
                "name": "Overworld",
                "towns": [
                    {"town_idx": 0, "name": "Harbor", "appear_switch": 0},
                    {"town_idx": 1, "name": "Citadel", "appear_switch": 50},
                ],
                "paths": [
                    {"appear_switch": 51, "move_switch": 52, "town_a": 0, "town_b": 1, "flags": 0},
                    {"appear_switch": 0, "move_switch": 0, "town_a": 0, "town_b": 1, "flags": 0},
                ],
            }
        ],
        "map_directory": [
            {"map_id": 1, "name": "Harbor Town", "width": 10, "height": 10},
            {"map_id": 2, "name": "North Cave", "width": 10, "height": 10},
        ],
    }

    maps_payloads = {
        1: {
            "map_id": 1,
            "name": "Harbor Town",
            "width": 10,
            "height": 10,
            "bgm_id": 1,
            "layer1": [[0] * 10 for _ in range(10)],
            "layer2": [[-1] * 10 for _ in range(10)],
            "layer2_above": [[0] * 10 for _ in range(10)],
            "intro_event": [
                {
                    "page_index": 0,
                    "conditions": [{"type": "switch_on", "switch_id": 10}],
                    "commands": [{"op": "SET_SWITCH", "switch_id": 11}],
                }
            ],
            "events": [
                {
                    "event_id": 1,
                    "x": 2,
                    "y": 3,
                    "is_treasure": False,
                    "pages": [
                        {
                            "page_index": 0,
                            "conditions": [{"type": "switch_off", "switch_id": 12}],
                            "commands": [
                                {"op": "SET_SWITCH", "switch_id": 12},
                                {"op": "GIVE_ITEM", "item_id": 5},
                                {"op": "TAKE_ITEM", "item_id": 999},  # unmapped fallback
                                {"op": "ADD_PARTY", "hero_id": 2},
                                {"op": "REMOVE_PARTY", "hero_id": 2},
                                {"op": "LEARN_MAGIC", "hero_id": 1, "magic_id": 1},
                                {"op": "CHANGE_SKILL", "hero_id": 1, "skill_id": 2},
                                {"op": "TELEPORT", "map_id": 2, "x": 4, "y": 5, "transition": 0},
                            ],
                        }
                    ],
                },
                {
                    "event_id": 2,
                    "x": 4,
                    "y": 4,
                    "is_treasure": True,
                    "pages": [
                        {
                            "page_index": 0,
                            "conditions": [{"type": "switch_off", "switch_id": 12}],
                            "commands": [
                                {"op": "GIVE_ITEM", "item_id": 1},
                                {"op": "TELEPORT", "is_field": True, "field_id": 1, "town_idx": 0, "transition": 0},
                            ],
                        }
                    ],
                },
                {
                    "event_id": 3,
                    "x": 5,
                    "y": 5,
                    "is_treasure": False,
                    "pages": [
                        {
                            "page_index": 0,
                            "conditions": [{"type": "switch_on", "switch_id": 20}],
                            "commands": [
                                {"op": "SET_SWITCH_RANGE", "start_id": 30, "end_id": 31},
                            ],
                        }
                    ],
                },
                {
                    "event_id": 4,
                    "x": 6,
                    "y": 5,
                    "is_treasure": False,
                    "pages": [
                        {
                            "page_index": 0,
                            "conditions": [{"type": "switch_on", "switch_id": 20}],
                            "commands": [
                                {"op": "SET_SWITCH_RANGE", "start_id": 25, "end_id": 27},
                            ],
                        }
                    ],
                },
                {
                    "event_id": 5,
                    "x": 7,
                    "y": 5,
                    "is_treasure": False,
                    "pages": [
                        {
                            "page_index": 0,
                            "conditions": [{"type": "switch_on", "switch_id": 26}],
                            "commands": [{"op": "SET_SWITCH", "switch_id": 60}],
                        }
                    ],
                },
            ],
        },
        2: {
            "map_id": 2,
            "name": "North Cave",
            "width": 10,
            "height": 10,
            "bgm_id": 2,
            "layer1": [[0] * 10 for _ in range(10)],
            "layer2": [[-1] * 10 for _ in range(10)],
            "layer2_above": [[0] * 10 for _ in range(10)],
            "intro_event": [],
            "events": [
                {
                    "event_id": 1,
                    "x": 1,
                    "y": 1,
                    "is_treasure": False,
                    "pages": [
                        {
                            "page_index": 0,
                            "conditions": [{"type": "switch_on", "switch_id": 60}],
                            "commands": [
                                {"op": "CLEAR_SWITCH", "switch_id": 60},
                                {"op": "CLEAR_SWITCH_RANGE", "start_id": 30, "end_id": 31},
                            ],
                        }
                    ],
                }
            ],
        },
    }
    return system_json, maps_payloads


VERIFY_RUNTIME_NO_REGISTRY_GD = r'''extends Node

func _ready() -> void:
	call_deferred("_run")

func _assert(cond: bool, msg: String) -> void:
	if not cond:
		printerr("NO_REG_FAIL: " + msg)
		get_tree().quit(1)

func _run() -> void:
	_assert(GameRegistry.flag_registry == null, "Runtime demo starts without flag_registry.tres")
	var events: Array = []
	var cb := func(k: String, v: bool) -> void: events.append([k, v])
	GameRegistry.flag_changed.connect(cb)

	GameRegistry.set_flag("story.custom_alpha", true)
	GameRegistry.set_flag("story.custom_alpha", true)
	_assert(GameRegistry.get_flag("story.custom_alpha") == true, "Custom flag set true")
	_assert(events.size() == 1 and events[0][0] == "story.custom_alpha" and events[0][1] == true, "flag_changed emitted once for custom flag")

	_assert(GameRegistry.save_game(0, Vector2i(1, 2), 2, true), "Save succeeded")
	GameRegistry.reset_for_new_game()
	_assert(GameRegistry.get_flag("story.custom_alpha") == false, "reset_for_new_game clears custom_flags")
	GameRegistry.load_game(0)
	_assert(GameRegistry.get_flag("story.custom_alpha") == true, "load_game restores custom_flags")

	# Legacy save lacking custom_flags key
	var sp := GameRegistry.get_save_path(1)
	var wf := FileAccess.open(sp, FileAccess.WRITE)
	wf.store_string('{"save_version":1,"map_id":1,"x":0,"y":0,"switches":{"5":true},"treasure_switches":{"2":true}}')
	wf.close()
	GameRegistry.load_game(1)
	_assert(GameRegistry.get_switch(5) == true, "Legacy save restores switch")
	_assert(GameRegistry.get_treasure_switch(2) == true, "Legacy save restores treasure switch")
	_assert(GameRegistry.custom_flags.is_empty(), "Legacy save without custom_flags clears custom_flags cleanly")

	GameRegistry.delete_save_slot(0)
	GameRegistry.delete_save_slot(1)
	print("NO_REG_VERIFY_OK")
	get_tree().quit(0)
'''


VERIFY_EMITTED_PROJECT_GD = r'''extends Node

func _ready() -> void:
	call_deferred("_run")

func _assert(cond: bool, msg: String) -> void:
	if not cond:
		printerr("EMITTED_FAIL: " + msg)
		get_tree().quit(1)

func _run() -> void:
	await get_tree().process_frame
	GameRegistry.load_system_database("res://resources/system_database.tres")
	_assert(GameRegistry.flag_registry != null, "flag_registry.tres auto-loaded")
	var def_ev := GameRegistry.get_flag_definition(12, false)
	var def_tr := GameRegistry.get_flag_definition(12, true)
	_assert(def_ev != null and String(def_ev.get("scope")) == "event_local", "Switch 12 classified event_local")
	_assert(def_tr != null and String(def_tr.get("scope")) == "treasure", "Treasure 12 isolated in treasure namespace")
	_assert(String(def_ev.get("key")) != String(def_tr.get("key")), "Switch 12 and Treasure 12 have distinct keys")

	var ev_key := String(def_ev.get("key"))
	var tr_key := String(def_tr.get("key"))
	var seen: Array = []
	var on_fc := func(k: String, v: bool) -> void: seen.append([k, v])
	GameRegistry.flag_changed.connect(on_fc)

	# set_flag routes to switch & emits exactly once
	GameRegistry.set_flag(ev_key, true)
	_assert(GameRegistry.get_switch(12) == true, "set_flag routed to set_switch")
	_assert(GameRegistry.get_treasure_switch(12) == false, "treasure switch remained isolated")
	_assert(seen.size() == 1 and seen[0][0] == ev_key and seen[0][1] == true, "Single flag_changed emit on set_flag(switch)")

	# set_flag routes to treasure switch & emits exactly once
	GameRegistry.set_flag(tr_key, true)
	_assert(GameRegistry.get_treasure_switch(12) == true, "set_flag routed to set_treasure_switch")
	_assert(seen.size() == 2 and seen[1][0] == tr_key and seen[1][1] == true, "Single flag_changed emit on set_flag(treasure)")

	# integer mutators emit flag_changed
	GameRegistry.set_switch(12, false)
	_assert(seen.size() == 3 and seen[2][0] == ev_key and seen[2][1] == false, "set_switch emits flag_changed")
	GameRegistry.set_treasure_switch(12, false)
	_assert(seen.size() == 4 and seen[3][0] == tr_key and seen[3][1] == false, "set_treasure_switch emits flag_changed")
	GameRegistry.set_switch_range(25, 27, true)
	_assert(seen.size() == 7, "set_switch_range emits flag_changed for each registered switch in range")

	# custom flag routing
	GameRegistry.set_flag("user.quest_note", true)
	_assert(GameRegistry.get_flag("user.quest_note") == true, "Custom flag supported alongside registry")
	_assert(seen.size() == 8 and seen[7][0] == "user.quest_note", "Custom flag emits flag_changed")

	# Verify GameIds.* resolution in map entry & switch indexes
	GameRegistry.set("_map_entries_cache", {})
	GameRegistry.set("_map_switches_cache", {})
	var entries := GameRegistry.get_map_entry_locations(2)
	var found_45 := false
	for loc in entries:
		if int(loc.get("x", -1)) == 4 and int(loc.get("y", -1)) == 5:
			found_45 = true
	_assert(found_45, "get_map_entry_locations resolved GameIds.Maps.* change_map target")

	var sw_idx := GameRegistry.get_all_map_switches_index()
	var map1_sw: Array = []
	for m in sw_idx.get("maps", []):
		if int(m.get("map_id", 0)) == 1:
			map1_sw = m.get("switches", [])
	_assert(map1_sw.has(12) and map1_sw.has(25) and map1_sw.has(27) and map1_sw.has(60), "get_all_map_switches_index resolved GameIds.Flags.*")

	# Verify EventDirector.get_current_map_referenced_switches resolves GameIds.Flags.*
	var map1_scr := ResourceLoader.load("res://scripts/maps/map_01_Harbor_Town_events.gd") as Script
	_assert(map1_scr != null, "map_01 script loaded")
	var map1_node := Node2D.new()
	map1_node.set_script(map1_scr)
	add_child(map1_node)
	EventDirector.set("_active_map", map1_node)
	EventDirector.set("_event_defs", map1_scr.get_script_constant_map().get("EVENT_DEFS", []))
	var refs := EventDirector.get_current_map_referenced_switches(Vector2i(2, 3))
	var ref_sw: Array = refs.get("switches", [])
	var ref_tr: Array = refs.get("treasure_switches", [])
	_assert(ref_sw.has(12) and ref_sw.has(25) and ref_sw.has(27) and ref_sw.has(60), "EventDirector resolved GameIds.Flags.* switch references")
	_assert(ref_tr.has(12), "EventDirector kept treasure switch 12 isolated")

	# Verify EventInspectorDock displays flag key, scope, description, and resolves GameIds.*
	var dock_scr := ResourceLoader.load("res://addons/shinbun_runtime/editor/EventInspectorDock.gd") as GDScript
	var dock: Control = dock_scr.new() as Control
	dock.call("_ensure_db_loaded", true)
	dock.set("_event_defs", map1_scr.get_script_constant_map().get("EVENT_DEFS", []))
	dock.set("_selected_event_idx", 0)
	dock.set("_selected_is_intro", false)
	var cond_bb := String(dock.call("_format_conditions_bbcode", [{"type": "switch_off", "switch_id": 12}], 0, 1))
	_assert(cond_bb.contains(ev_key) and cond_bb.contains("event_local") and cond_bb.contains("Iron Key"), "EventInspectorDock condition BBCode includes key, scope, description: " + cond_bb)
	var h_sw := String(dock.call("_humanize_line", "GameRegistry.set_switch(GameIds.Flags.MAP_01_EV_001_SW_012, true)"))
	_assert(h_sw.contains("Switch #12") and h_sw.contains(ev_key) and h_sw.contains("event_local"), "EventInspectorDock humanizes GameIds flag line: " + h_sw)
	var h_item := String(dock.call("_humanize_line", "GameRegistry.add_item(GameIds.Items.IRON_KEY, 1)"))
	_assert(h_item.contains("Iron Key (#5)"), "EventInspectorDock resolves GameIds.Items.*: " + h_item)
	dock.free()

	# Verify PlaytestDebugUI includes flag key, scope, and description
	var dbg_ui := MenuStack.get_debug_ui()
	_assert(dbg_ui != null, "PlaytestDebugUI present")
	dbg_ui.set("_switch_tab_idx", 2) # All SW
	var rows: Array = dbg_ui.call("_get_switch_tab_rows")
	var found_row := {}
	for r in rows:
		if int(r.get("id", -1)) == 12 and String(r.get("kind", "")) == "switch":
			found_row = r
			break
	_assert(not found_row.is_empty(), "PlaytestDebugUI All SW contains switch 12")
	_assert(String(found_row.get("label", "")).contains(ev_key) and String(found_row.get("label", "")).contains("event_local"), "PlaytestDebugUI row label displays key and scope")
	_assert(String(found_row.get("flag_desc", "")).contains("Iron Key"), "PlaytestDebugUI row carries description")

	print("EMITTED_VERIFY_OK")
	get_tree().quit(0)
'''


class TestSemanticAnalyzer(unittest.TestCase):
    def test_sanitize_and_constant_table_collisions(self) -> None:
        self.assertEqual(sanitize_const_name("", "ITEM", 7), "ITEM_7")
        self.assertEqual(sanitize_const_name("!!!", "ITEM", 8), "ITEM_8")
        self.assertEqual(sanitize_const_name("1st Shield!", "ITEM", 9), "ITEM_1ST_SHIELD")
        self.assertEqual(sanitize_const_name("match", "ITEM", 4), "MATCH_4")
        self.assertEqual(sanitize_const_name("pi", "ITEM", 5), "PI_5")

        pairs, id_map = build_constant_table(
            [(1, "Potion"), (2, "Potion"), (3, "Potion 2"), (4, "match")],
            "ITEM",
        )
        names = [name for name, _ in pairs]
        self.assertEqual(len(names), len(set(names)))
        self.assertEqual(id_map[1], "POTION_1")
        self.assertEqual(id_map[2], "POTION_2")
        self.assertEqual(id_map[3], "POTION_2_3")
        self.assertEqual(id_map[4], "MATCH_4")

    def test_scopes_all_sources_and_treasure_isolation(self) -> None:
        system_json, maps_payloads = _sample_system_and_maps()
        sem = analyze_semantics(system_json, maps_payloads)
        by_ns_id = {(f["namespace"], f["id"]): f for f in sem["flags"]}

        # Intro-only switches -> map_local
        self.assertEqual(by_ns_id[("switch", 10)]["scope"], "map_local")
        self.assertEqual(by_ns_id[("switch", 10)]["owner_map_id"], 1)
        self.assertEqual(by_ns_id[("switch", 11)]["scope"], "map_local")

        # Event 1 switch 12 vs Event 2 treasure 12 -> isolated namespaces
        ev_sw12 = by_ns_id[("switch", 12)]
        tr_12 = by_ns_id[("treasure", 12)]
        self.assertEqual(ev_sw12["scope"], "event_local")
        self.assertEqual(ev_sw12["owner_map_id"], 1)
        self.assertEqual(ev_sw12["owner_event_id"], 1)
        self.assertEqual(ev_sw12["key"], "map_01.ev_001.sw_012")
        self.assertIn("Iron Key", ev_sw12["description"])
        self.assertEqual(tr_12["scope"], "treasure")
        self.assertEqual(tr_12["owner_map_id"], 1)
        self.assertEqual(tr_12["owner_event_id"], 2)
        self.assertEqual(tr_12["key"], "map_01.ev_002.opened")

        # Multi-event switch on map 1 -> map_local
        self.assertEqual(by_ns_id[("switch", 20)]["scope"], "map_local")
        self.assertEqual(by_ns_id[("switch", 20)]["owner_event_id"], -1)

        # Cross-event switch range (25..27 written by ev 4, 26 read by ev 5) -> all promoted to map_local
        for sid in (25, 26, 27):
            self.assertEqual(by_ns_id[("switch", sid)]["scope"], "map_local")

        # Cross-map range (30..31 written on map 1 and cleared on map 2) -> global
        for sid in (30, 31):
            self.assertEqual(by_ns_id[("switch", sid)]["scope"], "global")

        # Class req_switch_id -> global (0 skipped)
        self.assertNotIn(("switch", 0), by_ns_id)
        self.assertEqual(by_ns_id[("switch", 40)]["scope"], "global")
        self.assertIn("Paladin", by_ns_id[("switch", 40)]["description"])

        # Field map switches -> global (0 skipped)
        for sid in (50, 51, 52):
            self.assertEqual(by_ns_id[("switch", sid)]["scope"], "global")

        # Cross-map switch 60 -> global
        self.assertEqual(by_ns_id[("switch", 60)]["scope"], "global")

        # All 9 constant groups emitted
        self.assertEqual(
            list(sem["constants"].keys()),
            ["Items", "Heroes", "Monsters", "Magics", "Classes", "Maps", "FieldMaps", "Flags", "TreasureFlags"],
        )

    def test_emit_godot_project_and_determinism(self) -> None:
        system_json, maps_payloads = _sample_system_and_maps()
        with tempfile.TemporaryDirectory() as tmp:
            out1 = Path(tmp) / "run1"
            out2 = Path(tmp) / "run2"
            emit_godot_project(out1, RUNTIME_DIR, system_json, maps_payloads, {})
            emit_godot_project(out2, RUNTIME_DIR, system_json, maps_payloads, {})

            self.assertEqual(_tree_hashes(out1), _tree_hashes(out2))
            self.assertTrue((out1 / "resources" / "flag_registry.tres").is_file())
            self.assertTrue((out1 / "scripts" / "game_ids.gd").is_file())

            map1_gd = (out1 / "scripts" / "maps" / "map_01_Harbor_Town_events.gd").read_text(encoding="utf-8")
            self.assertIn("GameRegistry.set_switch(GameIds.Flags.MAP_01_EV_001_SW_012, true)", map1_gd)
            self.assertIn("GameRegistry.set_switch_range(GameIds.Flags.MAP_01_SW_025, GameIds.Flags.MAP_01_SW_027, true)", map1_gd)
            self.assertIn("GameRegistry.add_item(GameIds.Items.IRON_KEY, 1)", map1_gd)
            self.assertIn("GameRegistry.take_item(999, 1)", map1_gd)  # fallback literal
            self.assertIn("GameRegistry.add_hero_by_id(GameIds.Heroes.HERO_1ST_SCOUT)", map1_gd)
            self.assertIn("GameRegistry.remove_party_member(GameIds.Heroes.HERO_1ST_SCOUT)", map1_gd)
            self.assertIn("GameRegistry.learn_magic(GameIds.Heroes.KNIGHT, GameIds.Magics.SPARK)", map1_gd)
            self.assertIn("GameRegistry.change_hero_skill(GameIds.Heroes.KNIGHT, GameIds.Classes.PALADIN)", map1_gd)
            self.assertIn("MapDirector.change_map(GameIds.Maps.NORTH_CAVE, Vector2i(4, 5), 0)", map1_gd)
            self.assertIn("MapDirector.enter_field_map(GameIds.FieldMaps.OVERWORLD, 0, 0)", map1_gd)

    def test_headless_godot_flag_registry_and_game_ids(self) -> None:
        godot_bin = shutil.which("godot") or shutil.which("godot4")
        if not godot_bin:
            self.skipTest("Godot binary not available in PATH")

        env = os.environ.copy()
        env.setdefault("HOME", "/tmp")

        # 1. Runtime without flag_registry.tres
        nr_script = RUNTIME_DIR / "_verify_no_reg.gd"
        nr_scene = RUNTIME_DIR / "_verify_no_reg.tscn"
        try:
            nr_script.write_text(VERIFY_RUNTIME_NO_REGISTRY_GD, encoding="utf-8")
            nr_scene.write_text(
                '[gd_scene load_steps=2 format=3]\n'
                '[ext_resource type="Script" path="res://_verify_no_reg.gd" id="1"]\n'
                '[node name="VerifyNoReg" type="Node"]\n'
                'script = ExtResource("1")\n',
                encoding="utf-8",
            )
            res_nr = subprocess.run(
                [godot_bin, "--headless", "--path", str(RUNTIME_DIR), "res://_verify_no_reg.tscn"],
                capture_output=True,
                text=True,
                timeout=60,
                env=env,
            )
            comb_nr = (res_nr.stdout or "") + "\n" + (res_nr.stderr or "")
            self.assertEqual(res_nr.returncode, 0, comb_nr)
            self.assertIn("NO_REG_VERIFY_OK", comb_nr)
            self.assertNotIn("SCRIPT ERROR:", comb_nr)
            self.assertNotIn("Parse Error:", comb_nr)
        finally:
            nr_script.unlink(missing_ok=True)
            nr_scene.unlink(missing_ok=True)

        # 2. Fresh emitted project with flag_registry.tres + game_ids.gd
        system_json, maps_payloads = _sample_system_and_maps()
        with tempfile.TemporaryDirectory() as tmp:
            proj_dir = Path(tmp) / "proj"
            emit_godot_project(proj_dir, RUNTIME_DIR, system_json, maps_payloads, {})

            # Fresh --quit BEFORE --import must succeed cleanly
            res_fresh = subprocess.run(
                [godot_bin, "--headless", "--path", str(proj_dir), "--quit"],
                capture_output=True,
                text=True,
                timeout=60,
                env=env,
            )
            comb_fresh = (res_fresh.stdout or "") + "\n" + (res_fresh.stderr or "")
            self.assertEqual(res_fresh.returncode, 0, comb_fresh)
            self.assertNotIn("SCRIPT ERROR:", comb_fresh)
            self.assertNotIn("Parse Error:", comb_fresh)

            # Import class cache so GameIds global class resolves inside map scripts
            res_imp = subprocess.run(
                [godot_bin, "--headless", "--path", str(proj_dir), "--import", "--quit"],
                capture_output=True,
                text=True,
                timeout=60,
                env=env,
            )
            comb_imp = (res_imp.stdout or "") + "\n" + (res_imp.stderr or "")
            self.assertEqual(res_imp.returncode, 0, comb_imp)

            em_script = proj_dir / "_verify_emitted.gd"
            em_scene = proj_dir / "_verify_emitted.tscn"
            em_script.write_text(VERIFY_EMITTED_PROJECT_GD, encoding="utf-8")
            em_scene.write_text(
                '[gd_scene load_steps=2 format=3]\n'
                '[ext_resource type="Script" path="res://_verify_emitted.gd" id="1"]\n'
                '[node name="VerifyEmitted" type="Node"]\n'
                'script = ExtResource("1")\n',
                encoding="utf-8",
            )
            res_em = subprocess.run(
                [godot_bin, "--headless", "--path", str(proj_dir), "res://_verify_emitted.tscn", "--quit-after", "300"],
                capture_output=True,
                text=True,
                timeout=60,
                env=env,
            )
            comb_em = (res_em.stdout or "") + "\n" + (res_em.stderr or "")
            self.assertEqual(res_em.returncode, 0, comb_em)
            self.assertIn("EMITTED_VERIFY_OK", comb_em)
            self.assertNotIn("SCRIPT ERROR:", comb_em)
            self.assertNotIn("Parse Error:", comb_em)


if __name__ == "__main__":
    unittest.main()
