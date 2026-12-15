"""Unit and headless Godot 4.3 tests for shinbun_runtime Playtest Debug Mode."""

from __future__ import annotations

import os
import shutil
import subprocess
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
RUNTIME_DIR = ROOT / "runtime"
ADDON_DIR = RUNTIME_DIR / "addons" / "shinbun_runtime"

VERIFY_DEBUG_GD = r'''extends Node


func _ready() -> void:
	call_deferred("_run_all_tests")


func _fail(msg: String) -> void:
	printerr("DEBUG_VERIFY_FAIL: " + msg)
	get_tree().quit(1)


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_fail(msg)


func _send_action(action_name: String, pressed: bool = true) -> void:
	var ev := InputEventAction.new()
	ev.action = action_name
	ev.pressed = pressed
	ev.strength = 1.0 if pressed else 0.0
	get_tree().root.push_input(ev)


func _tap(action_name: String) -> void:
	_send_action(action_name, true)
	_send_action(action_name, false)


func _cleanup_saves() -> void:
	for s in range(GameRegistry.get_save_slot_count()):
		GameRegistry.delete_save_slot(s)


func _run_all_tests() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	_cleanup_saves()

	var host := MapDirector.get("_host") as Node
	_assert(host != null, "Main host present")

	var tsm := get_node_or_null("/root/TitleSaveMenu")
	_assert(tsm != null, "TitleSaveMenu autoload present")
	GameRegistry.set_debug_mode_test_override(false)
	tsm.call("_rebuild_title_menu_options")
	_assert(not ("debug" in tsm.get_menu_option_ids()), "TitleSaveMenu hides Debug option when debug mode disabled")
	var sys_off: Array = MenuStack.call("_get_system_menu_options")
	for opt in sys_off:
		_assert(String(opt["id"]) != "playtest_debug", "Playtest Debug hidden when debug mode disabled")
	_assert(not GameRegistry.is_debug_noclip_active(), "Noclip inactive when debug mode disabled")

	GameRegistry.set_debug_mode_test_override(true)
	tsm.call("_rebuild_title_menu_options")
	_assert("debug" in tsm.get_menu_option_ids(), "TitleSaveMenu displays Debug option when enabled")
	var sys_on: Array = MenuStack.call("_get_system_menu_options")
	var has_dbg_opt := false
	for opt in sys_on:
		if String(opt["id"]) == "playtest_debug":
			has_dbg_opt = true
	_assert(has_dbg_opt, "Playtest Debug present in System menu when enabled")

	tsm.call("set_enabled", false)
	host.call("_refresh_title_menu")
	var title_lbl := host.get("_title_menu_lbl") as Label
	_assert(title_lbl != null and title_lbl.text.contains("Debug"), "Title menu displays Debug option when enabled")

	await MapDirector.start_new_game()
	await get_tree().process_frame
	_assert(not GameRegistry.debug_tainted, "New game starts untainted")

	# 2. Read-only debug tools (HUD + Inspect Event) must NOT taint saves
	GameRegistry.set_debug_hud_visible(true)
	await get_tree().process_frame
	var dbg_ui := MenuStack.get_debug_ui()
	_assert(dbg_ui != null, "PlaytestDebugUI attached to MenuStack")
	var hud_panel := dbg_ui.get("_hud_panel") as Control
	_assert(hud_panel != null and hud_panel.visible, "Debug HUD visible on map when toggled ON")

	var near_idx := EventDirector.find_inspectable_event_index(Vector2i(4, 2), 2)
	_assert(near_idx == 0, "find_inspectable_event_index locates demo event at (4,3) when facing down from (4,2)")
	var insp := EventDirector.request_editor_inspect_event(0)
	_assert(int(insp.get("event_index", -1)) == 0, "request_editor_inspect_event returns valid event metadata")
	_assert(not GameRegistry.debug_tainted, "Read-only HUD and Inspect Event do not taint save")

	# Clean save slot must NOT be marked debug_tainted
	_assert(GameRegistry.save_game(0, Vector2i(1, 1), 2, true), "Clean save slot 0 succeeded")
	var clean_sum := GameRegistry.get_slot_summary(0)
	_assert(bool(clean_sum.get("exists", false)) and not bool(clean_sum.get("debug_tainted", true)), "Clean save is not marked debug_tainted")

	# 3. Encounters session-only override (does not overwrite saved encounters_enabled)
	GameRegistry.encounters_enabled = true
	GameRegistry.set_debug_encounters_override(false)
	_assert(not GameRegistry.are_encounters_active(), "Session encounter override disables encounters")
	_assert(GameRegistry.encounters_enabled, "Underlying encounters_enabled remains true")
	_assert(GameRegistry.debug_tainted, "Encounter override taints run")

	_assert(GameRegistry.save_game(1, Vector2i(2, 2), 2, true), "Debug save slot 1 succeeded")
	var dbg_sum := GameRegistry.get_slot_summary(1)
	_assert(bool(dbg_sum.get("debug_tainted", false)), "Debug save slot summary reports debug_tainted=true")

	# Verify saved JSON still has encounters_enabled=true (session-only override!)
	var sf := FileAccess.open(GameRegistry.get_save_path(1), FileAccess.READ)
	var saved_dict: Dictionary = JSON.parse_string(sf.get_as_text())
	sf.close()
	_assert(bool(saved_dict.get("encounters_enabled", false)), "Session encounters override did not mutate saved encounters_enabled")
	_assert(bool(saved_dict.get("debug_tainted", false)), "Saved JSON persisted debug_tainted=true")

	# Verify Slot Picker renders DEBUG badge on tainted slot 1 and not on clean slot 0
	MenuStack.open_load_menu("pause")
	await get_tree().process_frame
	var card_nodes: Array = MenuStack.get("_slot_picker_card_nodes")
	var slot0_has_dbg := false
	var slot1_has_dbg := false
	var slot1_has_title := false
	for card in card_nodes:
		var cslot := int(card["slot"])
		var cwin := card["win"] as Node
		var labels_here: PackedStringArray = PackedStringArray()
		var stack_nodes: Array[Node] = [cwin]
		while not stack_nodes.is_empty():
			var cur: Node = stack_nodes.pop_back()
			if cur is Label and (cur as Label).visible:
				labels_here.append((cur as Label).text)
			for ch in cur.get_children():
				stack_nodes.append(ch)
		var joined_card := "\n".join(labels_here)
		if cslot == 0 and joined_card.contains("DEBUG"):
			slot0_has_dbg = true
		elif cslot == 1:
			if joined_card.contains("DEBUG"):
				slot1_has_dbg = true
			if joined_card.contains("SLOT 2"):
				slot1_has_title = true
	_assert(slot1_has_title and slot1_has_dbg, "Save slot picker shows DEBUG badge on tainted slot 2")
	_assert(not slot0_has_dbg, "Save slot picker omits DEBUG badge on clean slot 1")
	MenuStack.modal_closed.emit()
	await get_tree().process_frame

	# Exported build lock disables ALL debug options even when inspector overrides are true
	GameRegistry.force_playtest_debug_mode = true
	MenuStack.show_debug_settings = true
	GameRegistry.set_debug_mode_test_override(null)
	GameRegistry.set_exported_build_test_override(true)
	_assert(not GameRegistry.is_playtest_debug_available(), "Exported build disables Playtest Debug Mode despite inspector overrides")
	_assert(not GameRegistry.is_debug_noclip_active(), "Exported build disables Noclip")
	GameRegistry.force_playtest_debug_mode = false
	MenuStack.show_debug_settings = false
	GameRegistry.set_exported_build_test_override(null)
	GameRegistry.set_debug_mode_test_override(true)

	# Clean up IPC file if written by inspect check above
	if FileAccess.file_exists(EventDirector.INSPECT_IPC_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(EventDirector.INSPECT_IPC_PATH))

	# Loading tainted save preserves debug_tainted; New Game resets it
	GameRegistry.reset_for_new_game()
	_assert(not GameRegistry.debug_tainted, "reset_for_new_game clears debug_tainted")
	GameRegistry.load_game(1)
	_assert(GameRegistry.debug_tainted, "load_game restores debug_tainted from tainted save")
	GameRegistry.clear_debug_encounters_override()

	# 4. Party level & Skill learning with auto item + switch prerequisites
	GameRegistry.items_by_id[880] = {"id": 880, "name": "TestBlade", "item_type": 1, "slot_kind": "rhand", "power": 15}
	GameRegistry.classes_by_id[88] = {
		"id": 88,
		"name": "BladeMaster",
		"eligible_hero_mask": 0xFFFF,
		"req_level": 10,
		"req_prev_skill_id": 0,
		"req_item_id": 880,
		"req_switch_id": 42,
		"req_stats": [0xFFFF, 0xFFFF, 0xFFFF, 0xFFFF, 0xFFFF, 0xFFFF, 0xFFFF],
		"s_atk_learns_by_lv": [],
	}
	var hid := int(GameRegistry.party[0].get("id", 1))
	GameRegistry.set_hero_level_debug(hid, 3)
	_assert(int(GameRegistry.party[0]["level"]) == 3, "Hero level set to 3")
	var cond_low := GameRegistry.evaluate_hero_skill_conditions(GameRegistry.party[0], 88)
	_assert(not bool(cond_low["can_learn_with_auto_prereqs"]), "Skill blocked below req_level=10")
	var fail_learn := GameRegistry.debug_learn_hero_skill(hid, 88, true)
	_assert(not bool(fail_learn["ok"]), "debug_learn_hero_skill refuses skill when level condition not met")

	GameRegistry.set_hero_level_debug(hid, 10)
	_assert(int(GameRegistry.party[0]["level"]) == 10, "Hero level raised to 10")
	var cond_ok := GameRegistry.evaluate_hero_skill_conditions(GameRegistry.party[0], 88)
	_assert(bool(cond_ok["can_learn_with_auto_prereqs"]) and not bool(cond_ok["can_learn_now"]), "Skill eligible at Lv.10 with auto item/switch")
	_assert(not GameRegistry.has_item_including_equipped(880), "Req item not owned before learn")
	_assert(not GameRegistry.get_switch(42), "Req switch OFF before learn")
	var ok_learn := GameRegistry.debug_learn_hero_skill(hid, 88, true)
	_assert(bool(ok_learn["ok"]), "debug_learn_hero_skill succeeded at Lv.10")
	_assert(int(GameRegistry.party[0]["class_id"]) == 88, "Hero learned BladeMaster skill")
	_assert(GameRegistry.has_item_including_equipped(880), "Required weapon automatically added when learning skill")
	_assert(GameRegistry.get_switch(42), "Required switch automatically activated when learning skill")

	# 5. Map entry extraction from map_01_Demo_events.gd
	GameRegistry.map_directory[1] = {
		"map_id": 1,
		"name": "Demo",
		"width": 8,
		"height": 6,
		"scene_path": "res://scenes/maps/Map_01_Demo.tscn",
		"script_path": "res://scripts/maps/map_01_Demo_events.gd",
	}
	GameRegistry.set("_map_entries_cache", {})
	var entries := GameRegistry.get_map_entry_locations(1)
	var found_33 := false
	for loc in entries:
		if int(loc.get("x", -1)) == 3 and int(loc.get("y", -1)) == 3:
			found_33 = true
	_assert(found_33, "get_map_entry_locations extracted (3,3) warp entry from map_01_Demo_events.gd")

	# 6. Noclip mode: translucent party + bypasses all events
	GameRegistry.set("_debug_noclip_hold_override", true)
	await get_tree().process_frame
	_assert(GameRegistry.is_debug_noclip_active(), "Noclip active while held")
	_assert(PartyCaterpillar.is_debug_noclip_visual(), "PartyCaterpillar enables translucent visual in noclip")
	var lspr := PartyCaterpillar.leader_node.get_node_or_null("LeaderSprite") as Sprite2D
	_assert(lspr != null and lspr.modulate.a < 0.7, "Leader sprite is translucent during noclip")
	_assert(not EventDirector.check_blocking_touch_at(Vector2i(4, 3), 2), "Noclip bypasses blocking touch events")
	_assert(not EventDirector.trigger_touch_at(Vector2i(4, 3), 2), "Noclip bypasses step-on touch events")
	GameRegistry.set("_debug_noclip_hold_override", false)
	await get_tree().process_frame
	_assert(not PartyCaterpillar.is_debug_noclip_visual(), "PartyCaterpillar restores normal visual when noclip released")

	# 6b. Noclip R1 hold works on overworld and ignores R1 while inside a menu
	Input.action_press("shinbun_r1")
	await get_tree().process_frame
	_assert(GameRegistry.is_debug_noclip_active(), "Holding R1 activates noclip on overworld")
	_assert(PartyCaterpillar.is_debug_noclip_visual(), "R1 hold activates translucent party visual")
	MenuStack.open_debug_menu("map")
	await get_tree().process_frame
	_assert(not GameRegistry.is_debug_noclip_active(), "R1 hold does not trigger noclip while menu is open")
	_tap("ui_cancel")
	await get_tree().process_frame
	Input.action_release("shinbun_r1")
	await get_tree().process_frame
	_assert(not GameRegistry.is_debug_noclip_active(), "Releasing R1 deactivates noclip")

	# 6c. Switches proximity & by-map sorting
	var orig_ev_defs: Array = (EventDirector.get("_event_defs") as Array).duplicate(true)
	var saved_tile := PartyCaterpillar.leader_tile
	PartyCaterpillar.leader_tile = Vector2i(1, 2)
	var test_defs: Array = orig_ev_defs.duplicate(true)
	test_defs.append({
		"event_index": test_defs.size(), "event_id": 91, "x": 7, "y": 5, "is_treasure": false,
		"pages": [{"page_index": 0, "conditions": [{"type": "switch_on", "switch_id": 99}], "func_name": ""}],
	})
	test_defs.append({
		"event_index": test_defs.size(), "event_id": 92, "x": 1, "y": 1, "is_treasure": false,
		"pages": [{"page_index": 0, "conditions": [{"type": "switch_off", "switch_id": 77}], "func_name": ""}],
	})
	EventDirector.set("_event_defs", test_defs)
	var sw_refs := EventDirector.get_current_map_referenced_switches(Vector2i(1, 2))
	var sw_entries: Array = sw_refs.get("entries", [])
	_assert(sw_entries.size() >= 2, "get_current_map_referenced_switches parses switch_on/switch_off switch_id")
	_assert(int(sw_entries[0]["id"]) == 77 and int(sw_entries[1]["id"]) == 99, "Switches sorted by proximity to player (dist 1 before dist 9)")
	var map_sw_idx := GameRegistry.get_all_map_switches_index()
	_assert(map_sw_idx.has("maps") and map_sw_idx.has("fields"), "get_all_map_switches_index returns maps and fields")
	EventDirector.set("_event_defs", orig_ev_defs)
	PartyCaterpillar.leader_tile = saved_tile

	# 7. Battle Test snapshot/restore + God Mode + One-Hit KO
	GameRegistry.monsters_by_id[881] = {
		"id": 881, "name": "TestDummy", "width": 48, "height": 48,
		"hp": 500, "mp": 0, "atk": 999, "def": 5, "agi": 1, "mdef": 5,
		"exp": 99, "gold": 500, "actions": [], "action_probs": [],
	}
	GameRegistry.currency = 123
	var hp_before := int(GameRegistry.party[0]["hp"])
	GameRegistry.set_debug_battle_god_mode(true)
	GameRegistry.set_debug_battle_instant_win(true)
	BattleSystem.start_battle_auto = true
	var bt_res := {"done": false, "won": false}
	var on_bf := func(w: bool) -> void:
		bt_res["done"] = true
		bt_res["won"] = w
	BattleSystem.battle_finished.connect(on_bf, CONNECT_ONE_SHOT)
	BattleSystem.run_battle_test([881], 0)
	for _tick in range(120):
		await get_tree().process_frame
		if bool(bt_res["done"]):
			break
		if String(BattleSystem.get("_battle_state").get("phase", "")) == "victory":
			_tap("ui_accept")
	await get_tree().process_frame
	_assert(bool(bt_res["done"]) and bool(bt_res["won"]), "Battle test with God Mode + One-Hit KO won cleanly (fin=%s won=%s active=%s phase=%s)" % [
		str(bt_res["done"]), str(bt_res["won"]), str(BattleSystem.is_active()), String(BattleSystem.get("_battle_state").get("phase", ""))
	])
	_assert(GameRegistry.currency == 123, "Battle test restored currency non-destructively")
	_assert(int(GameRegistry.party[0]["hp"]) == hp_before, "Battle test restored hero HP non-destructively")
	BattleSystem.start_battle_auto = false
	GameRegistry.set_debug_battle_god_mode(false)
	GameRegistry.set_debug_battle_instant_win(false)

	# 8. Playtest Debug Menu opens, navigates sub-pages, and closes cleanly
	MenuStack.open_debug_menu("map")
	await get_tree().process_frame
	_assert(MenuStack.get_active_mode() == "debug", "open_debug_menu enters debug mode")
	_assert(not hud_panel.visible, "Debug HUD hides while debug menu is open")
	# Enter Map Selection -> Back -> Close
	_tap("ui_accept")
	await get_tree().process_frame
	_assert(String(dbg_ui.get("_page")) == "map_list", "Accept on row 0 enters map_list")
	_tap("ui_cancel")
	await get_tree().process_frame
	_assert(String(dbg_ui.get("_page")) == "root", "Cancel returns to debug root")
	_tap("ui_cancel")
	await get_tree().process_frame
	_assert(not MenuStack.has_active_menu(), "Cancel on debug root closes debug menu")

	_cleanup_saves()
	print("PLAYTEST_DEBUG_VERIFY_OK")
	get_tree().quit(0)
'''


