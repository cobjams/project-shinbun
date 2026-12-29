"""Unit and headless Godot 4.3 tests for Phase 3 decentralized reusable event scenes."""

from __future__ import annotations

import hashlib
import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path
from typing import Dict

from converter.mcr_transcoder.event_classifier import classify_event, plan_map_events
from converter.mcr_transcoder.godot_emitter import emit_godot_project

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


def _single_page_event(ev_id: int, cmds, trigger_kind: str = "check", trigger_byte: int = 2, x: int = 1, y: int = 1, is_clone: bool = False, master_index: int = -1, conds=None):
    return {
        "event_id": ev_id,
        "x": x,
        "y": y,
        "is_treasure": False,
        "is_overlay": False,
        "is_clone": is_clone,
        "master_index": master_index,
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
                "trigger_kind": trigger_kind,
                "trigger_byte": trigger_byte,
                "trigger_dir_mask": 0,
                "required_item_id": 0,
                "conditions": list(conds or []),
                "commands": list(cmds),
            }
        ],
    }


def _sample_phase3_data():
    system_json = {
        "game_title": "Phase 3 Event Test",
        "engine": "PS1 RPG Maker (USA) [SLUS-00640]",
        "terminology": {"currency": "Gold"},
        "startup": {"map_id": 1, "x": 1, "y": 1, "facing": 2, "initial_party_hero_ids": [1]},
        "heroes": [
            {"id": 1, "name": "Hero", "base_stats": {"hp": 50, "mp": 10}},
        ],
        "classes": [
            {"id": 1, "name": "Fighter", "req_switch_id": 0},
            {"id": 2, "name": "Mage", "req_switch_id": 0},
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
                "name": "World",
                "towns": [{"town_idx": 0, "name": "Town", "dest_map_id": 1, "dest_x": 1, "dest_y": 1}],
                "paths": [],
            }
        ],
        "map_directory": [
            {"map_id": 1, "name": "Village", "width": 12, "height": 10},
            {"map_id": 2, "name": "Dungeon", "width": 12, "height": 10},
        ],
    }

    events_m1 = [
        # 0: WarpDoor (map warp with set/clear switch + sfx)
        _single_page_event(
            1,
            [
                {"op": "SET_SWITCH", "switch_id": 5},
                {"op": "CLEAR_SWITCH", "switch_id": 6},
                {"op": "PLAY_SFX", "sfx_id": 3, "pitch_idx": 12},
                {"op": "TELEPORT", "map_id": 2, "x": 4, "y": 7, "transition": 1},
                {"op": "END"},
            ],
            trigger_kind="touch",
            trigger_byte=1,
            x=2,
            y=2,
        ),
        # 1: TreasureChest (item + gold + switch, sfx before message)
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
                    "conditions": [{"type": "switch_on", "switch_id": 14}],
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
                    "conditions": [],
                    "commands": [
                        {"op": "PLAY_SFX_DEFAULT", "sfx_id": 4},
                        {"op": "MESSAGE", "style": 0, "lines": ["Found a Potion!"]},
                        {"op": "GIVE_ITEM", "item_id": 1},
                        {"op": "CHANGE_GOLD", "amount": 25},
                        {"op": "SET_SWITCH", "switch_id": 15},
                    ],
                },
            ],
        },
        # 2: SimpleNPC
        _single_page_event(
            3,
            [
                {"op": "MESSAGE", "style": 0, "lines": ["Hello traveler."]},
                {"op": "MESSAGE", "style": 0, "lines": ["Safe journeys!"]},
            ],
            x=4,
            y=2,
        ),
        # 3: ShopEvent (skill shop with BGM + greeting + restore_map_bgm)
        _single_page_event(
            4,
            [
                {"op": "PLAY_BGM", "bgm_id": 9},
                {"op": "MESSAGE", "style": 0, "lines": ["Welcome!"]},
                {"op": "SKILL_SHOP", "skill_ids": [1, 2]},
                {"op": "RESTORE_MAP_BGM"},
                {"op": "MESSAGE", "style": 0, "lines": ["Come back soon."]},
            ],
            x=5,
            y=2,
        ),
        # 4: InnEvent
        _single_page_event(
            5,
            [
                {"op": "MESSAGE", "style": 0, "lines": ["Rest here?"]},
                {"op": "INN", "cost": 20},
                {"op": "PLAY_BGM", "bgm_id": 1},
            ],
            x=6,
            y=2,
        ),
        # 5: SavePoint (yes/no with sfx)
        _single_page_event(
            6,
            [
                {"op": "MESSAGE", "style": 0, "lines": ["Save progress?"]},
                {"op": "CHOICE_YES_NO", "branch_indices": [2, 5]},
                {"op": "PLAY_SFX", "sfx_id": 2, "pitch_idx": 10},
                {"op": "SAVE_POINT"},
                {"op": "END_BRANCH"},
            ],
            x=7,
            y=2,
        ),
        # 6: Generic master with 2 pages (page 0 has 0 commands for CALL_EVENT takeover!)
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
                    "initial_facing": 0,
                    "move_type": 6,
                    "fixed_facing": False,
                    "is_ghost": True,
                    "trigger_kind": "none",
                    "trigger_byte": 0,
                    "trigger_dir_mask": 0,
                    "required_item_id": 0,
                    "conditions": [],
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
                    "conditions": [],
                    "commands": [{"op": "SET_SWITCH", "switch_id": 31}],
                },
            ],
        },
        # 7: Generic clone sharing master's page 1 handler (deduplicated!)
        {
            "event_id": 7,
            "x": 9,
            "y": 2,
            "is_treasure": False,
            "is_overlay": False,
            "is_clone": True,
            "master_index": 6,
            "pages": [
                {
                    "page_index": 0,
                    "sprite_type": "none",
                    "sprite_id": 0,
                    "sprite_file": "",
                    "initial_facing": 0,
                    "move_type": 6,
                    "fixed_facing": False,
                    "is_ghost": True,
                    "trigger_kind": "none",
                    "trigger_byte": 0,
                    "trigger_dir_mask": 0,
                    "required_item_id": 0,
                    "conditions": [],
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
                    "conditions": [],
                    "commands": [{"op": "SET_SWITCH", "switch_id": 31}],
                },
            ],
        },
        # 8: Generic caller that invokes CALL_EVENT on event_id=7 page_num=2 (0-command page 0!)
        _single_page_event(
            8,
            [{"op": "CALL_EVENT", "event_id": 7, "page_num": 2}],
            x=10,
            y=2,
        ),
        # 9: Generic 0-command decorative event (must emit NO function stub)
        _single_page_event(9, [], x=1, y=5, trigger_kind="none", trigger_byte=0),
        # 10: Field warp
        _single_page_event(
            10,
            [{"op": "TELEPORT", "is_field": True, "field_id": 1, "town_idx": 0, "transition": 0}],
            trigger_kind="touch",
            trigger_byte=1,
            x=2,
            y=5,
        ),
        # 11: ShopEvent (item shop linked to ItemData)
        _single_page_event(
            11,
            [{"op": "ITEM_SHOP", "item_ids": [1, 2]}],
            x=3,
            y=5,
        ),
    ]

    maps_payloads = {
        1: {
            "map_id": 1,
            "name": "Village",
            "width": 12,
            "height": 10,
            "bgm_id": 1,
            "layer1": [[0] * 12 for _ in range(10)],
            "layer2": [[-1] * 12 for _ in range(10)],
            "layer2_above": [[0] * 12 for _ in range(10)],
            "intro_event": [],
            "events": events_m1,
        },
        2: {
            "map_id": 2,
            "name": "Dungeon",
            "width": 12,
            "height": 10,
            "bgm_id": 2,
            "layer1": [[0] * 12 for _ in range(10)],
            "layer2": [[-1] * 12 for _ in range(10)],
            "layer2_above": [[0] * 12 for _ in range(10)],
            "intro_event": [],
            "events": [],
        },
    }
    return system_json, maps_payloads


