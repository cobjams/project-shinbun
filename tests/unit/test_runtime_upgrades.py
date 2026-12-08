"""Unit and headless Godot 4.3 tests for upstream shinbun_runtime improvements."""

from __future__ import annotations

import os
import shutil
import subprocess
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
RUNTIME_DIR = ROOT / "runtime"
ADDON_DIR = RUNTIME_DIR / "addons" / "shinbun_runtime"
GODOT_EMITTER = ROOT / "converter" / "mcr_transcoder" / "godot_emitter.py"

VERIFY_RUNNER_GD = r'''extends Node

var _title_entered_count: int = 0
var _title_exited_count: int = 0
var _custom_handler_calls: Array = []


func _ready() -> void:
	MapDirector.title_entered.connect(func() -> void: _title_entered_count += 1)
	MapDirector.title_exited.connect(func() -> void: _title_exited_count += 1)
	# Set custom title flag BEFORE Main._ready() runs to verify zero stock title flash.
	MapDirector.use_custom_title_screen = true
	call_deferred("_run_all_tests")


func _fail(msg: String) -> void:
	printerr("VERIFY_FAIL: " + msg)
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


func _send_touch(finger_id: int, pos: Vector2, pressed: bool) -> void:
	var ev := InputEventScreenTouch.new()
	ev.index = finger_id
	ev.position = pos
	ev.pressed = pressed
	get_tree().root.push_input(ev)


func _run_all_tests() -> void:
	await get_tree().process_frame
	await get_tree().process_frame

	# 5a. Custom title screen hook & signals (pre-host override -> zero flash)
	var host := MapDirector.get("_host") as Node
	_assert(host != null, "Main host registered")
	var title_layer := host.get("title_layer") as CanvasLayer
	_assert(title_layer != null, "title_layer present")
	_assert(MapDirector.is_on_title(), "Starts on title")
	_assert(not title_layer.visible, "Stock title_layer must stay hidden when use_custom_title_screen=true")
	_assert(not ScreenFX.is_title_overlay_active(), "ScreenFX title overlay inactive")
	_assert(_title_entered_count >= 1, "title_entered emitted on startup")

	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	await get_tree().process_frame
	_assert(MapDirector.is_on_title(), "Stock title input must be suppressed when use_custom_title_screen=true")

	await MapDirector.start_new_game()
	await get_tree().process_frame
	_assert(not MapDirector.is_on_title(), "start_new_game exits title")
	_assert(_title_exited_count >= 1, "title_exited emitted on start_new_game")
	_assert(MapDirector.get_current_map_node() != null, "Demo map loaded")

	MapDirector.return_to_title()
	await get_tree().process_frame
	_assert(MapDirector.is_on_title(), "return_to_title sets on_title")
	_assert(not title_layer.visible, "return_to_title must not flash stock title_layer when use_custom_title_screen=true")

	MapDirector.use_custom_title_screen = false
	_assert(title_layer.visible, "Disabling use_custom_title_screen on title reveals stock title_layer")
	await MapDirector.start_new_game()
	await get_tree().process_frame

	# 1. TouchControls: headless default, SubViewport framing, safe-area layout, multi-touch
	_assert(not TouchControls.is_overlay_enabled(), "TouchControls disabled by default in headless")
	_assert(not TouchControls.is_game_frame_active(), "Game frame inactive by default in headless")

	var custom_overlay := CanvasLayer.new()
	custom_overlay.name = "CustomOverlayTest"
	get_tree().root.add_child(custom_overlay)
	TouchControls.register_framed_overlay(custom_overlay)
	TouchControls.set_force_enabled(true)
	await get_tree().process_frame
	await get_tree().process_frame

	_assert(TouchControls.is_overlay_enabled(), "TouchControls enabled when forced")
	_assert(TouchControls.is_game_frame_active(), "SubViewport frame active when TouchControls enabled")
	var gvp := TouchControls.get_game_viewport()
	_assert(gvp != null, "Game SubViewport exists")
	_assert(ScreenFX.get_parent() == gvp, "ScreenFX framed inside GameViewport")
	_assert(BattleSystem.get_parent() == gvp, "BattleSystem framed inside GameViewport")
	_assert(MenuStack.get_parent() == gvp, "MenuStack framed inside GameViewport")
	_assert(EventDirector.get_parent() == gvp, "EventDirector framed inside GameViewport")
	_assert(host.get_parent() == gvp, "Main/current_scene framed inside GameViewport")
	_assert(custom_overlay.get_parent() == gvp, "Registered custom overlay framed inside GameViewport")

	TouchControls.set_test_display_metrics(
		Vector2(640.0, 204.0),
		Vector2(1920.0, 612.0),
		Transform2D(Vector2(3.0, 0.0), Vector2(0.0, 3.0), Vector2.ZERO),
		Rect2(90.0, 0.0, 1740.0, 612.0)
	)
	var game_rect := TouchControls.get_game_display_rect()
	_assert(game_rect.position.x > 100.0, "Game rect centered horizontally in landscape")
	_assert(TouchControls.get_dpad_center().x >= 30.0, "D-pad respects left safe area inset")
	_assert(TouchControls.get_diamond_center().x <= 610.0, "Action diamond respects right safe area inset")

	# Simultaneous multi-touch: D-pad right + OK button
	var xf := TouchControls.get_viewport().get_final_transform()
	_send_touch(0, xf * (TouchControls.get_dpad_center() + Vector2(20.0, 0.0)), true)
	_send_touch(1, xf * TouchControls.get_button_center("ok"), true)
	await get_tree().process_frame
	_assert(Input.is_action_pressed("ui_right"), "Touch D-pad asserts ui_right")
	_assert(Input.is_action_pressed("ui_accept"), "Touch OK asserts ui_accept simultaneously")
	_send_touch(0, Vector2.ZERO, false)
	_send_touch(1, Vector2.ZERO, false)
	await get_tree().process_frame
	_assert(not Input.is_action_pressed("ui_right"), "Touch D-pad releases ui_right")
	_assert(not Input.is_action_pressed("ui_accept"), "Touch OK releases ui_accept")

	# Touch MENU & DROP actions
	_send_touch(2, xf * TouchControls.get_button_center("menu"), true)
	_send_touch(3, xf * TouchControls.get_button_center("drop"), true)
	await get_tree().process_frame
	_assert(Input.is_action_pressed("shinbun_menu"), "Touch MENU asserts shinbun_menu")
	_assert(Input.is_action_pressed("shinbun_drop"), "Touch DROP asserts shinbun_drop")
	await get_tree().process_frame
	_assert(MenuStack.get_active_mode() == "pause", "Touch MENU forwarded into GameViewport opens pause menu")
	_send_touch(2, Vector2.ZERO, false)
	_send_touch(3, Vector2.ZERO, false)
	await get_tree().process_frame
	_send_touch(4, xf * TouchControls.get_button_center("back"), true)
	_send_touch(4, Vector2.ZERO, false)
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(not MenuStack.has_active_menu(), "Touch BACK forwarded into GameViewport closes pause menu")

	TouchControls.unregister_framed_overlay(custom_overlay)
	_assert(custom_overlay.get_parent() == get_tree().root, "Unregistered overlay restored to root")
	TouchControls.clear_test_display_metrics()
	TouchControls.clear_force_enabled()
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(not TouchControls.is_overlay_enabled(), "TouchControls disabled after clear_force_enabled")
	_assert(not TouchControls.is_game_frame_active(), "Game frame inactive after clear_force_enabled")
	_assert(MenuStack.get_parent() == get_tree().root, "MenuStack restored to root")
	_assert(host.get_parent() == get_tree().root, "Main restored to root")
	_assert(get_tree().current_scene == host, "current_scene restored after unframing")
	custom_overlay.queue_free()

	# 2. Multi-slot save/load/overwrite/erase, thumbnails, most-recent, game-over non-zero reload
	var sys_opts: Array = MenuStack.call("_get_system_menu_options")
	for opt in sys_opts:
		_assert(not String(opt["label"]).contains("(Slot 0)"), "No hardcoded (Slot 0) in system menu labels")

	GameRegistry.currency = 111
	GameRegistry.step_count = 11
	_assert(GameRegistry.save_game(1, Vector2i(2, 2), 2, true), "Save slot 1 succeeded")
	_assert(GameRegistry.active_save_slot == 1, "active_save_slot updated to 1 on save")
	var thumb_img := Image.create(312, 204, false, Image.FORMAT_RGBA8)
	thumb_img.fill(Color(0.2, 0.5, 0.8, 1.0))
	_assert(GameRegistry.save_slot_thumbnail(1, thumb_img), "Save slot 1 thumbnail succeeded")
	_assert(GameRegistry.load_slot_thumbnail(1) != null, "Load slot 1 thumbnail succeeded")
	var sum1 := GameRegistry.get_slot_summary(1)
	_assert(bool(sum1["exists"]) and int(sum1["gold"]) == 111 and bool(sum1["has_thumbnail"]), "Slot 1 summary accurate")

	await get_tree().create_timer(0.02).timeout
	GameRegistry.currency = 222
	GameRegistry.step_count = 22
	_assert(GameRegistry.save_game(2, Vector2i(3, 3), 1, true), "Save slot 2 succeeded")
	_assert(GameRegistry.active_save_slot == 2, "active_save_slot updated to 2 on save")
	_assert(GameRegistry.has_any_save(), "has_any_save true")
	_assert(not GameRegistry.has_save_game(0), "Slot 0 still empty")
	_assert(GameRegistry.find_most_recent_slot(0) == 2, "find_most_recent_slot selects slot 2")

	# Test save-point UI picker + overwrite confirmation
	MenuStack.open_save_menu()
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(MenuStack.get_active_mode() == "save", "open_save_menu sets mode save")
	_assert(bool(MenuStack.get("_slot_picker_active")), "Slot picker active on save point")
	_assert(int(MenuStack.get("_slot_picker_cursor")) == 2, "Slot picker defaults to active_save_slot 2")
	_send_action("ui_up", true)
	_send_action("ui_up", false)
	await get_tree().process_frame
	_assert(int(MenuStack.get("_slot_picker_cursor")) == 1, "Cursor moved to slot 1")
	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	await get_tree().process_frame
	_assert(String(MenuStack.get("_slot_picker_confirm")) == "overwrite", "Occupied slot prompts overwrite")
	_send_action("ui_left", true)
	_send_action("ui_left", false)
	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(not MenuStack.has_active_menu(), "Save menu closed after overwrite confirmation")
	_assert(int(GameRegistry.get_slot_summary(1)["gold"]) == 222, "Slot 1 overwritten with new gold 222")

	# Test load UI + erase confirmation (Slot 1 + thumbnail)
	MenuStack.open_load_menu("title")
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(MenuStack.get_active_mode() == "slot_picker", "open_load_menu opens slot_picker")
	_send_action("shinbun_drop", true)
	_send_action("shinbun_drop", false)
	await get_tree().process_frame
	_assert(String(MenuStack.get("_slot_picker_confirm")) == "erase", "Drop action prompts erase")
	_send_action("ui_left", true)
	_send_action("ui_left", false)
	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	await get_tree().process_frame
	_assert(not GameRegistry.has_save_game(1), "Slot 1 erased")
	_assert(not FileAccess.file_exists(GameRegistry.get_save_thumbnail_path(1)), "Slot 1 thumbnail erased")
	_send_action("ui_cancel", true)
	_send_action("ui_cancel", false)
	await get_tree().process_frame
	_assert(not MenuStack.has_active_menu(), "Load menu closed on cancel")

	# Test game_over_auto_load_save loading non-zero Slot 2 when Slot 0 is empty
	GameRegistry.currency = 999
	GameRegistry.active_save_slot = 0
	MenuStack.game_over_auto_load_save = true
	await MenuStack.show_game_over()
	await get_tree().process_frame
	_assert(not MapDirector.is_on_title(), "Game over auto-load did not fall back to title")
	_assert(GameRegistry.currency == 222, "Game over auto-load restored Slot 2 currency")
	_assert(GameRegistry.active_save_slot == 2, "Game over auto-load updated active_save_slot to 2")

	# 3. open_pause_on_cancel on overworld & field map + InputMap key matching
	var ev_m := InputEventKey.new()
	ev_m.keycode = KEY_M
	ev_m.pressed = true
	_assert(GameRegistry.is_menu_action_pressed(ev_m), "InputEventKey(KEY_M) matches shinbun_menu")
	var ev_x := InputEventKey.new()
	ev_x.keycode = KEY_X
	ev_x.pressed = true
	_assert(GameRegistry.is_drop_action_pressed(ev_x), "InputEventKey(KEY_X) matches shinbun_drop")
	MapDirector.open_pause_on_cancel = false
	_send_action("ui_cancel", true)
	_send_action("ui_cancel", false)
	await get_tree().process_frame
	_assert(not MenuStack.has_active_menu(), "ui_cancel ignored on overworld when open_pause_on_cancel=false")

	_send_action("shinbun_menu", true)
	_send_action("shinbun_menu", false)
	await get_tree().process_frame
	_assert(MenuStack.get_active_mode() == "pause", "shinbun_menu opens pause menu on overworld")
	MenuStack.close_pause_menu()
	await get_tree().process_frame
	_assert(not MenuStack.has_active_menu(), "close_pause_menu closes pause menu")

	MapDirector.open_pause_on_cancel = true
	_send_action("ui_cancel", true)
	_send_action("ui_cancel", false)
	await get_tree().process_frame
	_assert(MenuStack.get_active_mode() == "pause", "ui_cancel opens pause menu when open_pause_on_cancel=true")
	MenuStack.close_pause_menu()
	await get_tree().process_frame

	GameRegistry.field_maps_by_id[99] = {
		"field_id": 99,
		"name": "TestField",
		"terrain_tiles": [],
		"towns": [{"town_idx": 0, "name": "Start", "x": 2, "y": 2, "dest_map_id": 1, "dest_x": 3, "dest_y": 3, "appear_switch": 0}],
		"paths": [],
	}
	await MapDirector.enter_field_map(99, 0, -1)
	await get_tree().process_frame
	_assert(MapDirector.is_in_field_map(), "Entered synthetic field map")
	MapDirector.open_pause_on_cancel = false
	_send_action("ui_cancel", true)
	_send_action("ui_cancel", false)
	await get_tree().process_frame
	_assert(not MenuStack.has_active_menu(), "ui_cancel ignored on field map when open_pause_on_cancel=false")
	_send_action("shinbun_menu", true)
	_send_action("shinbun_menu", false)
	await get_tree().process_frame
	_assert(MenuStack.get_active_mode() == "pause", "shinbun_menu opens pause menu on field map")
	MenuStack.close_pause_menu()
	await get_tree().process_frame
	MapDirector.open_pause_on_cancel = true
	await MapDirector.change_map(1, Vector2i(3, 3), -1)
	await get_tree().process_frame

	# 4. MapDirector camera clamp API + reset on return_to_title
	_assert(MapDirector.get_camera_clamp_enabled(), "Camera clamp defaults to true")
	var prev_clamp := MapDirector.set_camera_clamp_enabled(false, true)
	_assert(prev_clamp == true, "set_camera_clamp_enabled returns previous value")
	_assert(not MapDirector.get_camera_clamp_enabled(), "Camera clamp toggled off")
	var cam := host.get("camera") as Camera2D
	_assert(cam != null and cam.limit_left < 0, "Camera limits unclamped when clamp disabled")
	MapDirector.return_to_title()
	await get_tree().process_frame
	_assert(MapDirector.get_camera_clamp_enabled(), "return_to_title restores camera clamp to true")

	# 5b. MenuStack custom_save_load_handler, signal claim/complete & set_pause_status_message
	await MapDirector.start_new_game()
	await get_tree().process_frame
	MenuStack.set_custom_save_load_handler(func(action: String, source: String) -> bool:
		_custom_handler_calls.append("%s:%s" % [action, source])
		return true
	)
	await MenuStack.open_save_menu()
	await MenuStack.open_load_menu("title")
	_assert(_custom_handler_calls == ["save:save_point", "load:title"], "custom_save_load_handler delegated save and load")
	MenuStack.clear_custom_save_load_handler()

	var sig_sources: Array = []
	var on_save_req := func(source: String) -> void:
		sig_sources.append(source)
		MenuStack.claim_save_load_request()
	MenuStack.save_menu_requested.connect(on_save_req)
	MenuStack.open_save_menu()
	await get_tree().process_frame
	_assert(sig_sources == ["save_point"], "save_menu_requested emitted and claimed")
	_assert(MenuStack.has_active_menu(), "Save menu stays open while claimed")
	MenuStack.complete_save_load_request()
	await get_tree().process_frame
	_assert(not MenuStack.has_active_menu(), "complete_save_load_request closes claimed save menu")
	MenuStack.save_menu_requested.disconnect(on_save_req)

	MenuStack.open_pause_menu()
	await get_tree().process_frame
	MenuStack.set_pause_status_message("Custom Status!")
	_assert(String(MenuStack.get("_pause_msg")) == "Custom Status!", "set_pause_status_message updates pause status")
	MenuStack.close_pause_menu(true)
	await get_tree().process_frame

	print("VERIFY_ALL_PASSED")
	get_tree().quit(0)
'''