class TestPlaytestDebugMode(unittest.TestCase):
    def test_static_editor_bridge_contracts(self) -> None:
        bridge = (ADDON_DIR / "editor" / "EditorDebugBridge.gd").read_text(encoding="utf-8")
        plugin = (ADDON_DIR / "plugin.gd").read_text(encoding="utf-8")
        dock = (ADDON_DIR / "editor" / "EventInspectorDock.gd").read_text(encoding="utf-8")
        self.assertIn("extends EditorDebuggerPlugin", bridge)
        self.assertIn('capture == "shinbun"', bridge)
        self.assertIn('shinbun:inspect_event', bridge)
        self.assertIn("nonce", bridge)
        self.assertIn("add_debugger_plugin(_debug_bridge)", plugin)
        self.assertIn("remove_debugger_plugin(_debug_bridge)", plugin)
        self.assertIn("_process_pending_inspect", plugin)
        self.assertIn("INSPECT_IPC_PATH", plugin)
        self.assertIn("make_bottom_panel_item_visible(_dock)", plugin)
        self.assertIn("func select_page_by_index(", dock)
        self.assertIn("func clear_filter(", dock)
        self.assertIn("func get_current_func_line(", dock)

    def test_headless_playtest_debug_mode(self) -> None:
        godot_bin = shutil.which("godot") or shutil.which("godot4")
        if not godot_bin:
            self.skipTest("Godot binary not available in PATH")

        verify_script = RUNTIME_DIR / "_verify_playtest_debug.gd"
        verify_scene = RUNTIME_DIR / "_verify_playtest_debug.tscn"
        try:
            verify_script.write_text(VERIFY_DEBUG_GD, encoding="utf-8")
            verify_scene.write_text(
                '[gd_scene load_steps=3 format=3]\n'
                '[ext_resource type="PackedScene" path="res://addons/shinbun_runtime/scenes/Main.tscn" id="1"]\n'
                '[ext_resource type="Script" path="res://_verify_playtest_debug.gd" id="2"]\n'
                '[node name="VerifyRoot" type="Node"]\n'
                '[node name="Main" parent="." instance=ExtResource("1")]\n'
                '[node name="Runner" type="Node" parent="."]\n'
                'script = ExtResource("2")\n',
                encoding="utf-8",
            )
            env = os.environ.copy()
            env.setdefault("HOME", "/tmp")
            res = subprocess.run(
                [godot_bin, "--headless", "--path", str(RUNTIME_DIR), "res://_verify_playtest_debug.tscn"],
                capture_output=True,
                text=True,
                timeout=60,
                env=env,
            )
            combined = (res.stdout or "") + "\n" + (res.stderr or "")
            self.assertEqual(res.returncode, 0, f"Godot playtest debug verify failed:\n{combined}")
            self.assertIn("PLAYTEST_DEBUG_VERIFY_OK", combined)
            self.assertNotIn("SCRIPT ERROR:", combined)
            self.assertNotIn("Parse Error:", combined)
        finally:
            verify_script.unlink(missing_ok=True)
            verify_scene.unlink(missing_ok=True)


if __name__ == "__main__":
    unittest.main()