VERIFY_PHASE3_GD = r'''extends Node

var _failed: bool = false

func _ready() -> void:
	call_deferred("_run")

func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failed = true
		printerr("PHASE3_FAIL: " + msg)

func _run() -> void:
	await get_tree().process_frame
	_assert(GameRegistry.load_system_database("res://resources/system_database.tres"), "load_system_database ok")

	var map_ps := ResourceLoader.load("res://scenes/maps/Map_01_Village.tscn") as PackedScene
	_assert(map_ps != null, "Map_01_Village.tscn loaded")
	var map_node := map_ps.instantiate() as Node2D
	add_child(map_node)

	# Rename a node freely before bind_map to confirm name-independent binding
	var warp_node := map_node.get_node("Events/Ev_000_ID001") as Area2D
	warp_node.name = "VillageGateDoor"
	# Drag warp node by +1 tile right (24px) to verify live position -> grid_pos
	warp_node.position = Vector2(72.0, 48.0)

	EventDirector.bind_map(map_node)
	var defs: Array = EventDirector.get("_event_defs")
	_assert(defs.size() == 12, "All 12 events bound from scene tree (got %d)" % defs.size())
	_assert(int((defs[0] as Dictionary).get("x", -1)) == 3 and int((defs[0] as Dictionary).get("y", -1)) == 2, "Dragged WarpDoor resolved live grid_pos (3,2)")

	# Clone lockstep linkage preserved
	var clone_groups: Dictionary = EventDirector.get("_clone_groups")
	_assert(clone_groups.has(6) and (clone_groups[6] as Array).has(7), "Clone lockstep group links master 6 and clone 7")

	# 1. WarpDoor execution sets/clears switches
	_assert(warp_node is WarpDoor, "Ev_000 is WarpDoor")
	await warp_node.call("execute_page", 0, map_node)
	_assert(GameRegistry.get_switch(5) == true and GameRegistry.get_switch(6) == false, "WarpDoor set/clear switches executed")

	# 2. TreasureChest execution flips isolated treasure switch, grants ItemData + gold + switch, switches to opened state
	var tr_node := map_node.get_node("Events/Ev_001_ID002") as Area2D
	_assert(tr_node is TreasureChest, "Ev_001 is TreasureChest")
	_assert(int(tr_node.call("get_resolved_reward_item_id")) == 1, "TreasureChest resolved ItemData reward id=1")
	var gold_before := GameRegistry.currency
	var item_before := GameRegistry.get_item_count(1)
	EventDirector.execute_event_index(1)
	for _t in range(20):
		await get_tree().process_frame
		if bool(MenuStack.get("_dialogue_open")):
			MenuStack.message_dismissed.emit()
		if not EventDirector.is_busy():
			break
	_assert(GameRegistry.get_treasure_switch(14) == true, "TreasureChest flipped isolated treasure switch 14")
	_assert(GameRegistry.get_switch(14) == false, "TreasureChest did not touch normal switch 14")
	_assert(GameRegistry.get_switch(15) == true, "TreasureChest set normal switch 15")
	_assert(GameRegistry.currency == gold_before + 25, "TreasureChest granted +25 gold")
	_assert(GameRegistry.get_item_count(1) == item_before + 1, "TreasureChest granted reward item 1")
	var tr_active := EventDirector.get_active_page(defs[1])
	_assert(int(tr_active.get("page_index", -1)) == 0, "TreasureChest transitioned to opened page 0")

	# 3. Reusable type checks and stock resolution
	var npc_node := map_node.get_node("Events/Ev_002_ID003")
	var skill_shop := map_node.get_node("Events/Ev_003_ID004")
	var inn_node := map_node.get_node("Events/Ev_004_ID005")
	var save_node := map_node.get_node("Events/Ev_005_ID006")
	var item_shop := map_node.get_node("Events/Ev_011_ID011")
	_assert(npc_node is SimpleNPC, "Ev_002 is SimpleNPC")
	_assert(skill_shop is ShopEvent, "Ev_003 is ShopEvent (skill)")
	_assert(inn_node is InnEvent, "Ev_004 is InnEvent")
	_assert(save_node is SavePoint, "Ev_005 is SavePoint")
	_assert(item_shop is ShopEvent, "Ev_011 is ShopEvent (item)")
	var sk_ids: Array = skill_shop.call("get_resolved_stock_ids")
	var it_ids: Array = item_shop.call("get_resolved_stock_ids")
	_assert(sk_ids.size() == 2 and int(sk_ids[0]) == 1 and int(sk_ids[1]) == 2, "Skill ShopEvent resolved ClassData stock IDs")
	_assert(it_ids.size() == 2 and int(it_ids[0]) == 1 and int(it_ids[1]) == 2, "Item ShopEvent resolved ItemData stock IDs")

	# 4. Generic clone executes deduplicated master handler on map script
	EventDirector.execute_event_index(7)
	await get_tree().process_frame
	_assert(GameRegistry.get_switch(31) == true, "Clone event 7 executed deduplicated master handler")

	# 5. CALL_EVENT onto 0-command page 0 applies sprite/state takeover to master AND clone (within active event chain)
	EventDirector.set("_cutscene_depth", 1)
	await EventDirector.call_map_event(7, 2)
	var states: Dictionary = EventDirector.get("_event_states")
	_assert(bool((states[6] as Dictionary).get("ghost_override", false)) == true, "CALL_EVENT 0-cmd takeover set ghost on master")
	_assert(bool((states[7] as Dictionary).get("ghost_override", false)) == true, "CALL_EVENT 0-cmd takeover set ghost on clone")
	EventDirector.set("_cutscene_depth", 0)
	EventDirector.call("_on_event_chain_finished")

	# 6. GameRegistry scans Map_*.tscn for WarpDoor entries and switches/treasure switches
	GameRegistry.set("_map_entries_cache", {})
	var entries := GameRegistry.get_map_entry_locations(2)
	var found_47 := false
	for loc in entries:
		if int(loc.get("x", -1)) == 4 and int(loc.get("y", -1)) == 7:
			found_47 = true
	_assert(found_47, "GameRegistry.get_map_entry_locations resolved WarpDoor target (4,7) from .tscn")

	GameRegistry.set("_map_switches_cache", {})
	var sw_idx := GameRegistry.get_all_map_switches_index()
	var m1_sw: Array = []
	var m1_tr: Array = []
	for m in sw_idx.get("maps", []):
		if int(m.get("map_id", 0)) == 1:
			m1_sw = m.get("switches", [])
			m1_tr = m.get("treasure_switches", [])
	_assert(m1_sw.has(5) and m1_sw.has(6) and m1_sw.has(15) and m1_sw.has(31), "Map switches index found WarpDoor/Treasure/Script switches: " + str(m1_sw))
	_assert(m1_tr.has(14), "Map switches index isolated treasure switch 14: " + str(m1_tr))

	# 7. EventDirector.get_current_map_referenced_switches attributes clone handler distance and node switches
	var refs := EventDirector.get_current_map_referenced_switches(Vector2i(9, 2))
	var ref_sw: Array = refs.get("switches", [])
	var ref_tr: Array = refs.get("treasure_switches", [])
	_assert(ref_sw.has(5) and ref_sw.has(6) and ref_sw.has(15) and ref_sw.has(31), "EventDirector referenced switches include reusable nodes + clone handler")
	_assert(ref_tr.has(14), "EventDirector referenced treasure switches include TreasureChest switch 14")
	var dist_31 := -1
	for re in refs.get("entries", []):
		if String(re.get("kind", "")) == "switch" and int(re.get("id", 0)) == 31:
			dist_31 = int(re.get("min_dist", -1))
	_assert(dist_31 == 0, "Deduplicated clone handler attributed distance 0 to clone at (9,2), got %d" % dist_31)

	# 8. EventInspectorDock lists reusable tags & summary lines without map script handler
	var dock_scr := ResourceLoader.load("res://addons/shinbun_runtime/editor/EventInspectorDock.gd") as GDScript
	var dock: Control = dock_scr.new() as Control
	dock.call("inspect_context", map_node, 0, false)
	var title0 := String((dock.get("_detail_title_label") as Label).text)
	_assert(title0.contains("[WarpDoor]"), "EventInspectorDock displays [WarpDoor] tag: " + title0)
	var tree0 := dock.get("_cmd_tree") as Tree
	_assert(tree0.get_root() != null and tree0.get_root().get_child_count() >= 3, "EventInspectorDock populates WarpDoor summary lines")
	dock.call("inspect_context", map_node, 6, false)
	dock.call("select_page_by_index", 1)
	var tree6 := dock.get("_cmd_tree") as Tree
	_assert(tree6.get_root() != null and tree6.get_root().get_child_count() >= 1, "EventInspectorDock populates generic script lines")
	dock.free()

	if _failed:
		get_tree().quit(1)
		return
	print("PHASE3_VERIFY_OK")
	get_tree().quit(0)
'''