class TestRuntimeUpgrades(unittest.TestCase):
    def test_static_runtime_contracts(self) -> None:
        tc_text = (ADDON_DIR / "autoloads" / "TouchControls.gd").read_text(encoding="utf-8")
        for sym in (
            "func set_force_enabled(",
            "func clear_force_enabled(",
            "func register_framed_overlay(",
            "func unregister_framed_overlay(",
            "func set_test_display_metrics(",
            "func is_overlay_enabled(",
            "func is_game_frame_active(",
            '"shinbun_menu"',
            '"shinbun_drop"',
        ):
            self.assertIn(sym, tc_text)

        pg_text = (RUNTIME_DIR / "project.godot").read_text(encoding="utf-8")
        self.assertIn('TouchControls="*res://addons/shinbun_runtime/autoloads/TouchControls.gd"', pg_text)
        emitter_text = GODOT_EMITTER.read_text(encoding="utf-8")
        self.assertIn('TouchControls="*res://addons/shinbun_runtime/autoloads/TouchControls.gd"', emitter_text)

        reg_text = (ADDON_DIR / "autoloads" / "GameRegistry.gd").read_text(encoding="utf-8")
        for sym in (
            "var active_save_slot: int = 0",
            "func get_slot_summary(",
            "func has_any_save(",
            "func find_most_recent_slot(",
            "func delete_save_slot(",
            "func save_slot_thumbnail(",
            "func load_slot_thumbnail(",
            "static func is_menu_action_pressed(",
            "static func is_drop_action_pressed(",
        ):
            self.assertIn(sym, reg_text)

        main_text = (ADDON_DIR / "scenes" / "Main.gd").read_text(encoding="utf-8")
        self.assertNotIn("keycode == KEY_M", main_text)
        self.assertIn("open_pause_on_cancel", main_text)
        self.assertIn("use_custom_title_screen", main_text)

        menu_text = (ADDON_DIR / "autoloads" / "MenuStack.gd").read_text(encoding="utf-8")
        self.assertNotIn("(Slot 0)", menu_text)
        self.assertNotIn("keycode == KEY_M", menu_text)
        self.assertNotIn("keycode == KEY_X", menu_text)
        for sym in (
            "signal save_menu_requested(",
            "signal load_menu_requested(",
            "var custom_save_load_handler:",
            "func close_pause_menu(",
            "func set_pause_status_message(",
            "func open_load_menu(",
        ):
            self.assertIn(sym, menu_text)

        md_text = (ADDON_DIR / "autoloads" / "MapDirector.gd").read_text(encoding="utf-8")
        for sym in (
            "signal title_entered()",
            "signal title_exited()",
            "func is_on_title(",
            "func is_in_field_map(",
            "func start_new_game(",
            "func set_camera_clamp_enabled(",
            "func get_camera_clamp_enabled(",
        ):
            self.assertIn(sym, md_text)

        sfx_text = (ADDON_DIR / "autoloads" / "ScreenFX.gd").read_text(encoding="utf-8")
        self.assertIn("func is_title_overlay_active(", sfx_text)

    def test_headless_godot_runtime_upgrades(self) -> None:
        godot_bin = shutil.which("godot")
        if godot_bin is None:
            self.skipTest("godot binary not found on PATH")

        sandbox_dir = ROOT / "build" / "_test_runtime_upgrades"
        if sandbox_dir.exists():
            shutil.rmtree(sandbox_dir)

        try:
            proj_dir = sandbox_dir / "proj"
            user_home = sandbox_dir / "home"
            user_data = sandbox_dir / "xdg_data"
            user_config = sandbox_dir / "xdg_config"
            shutil.copytree(RUNTIME_DIR, proj_dir)
            user_home.mkdir(parents=True, exist_ok=True)
            user_data.mkdir(parents=True, exist_ok=True)
            user_config.mkdir(parents=True, exist_ok=True)

            runner_path = proj_dir / "VerifyRunner.gd"
            runner_path.write_text(VERIFY_RUNNER_GD, encoding="utf-8")
            pg_path = proj_dir / "project.godot"
            pg_text = pg_path.read_text(encoding="utf-8")
            pg_text = pg_text.replace(
                'TouchControls="*res://addons/shinbun_runtime/autoloads/TouchControls.gd"',
                'TouchControls="*res://addons/shinbun_runtime/autoloads/TouchControls.gd"\nVerifyRunner="*res://VerifyRunner.gd"',
            )
            pg_path.write_text(pg_text, encoding="utf-8")

            env = os.environ.copy()
            env["HOME"] = str(user_home)
            env["XDG_DATA_HOME"] = str(user_data)
            env["XDG_CONFIG_HOME"] = str(user_config)

            try:
                proc = subprocess.run(
                    [godot_bin, "--headless", "--path", str(proj_dir)],
                    stdout=subprocess.PIPE,
                    stderr=subprocess.STDOUT,
                    text=True,
                    timeout=20,
                    env=env,
                    check=False,
                )
            except subprocess.TimeoutExpired as exc:
                out = exc.stdout.decode("utf-8", errors="replace") if isinstance(exc.stdout, bytes) else (exc.stdout or "")
                self.fail(f"Godot verify runner timed out:\n{out}")
            self.assertEqual(proc.returncode, 0, f"Godot verify runner failed:\n{proc.stdout}")
            self.assertIn("VERIFY_ALL_PASSED", proc.stdout, f"Missing pass marker:\n{proc.stdout}")
            self.assertNotIn("SCRIPT ERROR:", proc.stdout)
            self.assertNotIn("Parse Error:", proc.stdout)
            self.assertNotIn("VERIFY_FAIL:", proc.stdout)
        finally:
            if sandbox_dir.exists():
                shutil.rmtree(sandbox_dir)


if __name__ == "__main__":
    unittest.main()