class TestDecentralizedEvents(unittest.TestCase):
    def test_classifier_all_kinds_and_fallbacks(self) -> None:
        # WarpDoor (field warp)
        w = _single_page_event(
            1,
            [{"op": "TELEPORT", "is_field": True, "field_id": 2, "town_idx": 3, "transition": 2}, {"op": "END"}],
            trigger_kind="touch",
        )
        cw = classify_event(w)
        self.assertEqual(cw["kind"], "warp_door")
        self.assertTrue(cw["props"]["is_field_warp"])
        self.assertEqual(cw["props"]["field_id"], 2)
        self.assertEqual(cw["props"]["town_idx"], 3)

        # TreasureChest with SFX after message
        tr = {
            "event_id": 2,
            "is_treasure": True,
            "pages": [
                {"page_index": 0, "conditions": [{"type": "switch_on", "switch_id": 9}], "commands": []},
                {
                    "page_index": 1,
                    "conditions": [],
                    "commands": [
                        {"op": "MESSAGE", "style": 0, "lines": ["Got Gold!"]},
                        {"op": "PLAY_SFX", "sfx_id": 8, "pitch_idx": 11},
                        {"op": "CHANGE_GOLD", "amount": 100},
                    ],
                },
            ],
        }
        ctr = classify_event(tr)
        self.assertEqual(ctr["kind"], "treasure_chest")
        self.assertTrue(ctr["props"]["play_sfx_after_message"])
        self.assertEqual(ctr["props"]["reward_gold"], 100)

        # SimpleNPC single-style passes, mixed styles fall back
        npc_ok = _single_page_event(3, [{"op": "MESSAGE", "style": 4, "lines": ["Banner!"]}])
        self.assertEqual(classify_event(npc_ok)["kind"], "simple_npc")
        npc_mix = _single_page_event(
            4,
            [
                {"op": "MESSAGE", "style": 0, "lines": ["A"]},
                {"op": "MESSAGE", "style": 4, "lines": ["B"]},
            ],
        )
        self.assertEqual(classify_event(npc_mix)["kind"], "generic")

        # Trade shop & Inn
        trade = _single_page_event(5, [{"op": "TRADE_SHOP", "item_ids": [3, 4]}, {"op": "RECALL_BGM"}])
        ctrade = classify_event(trade)
        self.assertEqual(ctrade["kind"], "shop")
        self.assertEqual(ctrade["props"]["shop_mode"], "trade")
        self.assertEqual(ctrade["props"]["exit_bgm_mode"], "recall_bgm")

        inn = _single_page_event(6, [{"op": "INN", "cost": 50}])
        cinn = classify_event(inn)
        self.assertEqual(cinn["kind"], "inn")
        self.assertEqual(cinn["props"]["inn_cost"], 50)

        # Direct SavePoint
        sp_dir = _single_page_event(7, [{"op": "MESSAGE", "style": 0, "lines": ["Saving"]}, {"op": "SAVE_POINT"}])
        csp = classify_event(sp_dir)
        self.assertEqual(csp["kind"], "save_point")
        self.assertFalse(csp["props"]["confirm_yes_no"])

        # Unhandled opcode rejects classification
        unh = _single_page_event(8, [{"op": "OP_0xFE", "opcode": 0xFE, "unhandled": True}, {"op": "TELEPORT", "map_id": 2, "x": 1, "y": 1}])
        self.assertEqual(classify_event(unh)["kind"], "generic")

        # Multi-page non-treasure falls back
        mp = {"event_id": 9, "is_treasure": False, "pages": [{"page_index": 0, "commands": []}, {"page_index": 1, "commands": [{"op": "MESSAGE", "style": 0, "lines": ["Hi"]}]}]}
        self.assertEqual(classify_event(mp)["kind"], "generic")

        # plan_map_events omits 0-command handlers and deduplicates identical clone handlers
        _, maps_payloads = _sample_phase3_data()
        plan = plan_map_events(maps_payloads[1])
        func_names = [fn for fn, _ in plan["event_funcs"]]
        self.assertEqual(func_names, ["run_event_006_id_007_p1", "run_event_008_id_008_p0"])
        self.assertEqual(plan["events"][7]["page_methods"][1], "run_event_006_id_007_p1")
        self.assertEqual(plan["events"][9]["page_methods"][0], "")

    def test_emit_decentralized_scenes_and_determinism(self) -> None:
        system_json, maps_payloads = _sample_phase3_data()
        with tempfile.TemporaryDirectory() as tmp:
            out1 = Path(tmp) / "run1"
            out2 = Path(tmp) / "run2"
            emit_godot_project(out1, RUNTIME_DIR, system_json, maps_payloads, {})
            emit_godot_project(out2, RUNTIME_DIR, system_json, maps_payloads, {})

            self.assertEqual(_tree_hashes(out1), _tree_hashes(out2))

            map_gd = (out1 / "scripts" / "maps" / "map_01_Village_events.gd").read_text(encoding="utf-8")
            self.assertNotIn("EVENT_DEFS", map_gd)
            self.assertNotIn("get_event_defs", map_gd)
            self.assertIn("func run_event_006_id_007_p1()", map_gd)
            self.assertNotIn("func run_event_007_id_007_p1()", map_gd)  # clone deduplicated
            self.assertNotIn("func run_event_009_id_009_p0()", map_gd)  # 0-command stub omitted

            map_tscn = (out1 / "scenes" / "maps" / "Map_01_Village.tscn").read_text(encoding="utf-8")
            for scene_name in ("WarpDoor.tscn", "TreasureChest.tscn", "SimpleNPC.tscn", "ShopEvent.tscn", "InnEvent.tscn", "SavePoint.tscn", "ShinbunEvent.tscn"):
                self.assertIn(scene_name, map_tscn)
            self.assertIn("res://resources/items/item_001_Potion.tres", map_tscn)
            self.assertIn("res://resources/classes/class_001_Fighter.tres", map_tscn)
            self.assertIn('handler_method = "run_event_006_id_007_p1"', map_tscn)

    def test_headless_godot_phase3_events(self) -> None:
        godot_bin = shutil.which("godot") or shutil.which("godot4")
        if not godot_bin:
            self.skipTest("Godot binary not available in PATH")

        env = os.environ.copy()
        env.setdefault("HOME", "/tmp")
        system_json, maps_payloads = _sample_phase3_data()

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

            # Import class cache for class_name type checks
            res_imp = subprocess.run(
                [godot_bin, "--headless", "--path", str(proj_dir), "--import", "--quit"],
                capture_output=True,
                text=True,
                timeout=60,
                env=env,
            )
            comb_imp = (res_imp.stdout or "") + "\n" + (res_imp.stderr or "")
            self.assertEqual(res_imp.returncode, 0, comb_imp)

            v_gd = proj_dir / "_verify_p3.gd"
            v_tscn = proj_dir / "_verify_p3.tscn"
            v_gd.write_text(VERIFY_PHASE3_GD, encoding="utf-8")
            v_tscn.write_text(
                '[gd_scene load_steps=2 format=3]\n'
                '[ext_resource type="Script" path="res://_verify_p3.gd" id="1"]\n'
                '[node name="VerifyP3" type="Node"]\n'
                'script = ExtResource("1")\n',
                encoding="utf-8",
            )
            res_v = subprocess.run(
                [godot_bin, "--headless", "--path", str(proj_dir), "res://_verify_p3.tscn", "--quit-after", "300"],
                capture_output=True,
                text=True,
                timeout=60,
                env=env,
            )
            comb_v = (res_v.stdout or "") + "\n" + (res_v.stderr or "")
            self.assertEqual(res_v.returncode, 0, comb_v)
            self.assertIn("PHASE3_VERIFY_OK", comb_v)
            self.assertNotIn("PHASE3_FAIL:", comb_v)
            self.assertNotIn("SCRIPT ERROR:", comb_v)
            self.assertNotIn("Parse Error:", comb_v)


if __name__ == "__main__":
    unittest.main()
