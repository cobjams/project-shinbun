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

	# 5a. Built-in TitleSaveMenu autoload + custom title screen hook & signals
	var tsm := get_node_or_null("/root/TitleSaveMenu")
	_assert(tsm != null, "TitleSaveMenu autoload present")
	_assert(bool(tsm.get("enabled")), "TitleSaveMenu enabled by default")
	var host := MapDirector.get("_host") as Node
	_assert(host != null, "Main host registered")
	var title_layer := host.get("title_layer") as CanvasLayer
	_assert(title_layer != null, "title_layer present")
	_assert(MapDirector.is_on_title(), "Starts on title")
	_assert(MapDirector.use_custom_title_screen, "TitleSaveMenu enables use_custom_title_screen by default")
	_assert(not title_layer.visible, "Stock title_layer must stay hidden when use_custom_title_screen=true")
	_assert(tsm.visible and tsm.get_title_state() == tsm.TitleState.ATTRACT, "TitleSaveMenu starts in ATTRACT")
	_assert(not ScreenFX.is_title_overlay_active(), "ScreenFX title overlay inactive")
	_assert(_title_entered_count >= 1, "title_entered emitted on startup")

	GameRegistry.set_debug_mode_test_override(false)
	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	await get_tree().process_frame
	_assert(MapDirector.is_on_title(), "Stock title input must be suppressed when use_custom_title_screen=true")
	_assert(tsm.get_title_state() == tsm.TitleState.MENU, "Pressing accept opens TitleSaveMenu start menu")
	_assert(not ("debug" in tsm.get_menu_option_ids()), "TitleSaveMenu omits Debug option when debug mode disabled")

	GameRegistry.set_debug_mode_test_override(true)
	tsm.call("_rebuild_title_menu_options")
	_assert("debug" in tsm.get_menu_option_ids(), "TitleSaveMenu includes Debug option when playtest debug enabled")
	tsm.call("_open_title_options")
	await get_tree().process_frame
	var opts_rows: Array = tsm.get("_options_rows")
	var has_tsm_tc := false
	for r in opts_rows:
		if r is Label and (r as Label).text.contains("Touch Controls"):
			has_tsm_tc = true
	_assert(has_tsm_tc, "TitleSaveMenu Options exposes Touch Controls mode row")

	# Save slot card right-side DEBUG badge via SaveSlotHelper
	GameRegistry.set_debug_encounters_override(false)
	_assert(GameRegistry.save_game(0, Vector2i(1, 1), 2, true), "Save debug-tainted slot 0")
	GameRegistry.clear_debug_encounters_override()
	GameRegistry.debug_tainted = false
	tsm.call("_open_title_slots")
	await get_tree().process_frame
	var title_cards: Array = tsm.get("_title_slot_ui").get("cards")
	var t_dbg_badge := title_cards[0].get("debug_badge") as Control
	var t_dbg_lbl := title_cards[0].get("debug_label") as Label
	var t_l1 := title_cards[0].get("line1") as Label
	_assert(t_dbg_badge != null and t_dbg_badge.visible and t_dbg_lbl.text == "DEBUG", "TitleSaveMenu shows DEBUG badge on tainted slot")
	_assert(t_dbg_badge.global_position.x > t_l1.global_position.x, "DEBUG badge appears on right side of slot header")
	GameRegistry.delete_save_slot(0)

	await MapDirector.start_new_game()
	await get_tree().process_frame
	_assert(not MapDirector.is_on_title(), "start_new_game exits title")
	_assert(_title_exited_count >= 1, "title_exited emitted on start_new_game")
	_assert(MapDirector.get_current_map_node() != null, "Demo map loaded")

	MapDirector.return_to_title()
	await get_tree().process_frame
	_assert(MapDirector.is_on_title(), "return_to_title sets on_title")
	_assert(not title_layer.visible, "return_to_title must not flash stock title_layer when use_custom_title_screen=true")

	tsm.set_enabled(false)
	_assert(not MapDirector.use_custom_title_screen and title_layer.visible, "TitleSaveMenu.set_enabled(false) reveals stock title_layer")
	_assert(MenuStack.custom_save_load_handler == null, "TitleSaveMenu.set_enabled(false) clears custom_save_load_handler")
	tsm.set_enabled(true)
	_assert(MapDirector.use_custom_title_screen and not title_layer.visible, "TitleSaveMenu.set_enabled(true) re-enables custom title screen")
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
	_assert(tsm.get_parent() == gvp, "Built-in TitleSaveMenu framed inside GameViewport")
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

	# Touch L1 & R1 shoulder buttons in upper-left / upper-right + simultaneous D-pad
	var l1_center := TouchControls.get_button_center("l1")
	var r1_center := TouchControls.get_button_center("r1")
	var l1_rect := TouchControls.get_button_rect("l1")
	var r1_rect := TouchControls.get_button_rect("r1")
	_assert(l1_rect.size.x > 0.0 and l1_rect.position.x >= 30.0, "L1 pill inside left safe area")
	_assert(r1_rect.size.x > 0.0 and r1_rect.end.x <= 610.0, "R1 pill inside right safe area")
	_assert(is_equal_approx(l1_center.x, TouchControls.get_dpad_center().x) and l1_center.y < TouchControls.get_dpad_center().y - 40.0, "L1 centered above D-pad")
	_assert(is_equal_approx(r1_center.x, TouchControls.get_diamond_center().x) and r1_center.y < TouchControls.get_diamond_center().y - 40.0, "R1 centered above diamond")
	_send_touch(0, xf * (TouchControls.get_dpad_center() + Vector2(-20.0, 0.0)), true)
	_send_touch(1, xf * l1_center, true)
	_send_touch(2, xf * r1_center, true)
	await get_tree().process_frame
	_assert(Input.is_action_pressed("ui_left"), "Touch D-pad asserts ui_left with L1/R1")
	_assert(Input.is_action_pressed("shinbun_l1"), "Touch L1 asserts shinbun_l1")
	_assert(Input.is_action_pressed("shinbun_r1"), "Touch R1 asserts shinbun_r1")
	_send_touch(0, Vector2.ZERO, false)
	_send_touch(1, Vector2.ZERO, false)
	_send_touch(2, Vector2.ZERO, false)
	await get_tree().process_frame
	_assert(not Input.is_action_pressed("ui_left"), "Touch D-pad releases ui_left")
	_assert(not Input.is_action_pressed("shinbun_l1"), "Touch L1 releases shinbun_l1")
	_assert(not Input.is_action_pressed("shinbun_r1"), "Touch R1 releases shinbun_r1")
	var _step_wait := 0
	while PartyCaterpillar.is_stepping and _step_wait < 40:
		_step_wait += 1
		await get_tree().process_frame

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

	# 1b. TouchControls DisplayMode (Auto / On / Off) and auto-hide on controller / keyboard
	TouchControls.set_test_mobile_override(true)
	TouchControls.set_display_mode(TouchControls.DisplayMode.OFF, false)
	await get_tree().process_frame
	_assert(not TouchControls.is_overlay_enabled(), "DisplayMode.OFF disables TouchControls on mobile")
	TouchControls.set_display_mode(TouchControls.DisplayMode.ON, false)
	await get_tree().process_frame
	_assert(TouchControls.is_overlay_enabled(), "DisplayMode.ON forces TouchControls on")
	TouchControls.set_display_mode(TouchControls.DisplayMode.AUTO, false)
	await get_tree().process_frame
	_assert(TouchControls.is_overlay_enabled(), "DisplayMode.AUTO enables TouchControls on mobile without external input")
	TouchControls.set_test_connected_joypads([0])
	await get_tree().process_frame
	_assert(not TouchControls.is_overlay_enabled(), "DisplayMode.AUTO auto-hides when controller connected")
	TouchControls.set_test_connected_joypads([])
	await get_tree().process_frame
	_assert(TouchControls.is_overlay_enabled(), "DisplayMode.AUTO restores when controller disconnected")
	var emu_key := InputEventKey.new()
	emu_key.device = InputEvent.DEVICE_ID_EMULATION
	emu_key.keycode = KEY_M
	emu_key.pressed = true
	TouchControls.call("_track_external_input", emu_key)
	_assert(TouchControls.is_overlay_enabled(), "Emulated touch key does not auto-hide TouchControls")
	var real_key := InputEventKey.new()
	real_key.device = 0
	real_key.keycode = KEY_A
	real_key.pressed = true
	TouchControls.call("_track_external_input", real_key)
	await get_tree().process_frame
	_assert(not TouchControls.is_overlay_enabled(), "Physical keyboard input auto-hides TouchControls")
	var touch_restore := InputEventScreenTouch.new()
	touch_restore.index = 0
	touch_restore.pressed = true
	TouchControls.call("_track_external_input", touch_restore)
	await get_tree().process_frame
	_assert(TouchControls.is_overlay_enabled(), "Screen touch restores TouchControls when only keyboard had been detected")
	TouchControls.set_test_connected_joypads(null)
	TouchControls.set_test_mobile_override(null)
	TouchControls.reset_external_input_detection()
	TouchControls.set_display_mode(TouchControls.DisplayMode.AUTO, false)
	await get_tree().process_frame
	await get_tree().process_frame
	var has_tc_sys := false
	for s_opt in MenuStack.call("_get_system_menu_options"):
		if String(s_opt["id"]) == "touch_controls":
			has_tc_sys = true
	_assert(has_tc_sys, "Pause system settings exposes touch_controls option")
	var has_tc_title := false
	for t_opt in MenuStack.call("_get_title_settings_options"):
		if String(t_opt["id"]) == "touch_controls":
			has_tc_title = true
	_assert(has_tc_title, "Title settings exposes touch_controls option")
	_assert(MenuStack.get_parent() == get_tree().root, "MenuStack restored to root")
	_assert(host.get_parent() == get_tree().root, "Main restored to root")
	_assert(get_tree().current_scene == host, "current_scene restored after unframing")
	_assert(tsm.get_parent() == get_tree().root, "TitleSaveMenu restored to root after unframing")
	tsm.set_enabled(false)
	_assert(not MapDirector.use_custom_title_screen and MapDirector.open_pause_on_cancel, "Disabling TitleSaveMenu restores stock title and open_pause_on_cancel")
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
	var resized_thumb := GameRegistry.resize_save_thumbnail(Image.create(16, 16, false, Image.FORMAT_RGBA8))
	_assert(resized_thumb != null and resized_thumb.get_size() == GameRegistry.SAVE_THUMB_SIZE, "resize_save_thumbnail scales to SAVE_THUMB_SIZE via autoload instance")
	_assert(ScreenFX.psx_rgb_to_modulate(Vector3i(128, 128, 128)).is_equal_approx(Color(1.0, 1.0, 1.0, 1.0)), "psx_rgb_to_modulate converts neutral RGB via autoload instance")
	_assert(not TouchControls.is_mobile_device(), "is_mobile_device returns false in headless mode via autoload instance")
	var tmp_spr := Sprite2D.new()
	PartyCaterpillar.apply_char_sprite_frame(tmp_spr, null, 0, 2)
	tmp_spr.free()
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

	# 6. Round 3 fixes (Items #1-#10 + continuous scroll)
	# #1: Poison step red flash triggers per step even at HP == 1
	await MapDirector.start_new_game()
	await get_tree().process_frame
	_assert(GameRegistry.party.size() >= 1, "Party initialized for poison test")
	GameRegistry.party[0]["status_flags"] = GameRegistry.STATUS_POISON
	GameRegistry.party[0]["hp"] = 5
	PartyCaterpillar.poison_flash_count = 0
	GameRegistry.tick_overworld_poison()
	_assert(int(GameRegistry.party[0]["hp"]) == 4, "Poison reduces HP by 1")
	_assert(PartyCaterpillar.poison_flash_count == 1, "Poison flashes member on step")
	GameRegistry.party[0]["hp"] = 1
	GameRegistry.tick_overworld_poison()
	_assert(int(GameRegistry.party[0]["hp"]) == 1, "Poison stops at 1 HP in overworld")
	_assert(PartyCaterpillar.poison_flash_count == 2, "Poison still flashes at 1 HP")

	# #4 & #7: Menu BGM ducking (no pause), SFX/Music volume controls & persistence
	_assert(AudioDirector.base_sfx_volume_db <= -10.0, "Base SFX volume attenuated")
	AudioDirector.set_music_volume(0.6)
	AudioDirector.set_sfx_volume(0.5)
	_assert(is_equal_approx(AudioDirector.music_volume, 0.6), "set_music_volume updates property")
	_assert(is_equal_approx(AudioDirector.sfx_volume, 0.5), "set_sfx_volume updates property")
	_assert(FileAccess.file_exists(AudioDirector.AUDIO_SETTINGS_PATH), "Audio settings persisted")
	AudioDirector.pause_bgm_for_menu()
	_assert(float(AudioDirector.get("_menu_duck_scalar")) < 0.9, "Menu ducks BGM volume instead of pausing")
	AudioDirector.resume_bgm_from_menu()
	_assert(is_equal_approx(float(AudioDirector.get("_menu_duck_scalar")), 1.0), "Resume restores BGM volume scalar")
	AudioDirector.set_music_volume(1.0)
	AudioDirector.set_sfx_volume(1.0)

	# #2 & #3: Consuming item plays choice_confirm_sfx (4, not 10) & crowded party selector uses separate HP/MP labels
	var scache := AudioDirector.get("_stream_cache") as Dictionary
	scache["res://audio/sfx/sfx_004.wav"] = AudioStreamWAV.new()
	scache["res://audio/sfx/sfx_010.wav"] = AudioStreamWAV.new()
	var played_sfx_ids: Array = []
	var on_sfx := func(sid: int, _pitch: float) -> void:
		played_sfx_ids.append(sid)
	AudioDirector.sfx_played.connect(on_sfx)
	GameRegistry.items_by_id[901] = {"id": 901, "name": "TestPotion", "item_type": 7, "sub_type": 0, "power": 20, "break_rate_idx": 7, "can_drop": true, "can_sell": true}
	GameRegistry.add_item(901, 2)
	var second_hero := GameRegistry.create_hero(1)
	second_hero["id"] = 2
	second_hero["name"] = "AllyTwo"
	GameRegistry.party.append(second_hero)
	MenuStack.open_pause_menu()
	await get_tree().process_frame
	MenuStack.set("_pause_tab", "item")
	MenuStack.set("_pause_target_picking", true)
	MenuStack.set("_pause_target_kind", "item")
	MenuStack.set("_pause_target_id", 901)
	MenuStack.call("_render_pause_menu")
	var mwin_root := MenuStack.get("_menu_windows_root") as Control
	var found_mp_lbl := false
	for ch in mwin_root.get_children():
		for sub in ch.find_children("*", "Label", true, false):
			var l := sub as Label
			if l.text.begins_with("MP ") or l.text.begins_with(GameRegistry.get_term("mp", "MP") + " "):
				found_mp_lbl = true
	_assert(found_mp_lbl, "Party target selector renders separate MP label with spacing")
	played_sfx_ids.clear()
	MenuStack.call("_apply_pause_item_on_hero", 901, 0, -1)
	_assert(MenuStack.choice_confirm_sfx in played_sfx_ids and not (10 in played_sfx_ids), "Consuming item plays confirm SFX 4, not SFX 10")
	AudioDirector.sfx_played.disconnect(on_sfx)
	MenuStack.close_pause_menu(true)
	await get_tree().process_frame

	# #8 & #8b: Equip menu displays 8 filtered rows + continuous scroll steps clamped
	for gi in range(9):
		var gid := 910 + gi
		GameRegistry.items_by_id[gid] = {"id": gid, "name": "Gear%d" % gi, "item_type": 1, "type": 1, "slot_kind": "rhand", "power": 5 + gi, "equip_mask": 0, "can_drop": true, "can_sell": true}
		GameRegistry.add_item(gid, 1)
	MenuStack.open_pause_menu()
	await get_tree().process_frame
	MenuStack.set("_pause_tab", "equip")
	MenuStack.set("_equip_stage", "item")
	MenuStack.set("_equip_slot_cur", 2) # rhand
	MenuStack.set("_pause_sub_cur", 0)
	MenuStack.call("_render_pause_menu")
	var gear_rows := 0
	for ch in mwin_root.get_children():
		for sub in ch.find_children("*", "Label", true, false):
			if (sub as Label).text.begins_with("Gear"):
				gear_rows += 1
	_assert(gear_rows == 8, "Equip menu renders 8 gear rows (got %d)" % gear_rows)
	var stepped: bool = bool(MenuStack.call("_step_menu_scroll_action", "ui_down", true))
	_assert(stepped and int(MenuStack.get("_pause_sub_cur")) == 1, "Continuous scroll advances equip cursor")
	MenuStack.close_pause_menu(true)
	await get_tree().process_frame

	# #6: Skill shop accepts equipped req_item, does NOT remove it, and shows description in lower panel
	GameRegistry.items_by_id[920] = {"id": 920, "name": "KeyGear", "item_type": 1, "power": 3, "equip_mask": 0, "can_drop": false, "can_sell": true}
	GameRegistry.party[0]["equip"]["rhand"] = 920
	GameRegistry.classes_by_id[95] = {"id": 95, "name": "TestClass", "ability_id": 3, "stat_mods": [2, 0, 0, 0, 0, 0, 0], "s_atk_learns": [], "req_item_id": 920, "req_level": 255, "req_prev_skill_id": 0, "req_switch_id": 0xFFFF, "eligible_hero_mask": 0xFFFF}
	_assert(GameRegistry.can_hero_change_skill(GameRegistry.party[0], 95), "Skill condition satisfied by equipped item")
	MenuStack.open_shop([95], "skill")
	await get_tree().process_frame
	var sk_desc := String(MenuStack.call("_format_skill_description", GameRegistry.classes_by_id[95]))
	_assert(sk_desc.contains("1/2 MP Cost") and sk_desc.contains("Req: KeyGear"), "Skill description formats ability & req: " + sk_desc)
	MenuStack.call("_confirm_shop_action")
	_assert(int(GameRegistry.party[0]["class_id"]) == 95, "Hero learned skill from skill shop")
	_assert(GameRegistry.has_item_including_equipped(920), "Skill shop did NOT remove required item")
	MenuStack.set("_shop_stage", "root")
	MenuStack.call("_hide_menu_overlay")
	MenuStack.modal_closed.emit()
	await get_tree().process_frame

	# #7 Title Settings menu + #9 Magic summon message + #10 XL monster solo spawn
	MapDirector.return_to_title()
	await get_tree().process_frame
	_assert(String((host.get("_title_menu_lbl") as Label).text).contains("Settings"), "Title menu displays Settings option")
	MenuStack.open_title_settings_menu()
	await get_tree().process_frame
	_assert(MenuStack.get_active_mode() == "title_settings", "Title settings menu opens cleanly")
	MenuStack.modal_closed.emit()
	await get_tree().process_frame

	var msg_inv := BattleSystem.format_magic_summon_message("Jim", {"name": "Migraine", "verb_id": 0x22})
	_assert(msg_inv == "Jim: Invoke Migraine!", "Magic verb 0x22 -> Invoke: " + msg_inv)
	var msg_rel := BattleSystem.format_magic_summon_message("Jim", {"name": "Sarcasm", "verb_id": 0x2D})
	_assert(msg_rel == "Jim: Release Sarcasm!", "Magic verb 0x2D -> Release: " + msg_rel)

	GameRegistry.monsters_by_id[901] = {"id": 901, "name": "GiantBoss", "width": 240, "height": 120, "hp": 100, "mp": 0, "atk": 10, "def": 5, "agi": 5, "mdef": 5, "exp": 10, "gold": 10, "actions": [], "action_probs": []}
	GameRegistry.monsters_by_id[902] = {"id": 902, "name": "SmallImp", "width": 48, "height": 48, "hp": 10, "mp": 0, "atk": 3, "def": 2, "agi": 5, "mdef": 1, "exp": 2, "gold": 2, "actions": [], "action_probs": []}
	var xl_group: Array = host.call("_build_random_encounter_group", [901], 4)
	_assert(xl_group.size() == 1 and int(xl_group[0]) == 901, "Extra-large monster spawns solo in random encounter")
	BattleSystem.run_battle([901, 901], 0, false, 0)
	await get_tree().process_frame
	var active_enemies: Array = BattleSystem.get("_battle_state").get("enemies", [])
	_assert(active_enemies.size() == 1, "Extra-large monster caps battle [901, 901] to 1 monster (got %d)" % active_enemies.size())
	BattleSystem.set("_battle_finished_won", true)
	BattleSystem.set("_battle_ended_cleanly", true)
	BattleSystem.emit_signal("_modal_closed")
	await get_tree().process_frame

	# 11. Tabletop map_object (pass_byte & 0x10 != 0) OT Y-sort layering vs YSortLayer2
	var img24 := Image.create(24, 24, false, Image.FORMAT_RGBA8)
	var tex24 := ImageTexture.create_from_image(img24)
	var img48 := Image.create(24, 48, false, Image.FORMAT_RGBA8)
	var tex48 := ImageTexture.create_from_image(img48)
	var img_chr := Image.create(72, 96, false, Image.FORMAT_RGBA8)
	var tex_chr := ImageTexture.create_from_image(img_chr)
	var tex_cache: Dictionary = GameRegistry.get("_tex_cache")
	tex_cache["res://assets/sprites/_test_obj24.png"] = tex24
	tex_cache["res://assets/sprites/_test_obj48.png"] = tex48
	tex_cache["res://assets/sprites/_test_char.png"] = tex_chr
	var saved_mos: Dictionary = GameRegistry.map_objects.duplicate(true)
	GameRegistry.map_objects["9501"] = {
		"sprite_id": 9501, "width": 24, "height": 24,
		"passable": false, "pass_byte": 0x94,
		"cells": [{"dx": 0, "dy": 0, "passable": false, "pass_byte": 0x94}],
	}
	GameRegistry.map_objects["9502"] = {
		"sprite_id": 9502, "width": 24, "height": 24,
		"passable": false, "pass_byte": 0x84,
		"cells": [{"dx": 0, "dy": 0, "passable": false, "pass_byte": 0x84}],
	}
	GameRegistry.map_objects["9503"] = {
		"sprite_id": 9503, "width": 24, "height": 48,
		"passable": false, "pass_byte": 0x84,
		"cells": [
			{"dx": 0, "dy": 0, "passable": false, "pass_byte": 0x84},
			{"dx": 0, "dy": -1, "passable": true, "pass_byte": 0x10},
		],
	}

	var layer_map := Node2D.new()
	layer_map.name = "LayerTestMap"
	layer_map.y_sort_enabled = true
	layer_map.set_meta("map_width", 10)
	layer_map.set_meta("map_height", 15)
	var l2_ys := TileMapLayer.new()
	l2_ys.name = "YSortLayer2"
	l2_ys.z_index = 2
	l2_ys.y_sort_enabled = true
	l2_ys.y_sort_origin = -11
	layer_map.add_child(l2_ys)
	var ev_root := Node2D.new()
	ev_root.name = "Events"
	ev_root.z_index = 2
	ev_root.y_sort_enabled = true
	layer_map.add_child(ev_root)

	var test_ev_defs: Array = [
		{
			"event_id": 24, "x": 2, "y": 11,
			"pages": [{
				"page_index": 0, "sprite_type": "map_object", "sprite_id": 9501,
				"sprite_file": "_test_obj24.png", "trigger_byte": 122, "conditions": [],
			}],
		},
		{
			"event_id": 25, "x": 2, "y": 11,
			"pages": [{
				"page_index": 0, "sprite_type": "map_object", "sprite_id": 9502,
				"sprite_file": "_test_obj24.png", "trigger_byte": 122, "conditions": [],
			}],
		},
		{
			"event_id": 26, "x": 2, "y": 11,
			"pages": [{
				"page_index": 0, "sprite_type": "map_object", "sprite_id": 9503,
				"sprite_file": "_test_obj48.png", "trigger_byte": 122, "conditions": [],
			}],
		},
		{
			"event_id": 27, "x": 3, "y": 5,
			"pages": [
				{
					"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 1,
					"sprite_file": "_test_char.png", "trigger_byte": 2, "func_name": "ev_27_p0",
					"conditions": [{"type": "switch_on", "switch_id": 77}],
				},
				{
					"page_index": 1, "sprite_type": "none", "sprite_id": 0,
					"sprite_file": "", "trigger_byte": 0, "func_name": "ev_27_p1", "conditions": [],
				},
			],
		},
		{
			"event_id": 28, "x": 1, "y": 8,
			"pages": [{
				"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 1,
				"sprite_file": "_test_char.png", "trigger_byte": 2, "conditions": [],
			}],
		},
		{
			"event_id": 29, "x": 2, "y": 8,
			"pages": [{
				"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 1,
				"sprite_file": "_test_char.png", "trigger_byte": 2, "conditions": [],
			}],
		},
	]
	for t_i in range(test_ev_defs.size()):
		var td: Dictionary = test_ev_defs[t_i]
		var area := Area2D.new()
		area.name = "Ev_%03d_ID%03d" % [t_i, int(td["event_id"])]
		area.position = Vector2(float(td["x"]) * 24.0, float(td["y"]) * 24.0)
		var col := CollisionShape2D.new()
		col.name = "CollisionShape2D"
		col.position = Vector2(12, 12)
		area.add_child(col)
		var spr := Sprite2D.new()
		spr.name = "EventSprite"
		spr.centered = false
		area.add_child(spr)
		ev_root.add_child(area)

	var ev_script := GDScript.new()
	ev_script.source_code = "extends Node2D\nvar map_width := 10\nvar map_height := 15\nvar EVENT_DEFS := []\nfunc get_event_defs() -> Array:\n\treturn EVENT_DEFS\nfunc ev_27_p0() -> void:\n\tpass\nfunc ev_27_p1() -> void:\n\tpass\n"
	ev_script.reload()
	layer_map.set_script(ev_script)
	layer_map.set("EVENT_DEFS", test_ev_defs)
	host.add_child(layer_map)
	EventDirector.bind_map(layer_map, false)
	await get_tree().process_frame

	var floor_root := layer_map.get_node_or_null("FloorEvents") as Node2D
	_assert(floor_root != null and floor_root.z_index == 1 and floor_root.y_sort_enabled, "FloorEvents has z_index=1 and y_sort_enabled=true")

	var ev_a := ev_root.get_node_or_null("Ev_000_ID024") as Area2D
	_assert(ev_a != null, "Event A (0x94 24x24) sorted under Events (z_index=2)")
	_assert(ev_a.position == Vector2(48.0, 266.0), "Event A nudged to y=266 > YSortLayer2 row 11 (265)")
	_assert((ev_a.get_node("EventSprite") as Sprite2D).offset == Vector2(0.0, -2.0), "Event A sprite offset compensated by -2px")
	_assert((ev_a.get_node("CollisionShape2D") as CollisionShape2D).position == Vector2(12.0, 10.0), "Event A collider center compensated by -2px")

	var ev_b := floor_root.get_node_or_null("Ev_001_ID025") as Area2D
	_assert(ev_b != null, "Event B (0x84 non-0x10 prop) parented to FloorEvents (z_index=1)")
	_assert(ev_b.position == Vector2(48.0, 264.0), "Event B un-nudged at y=264")
	_assert((ev_b.get_node("EventSprite") as Sprite2D).offset == Vector2(0.0, 0.0), "Event B sprite offset 0px")

	var ev_c := ev_root.get_node_or_null("Ev_002_ID026") as Area2D
	_assert(ev_c != null, "Event C (24x48 upper cell 0x10) sorted under Events (z_index=2)")
	_assert(ev_c.position == Vector2(48.0, 266.0), "Event C nudged to y=266")
	_assert((ev_c.get_node("EventSprite") as Sprite2D).offset == Vector2(0.0, -26.0), "Event C sprite offset -26px (24 - 48 - 2)")

	# Page/gfx switch off map_object resets nudge and position back to y=264
	var st_a: Dictionary = EventDirector.get("_event_states")[0]
	st_a["sprite_type"] = "builtin_char"
	st_a["sprite_id"] = 1
	st_a["sprite_file"] = "_test_char.png"
	EventDirector.refresh_event_sprite(0, false)
	_assert(ev_a.position == Vector2(48.0, 264.0), "Switching Event A to builtin_char resets position.y to 264")
	_assert(is_equal_approx(float(st_a.get("applied_ysort_nudge", -1.0)), 0.0), "Switching Event A to builtin_char resets applied_ysort_nudge to 0.0")
	_assert((ev_a.get_node("EventSprite") as Sprite2D).offset == Vector2(0.0, -8.0), "Switching Event A to builtin_char restores -8px char sprite offset")

	st_a["sprite_type"] = "none"
	st_a["sprite_id"] = 0
	st_a["sprite_file"] = ""
	EventDirector.refresh_event_sprite(0, false)
	_assert(ev_a.position == Vector2(48.0, 264.0) and is_equal_approx(float(st_a.get("applied_ysort_nudge", -1.0)), 0.0), "Switching Event A to none keeps nudge at 0.0")

	# #8: Switch changes during a running event chain do NOT flip other events' pages until the chain completes
	GameRegistry.set_switch(77, false)
	EventDirector.bind_map(layer_map, false)
	await get_tree().process_frame
	var st_27: Dictionary = EventDirector.get("_event_states")[3]
	_assert(not bool(st_27.get("applied_visible", true)), "Event 27 starts hidden while switch 77 is OFF")
	EventDirector.set("_cutscene_depth", 1)
	GameRegistry.set_switch(77, true)
	await get_tree().process_frame
	await get_tree().process_frame
	EventDirector.call("_ensure_pages_synced")
	_assert(not bool(st_27.get("applied_visible", true)), "Event 27 stays hidden while an event chain is still running")
	EventDirector.set("_cutscene_depth", 0)
	EventDirector.call("_on_event_chain_finished")
	_assert(bool(st_27.get("applied_visible", false)), "Event 27 page/graphics update once the event chain completes")
	GameRegistry.set_switch(77, false)
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(not bool(st_27.get("applied_visible", true)), "Idle switch change refreshes event pages (door/re-entry flows keep working)")
	GameRegistry.set_switch(77, true)
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(bool(st_27.get("applied_visible", false)), "Idle switch ON re-shows Event 27")

	# #12: Scripted MOVE_SELF/MOVE_EVENT_TO support wall-crossing while detouring around party/NPCs on walkable routes
	var saved_party_tiles: Array[Vector2i] = PartyCaterpillar.breadcrumb_tiles.duplicate()
	var saved_party_vis: bool = PartyCaterpillar.hero_visible
	var saved_party_ghost: bool = PartyCaterpillar.hero_ghost
	var saved_move_mode: int = EventDirector.scripted_move_mode
	PartyCaterpillar.hero_visible = true
	PartyCaterpillar.hero_ghost = false
	var st_28: Dictionary = EventDirector.get("_event_states")[4]
	var ev_stk: Array[int] = [4]
	EventDirector.set("_active_event_stack", ev_stk)
	_assert((EventDirector.get("_active_event_stack") as Array).size() == 1, "Typed active_event_stack populated")
	PartyCaterpillar.reset_trail(Vector2i(1, 7), 2)
	_assert(not bool(EventDirector.call("_can_event_step_to", 4, Vector2i(1, 7), true)), "Autonomous check avoids Party leader tile")
	_assert(not bool(EventDirector.call("_can_event_step_to", 4, Vector2i(2, 11), false)), "Terrain+object check flags solid map object at (2, 11)")
	# MOVE_SELF up 2: passes through the Party leader at (1, 7) to (1, 6)
	await EventDirector.move_active_event(0, 2, 0)
	_assert(st_28["grid_pos"] == Vector2i(1, 6), "MOVE_SELF up passes through Party leader to (1, 6), got %s" % [st_28["grid_pos"]])
	# MOVE_SELF right 1 & down 6: crosses solid map object at (2, 11) ("falling" over wall) to (2, 12)
	await EventDirector.move_active_event(1, 1, 0)
	await EventDirector.move_active_event(2, 6, 0)
	_assert(st_28["grid_pos"] == Vector2i(2, 12), "MOVE_SELF crosses solid map object at (2, 11) to (2, 12), got %s" % [st_28["grid_pos"]])
	# MOVE_SELF stops cleanly at map boundary (y=0)
	await EventDirector.move_active_event(0, 15, 0)
	_assert(st_28["grid_pos"] == Vector2i(2, 0), "MOVE_SELF stops at map edge y=0, got %s" % [st_28["grid_pos"]])
	# Return to (2, 10) and test MOVE_EVENT_TO crossing solid map object at (2, 11) in DETOUR_AROUND_PARTY mode
	await EventDirector.move_active_event(2, 10, 0)
	var wall_plan: Array = EventDirector.call("_plan_scripted_event_path", 4, Vector2i(2, 10), Vector2i(2, 12))
	_assert(wall_plan == [Vector2i(2, 11), Vector2i(2, 12)], "MOVE_EVENT_TO crosses solid map object directly without detouring (got %s)" % [wall_plan])
	await EventDirector.move_active_event_to(Vector2i(2, 12), 0)
	_assert(st_28["grid_pos"] == Vector2i(2, 12), "MOVE_EVENT_TO completes scripted move over solid map object to (2, 12), got %s" % [st_28["grid_pos"]])
	# Move back to (1, 8) and test DETOUR_AROUND_PARTY on walkable terrain blocked only by NPC Event 29 at (2, 8)
	await EventDirector.move_active_event(3, 1, 0)
	await EventDirector.move_active_event(0, 4, 0)
	_assert(st_28["grid_pos"] == Vector2i(1, 8), "Returned to (1, 8), got %s" % [st_28["grid_pos"]])
	PartyCaterpillar.reset_trail(Vector2i(4, 8), 2)
	if GameRegistry.party.size() >= 2:
		PartyCaterpillar.breadcrumb_tiles[1] = Vector2i(4, 7)
	var detour_plan: Array = EventDirector.call("_plan_scripted_event_path", 4, Vector2i(1, 8), Vector2i(3, 8))
	_assert(not detour_plan.is_empty() and not detour_plan.has(Vector2i(2, 8)) and detour_plan[detour_plan.size() - 1] == Vector2i(3, 8), "DETOUR_AROUND_PARTY detours around Event 29 at (2, 8) on walkable route (got %s)" % [detour_plan])
	await EventDirector.move_active_event_to(Vector2i(3, 8), 0)
	_assert(st_28["grid_pos"] == Vector2i(3, 8), "MOVE_EVENT_TO reaches (3, 8) via detour, got %s" % [st_28["grid_pos"]])
	# PS1_AUTHENTIC Inspector toggle skips detour and walks shorter axis first
	EventDirector.scripted_move_mode = EventDirector.ScriptedMoveMode.PS1_AUTHENTIC
	var auth_plan: Array = EventDirector.call("_plan_scripted_event_path", 4, Vector2i(1, 8), Vector2i(3, 8))
	_assert(auth_plan == [Vector2i(2, 8), Vector2i(3, 8)], "PS1_AUTHENTIC takes direct path without detouring (got %s)" % [auth_plan])
	var axis_plan: Array = EventDirector.call("_build_ps1_direct_path", Vector2i(1, 8), Vector2i(2, 11))
	_assert(axis_plan.size() == 4 and axis_plan[0] == Vector2i(2, 8) and axis_plan[1] == Vector2i(2, 9), "PS1 direct path walks shorter non-zero axis first (got %s)" % [axis_plan])
	EventDirector.scripted_move_mode = EventDirector.ScriptedMoveMode.DETOUR_AROUND_PARTY
	# MOVE_EVENT_TO along a 1-wide corridor where Party blocks the only route falls back to direct path through Party
	var mo_cells: Array[Vector2i] = [Vector2i(3, 7), Vector2i(3, 9), Vector2i(4, 7), Vector2i(4, 9), Vector2i(5, 7), Vector2i(5, 9)]
	var wall_states: Dictionary = EventDirector.get("_event_states")
	var wall_st: Dictionary = wall_states[0]
	var wall_cp: Dictionary = {}
	for wc in mo_cells:
		wall_cp[wc] = false
	var by_tile: Dictionary = EventDirector.get("_events_by_tile")
	for wc in mo_cells:
		var lst: Array = by_tile.get(wc, [])
		lst.append(0)
		by_tile[wc] = lst
	var saved_wall_cp: Variant = wall_st.get("cell_passable", {})
	wall_st["cell_passable"] = wall_cp
	PartyCaterpillar.reset_trail(Vector2i(4, 8), 1)
	await EventDirector.move_active_event_to(Vector2i(5, 8), 0)
	_assert(st_28["grid_pos"] == Vector2i(5, 8), "MOVE_EVENT_TO falls back to PS1 direct path through Party in 1-wide corridor to reach (5, 8), got %s" % [st_28["grid_pos"]])
	wall_st["cell_passable"] = saved_wall_cp
	for wc in mo_cells:
		var lst2: Array = by_tile.get(wc, [])
		lst2.erase(0)
		by_tile[wc] = lst2
	var empty_stk: Array[int] = []
	EventDirector.set("_active_event_stack", empty_stk)
	EventDirector.scripted_move_mode = saved_move_mode
	PartyCaterpillar.hero_visible = saved_party_vis
	PartyCaterpillar.hero_ghost = saved_party_ghost
	PartyCaterpillar.breadcrumb_tiles = saved_party_tiles

	EventDirector.bind_map(null, false)
	layer_map.queue_free()
	GameRegistry.map_objects = saved_mos
	await get_tree().process_frame

	# 12. Large monsters 1:1 pixel sizing + #11 Victory card
	GameRegistry.monsters_by_id[901] = {"id": 901, "name": "GiantBoss", "width": 240, "height": 120, "hp": 100, "mp": 0, "atk": 10, "def": 5, "agi": 5, "mdef": 5, "exp": 10, "gold": 10, "actions": [], "action_probs": []}
	GameRegistry.monsters_by_id[902] = {"id": 902, "name": "SmallImp", "width": 48, "height": 48, "hp": 10, "mp": 0, "atk": 3, "def": 2, "agi": 5, "mdef": 1, "exp": 2, "gold": 2, "actions": [], "action_probs": []}
	BattleSystem.run_battle([901], 0, false, 0)
	await get_tree().process_frame
	var xl_rects: Dictionary = BattleSystem.get("_enemy_slot_rects")
	_assert(xl_rects.has(0) and (xl_rects[0] as Rect2).size == Vector2(240.0, 120.0), "240x120 boss renders at 1:1 (got %s)" % [xl_rects.get(0, Rect2())])
	BattleSystem.set("_battle_finished_won", true)
	BattleSystem.set("_battle_ended_cleanly", true)
	BattleSystem.emit_signal("_modal_closed")
	await get_tree().process_frame

	BattleSystem.run_battle([902, 902], 0, false, 0)
	await get_tree().process_frame
	var sm_rects: Dictionary = BattleSystem.get("_enemy_slot_rects")
	_assert(sm_rects.has(0) and (sm_rects[0] as Rect2).size == Vector2(48.0, 48.0), "48x48 monster renders at 1:1 (got %s)" % [sm_rects.get(0, Rect2())])
	var layout_sm: Dictionary = BattleSystem.call("_get_battle_layout", Vector2(312.0, 204.0))
	var expected_sm_y := float(layout_sm["arena_top"]) + roundf((float(layout_sm["visible_arena_h"]) - 48.0) * 0.5)
	_assert(absf((sm_rects[0] as Rect2).position.y - expected_sm_y) <= 1.0, "48x48 monster vertically centered at y=%.1f (got %.1f)" % [expected_sm_y, (sm_rects[0] as Rect2).position.y])
	var vlogs: Array[String] = ["Hero strikes SmallImp for 99!"]
	BattleSystem.call("_handle_victory", vlogs)
	await get_tree().process_frame
	var vsum: Dictionary = BattleSystem.get("_battle_state").get("victory_summary", {})
	_assert(int(vsum.get("exp", 0)) == 4 and int(vsum.get("gold", 0)) == 4, "Victory summary tracks EXP/Gold")
	var sub_vbox := BattleSystem.get("_sub_menu_vbox") as VBoxContainer
	var sub_panel := BattleSystem.get("_sub_menu_panel") as PanelContainer
	var v_texts: Array[String] = []
	var v_title_fs := 0
	var v_reward_fs := 0
	var v_prompt_fs := 0
	for lbl in sub_vbox.find_children("*", "Label", true, false):
		var l := lbl as Label
		v_texts.append(l.text)
		var lfs := l.get_theme_font_size("font_size")
		if l.text == "VICTORY!":
			v_title_fs = lfs
		elif l.text.contains("+4"):
			v_reward_fs = lfs
		elif l.text.contains("Press OK"):
			v_prompt_fs = lfs
	var v_joined := "\n".join(v_texts)
	_assert(v_joined.contains("VICTORY!") and v_joined.contains("+4") and not v_joined.contains("Hero strikes"), "Victory card shows clean summary without combat noise: " + v_joined)
	_assert(v_title_fs >= 14 and v_reward_fs >= 12 and v_prompt_fs >= 10, "Victory box font sizes increased (title=%d, reward=%d, prompt=%d)" % [v_title_fs, v_reward_fs, v_prompt_fs])
	_assert(sub_panel.position.y + sub_panel.size.y < float(layout_sm["cards_y"]), "Victory panel stays above hero cards")
	BattleSystem.set("_battle_finished_won", true)
	BattleSystem.set("_battle_ended_cleanly", true)
	BattleSystem.emit_signal("_modal_closed")
	await get_tree().process_frame

	# 13. Confirm dialogues for Return to Title & Item Drop
	await MapDirector.start_new_game()
	await get_tree().process_frame
	GameRegistry.items_by_id[930] = {"id": 930, "name": "TestPotion", "item_type": 7, "sub_type": 0, "power": 20, "can_drop": true, "can_sell": true}
	GameRegistry.add_item(930, 2)
	MenuStack.open_pause_menu()
	await get_tree().process_frame
	MenuStack.set("_pause_tab", "item")
	MenuStack.set("_pause_sub_cur", GameRegistry.get_inventory_and_equipped_ids().find(930))
	MenuStack.call("_render_pause_menu")
	_send_action("shinbun_drop", true)
	_send_action("shinbun_drop", false)
	await get_tree().process_frame
	_assert(String(MenuStack.get("_pause_confirm_kind")) == "drop_item" and int(MenuStack.get("_pause_confirm_cur")) == 1, "Drop prompts confirmation defaulting to No")
	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	await get_tree().process_frame
	_assert(String(MenuStack.get("_pause_confirm_kind")) == "" and GameRegistry.get_item_count(930) == 2, "Cancelling drop keeps item count 2")
	_send_action("shinbun_drop", true)
	_send_action("shinbun_drop", false)
	await get_tree().process_frame
	_send_action("ui_left", true)
	_send_action("ui_left", false)
	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	await get_tree().process_frame
	_assert(GameRegistry.get_item_count(930) == 1, "Confirming drop decrements item count to 1")

	MenuStack.set("_pause_tab", "system")
	var s_opts: Array = MenuStack.call("_get_system_menu_options")
	MenuStack.set("_pause_sub_cur", s_opts.size() - 1)
	MenuStack.call("_render_pause_menu")
	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	await get_tree().process_frame
	_assert(String(MenuStack.get("_pause_confirm_kind")) == "return_title" and int(MenuStack.get("_pause_confirm_cur")) == 1, "Return to Title prompts confirmation defaulting to No")
	_send_action("ui_cancel", true)
	_send_action("ui_cancel", false)
	await get_tree().process_frame
	_assert(not MapDirector.is_on_title() and MenuStack.get_active_mode() == "pause", "Cancelling Return to Title stays in pause menu")
	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	await get_tree().process_frame
	_send_action("ui_left", true)
	_send_action("ui_left", false)
	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(MapDirector.is_on_title(), "Confirming Return to Title returns to main menu")
	await MapDirector.start_new_game()
	await get_tree().process_frame

	# 14. Specific buff/debuff/barrier labels + monster magic battle messages + confuse/status recovery
	var eff23 := String(MenuStack.call("_format_magic_effect", {"effect_id": 23, "power": 6, "range": 2}))
	_assert(eff23 == "DEF +6 (All)", "Effect 23 formats specific stat name (got %s)" % eff23)
	var eff22 := String(MenuStack.call("_format_magic_effect", {"effect_id": 22, "power": 10, "range": 0}))
	_assert(eff22 == "STR +10 (Single)", "Effect 22 formats STR +10 (got %s)" % eff22)
	var eff13 := String(MenuStack.call("_format_magic_effect", {"effect_id": 13, "power": 5, "range": 0}))
	_assert(eff13 == "DEF -5 (Single)", "Effect 13 formats DEF -5 (got %s)" % eff13)
	var eff26 := String(MenuStack.call("_format_magic_effect", {"effect_id": 26, "power": 0, "range": 1}))
	_assert(eff26 == "Reflect Magic (All)", "Effect 26 formats Reflect Magic (got %s)" % eff26)

	var prev_spd: int = BattleSystem.battle_message_speed
	BattleSystem.battle_message_speed = BattleSystem.BATTLE_MSG_SPEED_NORMAL
	BattleSystem.set("_battle_state", {"enemies": [{"mon": {"name": "Slime", "mdef": 0, "magic_class": 3, "magic_resist": [0, 0, 0, 0]}, "hp": 30, "maxHp": 30, "status_flags": 0}], "hero_states": [{"atk_mod": 0, "def_mod": 0, "agi_mod": 0, "shield": 0}], "log": "", "banner_text": ""})
	var mlogs: Array[String] = []
	await BattleSystem.call("_apply_offensive_magic_to_actor", 13, 8, 3, {}, GameRegistry.party[0], BattleSystem.get("_battle_state")["hero_states"][0], true, 0, 0, false, "Slime", "Jacob+1", "Slime: Jacob+1!", mlogs, false, false, false)
	_assert(int(BattleSystem.get("_battle_state")["hero_states"][0]["def_mod"]) == -8, "Enemy DEF debuff applies to hero_states def_mod")
	_assert(mlogs.size() >= 1 and mlogs[0].contains("DEF decreased (-8)"), "Monster debuff logs specific stat effect: " + str(mlogs))
	_assert(String(BattleSystem.get("_battle_state").get("log", "")).contains("DEF decreased (-8)"), "Monster magic message logged cleanly at Normal speed")
	BattleSystem.battle_message_speed = prev_spd

	var prev_hp := int(GameRegistry.party[0].get("hp", 30))
	var prev_max_hp := int(GameRegistry.party[0].get("maxHp", 30))
	GameRegistry.party[0]["maxHp"] = 999
	GameRegistry.party[0]["hp"] = 999
	GameRegistry.party[0]["status_flags"] = GameRegistry.STATUS_POISON | GameRegistry.STATUS_CONFUSE | GameRegistry.STATUS_SLEEP | GameRegistry.STATUS_SILENCE
	BattleSystem.run_battle([902], 0, true, 1)
	await get_tree().process_frame
	BattleSystem.set("_battle_finished_won", true)
	BattleSystem.set("_battle_ended_cleanly", true)
	BattleSystem.emit_signal("_modal_closed")
	await get_tree().process_frame
	var post_flags := int(GameRegistry.party[0].get("status_flags", 0))
	_assert((post_flags & GameRegistry.STATUS_POISON) != 0 and (post_flags & (GameRegistry.STATUS_CONFUSE | GameRegistry.STATUS_SLEEP | GameRegistry.STATUS_SILENCE)) == 0, "Battle end clears Confuse/Sleep/Silence while keeping Poison (got 0x%X)" % post_flags)
	GameRegistry.party[0]["status_flags"] = 0
	GameRegistry.party[0]["maxHp"] = prev_max_hp
	GameRegistry.party[0]["hp"] = prev_hp

	# 15. 1-based equip_mask ("Who" setting) bitmask check (1 << hero_id)
	var colby_hook := {"id": 940, "name": "ColbyHook", "item_type": 1, "slot_kind": "rhand", "equip_mask": 0x0009}
	var jim_mop := {"id": 941, "name": "JimMop", "item_type": 1, "slot_kind": "rhand", "equip_mask": 0x005F}
	_assert(not GameRegistry.can_hero_equip({"id": 1}, colby_hook), "Hero 1 cannot equip 0x0009 (bit 1 unset)")
	_assert(GameRegistry.can_hero_equip({"id": 3}, colby_hook), "Hero 3 (Colby) can equip 0x0009 (bit 3 set)")
	_assert(not GameRegistry.can_hero_equip({"id": 5}, jim_mop), "Hero 5 (Cart) cannot equip 0x005F (bit 5 unset)")
	_assert(GameRegistry.can_hero_equip({"id": 6}, jim_mop), "Hero 6 (Jim) can equip 0x005F (bit 6 set)")

	# 16. Window skins do not clip 3rd row of dialogue
	var prev_skin: int = MenuStack.psx_window_skin_style
	var three_line := "Speaker:\n  Line one of dialogue.\n  Line two and line three!"
	for skin_id in [0, 1, 2, 3]:
		MenuStack.psx_window_skin_style = skin_id
		MenuStack.call("_fit_dialogue_box_for_chunk", three_line, Vector2(312.0, 204.0))
		var dbox := MenuStack.get("_dialogue_box") as PanelContainer
		var dlbl := MenuStack.get("_dialogue_label") as Label
		var dm: Dictionary = MenuStack.call("_get_dialogue_box_margins")
		var inner_h := dbox.size.y - float(dm["top"]) - float(dm["bottom"])
		var font := dlbl.get_theme_font("font")
		var lh := ceilf(font.get_height(MenuStack.dialogue_font_size)) if font != null else 15.0
		var req_h := 3.0 * lh + 4.0
		_assert(inner_h >= req_h, "Skin %d dialogue inner_h (%.1f) >= 3-line height (%.1f)" % [skin_id, inner_h, req_h])
	MenuStack.psx_window_skin_style = prev_skin

	# 17. Opening quotes (0x201C -> 0xA6) vs closing quotes (0x22)
	var q_fmt := MenuStack.format_psx_quotes('It says: "OFFICE" and ("Test")')
	_assert(q_fmt == 'It says: \u201cOFFICE" and (\u201cTest")', "format_psx_quotes converts opening quotes only (got %s)" % q_fmt)
	var font_img := Image.create(256, 240, false, Image.FORMAT_RGBA8)
	font_img.fill(Color(0, 0, 0, 0))
	font_img.set_pixel((0x22 & 0xF) * 16 + 3, (0x22 >> 4) * 16 + 1, Color(1, 1, 1, 1))
	font_img.set_pixel((0xA6 & 0xF) * 16 + 2, (0xA6 >> 4) * 16 + 1, Color(1, 1, 1, 1))
	var test_font := MenuStack.call("_build_com681_bitmap_font", ImageTexture.create_from_image(font_img), false) as FontFile
	_assert(test_font != null, "Synthetic COM681 bitmap font builds")
	var uv_open: Rect2 = test_font.get_glyph_uv_rect(0, Vector2i(12, 0), 0x201C)
	var uv_close: Rect2 = test_font.get_glyph_uv_rect(0, Vector2i(12, 0), 0x22)
	_assert(uv_open.position == Vector2(float((0xA6 & 0xF) * 16), float((0xA6 >> 4) * 16)), "U+201C maps to cell 0xA6 (got %s)" % [uv_open])
	_assert(uv_close.position == Vector2(float((0x22 & 0xF) * 16), float((0x22 >> 4) * 16)), "ASCII 0x22 maps to cell 0x22 (got %s)" % [uv_close])

	# 18. Battle message strip clears hero cards (including forward-step), full 4-sided card bottom edge fits across skins 0..3, & PS1 defeat/recoil/bevel/3-row/slide-in defaults
	_assert(BattleSystem.hero_hit_screen_shake == false, "PS1 default disables full-screen hero hit shake")
	_assert(BattleSystem.hero_hit_screen_flash == true, "Red screen flash remains enabled by default")
	_assert(BattleSystem.psx_beveled_party_cards == true, "PS1 2-tone beveled party cards enabled by default")
	_assert(BattleSystem.party_card_slide_in == true, "Sequential party card slide-in enabled by default")
	_assert(BattleSystem.show_critical_hit_banner == true, "Action-strip Critical Hit! banner enabled by default")
	BattleSystem.run_battle([902], 0, false, 0)
	await get_tree().process_frame
	for skin_id in [0, 1, 2, 3]:
		MenuStack.psx_window_skin_style = skin_id
		BattleSystem.call("_apply_battle_ui_theme")
		var strip_panel := BattleSystem.get("_action_strip_panel") as PanelContainer
		var blay: Dictionary = BattleSystem.call("_get_battle_layout", Vector2(312.0, 204.0))
		var strip_bottom := strip_panel.position.y + strip_panel.size.y
		var stepped_card_top := float(blay["cards_y"]) - BattleSystem.attacker_step_px
		_assert(strip_bottom <= stepped_card_top, "Skin %d battle strip bottom (%.1f) <= stepped hero card top (%.1f)" % [skin_id, strip_bottom, stepped_card_top])
		var cards_box := BattleSystem.get("_party_cards_container") as Control
		var party_slots: Dictionary = BattleSystem.get("_party_slot_by_idx")
		_assert(party_slots.has(0), "Skin %d rendered PartyCard_0" % skin_id)
		var card0 := party_slots[0] as PanelContainer
		var card_h := maxf(card0.size.y, card0.get_combined_minimum_size().y)
		var card_bottom := cards_box.position.y + card0.position.y + card_h
		_assert(card_bottom <= 202.0, "Skin %d party card bottom edge (%.1f) fits within 204px viewport" % [skin_id, card_bottom])
		var card_sb := card0.get_theme_stylebox("panel")
		if card_sb is StyleBoxFlat:
			_assert((card_sb as StyleBoxFlat).border_width_bottom >= 1, "Skin %d flat party card has bottom border" % skin_id)
		elif card_sb is StyleBoxTexture:
			_assert((card_sb as StyleBoxTexture).texture_margin_bottom >= 4.0, "Skin %d textured party card preserves bottom frame edge" % skin_id)
		else:
			_fail("Skin %d party card missing StyleBox" % skin_id)
	var prev_magic_flag := GameRegistry.is_game_system_enabled(0)
	GameRegistry.set_game_system_flag(0, true)
	var layout_4row: Dictionary = BattleSystem.call("_get_battle_layout", Vector2(312.0, 204.0))
	GameRegistry.set_game_system_flag(0, false)
	BattleSystem.call("_apply_battle_ui_theme")
	var layout_3row: Dictionary = BattleSystem.call("_get_battle_layout", Vector2(312.0, 204.0))
	var card0_3row := (BattleSystem.get("_party_slot_by_idx") as Dictionary)[0] as PanelContainer
	var vbox_3row := card0_3row.get_child(0) as VBoxContainer
	_assert(int(BattleSystem.call("_get_party_card_row_count")) == 3, "Magic disabled uses 3-row party cards")
	_assert(vbox_3row.get_child_count() == 3, "3-row party card omits MP row (got %d rows)" % vbox_3row.get_child_count())
	_assert(float(layout_3row["card_h"]) < float(layout_4row["card_h"]), "3-row card height (%.1f) < 4-row card height (%.1f)" % [float(layout_3row["card_h"]), float(layout_4row["card_h"])])
	GameRegistry.set_game_system_flag(0, prev_magic_flag)
	BattleSystem.call("_apply_battle_ui_theme")
	await BattleSystem.call("_play_party_enter_anim")
	var card0_post_enter := (BattleSystem.get("_party_slot_by_idx") as Dictionary)[0] as Control
	_assert(card0_post_enter.position.y == 0.0 and card0_post_enter.modulate.a == 1.0, "Party enter anim finishes cleanly at rest")
	var bstate_18: Dictionary = BattleSystem.get("_battle_state")
	(bstate_18["enemies"][0] as Dictionary)["hp"] = 0
	await BattleSystem.call("_play_enemy_defeat_anim", [{"idx": 0, "crit": true}], false)
	_assert((BattleSystem.get("_defeating_enemy_indices") as Dictionary).is_empty(), "Crit defeat anim cleans up _defeating_enemy_indices")
	var eslots_18: Dictionary = BattleSystem.get("_enemy_slot_nodes")
	_assert(eslots_18.has(0) and not ((eslots_18[0] as Dictionary)["root"] as Control).visible, "Defeated enemy slot hidden cleanly")
	MenuStack.psx_window_skin_style = prev_skin
	BattleSystem.call("_apply_battle_ui_theme")
	BattleSystem.set("_battle_finished_won", true)
	BattleSystem.set("_battle_ended_cleanly", true)
	BattleSystem.emit_signal("_modal_closed")
	await get_tree().process_frame

	# 19. Event take_item removes equipped items when not in bag, bag-first otherwise, and respects flag
	GameRegistry.items_by_id[950] = {"id": 950, "name": "EquipHook", "item_type": 1, "slot_kind": "rhand", "equip_mask": 0xFFFF, "cursed": true}
	GameRegistry.party[0]["equip"] = {"head": 0, "body": 0, "rhand": 950, "lhand": 0, "acc1": 0, "acc2": 0}
	GameRegistry.add_item(950, 1)
	_assert(GameRegistry.take_item(950, 1) == 1, "take_item removes bag copy first")
	_assert(GameRegistry.get_item_count(950) == 0 and int(GameRegistry.party[0]["equip"]["rhand"]) == 950, "Bag removed first while equipped copy remains")
	GameRegistry.event_take_item_removes_equipped = false
	_assert(GameRegistry.take_item(950, 1) == 0 and int(GameRegistry.party[0]["equip"]["rhand"]) == 950, "Respects event_take_item_removes_equipped = false")
	GameRegistry.event_take_item_removes_equipped = true
	_assert(GameRegistry.take_item(950, 1) == 1 and int(GameRegistry.party[0]["equip"]["rhand"]) == 0, "take_item removes equipped item when enabled")
	GameRegistry.party[0]["equip"]["lhand"] = 950
	GameRegistry.add_item(950, -1)
	_assert(int(GameRegistry.party[0]["equip"]["lhand"]) == 950, "Plain add_item(id, -1) stays bag-only")
	GameRegistry.add_item(950, -1, true)
	_assert(int(GameRegistry.party[0]["equip"]["lhand"]) == 0, "add_item(id, -1, true) removes equipped item")

	# 20. Duplicate / Clone event group synchronization (MOVE_SELF, SET_EVENT_GFX, CALL_EVENT, UNABLE_TO_EXECUTE, treasure isolation)
	var dup_map := Node2D.new()
	dup_map.name = "DupGroupTestMap"
	var dup_ev_root := Node2D.new()
	dup_ev_root.name = "Events"
	dup_map.add_child(dup_ev_root)
	var dup_defs: Array = [
		{"event_index": 0, "event_id": 80, "x": 2, "y": 2, "is_treasure": false, "is_overlay": false, "is_clone": false, "master_index": -1, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_grp0"}]},
		{"event_index": 1, "event_id": 80, "x": 4, "y": 2, "is_treasure": false, "is_overlay": false, "is_clone": true, "master_index": 0, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_grp0"}]},
		{"event_index": 2, "event_id": 80, "x": 3, "y": 13, "is_treasure": false, "is_overlay": false, "is_clone": true, "master_index": 0, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_grp0"}]},
		{"event_index": 3, "event_id": 80, "x": 7, "y": 2, "is_treasure": false, "is_overlay": false, "is_clone": false, "master_index": -1, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_other"}]},
		{"event_index": 4, "event_id": 80, "x": 8, "y": 2, "is_treasure": true, "is_overlay": false, "is_clone": false, "master_index": -1, "pages": [{"page_index": 0, "sprite_type": "map_object", "sprite_id": 54, "sprite_file": "obj_36.png", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "check", "trigger_byte": 10, "trigger_dir_mask": 8, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_other"}]},
		{"event_index": 5, "event_id": 59, "x": 1, "y": 6, "is_treasure": false, "is_overlay": false, "is_clone": false, "master_index": -1, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 1, "trigger_dir_mask": 0, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_fire_a"}]},
		{"event_index": 6, "event_id": 61, "x": 2, "y": 6, "is_treasure": false, "is_overlay": false, "is_clone": true, "master_index": 5, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 1, "trigger_dir_mask": 0, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_fire_a_clone"}]},
		{"event_index": 7, "event_id": 60, "x": 1, "y": 8, "is_treasure": false, "is_overlay": false, "is_clone": false, "master_index": -1, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 1, "trigger_dir_mask": 0, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_fire_b"}]},
		{"event_index": 8, "event_id": 61, "x": 2, "y": 8, "is_treasure": false, "is_overlay": false, "is_clone": true, "master_index": 7, "pages": [{"page_index": 0, "sprite_type": "none", "sprite_id": 0, "sprite_file": "", "initial_facing": 2, "move_type": 0, "fixed_facing": false, "trigger_kind": "touch", "trigger_byte": 1, "trigger_dir_mask": 0, "is_ghost": false, "required_item_id": 0, "conditions": [], "func_name": "run_fire_b_clone"}]},
	]
	for dd in dup_defs:
		var deid := int(dd["event_id"])
		var didx := int(dd["event_index"])
		var darea := Area2D.new()
		darea.name = "Ev_%03d_ID%03d" % [didx, deid]
		darea.position = Vector2(float(dd["x"]) * 24.0, float(dd["y"]) * 24.0)
		var dcol := CollisionShape2D.new()
		dcol.name = "CollisionShape2D"
		dcol.position = Vector2(12, 12)
		darea.add_child(dcol)
		var dspr := Sprite2D.new()
		dspr.name = "EventSprite"
		dspr.centered = false
		darea.add_child(dspr)
		dup_ev_root.add_child(darea)
	var dup_script := GDScript.new()
	dup_script.source_code = "extends Node2D\nvar map_width := 10\nvar map_height := 15\nvar EVENT_DEFS := []\nvar calls: Array = []\nfunc get_event_defs() -> Array:\n\treturn EVENT_DEFS\nfunc run_grp0() -> void:\n\tawait EventDirector.move_active_event(2, 2, 0)\nfunc run_other() -> void:\n\tpass\nfunc run_fire_a() -> void:\n\tcalls.append(\"fire_a\")\n\tawait EventDirector.set_active_event_gfx(\"map_object\", 97, \"obj_61.png\", 0)\nfunc run_fire_a_clone() -> void:\n\tcalls.append(\"fire_a_clone\")\n\tawait EventDirector.set_active_event_gfx(\"map_object\", 97, \"obj_61.png\", 0)\nfunc run_fire_b() -> void:\n\tcalls.append(\"fire_b\")\nfunc run_fire_b_clone() -> void:\n\tcalls.append(\"fire_b_clone\")\n"
	dup_script.reload()
	dup_map.set_script(dup_script)
	dup_map.set("EVENT_DEFS", dup_defs)
	host.add_child(dup_map)
	EventDirector.bind_map(dup_map, false)
	await get_tree().process_frame

	# Trigger MOVE_SELF from clone idx=1: master (0) and clones (1, 2) all move down simultaneously,
	# clone 2 clamps at y=14 boundary while 0 and 1 advance full 2 steps; unrelated 3 and treasure 4 stay put.
	EventDirector.execute_event_index(1)
	await get_tree().process_frame
	var dup_states: Dictionary = EventDirector.get("_event_states")
	_assert(dup_states[0]["grid_pos"] == Vector2i(2, 4), "Clone-triggered MOVE_SELF moves master 0 down 2 tiles to (2,4)")
	_assert(dup_states[1]["grid_pos"] == Vector2i(4, 4), "Clone-triggered MOVE_SELF moves clone 1 down 2 tiles to (4,4)")
	_assert(dup_states[2]["grid_pos"] == Vector2i(3, 14), "Clone 2 stops at map bottom y=14 while siblings finish moving")
	_assert(dup_states[3]["grid_pos"] == Vector2i(7, 2), "Unrelated event sharing event_id=80 does not move")
	_assert(dup_states[4]["grid_pos"] == Vector2i(8, 2), "Treasure event does not move with clone group")

	# Colliding event_id=61 across two separate masters (5 vs 7):
	# SET_EVENT_GFX from clone idx=6 updates master 5 + clone 6 only, leaving master 7 + clone 8 untouched.
	var stk6: Array[int] = [6]
	EventDirector.set("_active_event_stack", stk6)
	await EventDirector.set_active_event_gfx("map_object", 97, "obj_61.png", 0)
	_assert(String(dup_states[5].get("sprite_type", "")) == "map_object" and int(dup_states[5].get("sprite_id", -1)) == 97, "SET_EVENT_GFX from clone 6 updates master 5")
	_assert(String(dup_states[6].get("sprite_type", "")) == "map_object" and int(dup_states[6].get("sprite_id", -1)) == 97, "SET_EVENT_GFX from clone 6 updates clone 6")
	_assert(String(dup_states[7].get("sprite_type", "")) == "", "SET_EVENT_GFX from clone 6 does not touch separate master 7")
	_assert(String(dup_states[8].get("sprite_type", "")) == "", "SET_EVENT_GFX from clone 6 does not touch clone 8 even with colliding event_id=61")

	# UNABLE_TO_EXECUTE from clone idx=6 disables master 5 + clone 6 only.
	EventDirector.disable_current_event()
	_assert(bool(GameRegistry.disabled_events.get(5, false)) and bool(GameRegistry.disabled_events.get(6, false)), "disable_current_event disables master 5 and clone 6")
	_assert(not bool(GameRegistry.disabled_events.get(7, false)) and not bool(GameRegistry.disabled_events.get(8, false)), "disable_current_event leaves separate group 7/8 enabled")
	var stk_empty: Array[int] = []
	EventDirector.set("_active_event_stack", stk_empty)

	# Re-enable group 5/6 and verify call_map_event skips clones and updates master 5 + clone 6.
	GameRegistry.disabled_events.erase(5)
	GameRegistry.disabled_events.erase(6)
	EventDirector.bind_map(dup_map, false)
	dup_states = EventDirector.get("_event_states")
	await EventDirector.call_map_event(59, 1)
	var dup_calls: Array = dup_map.get("calls")
	_assert(dup_calls.size() == 1 and String(dup_calls[0]) == "fire_a", "call_map_event invokes master 5 and skips clones")
	_assert(String(dup_states[5].get("sprite_file", "")) == "obj_61.png" and String(dup_states[6].get("sprite_file", "")) == "obj_61.png", "call_map_event syncs sprite to master 5 and clone 6")
	_assert(String(dup_states[7].get("sprite_file", "")) == "" and String(dup_states[8].get("sprite_file", "")) == "", "call_map_event does not modify unrelated group 7/8")

	# Treasure isolation: disable_current_event on treasure idx=4 disables only idx=4.
	var stk4: Array[int] = [4]
	EventDirector.set("_active_event_stack", stk4)
	EventDirector.disable_current_event()
	_assert(bool(GameRegistry.disabled_events.get(4, false)) and not bool(GameRegistry.disabled_events.get(0, false)), "Treasure disable stays isolated from normal events")
	EventDirector.set("_active_event_stack", stk_empty)

	# Bug 1: Save thumbnail cache invalidation & atomic thumbnail write before game_saved
	var dummy_thumb := Image.create(32, 24, false, Image.FORMAT_RGBA8)
	dummy_thumb.fill(Color(0.8, 0.3, 0.2, 1.0))
	MenuStack.set("_cached_save_thumb", dummy_thumb)
	MapDirector.notify_map_changed(2, null)
	_assert(MenuStack.get_cached_save_thumbnail() == null, "map_changed clears cached save thumbnail")
	MenuStack.set("_cached_save_thumb", dummy_thumb)
	MapDirector.notify_title_entered()
	_assert(MenuStack.get_cached_save_thumbnail() == null, "title_entered clears cached save thumbnail")
	GameRegistry.delete_save_slot(0)
	var thumb_seen_on_signal: Array[bool] = [false]
	var sig_cb := func(saved_slot: int) -> void:
		thumb_seen_on_signal[0] = (saved_slot == 0 and FileAccess.file_exists(GameRegistry.get_save_thumbnail_path(0)))
	GameRegistry.game_saved.connect(sig_cb, CONNECT_ONE_SHOT)
	_assert(GameRegistry.save_game(0, Vector2i(1, 1), 2, true, dummy_thumb), "save_game with thumbnail returns true")
	_assert(thumb_seen_on_signal[0], "Thumbnail exists on disk before game_saved signal fires")
	GameRegistry.delete_save_slot(0)

	# Bug 2: Weapon item details (Single/Double x Single/Group/All + compact mode)
	GameRegistry.terminology["attack"] = "Attack"
	var w_ss := {"id": 930, "name": "Keen Hook", "item_type": 1, "power": 8, "attack_hits": 1, "attack_range": 0}
	var w_dg := {"id": 931, "name": "Frost-B Hook", "item_type": 1, "power": 50, "attack_hits": 2, "attack_range": 1}
	var w_da := {"id": 932, "name": "Fine Broom", "item_type": 1, "power": 15, "attack_hits": 2, "attack_range": 2}
	_assert(String(MenuStack.call("_format_item_effect", w_ss)) == "Weapon: Attack:+8 Single Atk:Single", "Weapon 1x/Single detail format")
	_assert(String(MenuStack.call("_format_item_effect", w_dg)) == "Weapon: Attack:+50 Double Atk:Group", "Weapon 2x/Group detail format")
	_assert(String(MenuStack.call("_format_item_effect", w_da)) == "Weapon: Attack:+15 Double Atk:All", "Weapon 2x/All detail format")
	_assert(String(MenuStack.call("_format_item_effect", w_ss, true)) == "Attack:+8 1x/Single", "Weapon compact equip format")

	# Bug 3: PSX 16-entry Skill Ability table & BattleSystem wiring
	GameRegistry.terminology["mp"] = "MP"
	GameRegistry.terminology["magic"] = "Moves"
	GameRegistry.terminology["exp"] = "Whimsy"
	var expected_abilities: Array[String] = [
		"",
		"First Attack",
		"Treasure Find UP",
		"1/2 MP Cost",
		"2 x Moves Damage",
		"Critical Hit UP",
		"Battle Heal",
		"Counter Attack",
		"Attack +1",
		"Reflect Attack",
		"HP Drain",
		"Whimsy UP",
		"No Class",
		"Random Ability",
		"AI",
		"Resist Magic",
	]
	for ab_i in range(expected_abilities.size()):
		_assert(MenuStack.format_skill_ability_name(ab_i) == expected_abilities[ab_i], "Ability %d matches PSX table" % ab_i)
	GameRegistry.classes_by_id[96] = {"id": 96, "name": "FirstClass", "ability_id": GameRegistry.ABILITY_FIRST_ATTACK}
	GameRegistry.classes_by_id[97] = {"id": 97, "name": "HalfMpClass", "ability_id": GameRegistry.ABILITY_HALF_MP_COST}
	GameRegistry.classes_by_id[98] = {"id": 98, "name": "AiClass", "ability_id": GameRegistry.ABILITY_AI}
	var test_mg := {"id": 99, "mp_cost": 10, "is_special_attack": false}
	var ab_hero := {"id": 99, "name": "TestHero", "hp": 50, "maxHp": 50, "status_flags": 0, "class_id": 96}
	_assert(int(BattleSystem.call("_get_spell_cost", ab_hero, test_mg)) == 10, "First Attack (1) does NOT halve MP cost")
	ab_hero["class_id"] = 97
	_assert(int(BattleSystem.call("_get_spell_cost", ab_hero, test_mg)) == 5, "1/2 MP Cost (3) halves MP cost")
	_assert(bool(BattleSystem.call("_is_hero_controllable", ab_hero)), "Half MP hero is controllable")
	ab_hero["class_id"] = 98
	_assert(not bool(BattleSystem.call("_is_hero_controllable", ab_hero)), "AI (14) hero is not manually controllable")

	# Breakable items: roll_item_break, pause-menu notice, field use_item event (*Hook), & Skill Shop
	GameRegistry.items_by_id[940] = {"id": 940, "name": "SolidHook", "item_type": 1, "sub_type": 1, "power": 10, "break_rate_idx": 0, "can_drop": true, "can_sell": true}
	GameRegistry.items_by_id[941] = {"id": 941, "name": "TestHook", "item_type": 1, "sub_type": 1, "power": 8, "break_rate_idx": 6, "can_drop": true, "can_sell": true}
	GameRegistry.items_by_id[942] = {"id": 942, "name": "TestOnce", "item_type": 7, "sub_type": 0, "power": 15, "break_rate_idx": 7, "can_drop": true, "can_sell": true}
	GameRegistry.items_by_id[943] = {"id": 943, "name": "TestHerb", "item_type": 7, "sub_type": 0, "power": 20, "break_rate_idx": 6, "can_drop": true, "can_sell": true}
	GameRegistry.inventory.clear()
	GameRegistry.party.clear()
	var brk_hero := GameRegistry.create_hero(1)
	brk_hero["id"] = 1
	brk_hero["name"] = "BrkHero"
	brk_hero["hp"] = 5
	brk_hero["maxHp"] = 50
	brk_hero["equip"]["rhand"] = 0
	GameRegistry.party.append(brk_hero)

	GameRegistry.add_item(940, 1)
	var r0: Dictionary = GameRegistry.roll_item_break(940)
	_assert(not bool(r0["consumed"]) and not bool(r0["broke"]) and GameRegistry.get_item_count(940) == 1, "0% break_rate never breaks or consumes")

	GameRegistry.add_item(941, 1)
	var r_bag := {}
	for _i in range(32):
		r_bag = GameRegistry.roll_item_break(941)
		if bool(r_bag.get("consumed", false)):
			break
	_assert(bool(r_bag.get("consumed", false)) and bool(r_bag.get("broke", false)) and not bool(r_bag.get("was_once", true)) and not bool(r_bag.get("removed_from_equip", true)), "80% bag item breaks and sets broke=true")
	_assert(GameRegistry.get_item_count(941) == 0, "Broken bag item removed from inventory")

	brk_hero["equip"]["rhand"] = 941
	var inv_sig_items: Array[int] = []
	var on_inv_brk := func(item_id: int, _cnt: int) -> void:
		inv_sig_items.append(item_id)
	GameRegistry.inventory_changed.connect(on_inv_brk)
	var r_eq := {}
	for _i in range(32):
		r_eq = GameRegistry.roll_item_break(941, 0)
		if bool(r_eq.get("consumed", false)):
			break
	GameRegistry.inventory_changed.disconnect(on_inv_brk)
	_assert(bool(r_eq.get("consumed", false)) and bool(r_eq.get("broke", false)) and bool(r_eq.get("removed_from_equip", false)), "Equipped breakable item removes from equip slot")
	_assert(int(brk_hero["equip"]["rhand"]) == 0 and (941 in inv_sig_items), "Equipped break clears rhand and emits inventory_changed")

	GameRegistry.add_item(942, 1)
	var r_once: Dictionary = GameRegistry.roll_item_break(942)
	_assert(bool(r_once["consumed"]) and not bool(r_once["broke"]) and bool(r_once["was_once"]), "100% bag item returns was_once=true and broke=false")
	brk_hero["equip"]["rhand"] = 942
	var r_once_eq: Dictionary = GameRegistry.roll_item_break(942, 0)
	_assert(bool(r_once_eq["consumed"]) and bool(r_once_eq["was_once"]) and bool(r_once_eq["removed_from_equip"]), "100% equipped item sets removed_from_equip=true")

	# Pause-menu medicine break message formatting & toggle
	var brk_scache := AudioDirector.get("_stream_cache") as Dictionary
	brk_scache["res://audio/sfx/sfx_030.wav"] = AudioStreamWAV.new()
	var brk_sfx_ids: Array[int] = []
	var on_brk_sfx := func(sid: int, _pitch: float) -> void:
		brk_sfx_ids.append(sid)
	AudioDirector.sfx_played.connect(on_brk_sfx)
	MenuStack.show_field_item_break_message = true
	GameRegistry.add_item(943, 32)
	var prev_943 := GameRegistry.get_item_count(943)
	for _i in range(32):
		MenuStack.call("_apply_pause_item_on_hero", 943, 0, -1)
		if GameRegistry.get_item_count(943) < prev_943:
			break
	var pmsg1: String = String(MenuStack.get("_pause_msg"))
	_assert(pmsg1.begins_with("TestHerb Was Broken! (") and pmsg1.find("—") == -1, "Pause item break message puts Was Broken! first in ASCII (got %s)" % pmsg1)
	_assert(MenuStack.item_break_sfx in brk_sfx_ids, "Pause item break plays item_break_sfx")
	MenuStack.show_field_item_break_message = false
	prev_943 = GameRegistry.get_item_count(943)
	for _i in range(32):
		MenuStack.call("_apply_pause_item_on_hero", 943, 0, -1)
		if GameRegistry.get_item_count(943) < prev_943:
			break
	_assert(String(MenuStack.get("_pause_msg")).find("Was Broken!") == -1, "Disabling show_field_item_break_message suppresses pause break notice")
	MenuStack.show_field_item_break_message = true
	GameRegistry.inventory.erase(943)

	# Field use_item event break notice (*Hook) vs empty tile vs 100% one-use bag item
	var use_map := Node2D.new()
	var use_ev_root := Node2D.new()
	use_ev_root.name = "Events"
	use_map.add_child(use_ev_root)
	var use_defs: Array = [
		{
			"event_index": 0,
			"event_id": 1,
			"x": 3,
			"y": 3,
			"is_treasure": false,
			"is_overlay": false,
			"is_clone": false,
			"master_index": -1,
			"pages": [{
				"page_index": 0,
				"sprite_type": "none",
				"sprite_id": 0,
				"sprite_file": "",
				"initial_facing": 2,
				"move_type": 0,
				"fixed_facing": false,
				"trigger_kind": "use_item",
				"trigger_byte": 124,
				"trigger_dir_mask": 120,
				"is_ghost": false,
				"required_item_id": 941,
				"conditions": [],
				"func_name": "run_hook_use",
			}],
		},
		{
			"event_index": 1,
			"event_id": 2,
			"x": 5,
			"y": 3,
			"is_treasure": false,
			"is_overlay": false,
			"is_clone": false,
			"master_index": -1,
			"pages": [{
				"page_index": 0,
				"sprite_type": "none",
				"sprite_id": 0,
				"sprite_file": "",
				"initial_facing": 2,
				"move_type": 0,
				"fixed_facing": false,
				"trigger_kind": "use_item",
				"trigger_byte": 124,
				"trigger_dir_mask": 120,
				"is_ghost": false,
				"required_item_id": 942,
				"conditions": [],
				"func_name": "run_once_use",
			}],
		},
		{
			"event_index": 2,
			"event_id": 3,
			"x": 7,
			"y": 3,
			"is_treasure": false,
			"is_overlay": false,
			"is_clone": false,
			"master_index": -1,
			"pages": [{
				"page_index": 0,
				"sprite_type": "builtin_char",
				"sprite_id": 41,
				"sprite_file": "",
				"initial_facing": 1,
				"move_type": 0,
				"fixed_facing": false,
				"trigger_kind": "use_item",
				"trigger_byte": 124,
				"trigger_dir_mask": 120,
				"is_ghost": false,
				"required_item_id": 940,
				"conditions": [],
				"func_name": "run_char_use",
			}],
		},
		{
			"event_index": 3,
			"event_id": 4,
			"x": 8,
			"y": 3,
			"is_treasure": false,
			"is_overlay": false,
			"is_clone": false,
			"master_index": -1,
			"pages": [{
				"page_index": 0,
				"sprite_type": "custom_char",
				"sprite_id": 70,
				"sprite_file": "",
				"initial_facing": 2,
				"move_type": 0,
				"fixed_facing": false,
				"trigger_kind": "use_item",
				"trigger_byte": 123,
				"trigger_dir_mask": 120,
				"is_ghost": false,
				"required_item_id": 940,
				"conditions": [],
				"func_name": "run_char_use",
			}],
		},
		{
			"event_index": 4,
			"event_id": 5,
			"x": 7,
			"y": 5,
			"is_treasure": false,
			"is_overlay": false,
			"is_clone": false,
			"master_index": -1,
			"pages": [{
				"page_index": 0,
				"sprite_type": "builtin_char",
				"sprite_id": 41,
				"sprite_file": "",
				"initial_facing": 2,
				"move_type": 0,
				"fixed_facing": false,
				"trigger_kind": "use_item",
				"trigger_byte": 252,
				"trigger_dir_mask": 120,
				"is_ghost": true,
				"required_item_id": 940,
				"conditions": [],
				"func_name": "run_char_use",
			}],
		},
		{
			"event_index": 5,
			"event_id": 6,
			"x": 8,
			"y": 5,
			"is_treasure": false,
			"is_overlay": false,
			"is_clone": false,
			"master_index": -1,
			"pages": [{
				"page_index": 0,
				"sprite_type": "builtin_char",
				"sprite_id": 41,
				"sprite_file": "",
				"initial_facing": 2,
				"move_type": 0,
				"fixed_facing": false,
				"trigger_kind": "use_item",
				"trigger_byte": 20,
				"trigger_dir_mask": 16,
				"is_ghost": false,
				"required_item_id": 940,
				"conditions": [],
				"func_name": "run_char_use",
			}],
		},
	]
	for udef in use_defs:
		var uarea := Area2D.new()
		uarea.position = Vector2(int(udef["x"]) * 24, int(udef["y"]) * 24)
		var ucol := CollisionShape2D.new()
		var ushp := RectangleShape2D.new()
		ushp.size = Vector2(20, 20)
		ucol.shape = ushp
		ucol.position = Vector2(12, 12)
		uarea.add_child(ucol)
		var uspr := Sprite2D.new()
		uspr.name = "EventSprite"
		uspr.centered = false
		uarea.add_child(uspr)
		use_ev_root.add_child(uarea)
	var use_script := GDScript.new()
	use_script.source_code = "extends Node2D\nvar map_width := 10\nvar map_height := 10\nvar EVENT_DEFS := []\nvar hook_ran := 0\nvar once_ran := 0\nvar char_use_ran := 0\nfunc get_event_defs() -> Array:\n\treturn EVENT_DEFS\nfunc run_hook_use() -> void:\n\thook_ran += 1\nfunc run_once_use() -> void:\n\tonce_ran += 1\nfunc run_char_use() -> void:\n\tchar_use_ran += 1\n"
	use_script.reload()
	use_map.set_script(use_script)
	use_map.set("EVENT_DEFS", use_defs)
	host.add_child(use_map)
	EventDirector.bind_map(use_map, false)
	await get_tree().process_frame

	GameRegistry.inventory.clear()
	GameRegistry.add_item(941, 1)
	PartyCaterpillar.leader_tile = Vector2i(0, 0)
	PartyCaterpillar.leader_facing = 0
	MenuStack.open_pause_menu()
	await get_tree().process_frame
	MenuStack.set("_pause_tab", "item")
	MenuStack.set("_pause_sub_cur", 0)
	await MenuStack.call("_confirm_pause_action")
	_assert(String(MenuStack.get("_pause_msg")) == "Used TestHook, nothing happened." and GameRegistry.get_item_count(941) == 1, "Empty tile use_item does not roll or consume TestHook")
	MenuStack.close_pause_menu(true)
	await get_tree().process_frame

	GameRegistry.add_item(941, 31)
	PartyCaterpillar.leader_tile = Vector2i(3, 4)
	PartyCaterpillar.leader_facing = 0
	var field_broke := false
	for _i in range(32):
		brk_sfx_ids.clear()
		var before_cnt := GameRegistry.get_item_count(941)
		var before_ran := int(use_map.get("hook_ran"))
		MenuStack.open_pause_menu()
		await get_tree().process_frame
		MenuStack.set("_pause_tab", "item")
		MenuStack.set("_pause_sub_cur", 0)
		await MenuStack.call("_confirm_pause_action")
		await get_tree().process_frame
		await get_tree().process_frame
		_assert(int(use_map.get("hook_ran")) == before_ran + 1, "Field use_item event executed for TestHook")
		if GameRegistry.get_item_count(941) < before_cnt:
			field_broke = true
			_assert(bool(MenuStack.get("_dialogue_open")), "Field item break opens Was Broken! message")
			var dlbl := MenuStack.get("_dialogue_label") as Label
			_assert(dlbl != null and dlbl.text == "TestHook Was Broken!", "Field item break displays TestHook Was Broken!")
			_assert(MenuStack.item_break_sfx in brk_sfx_ids, "Field item break plays item_break_sfx")
			MenuStack.message_dismissed.emit()
			await get_tree().process_frame
			_assert(not MenuStack.has_active_menu() and not EventDirector.is_busy(), "Menu and event state clean after dismissing break notice")
			break
	_assert(field_broke, "80% TestHook broke within bounded field use_item attempts")

	# 100% bag consumable (Once) on use_item event consumes without Was Broken! dialogue
	GameRegistry.inventory.clear()
	GameRegistry.add_item(942, 1)
	PartyCaterpillar.leader_tile = Vector2i(5, 4)
	PartyCaterpillar.leader_facing = 0
	MenuStack.open_pause_menu()
	await get_tree().process_frame
	MenuStack.set("_pause_tab", "item")
	MenuStack.set("_pause_sub_cur", 0)
	await MenuStack.call("_confirm_pause_action")
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(int(use_map.get("once_ran")) == 1 and GameRegistry.get_item_count(942) == 0, "100% bag item consumed on use_item event")
	_assert(not bool(MenuStack.get("_dialogue_open")), "100% one-use bag item does not show Was Broken! dialogue")

	# Character-sprite use_item blocking, ghost exemption, directional mask, disabled/hidden skip, & NPC facing
	var cells_tr4: Array = EventDirector.get_event_occupied_cells(2, use_defs[2]["pages"][0])
	var cells_tr3: Array = EventDirector.get_event_occupied_cells(3, use_defs[3]["pages"][0])
	_assert(cells_tr4.size() == 1 and not bool(cells_tr4[0].get("passable", true)), "Non-ghost builtin_char use_item (tr=4) occupied cell is non-passable")
	_assert(cells_tr3.size() == 1 and not bool(cells_tr3[0].get("passable", true)), "Non-ghost custom_char use_item (tr=3) occupied cell is non-passable")
	_assert(bool(EventDirector.call("_is_event_blocking", 2, Vector2i(7, 3))), "Non-ghost builtin_char use_item (tr=4) blocks movement")
	_assert(bool(EventDirector.call("_is_event_blocking", 3, Vector2i(8, 3))), "Non-ghost custom_char use_item (tr=3) blocks movement")
	_assert(not EventDirector.is_tile_passable(Vector2i(7, 3)), "Tile occupied by non-ghost builtin_char use_item NPC is impassable")
	_assert(not EventDirector.is_tile_passable(Vector2i(8, 3)), "Tile occupied by non-ghost custom_char use_item NPC is impassable")
	_assert(not bool(EventDirector.call("_is_event_blocking", 4, Vector2i(7, 5))), "Ghost builtin_char use_item NPC does not block movement")
	_assert(EventDirector.is_tile_passable(Vector2i(7, 5)), "Tile occupied by ghost builtin_char use_item NPC remains passable")
	_assert(not EventDirector.is_tile_passable(Vector2i(8, 5)), "Directional non-ghost builtin_char use_item NPC still blocks tile")

	_assert(EventDirector.find_use_item_event_index(Vector2i(8, 6), 0, 940) == -1, "Directional use_item rejects player facing disallowed direction (Up vs Left-only)")
	_assert(EventDirector.find_use_item_event_index(Vector2i(9, 5), 3, 940) == 5, "Directional use_item matches when player faces allowed direction (Left)")

	GameRegistry.disabled_events[5] = true
	_assert(EventDirector.find_use_item_event_index(Vector2i(9, 5), 3, 940) == -1, "Disabled use_item event is skipped")
	GameRegistry.disabled_events.erase(5)
	var use_states: Dictionary = EventDirector.get("_event_states")
	(use_states[5] as Dictionary)["hidden"] = true
	_assert(EventDirector.find_use_item_event_index(Vector2i(9, 5), 3, 940) == -1, "Hidden use_item event is skipped")
	(use_states[5] as Dictionary)["hidden"] = false

	GameRegistry.inventory.clear()
	GameRegistry.add_item(940, 1)
	PartyCaterpillar.leader_tile = Vector2i(7, 4)
	PartyCaterpillar.leader_facing = 0
	MenuStack.open_pause_menu()
	await get_tree().process_frame
	MenuStack.set("_pause_tab", "item")
	MenuStack.set("_pause_sub_cur", 0)
	await MenuStack.call("_confirm_pause_action")
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(int(use_map.get("char_use_ran")) == 1, "Adjacent use_item executes on solid builtin_char NPC")
	_assert(int((use_states[2] as Dictionary).get("facing", -1)) == 2, "Character-sprite use_item NPC turns to face player (Down when player faces Up)")

	# Skill Shop req_item_id break roll
	GameRegistry.classes_by_id[99] = {
		"id": 99,
		"name": "HookMaster",
		"eligible_hero_mask": 65535,
		"req_prev_skill_id": 0,
		"req_switch_id": 65535,
		"req_item_id": 941,
		"req_level": 255,
		"req_stats": [],
		"stat_mods": [0, 0, 0, 0, 0, 0, 0],
		"ability_id": 0,
	}
	GameRegistry.inventory.clear()
	GameRegistry.add_item(941, 32)
	var shop_items_arr: Array[int] = [99]
	MenuStack.set("_shop_items", shop_items_arr)
	MenuStack.set("_shop_mode", "skill")
	MenuStack.set("_shop_cursor", 0)
	MenuStack.set("_shop_hero_idx", 0)
	var shop_broke := false
	for _i in range(32):
		brk_sfx_ids.clear()
		var before_s := GameRegistry.get_item_count(941)
		MenuStack.call("_confirm_shop_action")
		if GameRegistry.get_item_count(941) < before_s:
			shop_broke = true
			_assert(String(MenuStack.get("_shop_msg")).begins_with("TestHook Was Broken!"), "Skill Shop break shows TestHook Was Broken!")
			_assert(MenuStack.item_break_sfx in brk_sfx_ids, "Skill Shop break plays item_break_sfx")
			break
	_assert(shop_broke, "Skill Shop req_item_id broke within bounded attempts")
	MenuStack.set("_shop_mode", "item")
	AudioDirector.sfx_played.disconnect(on_brk_sfx)

	# Post-menu-close save screenshot & auto-dismissing save confirmation toast flow
	GameRegistry.delete_save_slot(0)
	GameRegistry.delete_save_slot(1)
	GameRegistry.delete_save_slot(2)
	MenuStack.hide_status_toast()
	MenuStack.clear_cached_save_thumbnail()

	# 1) Opening pause menu does not pre-capture thumbnail; canceling Save keeps pause menu open without toast
	tsm.set_enabled(true)
	MenuStack.open_pause_menu()
	await get_tree().process_frame
	_assert(MenuStack.get_cached_save_thumbnail() == null, "open_pause_menu does not speculatively pre-capture thumbnail")
	MenuStack.set("_pause_tab", "system")
	MenuStack.set("_pause_sub_cur", 0)
	MenuStack.call("_confirm_pause_action")
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(int(tsm.get("_ingame_mode")) == tsm.IngameMode.PAUSE_SAVE, "TitleSaveMenu opens ingame PAUSE_SAVE picker")
	_send_action("ui_cancel", true)
	_send_action("ui_cancel", false)
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(MenuStack.get_active_mode() == "pause", "Canceling save picker returns to pause menu")
	_assert(not MenuStack.is_status_toast_visible(), "Canceling save picker does not show save toast")

	# 2) Confirming Save from pause menu (TitleSaveMenu enabled) closes pause menu, saves, and shows toast
	MenuStack.set("_pause_tab", "system")
	MenuStack.set("_pause_sub_cur", 0)
	MenuStack.call("_confirm_pause_action")
	await get_tree().process_frame
	await get_tree().process_frame
	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(not MenuStack.has_active_menu(), "Pause menu closes immediately after confirming Save (TitleSaveMenu)")
	_assert(GameRegistry.has_save_game(GameRegistry.active_save_slot), "Pause save wrote slot to disk (TitleSaveMenu)")
	_assert(MenuStack.is_status_toast_visible(), "Status toast shown after pause save (TitleSaveMenu)")
	var toast_lbl := MenuStack.get("_status_toast_label") as Label
	_assert(toast_lbl != null and toast_lbl.text.begins_with("Saved to Slot "), "Toast displays Saved to Slot message (TitleSaveMenu)")

	# 3) Status toast auto-dismisses after duration and clears on title_entered
	MenuStack._process(MenuStack.status_toast_duration_sec + 0.1)
	_assert(not MenuStack.is_status_toast_visible(), "Status toast auto-dismisses after duration")
	MenuStack.show_status_toast("Saved to Slot 1!")
	_assert(MenuStack.is_status_toast_visible(), "Status toast visible when triggered")
	MapDirector.notify_title_entered()
	_assert(not MenuStack.is_status_toast_visible(), "title_entered hides status toast")

	# 4) Confirming Save from pause menu with TitleSaveMenu disabled (fallback slot picker)
	GameRegistry.delete_save_slot(0)
	GameRegistry.active_save_slot = 0
	tsm.set_enabled(false)
	MenuStack.open_pause_menu()
	await get_tree().process_frame
	MenuStack.set("_pause_tab", "system")
	MenuStack.set("_pause_sub_cur", 0)
	MenuStack.call("_confirm_pause_action")
	await get_tree().process_frame
	_assert(bool(MenuStack.get("_slot_picker_active")), "Fallback slot picker opens from pause menu")
	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(not MenuStack.has_active_menu(), "Pause menu closes immediately after confirming Save (fallback)")
	_assert(GameRegistry.has_save_game(0), "Fallback pause save wrote slot 0")
	_assert(MenuStack.is_status_toast_visible() and toast_lbl != null and toast_lbl.text == "Saved to Slot 1!", "Fallback pause save shows Saved to Slot 1! toast")
	MenuStack.hide_status_toast()

	# 5) Save-point open_save_menu with TitleSaveMenu enabled closes, saves, and shows toast
	GameRegistry.delete_save_slot(0)
	tsm.set_enabled(true)
	MenuStack.open_save_menu()
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(MenuStack.get_cached_save_thumbnail() == null, "open_save_menu does not pre-capture thumbnail")
	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(not MenuStack.has_active_menu(), "Save-point menu closes after saving (TitleSaveMenu)")
	_assert(GameRegistry.has_save_game(0), "Save-point save wrote slot 0 (TitleSaveMenu)")
	_assert(MenuStack.is_status_toast_visible() and toast_lbl != null and toast_lbl.text == "Saved to Slot 1!", "Save-point save shows Saved to Slot 1! toast")
	MenuStack.hide_status_toast()

	# 6) TitleSaveMenu._on_game_saved preserves explicit thumbnail passed to GameRegistry.save_game
	var explicit_thumb := Image.create(32, 24, false, Image.FORMAT_RGBA8)
	explicit_thumb.fill(Color(0.15, 0.75, 0.35, 1.0))
	_assert(GameRegistry.save_game(0, Vector2i(1, 1), 2, true, explicit_thumb), "save_game with explicit_thumb succeeds with TitleSaveMenu enabled")
	var loaded_explicit_tex := GameRegistry.load_slot_thumbnail(0)
	_assert(loaded_explicit_tex != null, "Explicit thumbnail loaded from disk")
	var loaded_explicit_img := loaded_explicit_tex.get_image()
	var px0 := loaded_explicit_img.get_pixel(0, 0)
	_assert(absf(px0.r - 0.15) < 0.05 and absf(px0.g - 0.75) < 0.05 and absf(px0.b - 0.35) < 0.05, "TitleSaveMenu._on_game_saved does not overwrite explicit thumbnail")
	GameRegistry.delete_save_slot(0)
	tsm.set_enabled(false)

	# 23. Treasure event graphic deferral across call_map_event (Take Over) & explicit gfx command
	var tr_map := Node2D.new()
	var tr_ev_root := Node2D.new()
	tr_ev_root.name = "Events"
	tr_map.add_child(tr_ev_root)
	var tr_defs: Array = [
		{
			"event_index": 0,
			"event_id": 1,
			"x": 1,
			"y": 1,
			"is_treasure": true,
			"is_overlay": false,
			"is_clone": false,
			"master_index": -1,
			"pages": [
				{
					"page_index": 0,
					"sprite_type": "none",
					"sprite_id": 0,
					"sprite_file": "",
					"initial_facing": 2,
					"move_type": 0,
					"fixed_facing": false,
					"trigger_kind": "none",
					"trigger_byte": 120,
					"trigger_dir_mask": 120,
					"is_ghost": false,
					"required_item_id": 0,
					"conditions": [{"type": "switch_on", "switch_id": 91}],
					"func_name": "run_tr0_after",
				},
				{
					"page_index": 1,
					"sprite_type": "map_object",
					"sprite_id": 1,
					"sprite_file": "obj_01.png",
					"initial_facing": 2,
					"move_type": 0,
					"fixed_facing": false,
					"trigger_kind": "check",
					"trigger_byte": 10,
					"trigger_dir_mask": 8,
					"is_ghost": false,
					"required_item_id": 0,
					"conditions": [],
					"func_name": "run_tr0_before",
				},
			],
		},
		{
			"event_index": 1,
			"event_id": 10,
			"x": 5,
			"y": 5,
			"is_treasure": false,
			"is_overlay": false,
			"is_clone": false,
			"master_index": -1,
			"pages": [
				{
					"page_index": 0,
					"sprite_type": "none",
					"sprite_id": 0,
					"sprite_file": "",
					"initial_facing": 2,
					"move_type": 0,
					"fixed_facing": false,
					"trigger_kind": "none",
					"trigger_byte": 120,
					"trigger_dir_mask": 120,
					"is_ghost": false,
					"required_item_id": 0,
					"conditions": [],
					"func_name": "run_called_takeover",
				},
			],
		},
		{
			"event_index": 2,
			"event_id": 2,
			"x": 2,
			"y": 1,
			"is_treasure": true,
			"is_overlay": false,
			"is_clone": false,
			"master_index": -1,
			"pages": [
				{
					"page_index": 0,
					"sprite_type": "none",
					"sprite_id": 0,
					"sprite_file": "",
					"initial_facing": 2,
					"move_type": 0,
					"fixed_facing": false,
					"trigger_kind": "none",
					"trigger_byte": 120,
					"trigger_dir_mask": 120,
					"is_ghost": false,
					"required_item_id": 0,
					"conditions": [{"type": "switch_on", "switch_id": 92}],
					"func_name": "run_tr2_after",
				},
				{
					"page_index": 1,
					"sprite_type": "map_object",
					"sprite_id": 1,
					"sprite_file": "obj_01.png",
					"initial_facing": 2,
					"move_type": 0,
					"fixed_facing": false,
					"trigger_kind": "check",
					"trigger_byte": 10,
					"trigger_dir_mask": 8,
					"is_ghost": false,
					"required_item_id": 0,
					"conditions": [],
					"func_name": "run_tr2_before",
				},
			],
		},
		{
			"event_index": 3,
			"event_id": 3,
			"x": 3,
			"y": 1,
			"is_treasure": true,
			"is_overlay": false,
			"is_clone": false,
			"master_index": -1,
			"pages": [
				{
					"page_index": 0,
					"sprite_type": "none",
					"sprite_id": 0,
					"sprite_file": "",
					"initial_facing": 2,
					"move_type": 0,
					"fixed_facing": false,
					"trigger_kind": "none",
					"trigger_byte": 120,
					"trigger_dir_mask": 120,
					"is_ghost": false,
					"required_item_id": 0,
					"conditions": [{"type": "switch_on", "switch_id": 93}],
					"func_name": "",
				},
				{
					"page_index": 1,
					"sprite_type": "map_object",
					"sprite_id": 1,
					"sprite_file": "obj_01.png",
					"initial_facing": 2,
					"move_type": 0,
					"fixed_facing": false,
					"trigger_kind": "check",
					"trigger_byte": 10,
					"trigger_dir_mask": 8,
					"is_ghost": false,
					"required_item_id": 0,
					"conditions": [],
					"func_name": "",
				},
			],
		},
	]
	for tdef in tr_defs:
		var tarea := Area2D.new()
		tarea.name = "Ev_%03d_ID%03d" % [int(tdef["event_index"]), int(tdef["event_id"])]
		tarea.position = Vector2(int(tdef["x"]) * 24, int(tdef["y"]) * 24)
		var tcol := CollisionShape2D.new()
		var tshp := RectangleShape2D.new()
		tshp.size = Vector2(20, 20)
		tcol.shape = tshp
		tcol.position = Vector2(12, 12)
		tarea.add_child(tcol)
		var tspr := Sprite2D.new()
		tspr.name = "EventSprite"
		tspr.centered = false
		tarea.add_child(tspr)
		tr_ev_root.add_child(tarea)
	var tr_script := GDScript.new()
	tr_script.source_code = """extends Node2D
signal takeover_resume()
var map_width := 10
var map_height := 10
var EVENT_DEFS := []
var takeover_entered := 0
func get_event_defs() -> Array:
	return EVENT_DEFS
func run_tr0_after() -> void:
	pass
func run_tr0_before() -> void:
	await EventDirector.call_map_event(10, 1)
func run_called_takeover() -> void:
	takeover_entered += 1
	await takeover_resume
func run_tr2_after() -> void:
	pass
func run_tr2_before() -> void:
	await EventDirector.set_active_event_gfx("map_object", 2, "obj_02.png", 0)
	await EventDirector.call_map_event(10, 1)
"""
	tr_script.reload()
	tr_map.set_script(tr_script)
	tr_map.set("EVENT_DEFS", tr_defs)
	host.add_child(tr_map)
	EventDirector.bind_map(tr_map, false)
	await get_tree().process_frame

	var tr_states: Dictionary = EventDirector.get("_event_states")
	_assert(int(tr_states[0]["active_page"]["page_index"]) == 1, "Treasure 0 starts on Before page 1")
	_assert(String(tr_states[0]["active_page"]["sprite_file"]) == "obj_01.png", "Treasure 0 starts with Before sprite")

	# Case A: Treasure 0 calls event 10 (Take Over) - keeps Before graphic until called event completes,
	# even if defer_event_page_refresh_during_events is false and refresh_all_event_sprites() is called.
	EventDirector.execute_event_index(0)
	await get_tree().process_frame
	_assert(int(tr_map.get("takeover_entered")) == 1, "Treasure 0 entered called event 10")
	_assert(int(tr_states[0]["active_page"]["page_index"]) == 1, "Treasure 0 stays on Before page during called event")
	_assert(String(tr_states[0]["active_page"]["sprite_file"]) == "obj_01.png", "Treasure 0 keeps Before graphic during called event")
	var prev_defer := EventDirector.defer_event_page_refresh_during_events
	EventDirector.defer_event_page_refresh_during_events = false
	EventDirector.refresh_all_event_sprites()
	_assert(int(tr_states[0]["active_page"]["page_index"]) == 1 and String(tr_states[0]["active_page"]["sprite_file"]) == "obj_01.png", "Treasure 0 active_page stays locked even on explicit refresh while on stack")
	EventDirector.defer_event_page_refresh_during_events = prev_defer
	tr_map.emit_signal("takeover_resume")
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(GameRegistry.get_treasure_switch(91), "Treasure 0 set treasure switch 91")
	_assert(int(tr_states[0]["active_page"]["page_index"]) == 0, "Treasure 0 flips to After page 0 after called event completes")
	_assert(String(tr_states[0]["active_page"]["sprite_file"]) == "", "Treasure 0 refreshes to After graphic after completion")

	# Case B: Treasure 2 calls explicit set_active_event_gfx then call_map_event(10, 1)
	EventDirector.execute_event_index(2)
	await get_tree().process_frame
	_assert(int(tr_map.get("takeover_entered")) == 2, "Treasure 2 entered called event 10")
	_assert(int(tr_states[2]["active_page"]["page_index"]) == 1, "Treasure 2 stays on page 1 during called event")
	_assert(String(tr_states[2]["sprite_file"]) == "obj_02.png", "Treasure 2 applies explicit set_active_event_gfx override immediately")
	tr_map.emit_signal("takeover_resume")
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(GameRegistry.get_treasure_switch(92), "Treasure 2 set treasure switch 92")
	_assert(int(tr_states[2]["active_page"]["page_index"]) == 0 and String(tr_states[2]["sprite_file"]) == "", "Treasure 2 refreshes to After page 0 after completion")

	# Case C: Treasure 3 with empty func_name sets switch and refreshes immediately
	EventDirector.execute_event_index(3)
	await get_tree().process_frame
	_assert(GameRegistry.get_treasure_switch(93), "Treasure 3 (empty func_name) sets treasure switch 93")
	_assert(int(tr_states[3]["active_page"]["page_index"]) == 0, "Treasure 3 (empty func_name) refreshes immediately to After page 0")

	EventDirector.bind_map(null, false)
	tr_map.queue_free()
	await get_tree().process_frame

	# 24. Display Message 2 (style 4): blended borders, multi-page pagination, and text fade-in/out
	var b_panel := ScreenFX.get("_banner_panel") as Control
	var b_bg := ScreenFX.get("_banner_bg") as TextureRect
	var b_lbl := ScreenFX.get("_banner_label") as Label
	var b_vbox := ScreenFX.get("_banner_vbox") as VBoxContainer
	var b_hint := ScreenFX.get("_banner_hint") as Label
	_assert(b_panel != null and b_bg != null and b_lbl != null and b_vbox != null and b_hint != null, "ScreenFX Message 2 banner nodes exist")
	_assert(b_bg.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR, "Message 2 background uses linear filtering for smooth edge fade")

	var p_single: Array[String] = ScreenFX.paginate_message_banner("\n        GALLERY")
	_assert(p_single.size() == 1 and p_single[0] == "GALLERY", "Short Message 2 banner stays 1 page trimmed")
	ScreenFX.show_message_banner(p_single[0], false, p_single, 0)
	_assert(b_vbox.get_child_count() == 1 and b_vbox.get_child(0) is Label, "Single-line Message 2 creates 1 label in _banner_vbox")
	var single_lbl := b_vbox.get_child(0) as Label
	_assert(single_lbl.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER and single_lbl.text == "GALLERY", "Single-line Message 2 heading is centered and trimmed")

	var p_ellipsis: Array[String] = ScreenFX.paginate_message_banner("\n   Upgrading Tool...")
	ScreenFX.show_message_banner(p_ellipsis[0], false, p_ellipsis, 0)
	var ell_lbl := b_vbox.get_child(0) as Label
	_assert(ell_lbl != null and ell_lbl.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER and ell_lbl.text == "Upgrading Tool...", "Unindented ellipsis Message 2 caption is centered and trimmed")

	var p_diagram: Array[String] = ScreenFX.paginate_message_banner("        3           2\n6       5\n               4         1")
	_assert(p_diagram.size() == 1 and p_diagram[0].contains("3           2"), "Message 2 preserves internal diagram spacing on <= 3 line messages")
	ScreenFX.show_message_banner(p_diagram[0], false, p_diagram, 0)
	_assert(b_vbox.get_child_count() == 3, "Diagram Message 2 creates 3 line labels")
	for di in range(b_vbox.get_child_count()):
		var d_lbl := b_vbox.get_child(di) as Label
		_assert(d_lbl != null and d_lbl.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER, "Diagram line %d stays centered" % di)
	_assert((b_vbox.get_child(0) as Label).text.contains("3           2"), "Diagram line 0 preserves internal spacing when centered")

	# Mixed heading + wrapping paragraph: heading centered, paragraph first line indented + all lines left-aligned even on page 2 tail
	var mixed_wrap := "DAILY BULLETIN\n\n  Here is a long paragraph that wraps cleanly across several lines inside the Message 2 banner and ends with a short tail."
	var p_mixed: Array[String] = ScreenFX.paginate_message_banner(mixed_wrap)
	_assert(p_mixed.size() >= 2, "Mixed heading + long paragraph paginates across multiple pages")
	ScreenFX.show_message_banner(p_mixed[0], true, p_mixed, 0)
	_assert(b_vbox.get_child_count() >= 3, "Mixed Message 2 page 0 renders heading, spacer, and paragraph line")
	var m_head := b_vbox.get_child(0) as Label
	_assert(m_head != null and m_head.text == "DAILY BULLETIN" and m_head.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER, "Mixed Message 2 heading is centered")
	var m_p0 := b_vbox.get_child(2) as Label
	_assert(m_p0 != null and m_p0.horizontal_alignment == HORIZONTAL_ALIGNMENT_LEFT and m_p0.text.begins_with("  "), "Mixed Message 2 paragraph line 0 is left-aligned and indented")
	ScreenFX.set_message_banner_page(p_mixed[1], p_mixed.size() > 2, 1)
	for ci in range(b_vbox.get_child_count()):
		var ch_lbl := b_vbox.get_child(ci) as Label
		if ch_lbl != null:
			_assert(ch_lbl.horizontal_alignment == HORIZONTAL_ALIGNMENT_LEFT and not ch_lbl.text.begins_with("  "), "Wrapped continuation line %d on page 1 is left-aligned without extra indent" % ci)

	# Multi-paragraph text indents the first line of each paragraph and left-justifies all lines
	var multi_para := "  First paragraph.\n  Second paragraph."
	var p_mp: Array[String] = ScreenFX.paginate_message_banner(multi_para)
	ScreenFX.show_message_banner(p_mp[0], false, p_mp, 0)
	_assert(b_vbox.get_child_count() == 2, "Multi-paragraph Message 2 creates 2 labels")
	for mi in range(2):
		var mp_lbl := b_vbox.get_child(mi) as Label
		_assert(mp_lbl != null and mp_lbl.horizontal_alignment == HORIZONTAL_ALIGNMENT_LEFT and mp_lbl.text.begins_with("  "), "Paragraph %d is left-aligned with 2-space indent" % mi)

	var p_four: Array[String] = ScreenFX.paginate_message_banner("Line 1\nLine 2\nLine 3\nLine 4")
	_assert(p_four.size() == 2 and p_four[0] == "Line 1\nLine 2\nLine 3" and p_four[1] == "Line 4", "4-line Message 2 paginates into 3 + 1 lines")

	var long_10_lines := "Line 01\nLine 02\nLine 03\nLine 04\nLine 05\nLine 06\nLine 07\nLine 08\nLine 09\nLine 10"
	var p_ten: Array[String] = ScreenFX.paginate_message_banner(long_10_lines)
	_assert(p_ten.size() == 4, "10-line Message 2 paginates into 4 pages")
	_assert(p_ten[0] == "Line 01\nLine 02\nLine 03" and p_ten[3] == "Line 10", "10-line Message 2 preserves all lines without cutoff")

	var wide_single := "This is a very long single line message that definitely exceeds three hundred and twelve pixels wide and needs to wrap cleanly across multiple lines and pages without overflowing"
	var p_wide: Array[String] = ScreenFX.paginate_message_banner(wide_single)
	_assert(p_wide.size() >= 2, "Wide single-line Message 2 wraps and paginates into multiple pages")
	for wp in p_wide:
		_assert(wp.split("\n").size() <= ScreenFX.banner_max_lines_per_page, "Wrapped Message 2 page stays within banner_max_lines_per_page")

	# Interactive multi-page MenuStack.show_message(..., 4) flow
	var msg2_state := {"done": false}
	var run_msg2 := func() -> void:
		await MenuStack.show_message(long_10_lines, 4)
		msg2_state["done"] = true
	run_msg2.call()
	await get_tree().process_frame
	_assert(b_panel.visible, "Message 2 banner is visible on page 1")
	_assert(MenuStack.get_active_mode() == "message2", "MenuStack mode is message2")
	_assert(b_bg.texture is GradientTexture2D, "Message 2 background uses GradientTexture2D")
	var gtex := b_bg.texture as GradientTexture2D
	_assert(gtex.gradient != null and gtex.gradient.colors.size() >= 4, "Message 2 gradient has blended stops")
	_assert(is_zero_approx(gtex.gradient.colors[0].a) and is_zero_approx(gtex.gradient.colors[gtex.gradient.colors.size() - 1].a), "Message 2 top and bottom border alpha fade to 0.0")
	var center_alpha := gtex.gradient.colors[int(gtex.gradient.colors.size() / 2)].a
	_assert(absf(center_alpha - ScreenFX.banner_bg_alpha) < 0.02, "Message 2 center alpha matches banner_bg_alpha")
	_assert(b_lbl.position.y >= 0.0 and (b_lbl.position.y + b_lbl.size.y) <= b_panel.size.y + 0.5, "Message 2 label fits inside banner panel bounds")

	for expected_idx in range(p_ten.size()):
		_assert(b_lbl.text == p_ten[expected_idx], "Message 2 page %d text matches expected chunk" % expected_idx)
		var expect_hint := expected_idx < (p_ten.size() - 1)
		_assert(b_hint.visible == expect_hint, "Message 2 continue hint visibility on page %d" % expected_idx)
		_send_action("ui_accept", true)
		_send_action("ui_accept", false)
		await get_tree().process_frame
		await get_tree().process_frame
	_assert(bool(msg2_state["done"]), "Message 2 completes after dismissing final page")
	_assert(not b_panel.visible and not MenuStack.has_active_menu(), "Message 2 closes cleanly after final page")

	# Fade helper sanity checks
	ScreenFX.show_message_banner("Fade check", true)
	ScreenFX.set("_banner_fading_in", true)
	b_lbl.modulate.a = 0.2
	b_vbox.modulate.a = 0.2
	_assert(ScreenFX.finish_banner_fade_in(), "finish_banner_fade_in returns true while fading in")
	_assert(is_equal_approx(b_lbl.modulate.a, 1.0) and is_equal_approx(b_vbox.modulate.a, 1.0) and not ScreenFX.is_banner_fading_in(), "finish_banner_fade_in snaps label and vbox alpha to 1.0")
	await ScreenFX.fade_out_message_banner_text()
	_assert(is_zero_approx(b_lbl.modulate.a) and is_zero_approx(b_vbox.modulate.a) and is_equal_approx(b_bg.modulate.a, 1.0), "fade_out_message_banner_text fades label and vbox to 0 while keeping background steady")
	await ScreenFX.hide_message_banner()
	_assert(not b_panel.visible, "hide_message_banner hides banner panel")

	# 24. Battle actions 240..243 (no clones), target nudge + name below image, centered compact battle messages, one-time Auto notice, and full-page item tabbing
	await MapDirector.start_new_game()
	await get_tree().process_frame
	GameRegistry.monsters_by_id[901] = {"id": 901, "name": "GiantBoss", "width": 240, "height": 120, "hp": 100, "mp": 50, "atk": 10, "def": 5, "agi": 5, "mdef": 5, "exp": 10, "gold": 10, "actions": [], "action_probs": []}
	GameRegistry.monsters_by_id[902] = {"id": 902, "name": "SmallImp", "width": 48, "height": 48, "hp": 50, "mp": 10, "atk": 3, "def": 2, "agi": 5, "mdef": 1, "exp": 2, "gold": 2, "actions": [], "action_probs": []}

	# 24a. Actions 240..243 in event battle: 242 Steal MP (no clone), 243 Hide (no clone, stays alive), 240 Flee (blocked in event battle)
	BattleSystem.run_battle([901], 0, true, 0)
	await get_tree().process_frame
	if not GameRegistry.party.is_empty():
		GameRegistry.party[0]["maxMp"] = 60
		GameRegistry.party[0]["mp"] = 40
	var b_logs: Array[String] = []
	await BattleSystem.call("_run_single_enemy_action", 0, b_logs, 242)
	var b_state: Dictionary = BattleSystem.get("_battle_state")
	var b_enemies: Array = b_state.get("enemies", [])
	_assert(b_enemies.size() == 1, "Action 242 (Steal MP) does not spawn boss clones (enemies=%d)" % b_enemies.size())
	if not GameRegistry.party.is_empty():
		_assert(int(GameRegistry.party[0].get("mp", 40)) < 40, "Action 242 steals MP from party")

	await BattleSystem.call("_run_single_enemy_action", 0, b_logs, 243)
	b_enemies = BattleSystem.get("_battle_state").get("enemies", [])
	_assert(b_enemies.size() == 1, "Action 243 (Hide) does not spawn boss clones")
	_assert(bool((b_enemies[0] as Dictionary).get("hidden", false)), "Action 243 sets hidden=true on monster")
	_assert(bool(BattleSystem.call("_is_enemy_alive", b_enemies[0])), "Hidden monster retains alive/HP state for reappear rolls while allies remain")
	_assert(int(BattleSystem.call("_count_alive_enemies")) == 0, "OVL[15] 0x80125f18: sole hidden monster leaves 0 active/visible enemies (triggers victory)")
	var boss_slot_entry: Dictionary = BattleSystem.get("_enemy_slot_nodes").get(0, {})
	var boss_slot_root := boss_slot_entry.get("root") as Control
	_assert(boss_slot_root != null and not boss_slot_root.visible, "Hidden monster slot becomes invisible")
	(b_enemies[0] as Dictionary)["hidden"] = false
	BattleSystem.call("_sync_enemy_slots_visuals")

	await BattleSystem.call("_run_single_enemy_action", 0, b_logs, 240)
	b_enemies = BattleSystem.get("_battle_state").get("enemies", [])
	_assert(not bool((b_enemies[0] as Dictionary).get("fled", false)), "Action 240 (Flee) cannot flee in event battle")

	# 24b. Target monster nudge down + name strictly below sprite and above party cards (GiantBoss 240x120 & SmallImp 48x48)
	var tgt_layout: Dictionary = BattleSystem.call("_get_battle_layout", Vector2(312.0, 204.0))
	var tgt_arena_top := float(tgt_layout["arena_top"])
	var tgt_cards_y := float(tgt_layout["cards_y"])
	var cur_bstate: Dictionary = BattleSystem.get("_battle_state")
	cur_bstate["phase"] = "target"
	cur_bstate["target_scope"] = "enemy"
	cur_bstate["target_idx"] = 0
	cur_bstate["target_range"] = 0
	BattleSystem.call("_render_battle")
	var boss_tr := boss_slot_entry.get("tex") as TextureRect
	var boss_lbl := boss_slot_entry.get("name_lbl") as Label
	var boss_base_y := float(boss_slot_entry.get("base_y", 0.0))
	_assert(boss_tr.position.y > boss_base_y, "Targeted GiantBoss nudges down (y=%.1f > base=%.1f)" % [boss_tr.position.y, boss_base_y])
	_assert(boss_lbl.visible, "Targeted GiantBoss name label is visible")
	_assert(boss_lbl.position.y >= boss_tr.position.y + boss_tr.size.y, "GiantBoss name label below nudged image (lbl_y=%.1f >= img_bot=%.1f)" % [boss_lbl.position.y, boss_tr.position.y + boss_tr.size.y])
	_assert(tgt_arena_top + boss_lbl.position.y + boss_lbl.size.y <= 204.0, "GiantBoss name label stays within 204px viewport")
	if tgt_cards_y >= 140.0:
		_assert(tgt_arena_top + boss_lbl.position.y + boss_lbl.size.y <= tgt_cards_y, "GiantBoss name label stays above party cards when room allows")

	BattleSystem.set("_battle_finished_won", true)
	BattleSystem.set("_battle_ended_cleanly", true)
	BattleSystem.emit_signal("_modal_closed")
	await get_tree().process_frame

	BattleSystem.run_battle([902], 0, false, 0)
	await get_tree().process_frame
	# Verify non-event battle Action 242 also never spawns clones
	await BattleSystem.call("_run_single_enemy_action", 0, b_logs, 242)
	_assert((BattleSystem.get("_battle_state").get("enemies", []) as Array).size() == 1, "Action 242 never spawns clones in random battle")
	var imp_state: Dictionary = BattleSystem.get("_battle_state")
	imp_state["phase"] = "target"
	imp_state["target_scope"] = "enemy"
	imp_state["target_idx"] = 0
	imp_state["target_range"] = 0
	BattleSystem.call("_render_battle")
	var imp_entry: Dictionary = BattleSystem.get("_enemy_slot_nodes").get(0, {})
	var imp_tr := imp_entry.get("tex") as TextureRect
	var imp_lbl := imp_entry.get("name_lbl") as Label
	var imp_base_y := float(imp_entry.get("base_y", 0.0))
	_assert(imp_tr.position.y > imp_base_y, "Targeted SmallImp nudges down (y=%.1f > base=%.1f)" % [imp_tr.position.y, imp_base_y])
	_assert(imp_lbl.visible and imp_lbl.position.y >= imp_tr.position.y + imp_tr.size.y, "SmallImp name label sits cleanly below nudged image")
	_assert(tgt_arena_top + imp_lbl.position.y + imp_lbl.size.y <= tgt_cards_y, "SmallImp name label stays above party cards")

	# 24c. Centered & compact battle message banner across all 4 window skins
	var msg_lbl := BattleSystem.get("_action_banner_label") as Label
	var msg_panel := BattleSystem.get("_action_strip_panel") as PanelContainer
	_assert(msg_lbl != null and msg_lbl.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER, "Battle message label is horizontally centered")
	_assert(msg_lbl.get_theme_font_size("font_size") == BattleSystem.battle_message_font_size and BattleSystem.battle_message_font_size == 9, "Battle message uses compact 9px font size")
	for skin_id in [0, 1, 2, 3]:
		MenuStack.psx_window_skin_style = skin_id
		BattleSystem.call("_apply_battle_ui_theme")
		imp_state["phase"] = "party_cmd"
		imp_state["banner_text"] = ""
		imp_state["feedback"] = ""
		BattleSystem.call("_render_battle")
		var cmd_w := msg_panel.size.x
		imp_state["phase"] = "resolving"
		imp_state["banner_text"] = "Slime's Attack!"
		BattleSystem.call("_render_battle")
		var b_lay: Dictionary = BattleSystem.call("_get_battle_layout", Vector2(312.0, 204.0))
		var stepped_top := float(b_lay["cards_y"]) - BattleSystem.attacker_step_px
		_assert(msg_panel.visible and msg_panel.size.x < cmd_w, "Skin %d short battle message box narrower than full command bar (%.1f < %.1f)" % [skin_id, msg_panel.size.x, cmd_w])
		_assert(absf((msg_panel.position.x + msg_panel.size.x * 0.5) - 156.0) <= 1.5, "Skin %d battle message box centered on 312px screen" % skin_id)
		_assert(msg_panel.position.y + msg_panel.size.y <= stepped_top, "Skin %d compact battle message clears stepped hero card" % skin_id)
	MenuStack.psx_window_skin_style = 0
	BattleSystem.call("_apply_battle_ui_theme")

	# 24d. Auto battle notice appears once upon initiation, not between each attack
	imp_state["phase"] = "resolving"
	imp_state["auto_battle"] = true
	imp_state["banner_text"] = ""
	imp_state["feedback"] = ""
	BattleSystem.call("_render_battle")
	_assert(not msg_panel.visible, "During Auto resolving between attacks, Esc cancel banner does not reappear")
	imp_state["auto_hint_shown"] = false
	await BattleSystem.call("_show_auto_battle_notice_once")
	_assert(bool(imp_state.get("auto_hint_shown", false)), "_show_auto_battle_notice_once marks auto_hint_shown=true")
	_send_action("ui_cancel", true)
	_send_action("ui_cancel", false)
	await get_tree().process_frame
	_assert(not bool(imp_state.get("auto_battle", true)) and not bool(imp_state.get("auto_hint_shown", true)), "Cancelling Auto resets auto_battle and auto_hint_shown")

	# 24e. D-pad left/right full-page tabbing in Battle item submenu (4 items/page)
	GameRegistry.inventory.clear()
	var shop_test_ids: Array[int] = []
	for k in range(32):
		var tid := 950 + k
		GameRegistry.items_by_id[tid] = {"id": tid, "name": "PageItem%02d" % k, "item_type": 7, "sub_type": 0, "power": 5, "price": 10, "can_drop": true, "can_sell": true}
		GameRegistry.add_item(tid, 1)
		if k < 16:
			shop_test_ids.append(tid)
	imp_state["phase"] = "item"
	imp_state["sub_menu"] = "item"
	imp_state["sub_cursor"] = 0
	BattleSystem.call("_render_battle")
	_send_action("ui_right", true)
	_send_action("ui_right", false)
	await get_tree().process_frame
	_assert(int(imp_state.get("sub_cursor", -1)) == 4, "Battle item menu ui_right jumps 1 full page (+4, got %d)" % int(imp_state.get("sub_cursor", -1)))
	_send_action("ui_right", true)
	_send_action("ui_right", false)
	await get_tree().process_frame
	_assert(int(imp_state.get("sub_cursor", -1)) == 8, "Battle item menu second ui_right jumps to 8")
	_send_action("ui_left", true)
	_send_action("ui_left", false)
	await get_tree().process_frame
	_assert(int(imp_state.get("sub_cursor", -1)) == 4, "Battle item menu ui_left jumps back 1 full page (-4)")

	BattleSystem.set("_battle_finished_won", true)
	BattleSystem.set("_battle_ended_cleanly", true)
	BattleSystem.emit_signal("_modal_closed")
	await get_tree().process_frame

	# 24f. Pause item menu (2 cols x 7 rows = 14/page) & Item Shop buy (7/page) D-pad left/right tabbing
	MenuStack.open_pause_menu()
	await get_tree().process_frame
	MenuStack.set("_pause_tab", "item")
	MenuStack.set("_pause_sub_cur", 0)
	MenuStack.call("_render_pause_menu")
	_send_action("ui_right", true)
	_send_action("ui_right", false)
	await get_tree().process_frame
	_assert(int(MenuStack.get("_pause_sub_cur")) == 1, "Pause item ui_right moves from left col (0) to right col (1)")
	_send_action("ui_right", true)
	_send_action("ui_right", false)
	await get_tree().process_frame
	_assert(int(MenuStack.get("_pause_sub_cur")) == 15, "Pause item ui_right from right col tabs 1 full page (+14 -> 15)")
	_send_action("ui_left", true)
	_send_action("ui_left", false)
	await get_tree().process_frame
	_assert(int(MenuStack.get("_pause_sub_cur")) == 14, "Pause item ui_left moves from right col (15) to left col (14)")
	_send_action("ui_left", true)
	_send_action("ui_left", false)
	await get_tree().process_frame
	_assert(int(MenuStack.get("_pause_sub_cur")) == 0, "Pause item ui_left from left col tabs back 1 full page (-14 -> 0)")
	_send_action("shinbun_r1", true)
	_send_action("shinbun_r1", false)
	await get_tree().process_frame
	_assert(int(MenuStack.get("_pause_sub_cur")) == 14, "Pause item R1 jumps 1 full page (+14 -> 14)")
	MenuStack.close_pause_menu(true)
	await get_tree().process_frame

	MenuStack.set("_shop_items", shop_test_ids)
	MenuStack.set("_shop_mode", "item")
	MenuStack.set("_shop_stage", "buy")
	MenuStack.set("_shop_cursor", 0)
	MenuStack.set("_mode", "shop")
	MenuStack.call("_render_shop")
	_send_action("ui_right", true)
	_send_action("ui_right", false)
	await get_tree().process_frame
	_assert(int(MenuStack.get("_shop_cursor")) == 7, "Item Shop buy ui_right jumps 1 full page (+7 -> 7)")
	_send_action("ui_left", true)
	_send_action("ui_left", false)
	await get_tree().process_frame
	_assert(int(MenuStack.get("_shop_cursor")) == 0, "Item Shop buy ui_left jumps back 1 full page (-7 -> 0)")
	MenuStack.set("_mode", "")
	MenuStack.call("_hide_menu_overlay")
	await get_tree().process_frame

	# 25. PS1 battle message audit + enemy pending-defeat visibility guard
	var prev_msg_spd_25: int = BattleSystem.battle_message_speed
	BattleSystem.battle_message_speed = BattleSystem.BATTLE_MSG_SPEED_NORMAL
	if not GameRegistry.party.is_empty():
		GameRegistry.party[0]["maxHp"] = 200
		GameRegistry.party[0]["hp"] = 120
		GameRegistry.party[0]["maxMp"] = 50
		GameRegistry.party[0]["mp"] = 20
	BattleSystem.run_battle([902], 0, false, 0)
	await get_tree().process_frame

	var b_state_25: Dictionary = BattleSystem.get("_battle_state")
	var en0_25: Dictionary = (b_state_25.get("enemies", []) as Array)[0]
	var slot0_25: Dictionary = BattleSystem.get("_enemy_slot_nodes").get(0, {})
	var root0_25 := slot0_25.get("root") as Control
	var lbl0_25 := slot0_25.get("name_lbl") as Label
	_assert(root0_25 != null and root0_25.visible, "Test 25 enemy slot initially visible")

	# 25a. Pending-defeat keeps enemy visible during intermediate _render_battle(), then defeat anim hides & clears it
	en0_25["hp"] = 0
	(BattleSystem.get("_pending_defeat_enemy_indices") as Dictionary)[0] = true
	BattleSystem.call("_render_battle")
	_assert(root0_25.visible, "Pending-defeat enemy stays visible before defeat dissolve starts")
	_assert(lbl0_25 == null or not lbl0_25.visible, "Pending-defeat enemy hides target name label")
	await BattleSystem.call("_play_enemy_defeat_anim", [{"idx": 0, "crit": true}], false)
	_assert((BattleSystem.get("_pending_defeat_enemy_indices") as Dictionary).is_empty(), "Defeat anim clears _pending_defeat_enemy_indices")
	_assert((BattleSystem.get("_defeating_enemy_indices") as Dictionary).is_empty(), "Defeat anim clears _defeating_enemy_indices")
	_assert(not root0_25.visible, "Defeat anim hides defeated enemy afterward")

	# 25b. Lethal magic attack (eff=1) emits 0 redundant damage/defeat banners and cleans up defeat state
	en0_25["hp"] = 10
	en0_25["maxHp"] = 50
	BattleSystem.call("_sync_enemy_slots_visuals")
	_assert(root0_25.visible, "Revived test enemy visible before lethal magic")
	var banners_25: Array = BattleSystem.get("_shown_banners")
	banners_25.clear()
	var logs_25: Array[String] = []
	await BattleSystem.call("_execute_magic_action", true, 0, {"id": 980, "name": "FireTest", "effect_id": 1, "power": 50, "range": 0, "magic_class": 3}, 0, logs_25, false, false)
	_assert(int(en0_25.get("hp", 1)) == 0, "Lethal eff=1 magic reduces enemy HP to 0")
	_assert(banners_25.is_empty(), "Offensive magic emits 0 redundant damage/defeat banners (got %s)" % str(banners_25))
	_assert((BattleSystem.get("_pending_defeat_enemy_indices") as Dictionary).is_empty() and (BattleSystem.get("_defeating_enemy_indices") as Dictionary).is_empty(), "Lethal magic leaves no stale defeat indices")
	_assert(not root0_25.visible, "Lethal magic hides defeated enemy after dissolve")
	_assert(logs_25.size() >= 2 and logs_25[0].contains("takes") and logs_25[1].contains("has been defeated"), "Lethal magic still records silent battle log entries")

	# 25c. Drain magic (eff=25) & Support heal/MP magic (eff=2, 36) & Evade emit 0 redundant banners
	en0_25["hp"] = 40
	BattleSystem.call("_sync_enemy_slots_visuals")
	banners_25.clear()
	logs_25.clear()
	await BattleSystem.call("_execute_magic_action", true, 0, {"id": 981, "name": "DrainTest", "effect_id": 25, "power": 15, "range": 0, "magic_class": 3}, 0, logs_25, false, false)
	_assert(banners_25.is_empty(), "Drain magic emits 0 redundant drain/damage banners (got %s)" % str(banners_25))
	if not GameRegistry.party.is_empty():
		GameRegistry.party[0]["hp"] = 80
		GameRegistry.party[0]["mp"] = 10
	await BattleSystem.call("_execute_magic_action", true, 0, {"id": 982, "name": "HealTest", "effect_id": 2, "power": 25, "range": 0, "magic_class": 3}, 0, logs_25, false, false)
	await BattleSystem.call("_execute_magic_action", true, 0, {"id": 983, "name": "EtherTest", "effect_id": 36, "power": 10, "range": 0, "magic_class": 3}, 0, logs_25, false, false)
	_assert(banners_25.is_empty(), "Support HP/MP recovery magic emits 0 redundant recovery banners (got %s)" % str(banners_25))

	en0_25["hidden"] = true
	await BattleSystem.call("_execute_magic_action", true, 0, {"id": 984, "name": "BoltTest", "effect_id": 1, "power": 20, "range": 0, "magic_class": 3}, 0, logs_25, false, false)
	_assert(banners_25.is_empty(), "Magic evade (hidden) emits 0 redundant evade banners (got %s)" % str(banners_25))
	en0_25["hidden"] = false

	# 25d. Watch (238) emits 0 banners; Charge Attack (232) suppresses duplicate Critical Hit! banner
	await BattleSystem.call("_run_single_enemy_action", 0, logs_25, 238)
	_assert(banners_25.is_empty(), "Enemy Watch (238) emits 0 banners (got %s)" % str(banners_25))

	await BattleSystem.call("_run_single_enemy_action", 0, logs_25, 232)
	var saw_charge_banner := false
	var saw_dup_crit_banner := false
	for btxt in banners_25:
		if String(btxt).begins_with("Charge Attack by "):
			saw_charge_banner = true
		if String(btxt).begins_with("Critical Hit!"):
			saw_dup_crit_banner = true
	_assert(saw_charge_banner and not saw_dup_crit_banner, "Charge Attack (232) shows Charge Attack banner without duplicate Critical Hit! banner (got %s)" % str(banners_25))

	# 25e. HP/MP medicine uses concise Used <Item>! banner without +HP/+MP clutter
	banners_25.clear()
	await BattleSystem.call("_apply_cure_item_to_hero", {"id": 985, "name": "Potion", "item_type": 7, "sub_type": 0, "power": 30}, 0, logs_25)
	await BattleSystem.call("_apply_cure_item_to_hero", {"id": 986, "name": "Ether", "item_type": 7, "sub_type": 1, "power": 15}, 0, logs_25)
	_assert(banners_25.size() == 2 and String(banners_25[0]).begins_with("Used Potion!") and String(banners_25[1]).begins_with("Used Ether!"), "HP/MP medicine shows concise Used <Item>! banners (got %s)" % str(banners_25))

	# 25f. Reflect Attack (OVL[15] 0x2000): 0 damage taken, 100% reflected on normal attack, suppressed on Charge (232)/Paralyze, mutual reflect = 0
	var prev_party_25f: Array = GameRegistry.party.duplicate(true)
	var prev_hstates_25f: Array = (b_state_25.get("hero_states", []) as Array).duplicate(true)
	var prev_en0_25f: Dictionary = en0_25.duplicate(true)
	GameRegistry.classes_by_id[995] = {"id": 995, "name": "ReflectClass", "ability_id": GameRegistry.ABILITY_REFLECT_ATTACK}
	var refl_hero: Dictionary = {
		"id": 950, "name": "MirrorHero", "hp": 200, "maxHp": 200, "mp": 20, "maxMp": 20,
		"str": 100, "def": 0, "agi": 100, "luck": 0, "mdef": 0,
		"status_flags": 0, "class_id": 995,
		"equip": {"rhand": 0, "lhand": 0, "head": 0, "body": 0, "acc1": 0, "acc2": 0},
	}
	var norm_hero: Dictionary = {
		"id": 951, "name": "SwingHero", "hp": 200, "maxHp": 200, "mp": 20, "maxMp": 20,
		"str": 100, "def": 0, "agi": 100, "luck": 0, "mdef": 0,
		"status_flags": 0, "class_id": 0,
		"equip": {"rhand": 0, "lhand": 0, "head": 0, "body": 0, "acc1": 0, "acc2": 0},
	}
	GameRegistry.party.clear()
	GameRegistry.party.append(refl_hero)
	b_state_25["hero_states"] = [{"guarding": false, "atk_mod": 0, "def_mod": 0, "shield": 0, "random_ability_id": 0}]
	en0_25["hp"] = 500
	en0_25["maxHp"] = 500
	en0_25["status_flags"] = 0
	en0_25["fled"] = false
	en0_25["hidden"] = false
	en0_25["guarding"] = false
	en0_25["charge"] = false
	en0_25["atk_mod"] = 0
	en0_25["def_mod"] = 0
	en0_25["mon"] = {
		"id": 902, "name": "ReflectDummy", "hp": 500, "atk": 100, "def": 0, "agi": 100,
		"magic_class": 3, "abilities_mask": 0, "gfx_id": 0, "attack_sub_type": 3,
	}
	BattleSystem.call("_sync_enemy_slots_visuals")

	# Normal attack (231): retry if 5% base miss occurs
	var saw_refl_hit := false
	for _r_i in range(16):
		refl_hero["hp"] = 200
		refl_hero["status_flags"] = 0
		en0_25["hp"] = 500
		banners_25.clear()
		logs_25.clear()
		await BattleSystem.call("_run_single_enemy_action", 0, logs_25, 231)
		if int(en0_25["hp"]) < 500 or ("MirrorHero Reflects Attack!" in banners_25):
			saw_refl_hit = true
			break
	_assert(saw_refl_hit, "Reflect Attack (231) triggers on hit within 16 tries")
	_assert(int(refl_hero["hp"]) == 200, "Reflect Attack negates 100% of incoming physical damage (hp=%d)" % int(refl_hero["hp"]))
	_assert(500 - int(en0_25["hp"]) >= 45, "Reflect Attack deals 100% of rolled damage back (reflected=%d)" % (500 - int(en0_25["hp"])))
	_assert("MirrorHero Reflects Attack!" in banners_25, "Reflect Attack displays Reflects Attack! banner (got %s)" % str(banners_25))

	# Charge Attack (232): still negates incoming damage, but does NOT reflect
	refl_hero["hp"] = 200
	en0_25["hp"] = 500
	banners_25.clear()
	logs_25.clear()
	await BattleSystem.call("_run_single_enemy_action", 0, logs_25, 232)
	_assert(int(refl_hero["hp"]) == 200, "Reflect Attack negates Charge Attack (232) damage (hp=%d)" % int(refl_hero["hp"]))
	_assert(int(en0_25["hp"]) == 500, "Reflect Attack does not reflect Charge Attack (232) (enemy hp=%d)" % int(en0_25["hp"]))
	_assert(not ("MirrorHero Reflects Attack!" in banners_25), "Charge Attack (232) emits no Reflects Attack! banner (got %s)" % str(banners_25))

	# Paralyzed defender (0x02): auto-hits, still negates incoming damage, does NOT reflect
	refl_hero["hp"] = 200
	refl_hero["status_flags"] = 0x02
	en0_25["hp"] = 500
	banners_25.clear()
	logs_25.clear()
	await BattleSystem.call("_run_single_enemy_action", 0, logs_25, 231)
	_assert(int(refl_hero["hp"]) == 200, "Paralyzed Reflect defender still takes 0 physical damage (hp=%d)" % int(refl_hero["hp"]))
	_assert(int(en0_25["hp"]) == 500, "Paralyzed Reflect defender does not reflect (enemy hp=%d)" % int(en0_25["hp"]))
	_assert(not ("MirrorHero Reflects Attack!" in banners_25), "Paralyzed Reflect defender emits no Reflects Attack! banner (got %s)" % str(banners_25))

	# Confused hero-vs-ally attack: non-reflect attacker vs Reflect ally
	refl_hero["status_flags"] = 0
	GameRegistry.party.clear()
	GameRegistry.party.append(norm_hero)
	GameRegistry.party.append(refl_hero)
	b_state_25["hero_states"] = [
		{"guarding": false, "atk_mod": 0, "def_mod": 0, "shield": 0, "random_ability_id": 0},
		{"guarding": false, "atk_mod": 0, "def_mod": 0, "shield": 0, "random_ability_id": 0},
	]
	var saw_ally_refl := false
	for _c_i in range(16):
		norm_hero["hp"] = 200
		refl_hero["hp"] = 200
		banners_25.clear()
		logs_25.clear()
		await BattleSystem.call("_run_confused_ally_attack", 0, 1, logs_25)
		if int(norm_hero["hp"]) < 200 or ("MirrorHero Reflects Attack!" in banners_25):
			saw_ally_refl = true
			break
	_assert(saw_ally_refl, "Confused ally attack triggers Reflect Attack within 16 tries")
	_assert(int(refl_hero["hp"]) == 200, "Confused ally attack deals 0 damage to Reflect ally (hp=%d)" % int(refl_hero["hp"]))
	_assert(200 - int(norm_hero["hp"]) >= 45, "Confused ally Reflect deals 100% damage back to attacker (reflected=%d)" % (200 - int(norm_hero["hp"])))
	_assert("MirrorHero Reflects Attack!" in banners_25, "Confused ally Reflect displays Reflects Attack! banner (got %s)" % str(banners_25))

	# Mutual Reflect (both attacker and defender have Reflect Attack): both take 0 damage
	norm_hero["class_id"] = 995
	norm_hero["hp"] = 200
	refl_hero["hp"] = 200
	banners_25.clear()
	logs_25.clear()
	await BattleSystem.call("_run_confused_ally_attack", 0, 1, logs_25)
	_assert(int(norm_hero["hp"]) == 200 and int(refl_hero["hp"]) == 200, "Mutual Reflect Attack deals 0 damage to both heroes")

	# Clean up Test 25f state
	GameRegistry.classes_by_id.erase(995)
	GameRegistry.party.clear()
	for ph_25f in prev_party_25f:
		GameRegistry.party.append(ph_25f)
	b_state_25["hero_states"] = prev_hstates_25f
	en0_25.clear()
	en0_25.merge(prev_en0_25f)

	BattleSystem.battle_message_speed = prev_msg_spd_25
	BattleSystem.set("_battle_finished_won", true)
	BattleSystem.set("_battle_ended_cleanly", true)
	BattleSystem.emit_signal("_modal_closed")
	await get_tree().process_frame

	# 26. Out-of-bounds void spawning, scripted movement, and camera clamping bypass (PS1 65x65 logical grid)
	_assert(MapDirector.get_camera_clamp_enabled(), "Test 26: camera clamp setting defaults to true")
	await MapDirector.change_map(1, Vector2i(3, 51), -1, 2, false)
	await get_tree().process_frame
	_assert(PartyCaterpillar.leader_tile == Vector2i(3, 51), "OOB void spawn preserves (3, 51), got %s" % [PartyCaterpillar.leader_tile])
	var oob_cam := host.get("camera") as Camera2D
	_assert(oob_cam != null and oob_cam.limit_bottom >= host.CAMERA_UNCLAMPED_LIMIT and oob_cam.limit_right >= host.CAMERA_UNCLAMPED_LIMIT, "OOB void spawn unclamps camera limits")
	_assert(MapDirector.get_clamped_camera_rest_offset(oob_cam.global_position) == Vector2.ZERO, "OOB void spawn returns zero camera rest offset")
	_assert(not MapDirector.is_camera_axis_clamped(1), "OOB void spawn reports Y axis unclamped")
	_assert(MapDirector.get_camera_clamp_enabled(), "OOB void spawn does not mutate clamp_camera_to_map setting")

	# Replicate falling-void intro sequence
	ScreenFX.begin_pre_fade_intro(0.0)
	await ScreenFX.shift_camera(2, 6)
	_assert(oob_cam.offset == Vector2(0.0, 144.0), "Pre-fade shift_camera(2, 6) offsets Y to +144px, got %s" % [oob_cam.offset])
	await PartyCaterpillar.step_sequence(2, 3)
	_assert(PartyCaterpillar.leader_tile == Vector2i(3, 54), "Scripted step_sequence(2, 3) moves leader to (3, 54), got %s" % [PartyCaterpillar.leader_tile])
	_assert(PartyCaterpillar.get_follower_tile(1) == Vector2i(3, 53) and PartyCaterpillar.get_follower_tile(2) == Vector2i(3, 52) and PartyCaterpillar.get_follower_tile(3) == Vector2i(3, 51), "Followers trail vertically at y=53, 52, 51")
	await ScreenFX.finish_pre_fade_intro()
	await ScreenFX.shift_camera(0, 12)
	_assert(oob_cam.offset == Vector2(0.0, -144.0), "shift_camera(0, 12) pans offset Y to -144px, got %s" % [oob_cam.offset])
	await ScreenFX.shift_camera(2, 6)
	_assert(oob_cam.offset == Vector2.ZERO, "shift_camera(2, 6) returns offset to ZERO, got %s" % [oob_cam.offset])
	_assert(oob_cam.limit_bottom >= host.CAMERA_UNCLAMPED_LIMIT, "shift_camera return keeps camera unclamped in OOB void")

	# move_party_to works in the void without clamping to trimmed map height
	await PartyCaterpillar.move_party_to(Vector2i(5, 56), true)
	_assert(PartyCaterpillar.leader_tile == Vector2i(5, 56), "move_party_to reaches OOB void tile (5, 56), got %s" % [PartyCaterpillar.leader_tile])

	# Empty void tiles remain impassable for normal player walking
	_assert(not EventDirector.is_tile_passable(Vector2i(3, 51)), "Unpainted void tile remains impassable")

	# Loading an in-bounds tile automatically restores camera clamping & non-scripted step clamping
	await MapDirector.change_map(1, Vector2i(3, 3), -1, 2, false)
	await get_tree().process_frame
	_assert(oob_cam.limit_bottom == 6 * 24, "In-bounds map load restores camera limit_bottom to 144, got %d" % oob_cam.limit_bottom)
	_assert(MapDirector.is_camera_axis_clamped(1), "In-bounds map load restores Y axis clamping")
	PartyCaterpillar.reset_trail(Vector2i(3, 5), 2)
	await PartyCaterpillar.step_direction(2, true)
	_assert(PartyCaterpillar.leader_tile == Vector2i(3, 5), "Non-scripted step_direction at bottom edge clamps to (3, 5), got %s" % [PartyCaterpillar.leader_tile])

	# 27. PS1 OVL[15] 0x80125f18 hidden enemy battle-end + auto targeting + fled enemy victory rewards
	# 27a. 4-monster battle: 2 hidden + 2 defeated -> 0 active enemies, no targeting empty slots, immediate victory
	BattleSystem.run_battle([902, 902, 902, 902], 0, false, 0)
	await get_tree().process_frame
	var bs_27: Dictionary = BattleSystem.get("_battle_state")
	var ens_27: Array = bs_27.get("enemies", [])
	_assert(ens_27.size() == 4, "Test 27a spawns 4 monsters")
	(ens_27[0] as Dictionary)["hidden"] = true
	(ens_27[1] as Dictionary)["hidden"] = true
	(ens_27[2] as Dictionary)["hp"] = 0
	(ens_27[3] as Dictionary)["hp"] = 0
	_assert(int(BattleSystem.call("_count_alive_enemies")) == 0, "2 hidden + 2 defeated leaves 0 active enemies")
	_assert(int(BattleSystem.call("_first_alive_enemy_idx")) == -1, "_first_alive_enemy_idx returns -1 when only hidden enemies remain")
	_assert((BattleSystem.call("_resolve_enemy_targets", 0, 0) as Array).is_empty(), "Single-target resolution returns [] when only hidden enemies remain")
	_assert((BattleSystem.call("_resolve_enemy_targets", 0, 2) as Array).is_empty(), "All-target resolution returns [] when only hidden enemies remain")
	if not GameRegistry.party.is_empty():
		var auto_act_27: Dictionary = BattleSystem.call("_choose_auto_hero_action", 0)
		_assert(String(auto_act_27.get("kind", "")) != "attack", "Auto AI does not attack empty hidden slots")
	bs_27["auto_battle"] = true
	var hstates_27: Array = bs_27.get("hero_states", [])
	if not hstates_27.is_empty():
		(hstates_27[0] as Dictionary)["queued"] = {"kind": "auto"}
	await BattleSystem.call("_resolve_battle_round")
	_assert(bool(bs_27.get("victory", false)), "Round resolves immediately to victory when only hidden/defeated enemies remain")
	BattleSystem.set("_battle_finished_won", true)
	BattleSystem.set("_battle_ended_cleanly", true)
	BattleSystem.emit_signal("_modal_closed")
	await get_tree().process_frame

	# 27b. 2-monster battle: 1 hidden + 1 visible -> 1 active, targeting only selects visible enemy, hidden stays alive
	BattleSystem.run_battle([902, 902], 0, false, 0)
	await get_tree().process_frame
	var bs_27b: Dictionary = BattleSystem.get("_battle_state")
	var ens_27b: Array = bs_27b.get("enemies", [])
	(ens_27b[0] as Dictionary)["hidden"] = true
	_assert(bool(BattleSystem.call("_is_enemy_alive", ens_27b[0])), "Hidden monster stays _is_enemy_alive while visible ally remains")
	_assert(int(BattleSystem.call("_count_alive_enemies")) == 1, "1 hidden + 1 visible counts as 1 active enemy")
	_assert(int(BattleSystem.call("_first_alive_enemy_idx")) == 1, "Targeting skips hidden slot 0 and picks visible slot 1")
	_assert((BattleSystem.call("_resolve_enemy_targets", 0, 2) as Array) == [1], "All-target only includes visible slot 1")
	BattleSystem.set("_battle_finished_won", true)
	BattleSystem.set("_battle_ended_cleanly", true)
	BattleSystem.emit_signal("_modal_closed")
	await get_tree().process_frame

	# 27c. Victory rewards exclude fled monsters (OVL[15] 0x8012a04c / 0x8012ee64)
	GameRegistry.monsters_by_id[905] = {"id": 905, "name": "Runner", "width": 48, "height": 48, "hp": 20, "mp": 0, "atk": 1, "def": 1, "agi": 5, "mdef": 0, "exp": 11, "gold": 7, "actions": [], "action_probs": []}
	BattleSystem.run_battle([905, 905, 905, 905], 0, false, 0)
	await get_tree().process_frame
	var bs_27c: Dictionary = BattleSystem.get("_battle_state")
	var ens_27c: Array = bs_27c.get("enemies", [])
	(ens_27c[0] as Dictionary)["fled"] = true
	(ens_27c[1] as Dictionary)["fled"] = true
	(ens_27c[2] as Dictionary)["hp"] = 0
	(ens_27c[3] as Dictionary)["hp"] = 0
	var vlogs_27c: Array[String] = []
	BattleSystem.call("_handle_victory", vlogs_27c)
	var vsum_27c: Dictionary = bs_27c.get("victory_summary", {})
	_assert(int(vsum_27c.get("exp", -1)) == 22, "Victory EXP excludes 2 fled monsters (expected 22, got %d)" % int(vsum_27c.get("exp", -1)))
	_assert(int(vsum_27c.get("gold", -1)) == 14, "Victory Gold excludes 2 fled monsters (expected 14, got %d)" % int(vsum_27c.get("gold", -1)))
	BattleSystem.set("_battle_finished_won", true)
	BattleSystem.set("_battle_ended_cleanly", true)
	BattleSystem.emit_signal("_modal_closed")
	await get_tree().process_frame

	# 28. Redesigned 3-stage Equip menu flow, slot filtering/sorting & live stat delta preview
	GameRegistry.inventory.clear()
	GameRegistry.game_system_flags = [true, true, true, true, true, true, true, true, true, true, true]
	var eq_h1 := GameRegistry.create_hero(1)
	eq_h1["id"] = 1
	eq_h1["name"] = "Alpha"
	eq_h1["str"] = 10
	eq_h1["def"] = 10
	eq_h1["agi"] = 6
	eq_h1["luck"] = 4
	eq_h1["mdef"] = 5
	eq_h1["equip"] = {"head": 0, "body": 0, "rhand": 961, "lhand": 0, "acc1": 0, "acc2": 0}
	var eq_h2 := GameRegistry.create_hero(1)
	eq_h2["id"] = 2
	eq_h2["name"] = "Beta"
	eq_h2["str"] = 14
	eq_h2["def"] = 8
	eq_h2["equip"] = {"head": 0, "body": 0, "rhand": 0, "lhand": 0, "acc1": 0, "acc2": 0}
	GameRegistry.items_by_id[961] = {"id": 961, "name": "OldBlade", "item_type": 1, "type": 1, "slot_kind": "rhand", "power": 8, "equip_mask": 0, "can_drop": true, "can_sell": true}
	GameRegistry.items_by_id[962] = {"id": 962, "name": "StrongBlade", "item_type": 1, "type": 1, "slot_kind": "rhand", "power": 15, "equip_mask": 0, "can_drop": true, "can_sell": true}
	GameRegistry.items_by_id[963] = {"id": 963, "name": "WeakBlade", "item_type": 1, "type": 1, "slot_kind": "rhand", "power": 3, "equip_mask": 0, "can_drop": true, "can_sell": true}
	GameRegistry.items_by_id[964] = {"id": 964, "name": "Buckler", "item_type": 3, "type": 3, "slot_kind": "lhand", "power": 6, "equip_mask": 0, "can_drop": true, "can_sell": true}
	GameRegistry.items_by_id[965] = {"id": 965, "name": "BetaOnlyAxe", "item_type": 1, "type": 1, "slot_kind": "rhand", "power": 25, "equip_mask": (1 << 2), "can_drop": true, "can_sell": true}
	GameRegistry.items_by_id[966] = {"id": 966, "name": "IronHelm", "item_type": 4, "type": 4, "slot_kind": "head", "power": 5, "equip_mask": 0, "can_drop": true, "can_sell": true}
	GameRegistry.items_by_id[967] = {"id": 967, "name": "ClothVest", "item_type": 2, "type": 2, "slot_kind": "body", "power": 4, "equip_mask": 0, "can_drop": true, "can_sell": true}
	GameRegistry.items_by_id[968] = {"id": 968, "name": "ElemCharm", "item_type": 5, "type": 5, "slot_kind": "acc", "sub_type": 6, "power": 25, "equip_mask": 0, "can_drop": true, "can_sell": true}
	GameRegistry.items_by_id[969] = {"id": 969, "name": "Herb", "item_type": 7, "type": 7, "slot_kind": "consumable", "power": 20, "equip_mask": 0, "can_drop": true, "can_sell": true}
	GameRegistry.items_by_id[970] = {"id": 970, "name": "CursedDirk", "item_type": 1, "type": 1, "slot_kind": "rhand", "power": 9, "equip_mask": 0, "cursed": true, "can_drop": true, "can_sell": true}
	GameRegistry.items_by_id[971] = {"id": 971, "name": "EqOnlySword", "item_type": 1, "type": 1, "slot_kind": "rhand", "power": 11, "equip_mask": 0, "can_drop": true, "can_sell": true}
	eq_h2["equip"]["rhand"] = 971
	GameRegistry.add_item(962, 1)
	GameRegistry.add_item(963, 1)
	GameRegistry.add_item(964, 1)
	GameRegistry.add_item(965, 1)
	GameRegistry.add_item(966, 1)
	GameRegistry.add_item(967, 1)
	GameRegistry.add_item(968, 1)
	GameRegistry.add_item(969, 1)
	GameRegistry.party = [eq_h1, eq_h2]

	# Helper closure to collect all label texts in MenuWindowsRoot
	var collect_menu_labels := func() -> Array[String]:
		var out: Array[String] = []
		var mr := MenuStack.get("_menu_windows_root") as Control
		if mr != null:
			for sub in mr.find_children("*", "Label", true, false):
				out.append((sub as Label).text)
		return out

	# 28a. Multi-hero enters "hero" stage; Up/Down switches hero; Accept -> "slot"; Cancel -> "hero" -> "main"
	MenuStack.open_pause_menu()
	await get_tree().process_frame
	var eq_tabs: Array = MenuStack.call("_get_pause_tabs")
	var eq_tab_idx := -1
	for ti in range(eq_tabs.size()):
		if String(eq_tabs[ti][0]) == "equip":
			eq_tab_idx = ti
			break
	_assert(eq_tab_idx >= 0, "Equip tab present in pause menu")
	MenuStack.set("_pause_main_cur", eq_tab_idx)
	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	await get_tree().process_frame
	_assert(String(MenuStack.get("_pause_tab")) == "equip" and String(MenuStack.get("_equip_stage")) == "hero", "Multi-hero equip enters hero stage")
	_assert(int(MenuStack.get("_pause_hero_idx")) == 0, "Starts on hero 0")
	_send_action("ui_down", true)
	_send_action("ui_down", false)
	await get_tree().process_frame
	_assert(int(MenuStack.get("_pause_hero_idx")) == 1, "ui_down switches hero preview to hero 1")
	_send_action("ui_up", true)
	_send_action("ui_up", false)
	await get_tree().process_frame
	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	await get_tree().process_frame
	_assert(String(MenuStack.get("_equip_stage")) == "slot", "Accept advances from hero stage to slot stage")
	_send_action("ui_cancel", true)
	_send_action("ui_cancel", false)
	await get_tree().process_frame
	_assert(String(MenuStack.get("_equip_stage")) == "hero", "Cancel in slot stage returns to hero stage (multi-hero)")
	_send_action("ui_cancel", true)
	_send_action("ui_cancel", false)
	await get_tree().process_frame
	_assert(String(MenuStack.get("_pause_tab")) == "main", "Cancel in hero stage returns to main pause tab")

	# 28b. Slot filtering & sorting in Head and R Hand
	MenuStack.set("_pause_tab", "equip")
	MenuStack.set("_equip_stage", "slot")
	MenuStack.set("_pause_hero_idx", 0)
	MenuStack.set("_equip_slot_cur", 0) # head
	MenuStack.call("_render_pause_menu")
	var head_entries: Array = MenuStack.call("_get_equip_entries_for_slot", GameRegistry.party[0], "head")
	_assert(head_entries.size() == 1 and int(head_entries[0]["item_id"]) == 966, "Head slot filters strictly to helmets")
	var rhand_entries: Array = MenuStack.call("_get_equip_entries_for_slot", GameRegistry.party[0], "rhand")
	_assert(rhand_entries.size() == 6, "R Hand lists 3 equippable + 1 restricted + 2 equipped-only (got %d)" % rhand_entries.size())
	_assert(int(rhand_entries[0]["item_id"]) == 962 and int(rhand_entries[1]["item_id"]) == 963 and int(rhand_entries[2]["item_id"]) == 964, "Equippable items sorted by (item_type, item_id) with weapons before shields")
	_assert(int(rhand_entries[3]["item_id"]) == 965, "Non-equippable bag item follows equippable items")
	_assert(int(rhand_entries[4]["item_id"]) == 961 and int(rhand_entries[5]["item_id"]) == 971, "Equipped-only items appear last sorted by item_id")
	for re_entry in rhand_entries:
		_assert(String(re_entry.get("kind", "")) != "unequip", "No (Unequip) entry in equip item list")

	# 28c. Live stat delta previews on left panel
	MenuStack.set("_equip_slot_cur", 2) # rhand
	MenuStack.set("_equip_stage", "item")
	# StrongBlade (+7 AttackR -> 25)
	MenuStack.set("_pause_sub_cur", 0)
	MenuStack.call("_render_pause_menu")
	var lbls_strong: Array[String] = collect_menu_labels.call()
	_assert("+7" in lbls_strong and "25" in lbls_strong and "=" in lbls_strong, "StrongBlade previews +7 AttackR (25) and = unchanged: " + str(lbls_strong))
	# WeakBlade (-5 AttackR -> 13)
	MenuStack.set("_pause_sub_cur", 1)
	MenuStack.call("_render_pause_menu")
	var lbls_weak: Array[String] = collect_menu_labels.call()
	_assert("-5" in lbls_weak and "13" in lbls_weak, "WeakBlade previews -5 AttackR (13): " + str(lbls_weak))
	# Buckler shield replacing weapon (-8 AttackR -> 10, +6 Guard -> 16)
	MenuStack.set("_pause_sub_cur", 2)
	MenuStack.call("_render_pause_menu")
	var lbls_shield: Array[String] = collect_menu_labels.call()
	_assert("-8" in lbls_shield and "+6" in lbls_shield and "16" in lbls_shield, "Shield replacing weapon previews -8 AttackR and +6 Guard (16): " + str(lbls_shield))
	# Restricted BetaOnlyAxe shows no +/-/= stat delta labels
	MenuStack.set("_pause_sub_cur", 3)
	MenuStack.call("_render_pause_menu")
	var lbls_restr: Array[String] = collect_menu_labels.call()
	_assert(not ("=" in lbls_restr) and not ("+17" in lbls_restr) and not ("+25" in lbls_restr), "Restricted item suppresses stat delta preview: " + str(lbls_restr))
	# Accessory elemental resist preview (+25 under elem_1)
	MenuStack.set("_equip_slot_cur", 4) # acc1
	MenuStack.set("_pause_sub_cur", 0)
	MenuStack.call("_render_pause_menu")
	var lbls_acc: Array[String] = collect_menu_labels.call()
	_assert("+25" in lbls_acc and "25" in lbls_acc, "Elemental-resist accessory previews +25 resist: " + str(lbls_acc))

	# 28d. Direct replace in R Hand (no auto-shift to empty L Hand) & returns to slot stage
	MenuStack.set("_equip_slot_cur", 2) # rhand
	MenuStack.set("_pause_sub_cur", 0) # StrongBlade
	MenuStack.call("_render_pause_menu")
	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	await get_tree().process_frame
	_assert(int(GameRegistry.party[0]["equip"]["rhand"]) == 962, "StrongBlade equipped in rhand")
	_assert(int(GameRegistry.party[0]["equip"]["lhand"]) == 0, "Displaced OldBlade did NOT auto-shift into empty lhand")
	_assert(GameRegistry.get_item_count(961) == 1, "Displaced OldBlade returned to bag")
	_assert(String(MenuStack.get("_equip_stage")) == "slot", "Equipping returns to slot stage")

	# 28e. X quick-unequip in slot and item stages, plus cursed block
	MenuStack.set("_equip_stage", "slot")
	_send_action("shinbun_drop", true)
	_send_action("shinbun_drop", false)
	await get_tree().process_frame
	_assert(int(GameRegistry.party[0]["equip"]["rhand"]) == 0 and GameRegistry.get_item_count(962) == 1, "X quick-unequips rhand to bag from slot stage")
	GameRegistry.party[0]["equip"]["rhand"] = 970 # cursed
	MenuStack.set("_equip_stage", "slot")
	_send_action("shinbun_drop", true)
	_send_action("shinbun_drop", false)
	await get_tree().process_frame
	_assert(int(GameRegistry.party[0]["equip"]["rhand"]) == 970, "Cursed item blocks X quick-unequip in slot stage")
	MenuStack.set("_equip_stage", "item")
	MenuStack.call("_render_pause_menu")
	_send_action("shinbun_drop", true)
	_send_action("shinbun_drop", false)
	await get_tree().process_frame
	_assert(int(GameRegistry.party[0]["equip"]["rhand"]) == 970, "Cursed item blocks X quick-unequip in item stage")
	GameRegistry.party[0]["equip"]["rhand"] = 961
	MenuStack.set("_equip_stage", "item")
	MenuStack.call("_render_pause_menu")
	_send_action("shinbun_drop", true)
	_send_action("shinbun_drop", false)
	await get_tree().process_frame
	_assert(int(GameRegistry.party[0]["equip"]["rhand"]) == 0 and String(MenuStack.get("_equip_stage")) == "slot", "X quick-unequip in item stage removes non-cursed item and returns to slot stage")
	MenuStack.close_pause_menu(true)
	await get_tree().process_frame

	# 28f. Single-hero party skips hero stage and cancels straight to main
	GameRegistry.party = [eq_h1]
	MenuStack.open_pause_menu()
	await get_tree().process_frame
	MenuStack.set("_pause_main_cur", eq_tab_idx)
	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	await get_tree().process_frame
	_assert(String(MenuStack.get("_equip_stage")) == "slot", "Single-hero equip skips hero stage directly to slot stage")
	_send_action("ui_cancel", true)
	_send_action("ui_cancel", false)
	await get_tree().process_frame
	_assert(String(MenuStack.get("_pause_tab")) == "main", "Single-hero cancel in slot stage returns straight to main")
	MenuStack.close_pause_menu(true)
	await get_tree().process_frame

	# 26. Custom padded monster target name alignment, compact bitmap font metrics, card-top clamping, and flip_h mirroring
	var ui_dir_abs := ProjectSettings.globalize_path("res://assets/ui")
	DirAccess.make_dir_recursive_absolute(ui_dir_abs)
	var syn_font_img := Image.create(256, 240, false, Image.FORMAT_RGBA8)
	syn_font_img.fill(Color(0, 0, 0, 0))
	for cp in range(0x21, 0x7F):
		var gx := (cp & 0xF) * 16
		var gy := (cp >> 4) * 16
		syn_font_img.fill_rect(Rect2i(gx, gy + 1, 5, 9), Color(1, 1, 1, 1))
	_assert(syn_font_img.save_png(ui_dir_abs.path_join("font_psx_ui_compact.png")) == OK, "Saved synthetic font_psx_ui_compact.png")
	(GameRegistry.get("_tex_cache") as Dictionary).erase("res://assets/ui/font_psx_ui_compact.png")
	MenuStack.set("_psx_font_compact_nofb", null)
	MenuStack.set("_psx_font_compact_nofb_checked", false)
	MenuStack.set("_psx_font_compact", null)
	MenuStack.set("_psx_font_compact_checked", false)
	var prev_skin_26: int = MenuStack.psx_window_skin_style
	MenuStack.psx_window_skin_style = 0
	BattleSystem.call("_apply_battle_ui_theme")
	var cf_nofb_26 := MenuStack.get_ui_bitmap_font(true, false) as Font
	var cf_fb_26 := MenuStack.get_ui_bitmap_font(true, true) as Font
	_assert(cf_nofb_26 != null and cf_fb_26 != null, "Synthetic compact bitmap font loaded with and without fallback")
	_assert(absf(cf_nofb_26.get_height(9) - 9.0) <= 0.01, "No-fallback compact bitmap font height(9)=%.1f == 9.0" % cf_nofb_26.get_height(9))
	_assert(cf_fb_26.get_height(12) > 12.0, "Fallback compact bitmap font height(12)=%.1f preserves original card spacing" % cf_fb_26.get_height(12))

	var mon_dir_abs := ProjectSettings.globalize_path("res://assets/monsters")
	DirAccess.make_dir_recursive_absolute(mon_dir_abs)
	var pad_wide_img := Image.create(72, 120, false, Image.FORMAT_RGBA8)
	pad_wide_img.fill(Color(0, 0, 0, 0))
	pad_wide_img.fill_rect(Rect2i(3, 58, 64, 44), Color(0.8, 0.5, 0.2, 1.0))
	_assert(pad_wide_img.save_png(mon_dir_abs.path_join("test_pad_wide.png")) == OK, "Saved test_pad_wide.png")
	var pad_narrow_img := Image.create(48, 120, false, Image.FORMAT_RGBA8)
	pad_narrow_img.fill(Color(0, 0, 0, 0))
	pad_narrow_img.fill_rect(Rect2i(2, 63, 43, 24), Color(0.7, 0.4, 0.2, 1.0))
	_assert(pad_narrow_img.save_png(mon_dir_abs.path_join("test_pad_narrow.png")) == OK, "Saved test_pad_narrow.png")
	var tall_full_img := Image.create(144, 120, false, Image.FORMAT_RGBA8)
	tall_full_img.fill(Color(0.3, 0.6, 0.4, 1.0))
	_assert(tall_full_img.save_png(mon_dir_abs.path_join("test_tall_full.png")) == OK, "Saved test_tall_full.png")
	var offcenter_img := Image.create(72, 120, false, Image.FORMAT_RGBA8)
	offcenter_img.fill(Color(0, 0, 0, 0))
	offcenter_img.fill_rect(Rect2i(4, 40, 20, 50), Color(0.4, 0.7, 0.9, 1.0))
	_assert(offcenter_img.save_png(mon_dir_abs.path_join("test_offcenter.png")) == OK, "Saved test_offcenter.png")

	GameRegistry.monsters_by_id[910] = {"id": 910, "name": "Crate A", "width": 72, "height": 120, "sprite_file": "test_pad_wide.png", "hp": 30, "mp": 0, "atk": 5, "def": 1, "agi": 1, "mdef": 1, "exp": 1, "gold": 1, "is_custom": true, "reverse_180": false, "actions": [], "action_probs": []}
	GameRegistry.monsters_by_id[911] = {"id": 911, "name": "Crate B", "width": 48, "height": 120, "sprite_file": "test_pad_narrow.png", "hp": 30, "mp": 0, "atk": 5, "def": 1, "agi": 1, "mdef": 1, "exp": 1, "gold": 1, "is_custom": true, "reverse_180": false, "actions": [], "action_probs": []}
	GameRegistry.monsters_by_id[912] = {"id": 912, "name": "TallFoe", "width": 144, "height": 120, "sprite_file": "test_tall_full.png", "hp": 30, "mp": 0, "atk": 5, "def": 1, "agi": 1, "mdef": 1, "exp": 1, "gold": 1, "is_custom": true, "reverse_180": false, "actions": [], "action_probs": []}
	GameRegistry.monsters_by_id[913] = {"id": 913, "name": "OffCent", "width": 72, "height": 120, "sprite_file": "test_offcenter.png", "hp": 30, "mp": 0, "atk": 5, "def": 1, "agi": 1, "mdef": 1, "exp": 1, "gold": 1, "is_custom": true, "reverse_180": false, "actions": [], "action_probs": []}
	GameRegistry.monsters_by_id[914] = {"id": 914, "name": "OffCent", "width": 72, "height": 120, "sprite_file": "test_offcenter.png", "hp": 30, "mp": 0, "atk": 5, "def": 1, "agi": 1, "mdef": 1, "exp": 1, "gold": 1, "is_custom": true, "reverse_180": true, "actions": [], "action_probs": []}

	# 26a. Mixed 4-enemy battle: 2x 72x120 (bottom=102) + 2x 48x120 (bottom=87)
	var prev_card_fs_26: int = BattleSystem.battle_card_font_size
	BattleSystem.run_battle([910, 910, 911, 911], 0, false, 0)
	await get_tree().process_frame
	var bstate_26: Dictionary = BattleSystem.get("_battle_state")
	bstate_26["phase"] = "target"
	bstate_26["target_scope"] = "enemy"
	bstate_26["target_range"] = 0
	var stage_26 := BattleSystem.get("_battle_enemies_stage") as Control
	var cards_26 := BattleSystem.get("_party_cards_container") as Control
	var nodes_26: Dictionary = BattleSystem.get("_enemy_slot_nodes")
	var expected_vis_bots: Array[float] = [102.0, 102.0, 87.0, 87.0]
	for si in range(4):
		bstate_26["target_idx"] = si
		BattleSystem.call("_sync_enemy_slots_visuals")
		var se: Dictionary = nodes_26[si]
		var sroot := se.get("root") as Control
		var str_tex := se.get("tex") as TextureRect
		var slbl := se.get("name_lbl") as Label
		var vis_bot := float(se.get("vis_bottom", -1.0))
		var eff_n := float(se.get("nudge_y", 0.0))
		_assert(absf(vis_bot - expected_vis_bots[si]) <= 0.5, "Slot %d vis_bottom=%.1f matches opaque rect bottom %.1f" % [si, vis_bot, expected_vis_bots[si]])
		_assert(slbl.visible, "Slot %d target label visible" % si)
		_assert(absf(slbl.size.y - 12.0) <= 0.5, "Slot %d target label height=%.1f == 12.0" % [si, slbl.size.y])
		var expected_lbl_y := float(se.get("base_y", 0.0)) + vis_bot + eff_n + 2.0
		_assert(absf(slbl.position.y - expected_lbl_y) <= 1.0, "Slot %d label hugs nudged visible bottom (lbl_y=%.1f vs expected=%.1f, raw_bot=%.1f)" % [si, slbl.position.y, expected_lbl_y, str_tex.position.y + str_tex.size.y])
		_assert(slbl.position.y < float(se.get("base_y", 0.0)) + 120.0, "Slot %d label sits above raw 120px canvas bottom" % si)
		var lbl_screen_bot := stage_26.position.y + slbl.position.y + slbl.size.y
		_assert(lbl_screen_bot <= maxf(cards_26.position.y, 128.0), "Slot %d label bottom (%.1f) clears card top (%.1f)" % [si, lbl_screen_bot, maxf(cards_26.position.y, 128.0)])
		if si == 3:
			var used_cx_3 := 2.0 + 43.0 * 0.5
			var vis_cx_screen := sroot.position.x + used_cx_3
			var lbl_cx_screen := sroot.position.x + slbl.position.x + slbl.size.x * 0.5
			_assert(absf(lbl_cx_screen - vis_cx_screen) <= 1.5, "Rightmost narrow slot label centered on visible sprite center (lbl_cx=%.1f vs vis_cx=%.1f)" % [lbl_cx_screen, vis_cx_screen])

	BattleSystem.set("_battle_finished_won", true)
	BattleSystem.set("_battle_ended_cleanly", true)
	BattleSystem.emit_signal("_modal_closed")
	await get_tree().process_frame

	# 26b. Full-height 144x120 monster sits strictly below nudged sprite AND above party cards across all 4 skins
	BattleSystem.run_battle([912], 0, false, 0)
	await get_tree().process_frame
	var bstate_26b: Dictionary = BattleSystem.get("_battle_state")
	bstate_26b["phase"] = "target"
	bstate_26b["target_scope"] = "enemy"
	bstate_26b["target_idx"] = 0
	bstate_26b["target_range"] = 0
	for skin_id in [0, 1, 2, 3]:
		MenuStack.psx_window_skin_style = skin_id
		BattleSystem.call("_apply_battle_ui_theme")
		var tall_entry: Dictionary = BattleSystem.get("_enemy_slot_nodes")[0]
		var tall_tr := tall_entry.get("tex") as TextureRect
		var tall_lbl := tall_entry.get("name_lbl") as Label
		var tall_img_bot := tall_tr.position.y + tall_tr.size.y
		var tall_screen_bot := stage_26.position.y + tall_lbl.position.y + tall_lbl.size.y
		_assert(absf(tall_lbl.size.y - 12.0) <= 0.5, "Skin %d TallFoe label height=%.1f == 12.0" % [skin_id, tall_lbl.size.y])
		_assert(tall_lbl.position.y >= tall_img_bot, "Skin %d TallFoe label (%.1f) >= nudged sprite bottom (%.1f)" % [skin_id, tall_lbl.position.y, tall_img_bot])
		if cards_26.position.y >= 145.0:
			_assert(tall_screen_bot <= cards_26.position.y, "Skin %d TallFoe label (bot=%.1f) clears party cards (%.1f)" % [skin_id, tall_screen_bot, cards_26.position.y])
	MenuStack.psx_window_skin_style = prev_skin_26
	BattleSystem.call("_apply_battle_ui_theme")

	BattleSystem.set("_battle_finished_won", true)
	BattleSystem.set("_battle_ended_cleanly", true)
	BattleSystem.emit_signal("_modal_closed")
	await get_tree().process_frame

	# 26c. flip_h (reverse_180 = true) mirrors vis_center_x on off-center padded custom texture
	BattleSystem.run_battle([913, 914], 0, false, 0)
	await get_tree().process_frame
	var bstate_26c: Dictionary = BattleSystem.get("_battle_state")
	bstate_26c["phase"] = "target"
	bstate_26c["target_scope"] = "enemy"
	bstate_26c["target_range"] = 0
	var nodes_26c: Dictionary = BattleSystem.get("_enemy_slot_nodes")
	var lbl_unflipped := (nodes_26c[0] as Dictionary).get("name_lbl") as Label
	var lbl_flipped := (nodes_26c[1] as Dictionary).get("name_lbl") as Label
	var unflip_cx := lbl_unflipped.position.x + lbl_unflipped.size.x * 0.5
	var flip_cx := lbl_flipped.position.x + lbl_flipped.size.x * 0.5
	_assert(unflip_cx < 36.0 and flip_cx > 36.0, "Off-center label shifts left unflipped (%.1f) and right when flip_h=true (%.1f)" % [unflip_cx, flip_cx])
	_assert(absf((unflip_cx + flip_cx) - 72.0) <= 2.0, "flip_h mirrors label center across 72px canvas (sum=%.1f)" % (unflip_cx + flip_cx))

	BattleSystem.set("_battle_finished_won", true)
	BattleSystem.set("_battle_ended_cleanly", true)
	BattleSystem.emit_signal("_modal_closed")
	BattleSystem.battle_card_font_size = prev_card_fs_26
	await get_tree().process_frame

	# 27. SET_HERO_GFX (0x43) invisible persistence & built-in/custom resolution + Game System Flags #8/#9/#10
	var spr_dir_27 := DirAccess.open("res://")
	if spr_dir_27 != null:
		spr_dir_27.make_dir_recursive("assets/sprites")
	var dummy_img_27 := Image.create(72, 96, false, Image.FORMAT_RGBA8)
	dummy_img_27.fill(Color(1.0, 0.5, 0.2, 1.0))
	for fn_27 in [
		"char_builtin_05.png",
		"char_builtin_05_p2.png",
		"char_custom_45_Alpha.png",
		"char_custom_46_Beta.png",
		"char_custom_4C_Vehicle.png",
	]:
		dummy_img_27.save_png("res://assets/sprites/" + fn_27)

	GameRegistry.custom_characters = {
		"69": {"id": 69, "file": "char_custom_45_Alpha.png"},
		"70": {"id": 70, "file": "char_custom_46_Beta.png"},
		"76": {"id": 76, "file": "char_custom_4C_Vehicle.png"},
	}
	GameRegistry.heroes_by_id[801] = {"id": 801, "name": "A", "sprite_id": 69, "sprite_file": "char_custom_45_Alpha.png", "class_id": 1, "base_stats": {"hp": 50, "mp": 10, "str": 10, "def": 10, "agi": 10, "luck": 5, "mdef": 5}}
	GameRegistry.heroes_by_id[802] = {"id": 802, "name": "B", "sprite_id": 70, "sprite_file": "char_custom_46_Beta.png", "class_id": 1, "base_stats": {"hp": 50, "mp": 10, "str": 10, "def": 10, "agi": 10, "luck": 5, "mdef": 5}}
	GameRegistry.heroes_by_id[803] = {"id": 803, "name": "C", "sprite_id": 5, "sprite_file": "char_builtin_05.png", "class_id": 1, "base_stats": {"hp": 50, "mp": 10, "str": 10, "def": 10, "agi": 10, "luck": 5, "mdef": 5}}
	GameRegistry.heroes_by_id[804] = {"id": 804, "name": "D", "sprite_id": 76, "sprite_file": "char_custom_4C_Vehicle.png", "class_id": 1, "base_stats": {"hp": 50, "mp": 10, "str": 10, "def": 10, "agi": 10, "luck": 5, "mdef": 5}}
	GameRegistry.magics_by_id[801] = {"id": 801, "name": "Bash", "is_satk": true, "cost": 1}

	GameRegistry.hero_roster.clear()
	GameRegistry.set_party_by_ids([801, 802, 803])
	PartyCaterpillar.restore_persisted_state(true, false, {})
	PartyCaterpillar.reset_trail(Vector2i(2, 2), 2, 4)

	var lspr_27 := PartyCaterpillar.leader_node.get_node_or_null("LeaderSprite") as Sprite2D
	_assert(lspr_27 != null and lspr_27.visible and lspr_27.texture != null, "Leader sprite starts visible with texture")

	# Built-in character resolution with palette variant
	_assert(PartyCaterpillar.resolve_hero_gfx_file(5, 0) == "char_builtin_05.png", "Built-in gfx_id 5 pal 0 resolves char_builtin_05.png")
	_assert(PartyCaterpillar.resolve_hero_gfx_file(5, 2) == "char_builtin_05_p2.png", "Built-in gfx_id 5 pal 2 resolves char_builtin_05_p2.png")
	# Custom character resolution via GameRegistry.custom_characters
	_assert(PartyCaterpillar.resolve_hero_gfx_file(76, 0) == "char_custom_4C_Vehicle.png", "Custom gfx_id 76 resolves via custom_characters")
	# Invisible resolution
	_assert(PartyCaterpillar.resolve_hero_gfx_file(0, 0) == "", "gfx_id 0 resolves to empty invisible string")

	# Boarding sequence matching PS1 vehicle pattern: hide 801, remove 801, hide 802, hide 803, add 804, set_leader 804
	PartyCaterpillar.set_hero_gfx(801, 0, 0)
	_assert(not lspr_27.visible and lspr_27.texture == null, "set_hero_gfx(leader, 0, 0) hides leader sprite and clears texture")
	GameRegistry.remove_party_member(801)
	GameRegistry.set_leader(802)
	PartyCaterpillar.set_hero_gfx(802, 0, 0)
	GameRegistry.set_leader(803)
	PartyCaterpillar.set_hero_gfx(803, 0, 0)
	GameRegistry.add_hero_by_id(804)
	GameRegistry.set_leader(804)
	await PartyCaterpillar.step_direction(1, true)

	_assert(lspr_27.visible and lspr_27.texture != null, "New vehicle leader 804 is visible after boarding and stepping")
	_assert(PartyCaterpillar.follower_nodes.size() == 2, "Boarding leaves 2 followers in party")
	for fi_27 in range(PartyCaterpillar.follower_nodes.size()):
		var fspr_27 := PartyCaterpillar.follower_nodes[fi_27]
		_assert(not fspr_27.visible and fspr_27.texture == null, "Follower %d stays invisible after boarding and stepping" % fi_27)

	# Save/load preserves explicit empty (invisible) overrides
	var saved_ok_27 := GameRegistry.save_game(7, Vector2i(3, 2), 1, true)
	_assert(saved_ok_27, "Save slot 7 succeeded for invisible hero persistence check")
	PartyCaterpillar.hero_gfx_override.clear()
	var loaded_27 := GameRegistry.load_game(7)
	PartyCaterpillar.restore_persisted_state(
		bool(loaded_27.get("hero_visible", true)),
		bool(loaded_27.get("hero_ghost", false)),
		loaded_27.get("hero_gfx_override", {})
	)
	_assert(PartyCaterpillar.hero_gfx_override.has(802) and String(PartyCaterpillar.hero_gfx_override[802]) == "", "Empty override for hero 802 survives save/load")
	_assert(PartyCaterpillar.hero_gfx_override.has(803) and String(PartyCaterpillar.hero_gfx_override[803]) == "", "Empty override for hero 803 survives save/load")
	for fi_27b in range(PartyCaterpillar.follower_nodes.size()):
		var fspr_27b := PartyCaterpillar.follower_nodes[fi_27b]
		_assert(not fspr_27b.visible and fspr_27b.texture == null, "Follower %d stays invisible after save/load" % fi_27b)
	GameRegistry.delete_save_slot(7)

	# Restoring built-in and custom sprites makes followers visible again
	PartyCaterpillar.set_hero_gfx(802, 5, 2)
	PartyCaterpillar.set_hero_gfx(803, 70, 0)
	_assert(String(PartyCaterpillar.hero_gfx_override[802]) == "char_builtin_05_p2.png", "Restoring built-in gfx updates override")
	_assert(String(PartyCaterpillar.hero_gfx_override[803]) == "char_custom_46_Beta.png", "Restoring custom gfx updates override")
	for fi_27c in range(PartyCaterpillar.follower_nodes.size()):
		var fspr_27c := PartyCaterpillar.follower_nodes[fi_27c]
		_assert(fspr_27c.visible and fspr_27c.texture != null, "Follower %d becomes visible again when restored" % fi_27c)

	# Game System Flag #10 (Monster / Encounters) vs Flag #8 (Skill / S-ATK) vs Flag #9 (Gold / Item Shop)
	GameRegistry.encounters_enabled = true
	GameRegistry.clear_debug_encounters_override()
	GameRegistry.game_system_flags = [true, true, true, true, true, true, true, true, true, true, true]
	var satk_hero_27: Dictionary = GameRegistry.party[0]
	satk_hero_27["magics"] = [801]
	_assert(GameRegistry.are_encounters_active(), "Encounters active when Flag #10 is ON")
	_assert(GameRegistry.hero_has_satk(satk_hero_27), "S-ATK enabled when Flag #8 is ON")

	GameRegistry.set_game_system_flag(10, false)
	_assert(not GameRegistry.are_encounters_active(), "Flag #10 OFF disables random encounters")
	_assert(GameRegistry.is_game_system_enabled(8), "Flag #10 OFF leaves Flag #8 (Skill) ON")
	_assert(GameRegistry.hero_has_satk(satk_hero_27), "Flag #10 OFF leaves S-ATK enabled")
	var tabs_f10_off: Array = MenuStack.call("_get_pause_tabs")
	var has_satk_f10_off := false
	for tb in tabs_f10_off:
		if String(tb[0]) == "satk":
			has_satk_f10_off = true
	_assert(has_satk_f10_off, "Flag #10 OFF keeps S-ATK pause tab visible")

	GameRegistry.set_game_system_flag(10, true)
	_assert(GameRegistry.are_encounters_active(), "Flag #10 ON re-enables random encounters")

	GameRegistry.set_game_system_flag(8, false)
	_assert(GameRegistry.are_encounters_active(), "Flag #8 OFF leaves random encounters ON")
	_assert(not GameRegistry.hero_has_satk(satk_hero_27), "Flag #8 OFF disables S-ATK")
	var tabs_f8_off: Array = MenuStack.call("_get_pause_tabs")
	var has_satk_f8_off := false
	for tb2 in tabs_f8_off:
		if String(tb2[0]) == "satk":
			has_satk_f8_off = true
	_assert(not has_satk_f8_off, "Flag #8 OFF hides S-ATK pause tab")
	await MenuStack.open_shop([1], "skill")
	_assert((MenuStack.get("_stack") as Array).is_empty(), "Flag #8 OFF prevents Skill Shop from opening")

	GameRegistry.set_game_system_flag(9, false)
	await MenuStack.open_shop([1], "item")
	_assert((MenuStack.get("_stack") as Array).is_empty(), "Flag #9 OFF prevents Item Shop from opening")

	GameRegistry.set_game_system_flag(8, true)
	GameRegistry.set_game_system_flag(9, true)
	GameRegistry.heroes_by_id.erase(801)
	GameRegistry.heroes_by_id.erase(802)
	GameRegistry.heroes_by_id.erase(803)
	GameRegistry.heroes_by_id.erase(804)
	GameRegistry.magics_by_id.erase(801)

	# ------------------------------------------------------------------
	# Turn-limited event battle interrupt (no Victory message or rewards)
	# ------------------------------------------------------------------
	var tl_prev_auto := BattleSystem.start_battle_auto
	BattleSystem.start_battle_auto = true
	if GameRegistry.party.is_empty():
		GameRegistry.reset_for_new_game()
	var tl_prev_exp := int(GameRegistry.party[0].get("exp", 0))
	var tl_prev_gold := GameRegistry.currency
	var tl_prev_hp := int(GameRegistry.party[0].get("hp", 20))
	var tl_prev_max_hp := int(GameRegistry.party[0].get("maxHp", 20))
	GameRegistry.party[0]["hp"] = maxi(tl_prev_max_hp, 50)
	GameRegistry.party[0]["maxHp"] = maxi(tl_prev_max_hp, 50)
	GameRegistry.party[0]["status_flags"] = 0
	GameRegistry.monsters_by_id[995] = {
		"id": 995,
		"name": "StallDummy",
		"hp": 9999,
		"mp": 0,
		"atk": 1,
		"def": 1,
		"agi": 1,
		"exp": 50,
		"gold": 25,
		"drop_item_id": 0,
		"drop_rate_pct": 0,
		"width": 32,
	}
	GameRegistry.monsters_by_id[996] = {
		"id": 996,
		"name": "FragileDummy",
		"hp": 1,
		"mp": 0,
		"atk": 1,
		"def": 1,
		"agi": 1,
		"exp": 10,
		"gold": 5,
		"drop_item_id": 0,
		"drop_rate_pct": 0,
		"width": 32,
	}
	var tl_won := await BattleSystem.run_battle([995], 0, true, 1, false)
	var tl_state: Dictionary = BattleSystem.get("_battle_state")
	_assert(tl_won, "Turn-limited battle interrupt returns true to continue event")
	_assert(GameRegistry.last_battle_won, "Turn-limited battle interrupt sets last_battle_won = true")
	_assert(bool(tl_state.get("interrupted", false)), "Turn-limited battle interrupt sets interrupted flag")
	_assert(not bool(tl_state.get("victory", false)), "Turn-limited battle interrupt does not set victory flag")
	_assert((tl_state.get("victory_summary", {}) as Dictionary).is_empty(), "Turn-limited battle interrupt skips victory_summary")
	_assert(int(GameRegistry.party[0].get("exp", 0)) == tl_prev_exp, "Turn-limited battle interrupt grants no EXP")
	_assert(GameRegistry.currency == tl_prev_gold, "Turn-limited battle interrupt grants no Gold")
	_assert(not BattleSystem.is_active(), "BattleSystem inactive after turn-limit interrupt")

	# Defeating all enemies before turn limit still triggers normal Victory
	var vic_done := [false, false]
	var run_vic := func() -> void:
		vic_done[1] = await BattleSystem.run_battle([996], 0, true, 2, false)
		vic_done[0] = true
	run_vic.call()
	for _i in range(10):
		await get_tree().process_frame
		if bool((BattleSystem.get("_battle_state") as Dictionary).get("victory", false)):
			break
	var v_state: Dictionary = BattleSystem.get("_battle_state")
	_assert(bool(v_state.get("victory", false)), "Defeating all enemies before turn limit triggers Victory")
	_assert(not bool(v_state.get("interrupted", false)), "Normal Victory before turn limit does not set interrupted")
	_assert(int(GameRegistry.party[0].get("exp", 0)) > tl_prev_exp, "Normal Victory before turn limit grants EXP")
	_assert(GameRegistry.currency > tl_prev_gold, "Normal Victory before turn limit grants Gold")
	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	for _i in range(5):
		await get_tree().process_frame
		if vic_done[0]:
			break
	_assert(bool(vic_done[0]) and bool(vic_done[1]), "Normal Victory closes cleanly after confirm")
	BattleSystem.start_battle_auto = tl_prev_auto
	GameRegistry.monsters_by_id.erase(995)
	GameRegistry.monsters_by_id.erase(996)
	GameRegistry.party[0]["exp"] = tl_prev_exp
	GameRegistry.currency = tl_prev_gold
	GameRegistry.party[0]["hp"] = tl_prev_hp
	GameRegistry.party[0]["maxHp"] = tl_prev_max_hp

	# ------------------------------------------------------------------
	# Fleeing NPC perpendicular escape pathing
	# ------------------------------------------------------------------
	var flee_map := Node2D.new()
	flee_map.name = "FleeTestMap"
	var flee_ev_root := Node2D.new()
	flee_ev_root.name = "Events"
	flee_map.add_child(flee_ev_root)
	var flee_defs := [
		{
			"event_id": 1,
			"x": 5,
			"y": 5,
			"pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 1, "trigger_byte": 2, "move_type": 5, "conditions": [], "func_name": ""}],
		},
		{
			"event_id": 2,
			"x": 5,
			"y": 4,
			"pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 1, "trigger_byte": 2, "move_type": 0, "conditions": [], "func_name": ""}],
		},
		{
			"event_id": 3,
			"x": 6,
			"y": 5,
			"pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 1, "trigger_byte": 2, "move_type": 0, "conditions": [], "func_name": ""}],
		},
		{
			"event_id": 4,
			"x": 4,
			"y": 5,
			"pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 1, "trigger_byte": 2, "move_type": 0, "conditions": [], "func_name": ""}],
		},
	]
	for fd_i in range(flee_defs.size()):
		var fd: Dictionary = flee_defs[fd_i]
		var fa := Area2D.new()
		fa.name = "Ev_%d" % fd_i
		fa.position = Vector2(float(fd["x"]) * 24.0, float(fd["y"]) * 24.0)
		var fcol := CollisionShape2D.new()
		var fshp := RectangleShape2D.new()
		fshp.size = Vector2(24, 24)
		fcol.shape = fshp
		fcol.position = Vector2(12, 12)
		fa.add_child(fcol)
		var fspr := Sprite2D.new()
		fspr.name = "EventSprite"
		fa.add_child(fspr)
		flee_ev_root.add_child(fa)
	var flee_script := GDScript.new()
	flee_script.source_code = "extends Node2D\nvar map_width := 10\nvar map_height := 10\nvar EVENT_DEFS := []\nfunc get_event_defs() -> Array:\n\treturn EVENT_DEFS\n"
	flee_script.reload()
	flee_map.set_script(flee_script)
	flee_map.set("EVENT_DEFS", flee_defs)
	host.add_child(flee_map)
	EventDirector.bind_map(flee_map, false)
	await get_tree().process_frame
	var f_states: Dictionary = EventDirector.get("_event_states")
	PartyCaterpillar.leader_tile = Vector2i(5, 6)
	(f_states[2] as Dictionary)["hidden"] = true
	(f_states[3] as Dictionary)["hidden"] = true
	var d_open := int(EventDirector.call("_choose_flee_dir", 0, Vector2i(5, 5), Vector2i(5, 6), {}))
	_assert(d_open == 1 or d_open == 3, "Fleeing NPC chooses perpendicular escape when North is blocked (got %d)" % d_open)
	var d_pref := int(EventDirector.call("_choose_flee_dir", 0, Vector2i(5, 5), Vector2i(5, 6), {"last_move_dir": 1, "flee_lat_pref": 1}))
	_assert(d_pref == 1, "Fleeing NPC deprioritizes reversing last_move_dir on perpendicular escape (got %d)" % d_pref)
	(f_states[2] as Dictionary)["hidden"] = false
	var d_fallback := int(EventDirector.call("_choose_flee_dir", 0, Vector2i(5, 5), Vector2i(5, 6), {"last_move_dir": 1, "flee_lat_pref": 0}))
	_assert(d_fallback == 3, "Fleeing NPC falls back to opposite perpendicular dir when preferred side is blocked (got %d)" % d_fallback)
	(f_states[3] as Dictionary)["hidden"] = false
	var d_trapped := int(EventDirector.call("_choose_flee_dir", 0, Vector2i(5, 5), Vector2i(5, 6), {}))
	_assert(d_trapped == -1, "Fleeing NPC returns -1 when truly trapped on all sides (got %d)" % d_trapped)
	flee_map.queue_free()
	await get_tree().process_frame

	# ------------------------------------------------------------------
	# Inventory item-triggered event brief post-menu-close pause
	# ------------------------------------------------------------------
	_assert(is_equal_approx(MenuStack.field_item_event_delay_sec, 0.4), "Default field_item_event_delay_sec is 0.4s")
	var delay_map := Node2D.new()
	delay_map.name = "DelayUseTestMap"
	var delay_ev_root := Node2D.new()
	delay_ev_root.name = "Events"
	delay_map.add_child(delay_ev_root)
	var delay_defs := [
		{
			"event_id": 1,
			"x": 3,
			"y": 3,
			"pages": [{"page_index": 0, "sprite_type": "builtin_char", "sprite_id": 1, "trigger_byte": 4, "required_item_id": 943, "dir_mask": 255, "move_type": 0, "conditions": [], "func_name": "run_delay_use"}],
		},
	]
	var da := Area2D.new()
	da.name = "Ev_0"
	da.position = Vector2(3.0 * 24.0, 3.0 * 24.0)
	var dcol := CollisionShape2D.new()
	var dshp := RectangleShape2D.new()
	dshp.size = Vector2(24, 24)
	dcol.shape = dshp
	dcol.position = Vector2(12, 12)
	da.add_child(dcol)
	var dspr := Sprite2D.new()
	dspr.name = "EventSprite"
	da.add_child(dspr)
	delay_ev_root.add_child(da)
	var delay_script := GDScript.new()
	delay_script.source_code = "extends Node2D\nvar map_width := 10\nvar map_height := 10\nvar EVENT_DEFS := []\nvar ran := 0\nfunc get_event_defs() -> Array:\n\treturn EVENT_DEFS\nfunc run_delay_use() -> void:\n\tran += 1\n"
	delay_script.reload()
	delay_map.set_script(delay_script)
	delay_map.set("EVENT_DEFS", delay_defs)
	host.add_child(delay_map)
	EventDirector.bind_map(delay_map, false)
	await get_tree().process_frame
	GameRegistry.items_by_id[943] = {"id": 943, "name": "DelayKey", "item_type": 9, "sub_type": 0, "break_rate_pct": 0}
	GameRegistry.inventory.clear()
	GameRegistry.add_item(943, 1)
	PartyCaterpillar.leader_tile = Vector2i(3, 4)
	PartyCaterpillar.leader_facing = 0
	var prev_allow_hd := bool(MenuStack.get("_allow_headless_field_item_delay"))
	var prev_delay := MenuStack.field_item_event_delay_sec
	MenuStack.set("_allow_headless_field_item_delay", true)
	MenuStack.field_item_event_delay_sec = 0.08
	MenuStack.open_pause_menu()
	await get_tree().process_frame
	MenuStack.set("_pause_tab", "item")
	MenuStack.set("_pause_sub_cur", 0)
	await MenuStack.call("_confirm_pause_action")
	await get_tree().process_frame
	_assert(MenuStack.has_active_menu(), "Menu stack stays locked during field item event delay")
	_assert(int(delay_map.get("ran")) == 0, "Item-triggered event waits before executing after menu close")
	await get_tree().create_timer(0.12).timeout
	await get_tree().process_frame
	_assert(not MenuStack.has_active_menu(), "Menu stack clears after field item event delay")
	_assert(int(delay_map.get("ran")) == 1, "Item-triggered event executes after brief delay")
	MenuStack.set("_allow_headless_field_item_delay", prev_allow_hd)
	MenuStack.field_item_event_delay_sec = prev_delay
	GameRegistry.items_by_id.erase(943)
	delay_map.queue_free()
	await get_tree().process_frame

	# ------------------------------------------------------------------
	# Screen-space WallpaperLayer fitting, color modulation & bridge passability
	# ------------------------------------------------------------------
	var wp_map := Node2D.new()
	wp_map.name = "WallpaperTestMap"
	var wp_script := GDScript.new()
	wp_script.source_code = "extends Node2D\n@export var map_width: int = 8\n@export var map_height: int = 6\nconst EVENT_DEFS: Array = []\nfunc get_event_defs() -> Array:\n\treturn EVENT_DEFS\n"
	wp_script.reload()
	wp_map.set_script(wp_script)
	var wp_cl := CanvasLayer.new()
	wp_cl.name = "WallpaperLayer"
	wp_cl.layer = -1
	wp_map.add_child(wp_cl)
	var wp_sub := TileMapLayer.new()
	wp_sub.name = "SubGroundLayer0"
	wp_sub.set_meta("wallpaper_size", Vector2i(312, 240))
	wp_cl.add_child(wp_sub)

	var wp_ts := TileSet.new()
	wp_ts.tile_size = Vector2i(24, 24)
	wp_ts.add_custom_data_layer(-1)
	wp_ts.set_custom_data_layer_name(0, "passable")
	wp_ts.set_custom_data_layer_type(0, TYPE_BOOL)
	wp_ts.add_custom_data_layer(-1)
	wp_ts.set_custom_data_layer_name(1, "pass_byte")
	wp_ts.set_custom_data_layer_type(1, TYPE_INT)
	wp_ts.add_custom_data_layer(-1)
	wp_ts.set_custom_data_layer_name(2, "overhead")
	wp_ts.set_custom_data_layer_type(2, TYPE_BOOL)
	wp_ts.add_custom_data_layer(-1)
	wp_ts.set_custom_data_layer_name(3, "bridge_override")
	wp_ts.set_custom_data_layer_type(3, TYPE_BOOL)
	var wp_img := Image.create(24, 24, false, Image.FORMAT_RGBA8)
	wp_img.fill(Color.WHITE)
	var wp_src := TileSetAtlasSource.new()
	wp_src.texture = ImageTexture.create_from_image(wp_img)
	wp_src.texture_region_size = Vector2i(24, 24)
	wp_src.create_tile(Vector2i(0, 0))
	wp_ts.add_source(wp_src, 0)
	wp_src.get_tile_data(Vector2i(0, 0), 0).set_custom_data("passable", true)
	wp_src.get_tile_data(Vector2i(0, 0), 0).set_custom_data("bridge_override", true)

	var wp_l1 := TileMapLayer.new()
	wp_l1.name = "GroundLayer1"
	wp_l1.tile_set = wp_ts
	wp_map.add_child(wp_l1)
	var wp_l2 := TileMapLayer.new()
	wp_l2.name = "ObjectLayer2"
	wp_l2.tile_set = wp_ts
	wp_l2.set_cell(Vector2i(3, 2), 0, Vector2i(0, 0), 0)
	wp_map.add_child(wp_l2)

	var main_host := get_tree().current_scene
	if main_host == null:
		main_host = get_tree().root.get_node_or_null("Main")
	_assert(main_host != null and main_host.has_method("fit_map_wallpaper"), "Main exposes fit_map_wallpaper")
	main_host.add_child(wp_map)
	var prev_map_ref: Node2D = main_host.get("current_map_node")
	main_host.set("current_map_node", wp_map)

	main_host.call("fit_map_wallpaper", wp_map, Vector2(312.0, 204.0))
	_assert(wp_sub.scale.is_equal_approx(Vector2(1.0, 1.0)) and wp_sub.position.is_equal_approx(Vector2(0.0, -10.0)), "fit_map_wallpaper aligns 312x240 wallpaper at 312x204")
	main_host.call("fit_map_wallpaper", wp_map, Vector2(312.0, 224.0))
	_assert(wp_sub.scale.is_equal_approx(Vector2(1.0, 1.0)) and wp_sub.position.is_equal_approx(Vector2(0.0, 0.0)), "fit_map_wallpaper aligns 312x240 wallpaper at 312x224")
	main_host.call("fit_map_wallpaper", wp_map, Vector2(640.0, 360.0))
	_assert(wp_sub.scale.x >= (640.0 / 312.0) - 0.001 and is_equal_approx(wp_sub.position.x, 0.0) and wp_sub.position.y <= 0.0 and wp_sub.position.y + 240.0 * wp_sub.scale.y >= 359.5, "fit_map_wallpaper covers 640x360 edge-to-edge centered")
	main_host.call("fit_map_wallpaper", wp_map, Vector2(312.0, 300.0))
	_assert(wp_sub.scale.x >= 1.249 and wp_sub.position.x <= 0.0 and wp_sub.position.x + 312.0 * wp_sub.scale.x >= 311.5 and is_equal_approx(wp_sub.position.y, 0.0), "fit_map_wallpaper covers 312x300 edge-to-edge centered")

	await ScreenFX.change_color(0x01, 64, 96, 128, false)
	_assert(wp_sub.modulate.is_equal_approx(ScreenFX.psx_rgb_to_modulate(Vector3i(64, 96, 128))), "ScreenFX.change_color modulates WallpaperLayer/SubGroundLayer0")
	await ScreenFX.default_color(false)

	EventDirector.bind_map(wp_map)
	_assert(not EventDirector.is_tile_passable(Vector2i(2, 2)), "Empty GroundLayer1 cell without bridge is impassable")
	_assert(EventDirector.is_tile_passable(Vector2i(3, 2)), "Empty GroundLayer1 cell with bridge_override is passable")
	EventDirector.bind_map(null)

	# sub_mode == 2 repeating background tile passability (direct child SubGroundLayer0)
	var bg_map := Node2D.new()
	bg_map.name = "BgTileTestMap"
	bg_map.set_script(wp_script)
	var bg_img := Image.create(48, 24, false, Image.FORMAT_RGBA8)
	bg_img.fill(Color.WHITE)
	var bg_src := TileSetAtlasSource.new()
	bg_src.texture = ImageTexture.create_from_image(bg_img)
	bg_src.texture_region_size = Vector2i(24, 24)
	bg_src.create_tile(Vector2i(0, 0))
	bg_src.create_tile(Vector2i(1, 0))
	var bg_ts := TileSet.new()
	bg_ts.tile_size = Vector2i(24, 24)
	bg_ts.add_custom_data_layer(-1)
	bg_ts.set_custom_data_layer_name(0, "passable")
	bg_ts.set_custom_data_layer_type(0, TYPE_BOOL)
	bg_ts.add_custom_data_layer(-1)
	bg_ts.set_custom_data_layer_name(1, "pass_byte")
	bg_ts.set_custom_data_layer_type(1, TYPE_INT)
	bg_ts.add_custom_data_layer(-1)
	bg_ts.set_custom_data_layer_name(2, "overhead")
	bg_ts.set_custom_data_layer_type(2, TYPE_BOOL)
	bg_ts.add_custom_data_layer(-1)
	bg_ts.set_custom_data_layer_name(3, "bridge_override")
	bg_ts.set_custom_data_layer_type(3, TYPE_BOOL)
	bg_ts.add_source(bg_src, 0)
	bg_src.get_tile_data(Vector2i(0, 0), 0).set_custom_data("passable", true)
	bg_src.get_tile_data(Vector2i(1, 0), 0).set_custom_data("passable", false)
	var bg_sub := TileMapLayer.new()
	bg_sub.name = "SubGroundLayer0"
	bg_sub.tile_set = bg_ts
	bg_sub.set_cell(Vector2i(1, 1), 0, Vector2i(0, 0), 0)
	bg_sub.set_cell(Vector2i(2, 1), 0, Vector2i(1, 0), 0)
	bg_map.add_child(bg_sub)
	var bg_l1 := TileMapLayer.new()
	bg_l1.name = "GroundLayer1"
	bg_l1.tile_set = bg_ts
	bg_map.add_child(bg_l1)
	main_host.add_child(bg_map)
	EventDirector.bind_map(bg_map)
	_assert(EventDirector.is_tile_passable(Vector2i(1, 1)), "Empty GroundLayer1 cell over passable direct SubGroundLayer0 is passable")
	_assert(not EventDirector.is_tile_passable(Vector2i(2, 1)), "Empty GroundLayer1 cell over blocked direct SubGroundLayer0 is impassable")
	EventDirector.bind_map(null)
	bg_map.queue_free()

	main_host.set("current_map_node", prev_map_ref)
	wp_map.queue_free()
	await get_tree().process_frame

	# Spotlight apex origin above top of screen (RPG3.EXE 0x80069924 / 0x80069984..0x800699a8)
	for sp_cy in [24.0, 102.0, 112.0, 196.0, 224.0]:
		var got_apex := ScreenFX.compute_spotlight_apex_y(sp_cy)
		var exp_apex := minf(-8.0, sp_cy - 180.0)
		_assert(is_equal_approx(got_apex, exp_apex), "Spotlight apex for cy=%.1f equals %.1f (got %.1f)" % [sp_cy, exp_apex, got_apex])
		_assert(got_apex < 0.0, "Spotlight apex for cy=%.1f is strictly above screen top" % sp_cy)
	var sp_origin := Vector2(156.0, 102.0)
	var sp_apex := ScreenFX.compute_spotlight_apex_y(sp_origin.y)
	var sp_top_band := PackedVector2Array([
		Vector2(0.0, 0.0),
		Vector2(312.0, 0.0),
		Vector2(312.0, sp_origin.y),
		Vector2(0.0, sp_origin.y),
	])
	var sp_cone := PackedVector2Array([
		Vector2(sp_origin.x, sp_apex),
		Vector2(sp_origin.x + 60.0, sp_origin.y),
		Vector2(sp_origin.x - 60.0, sp_origin.y),
	])
	var sp_flanks := Geometry2D.clip_polygons(sp_top_band, sp_cone)
	var sp_non_empty := 0
	var sp_left_edge := 0.0
	var sp_right_edge := 312.0
	for sp_poly in sp_flanks:
		if sp_poly.size() >= 3 and not Geometry2D.is_polygon_clockwise(sp_poly):
			sp_non_empty += 1
			for sp_pt in sp_poly:
				if absf(sp_pt.y) <= 0.5:
					if sp_pt.x < sp_origin.x:
						sp_left_edge = maxf(sp_left_edge, sp_pt.x)
					else:
						sp_right_edge = minf(sp_right_edge, sp_pt.x)
	_assert(sp_non_empty == 2, "Spotlight top band clips into 2 dark flank polygons (got %d)" % sp_non_empty)
	_assert((sp_right_edge - sp_left_edge) > 1.0, "Spotlight beam has positive width at top edge y=0 (%.1f..%.1f)" % [sp_left_edge, sp_right_edge])
	var sp_fx_container := ScreenFX.get("_fx_container") as Control
	var sp_player: Control = ScreenFX._ScreenEffectPlayer.new()
	sp_fx_container.add_child(sp_player)
	sp_player.setup(5, 0, Vector2(156.0, 102.0), Vector2.ZERO, Vector2(312.0, 204.0), {})
	await get_tree().process_frame
	var sp_glow := sp_player.get("_glow_child") as Control
	_assert(sp_player.size.is_equal_approx(Vector2(312.0, 204.0)), "Spotlight player spans full viewport size (got %s)" % str(sp_player.size))
	_assert(not sp_player.clip_contents, "Spotlight player does not clip to a stale rect")
	_assert(sp_glow != null and sp_glow.size.is_equal_approx(Vector2(312.0, 204.0)) and not sp_glow.clip_contents, "Spotlight glow child spans full viewport without clipping")
	sp_player.queue_free()
	await get_tree().process_frame

	# PS1 SCREEN_EFFECT ground-anchor origin offset (RPG3.EXE 0x80041D2C..0x80041E44)
	var prev_fx_leader := PartyCaterpillar.leader_node
	var tmp_fx_leader := Node2D.new()
	tmp_fx_leader.position = Vector2(144.0, 120.0)
	add_child(tmp_fx_leader)
	PartyCaterpillar.leader_node = tmp_fx_leader
	var orig_exp: Vector2 = ScreenFX.call("_resolve_fx_origin", 0, Vector2(312.0, 204.0), Vector2(-1.0, -1.0), 0)
	_assert(is_equal_approx(orig_exp.y, 128.0), "Explosion (sub 0) origin.y centers on sprite (expected 128.0, got %.1f)" % orig_exp.y)
	for ga_sub in [3, 5, 9]:
		var orig_ga: Vector2 = ScreenFX.call("_resolve_fx_origin", 0, Vector2(312.0, 204.0), Vector2(-1.0, -1.0), ga_sub)
		_assert(is_equal_approx(orig_ga.y, 144.0), "Ground-anchored sub %d origin.y lands at hero feet (expected 144.0, got %.1f)" % [ga_sub, orig_ga.y])
	PartyCaterpillar.leader_node = prev_fx_leader
	tmp_fx_leader.queue_free()
	await get_tree().process_frame

	# Consecutive Style 0 dialogue boxes stay open without hide/show flash
	var dlg_box_node := MenuStack.get("_dialogue_box") as PanelContainer
	var dlg_lbl_node := MenuStack.get("_dialogue_label") as Label
	var dlg_vis_stats := {"hides": 0}
	var dlg_vis_cb := func() -> void:
		if not dlg_box_node.visible:
			dlg_vis_stats["hides"] = int(dlg_vis_stats["hides"]) + 1
	dlg_box_node.visibility_changed.connect(dlg_vis_cb)
	var dlg_seq := {"done": false}
	var run_dlg_seq := func() -> void:
		await MenuStack.show_message("First block of dialogue.", 0)
		await MenuStack.show_message("Second block of dialogue.", 0)
		dlg_seq["done"] = true
	run_dlg_seq.call()
	await get_tree().process_frame
	_assert(dlg_box_node.visible and dlg_lbl_node.text == "First block of dialogue.", "Style 0 block 1 visible with expected text")
	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	await get_tree().process_frame
	_assert(dlg_box_node.visible and dlg_lbl_node.text == "Second block of dialogue.", "Style 0 transitions directly to block 2 while staying visible")
	_assert(int(dlg_vis_stats["hides"]) == 0, "Style 0 dialogue box never hid between consecutive blocks (hides=%d)" % int(dlg_vis_stats["hides"]))
	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(bool(dlg_seq["done"]), "Style 0 sequence completes after dismissing block 2")
	_assert(not dlg_box_node.visible and not MenuStack.has_active_menu(), "Style 0 dialogue box closes cleanly after final block")
	dlg_box_node.visibility_changed.disconnect(dlg_vis_cb)

	# Consecutive Style 4 Message 2 banners stay open without closing/reopening
	var bn_panel_node := ScreenFX.get("_banner_panel") as Control
	var bn_bg_node := ScreenFX.get("_banner_bg") as TextureRect
	var bn_lbl_node := ScreenFX.get("_banner_label") as Label
	var bn_vis_stats := {"hides": 0}
	var bn_vis_cb := func() -> void:
		if not bn_panel_node.visible:
			bn_vis_stats["hides"] = int(bn_vis_stats["hides"]) + 1
	bn_panel_node.visibility_changed.connect(bn_vis_cb)
	var bn_seq := {"done": false}
	var run_bn_seq := func() -> void:
		await MenuStack.show_message("Banner block one.", 4)
		await MenuStack.show_message("Banner block two.", 4)
		bn_seq["done"] = true
	run_bn_seq.call()
	await get_tree().process_frame
	_assert(bn_panel_node.visible and bn_lbl_node.text == "Banner block one.", "Style 4 block 1 visible with expected text")
	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	await get_tree().process_frame
	_assert(bn_panel_node.visible and is_equal_approx(bn_bg_node.modulate.a, 1.0) and bn_lbl_node.text == "Banner block two.", "Style 4 transitions directly to block 2 with background steady at alpha 1.0")
	_assert(int(bn_vis_stats["hides"]) == 0, "Style 4 banner never hid between consecutive blocks (hides=%d)" % int(bn_vis_stats["hides"]))
	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(bool(bn_seq["done"]), "Style 4 sequence completes after dismissing block 2")
	_assert(not bn_panel_node.visible and not MenuStack.has_active_menu(), "Style 4 banner closes cleanly after final block")
	bn_panel_node.visibility_changed.disconnect(bn_vis_cb)

	# Multi-chunk and consecutive same-speaker Style 1 speech balloons stay open without hide/show flash
	var prev_leader_node := PartyCaterpillar.leader_node
	var tmp_leader := Node2D.new()
	tmp_leader.position = Vector2(144.0, 120.0)
	add_child(tmp_leader)
	PartyCaterpillar.leader_node = tmp_leader
	var bal_root_node := MenuStack.get("_balloon_root") as Control
	var bal_lbl_node := MenuStack.get("_balloon_label") as Label
	var bal_vis_stats := {"hides": 0}
	var bal_vis_cb := func() -> void:
		if not bal_root_node.visible:
			bal_vis_stats["hides"] = int(bal_vis_stats["hides"]) + 1
	bal_root_node.visibility_changed.connect(bal_vis_cb)
	var bal_seq := {"done": false}
	var run_bal_seq := func() -> void:
		await MenuStack.show_message("B1L1\nB1L2\nB1L3\nB1L4", 1)
		await MenuStack.show_message("B2L1", 1)
		bal_seq["done"] = true
	run_bal_seq.call()
	await get_tree().process_frame
	_assert(bal_root_node.visible and bal_lbl_node.text == "B1L1\nB1L2\nB1L3", "Style 1 balloon chunk 1 visible")
	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	await get_tree().process_frame
	_assert(bal_root_node.visible and bal_lbl_node.text == "B1L4", "Style 1 balloon chunk 2 visible")
	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	await get_tree().process_frame
	_assert(bal_root_node.visible and bal_lbl_node.text == "B2L1", "Style 1 consecutive same-speaker balloon visible")
	_assert(int(bal_vis_stats["hides"]) == 0, "Style 1 balloon never hid across chunks or consecutive same-speaker blocks (hides=%d)" % int(bal_vis_stats["hides"]))
	_send_action("ui_accept", true)
	_send_action("ui_accept", false)
	await get_tree().process_frame
	await get_tree().process_frame
	_assert(bool(bal_seq["done"]), "Style 1 balloon sequence completes after final dismiss")
	_assert(not bal_root_node.visible and not MenuStack.has_active_menu(), "Style 1 balloon closes cleanly after final dismiss")
	bal_root_node.visibility_changed.disconnect(bal_vis_cb)
	PartyCaterpillar.leader_node = prev_leader_node
	tmp_leader.queue_free()
	await get_tree().process_frame

	# 42. End credits sequence, snapshot scheduling, PNG persistence, & font horizontal fit
	_assert(MenuStack.compute_credits_snapshot_index(1, 0, 37) == 0, "0 snapshots maps to index 0")
	_assert(MenuStack.compute_credits_snapshot_index(1, 1, 37) == 1 and MenuStack.compute_credits_snapshot_index(37, 1, 37) == 1, "1 snapshot stays on index 1")
	_assert(MenuStack.compute_credits_snapshot_index(1, 5, 37) == 1 and MenuStack.compute_credits_snapshot_index(37, 5, 37) == 5, "5 snapshots span 1..5 across 37 slots")
	_assert(MenuStack.compute_credits_snapshot_index(1, 20, 37) == 1 and MenuStack.compute_credits_snapshot_index(37, 20, 37) == 20, "20 snapshots span 1..20 across 37 slots")
	_assert(MenuStack.compute_credits_snapshot_index(19, 37, 37) == 19 and MenuStack.compute_credits_snapshot_index(37, 37, 37) == 37, "37 snapshots map 1:1")

	# Snapshot PNG persistence, stale file cleanup, and delete cleanup
	var prev_credits := GameRegistry.credits.duplicate(true)
	var prev_enforce_cap := GameRegistry.enforce_ps1_snapshot_cap
	var prev_return_title := MenuStack.credits_return_to_title
	var prev_include_staff := MenuStack.include_ps1_engine_staff_credits
	var prev_custom_pages := MenuStack.custom_credit_pages.duplicate(true)

	GameRegistry.snapshots.clear()
	GameRegistry.reset_for_new_game()
	await GameRegistry.capture_snapshot()
	await GameRegistry.capture_snapshot()
	await GameRegistry.capture_snapshot()
	_assert(GameRegistry.snapshots.size() == 3, "capture_snapshot records 3 metadata entries headlessly")
	var snap_img_0 := Image.create(312, 204, false, Image.FORMAT_RGBA8)
	snap_img_0.fill(Color(0.8, 0.2, 0.1, 1.0))
	var snap_img_1 := Image.create(624, 408, false, Image.FORMAT_RGBA8)
	snap_img_1.fill(Color(0.1, 0.7, 0.3, 1.0))
	GameRegistry.set_snapshot_image(0, snap_img_0)
	GameRegistry.set_snapshot_image(1, snap_img_1)
	var stex_1 := GameRegistry.get_snapshot_texture(1)
	_assert(stex_1 != null and stex_1.get_width() == 312 and stex_1.get_height() == 204, "Snapshot image resizes to 312x204 texture")
	var slot_snap := 17
	_assert(GameRegistry.save_game(slot_snap, Vector2i(2, 3), 2, true), "save_game persists snapshot PNGs")
	_assert(FileAccess.file_exists(GameRegistry.get_save_snapshot_path(slot_snap, 0)), "Snapshot 0 PNG written to user://")
	_assert(FileAccess.file_exists(GameRegistry.get_save_snapshot_path(slot_snap, 1)), "Snapshot 1 PNG written to user://")
	_assert(not FileAccess.file_exists(GameRegistry.get_save_snapshot_path(slot_snap, 2)), "Empty snapshot 2 does not write stale PNG")

	GameRegistry.reset_for_new_game()
	_assert(GameRegistry.snapshots.is_empty(), "reset_for_new_game clears snapshots")
	GameRegistry.load_game(slot_snap)
	_assert(GameRegistry.snapshots.size() == 3, "load_game restores 3 snapshot records")
	_assert(GameRegistry.get_snapshot_texture(0) != null and GameRegistry.get_snapshot_texture(1) != null and GameRegistry.get_snapshot_texture(2) == null, "load_game restores PNG textures for saved snapshots only")

	# Overwrite save with fewer snapshots cleans up stale snap PNGs
	GameRegistry.reset_for_new_game()
	await GameRegistry.capture_snapshot()
	GameRegistry.set_snapshot_image(0, snap_img_0)
	GameRegistry.save_game(slot_snap, Vector2i(1, 1), 2, true)
	_assert(FileAccess.file_exists(GameRegistry.get_save_snapshot_path(slot_snap, 0)), "Overwritten snapshot 0 PNG remains")
	_assert(not FileAccess.file_exists(GameRegistry.get_save_snapshot_path(slot_snap, 1)), "Overwritten save cleans up stale snapshot 1 PNG")
	GameRegistry.delete_save_slot(slot_snap)
	_assert(not FileAccess.file_exists(GameRegistry.get_save_snapshot_path(slot_snap, 0)), "delete_save_slot removes snapshot PNGs")

	# Headless multi-page show_credits() with user slots + snapshots
	GameRegistry.credits = {
		"game_design": "Creator A",
		"game_concept": "Creator B",
		"programmer": "Creator C",
		"thanks": "Creator D",
		"entries": [
			{"role": "DIRECTOR", "author": "Creator A"},
			{"role": "WRITER", "author": "Creator B"},
			{"role": "CODER", "author": "Creator C"},
			{"role": "THANKS", "author": "Creator D"},
		],
	}
	GameRegistry.reset_for_new_game()
	for _si in range(5):
		await GameRegistry.capture_snapshot()
	MenuStack.credits_return_to_title = false
	MenuStack.include_ps1_engine_staff_credits = true
	MenuStack.custom_credit_pages = []
	await MenuStack.show_credits(255)
	_assert(MenuStack.credits_last_pages_shown == 41, "Full PS1 credits plays all 41 pages (got %d)" % MenuStack.credits_last_pages_shown)
	_assert(MenuStack.credits_last_rendered_lines.has("ORIGINAL GAME STAFF") and MenuStack.credits_last_rendered_lines.has("Creator A") and MenuStack.credits_last_rendered_lines.has("RPG MAKER STAFF") and MenuStack.credits_last_rendered_lines.has("End"), "Full PS1 credits resolves user slots and engine staff")
	_assert(MenuStack.credits_last_snapshots_shown == [1, 2, 3, 4, 5], "5 snapshots step 1..5 across credits (got %s)" % str(MenuStack.credits_last_snapshots_shown))

	# Engine staff filtered off mode
	MenuStack.include_ps1_engine_staff_credits = false
	await MenuStack.show_credits(255)
	_assert(MenuStack.credits_last_pages_shown == 7, "Creator-only credits plays 7 pages (got %d)" % MenuStack.credits_last_pages_shown)
	_assert(not MenuStack.credits_last_rendered_lines.has("RPG MAKER STAFF"), "Creator-only credits omits engine staff")

	# Custom credit pages override
	MenuStack.custom_credit_pages = [
		{"role": "LEAD", "authors": ["Person One"], "snapshot": true},
		{"lines": ["FIN"]},
	]
	await MenuStack.show_credits(255)
	_assert(MenuStack.credits_last_pages_shown == 2 and MenuStack.credits_last_rendered_lines.has("Person One") and MenuStack.credits_last_rendered_lines.has("FIN"), "custom_credit_pages overrides ending script")

	# Restore MenuStack / GameRegistry state
	GameRegistry.credits = prev_credits
	GameRegistry.enforce_ps1_snapshot_cap = prev_enforce_cap
	MenuStack.credits_return_to_title = prev_return_title
	MenuStack.include_ps1_engine_staff_credits = prev_include_staff
	MenuStack.custom_credit_pages = prev_custom_pages
	GameRegistry.reset_for_new_game()

	# Horizontal compression & bitmap NBSP advance helper
	var wide_lbl := Label.new()
	var short_lbl := Label.new()
	ScreenFX.apply_psx_title_label_style(wide_lbl, "PACKAGE ILLUSTRATION WIDE CREDIT HEADER", 1)
	ScreenFX.apply_psx_title_label_style(short_lbl, "End", 3)
	var wide_sx := ScreenFX.fit_psx_title_label_horizontal(wide_lbl, 312.0, 12.0)
	var short_sx := ScreenFX.fit_psx_title_label_horizontal(short_lbl, 312.0, 12.0)
	_assert(wide_sx < 1.0 and wide_lbl.size.x * wide_sx <= 316.0, "Wide credit string compresses to fit 312px (sx=%.3f, w=%.1f)" % [wide_sx, wide_lbl.size.x])
	_assert(is_equal_approx(short_sx, 1.0), "Short credit string stays at 1.0 scale")
	wide_lbl.queue_free()
	short_lbl.queue_free()

	# SET_EVENT_GFX (0x54): builtin_char palette variant resolution, ghost flag (0x80), and preserving facing
	var seg_dir := DirAccess.open("res://")
	if seg_dir != null:
		seg_dir.make_dir_recursive("assets/sprites")
	var seg_img := Image.create(72, 96, false, Image.FORMAT_RGBA8)
	seg_img.fill(Color(0.3, 0.7, 1.0, 1.0))
	for seg_fn in ["char_builtin_05.png", "char_builtin_05_p2.png", "char_builtin_05_p3.png", "char_custom_4C_Vehicle.png"]:
		if not FileAccess.file_exists("res://assets/sprites/" + seg_fn):
			seg_img.save_png("res://assets/sprites/" + seg_fn)
	var seg_map := Node2D.new()
	seg_map.name = "SetEventGfxTestMap"
	var seg_ev_root := Node2D.new()
	seg_ev_root.name = "Events"
	seg_map.add_child(seg_ev_root)
	var seg_area := Area2D.new()
	seg_area.name = "Ev_000_ID000"
	var seg_col := CollisionShape2D.new()
	seg_col.name = "CollisionShape2D"
	seg_area.add_child(seg_col)
	var seg_spr := Sprite2D.new()
	seg_spr.name = "EventSprite"
	seg_spr.centered = false
	seg_area.add_child(seg_spr)
	seg_ev_root.add_child(seg_area)
	var seg_defs := [
		{
			"event_id": 0, "x": 1, "y": 1, "is_treasure": false, "is_overlay": false, "is_clone": false, "master_index": -1,
			"pages": [
				{
					"page_index": 0, "func_name": "", "sprite_type": "builtin_char", "sprite_id": 5,
					"sprite_file": "char_builtin_05.png", "initial_facing": 0, "trigger_byte": 2,
					"move_type": 0, "is_ghost": false, "conditions": [],
				}
			],
		}
	]
	var seg_script := GDScript.new()
	seg_script.source_code = "extends Node2D\nvar map_width := 8\nvar map_height := 8\nvar EVENT_DEFS := []\nfunc get_event_defs() -> Array:\n\treturn EVENT_DEFS\n"
	seg_script.reload()
	seg_map.set_script(seg_script)
	seg_map.set("EVENT_DEFS", seg_defs)
	host.add_child(seg_map)
	EventDirector.bind_map(seg_map, false)
	await get_tree().process_frame
	var seg_prev_stack: Array = (EventDirector.get("_active_event_stack") as Array).duplicate()
	var seg_stack: Array[int] = [0]
	EventDirector.set("_active_event_stack", seg_stack)
	var seg_states: Dictionary = EventDirector.get("_event_states")

	seg_states[0]["facing"] = 0
	await EventDirector.set_active_event_gfx("builtin_char", 5, "char_builtin_05.png", 2)
	_assert(String(seg_states[0]["sprite_file"]) == "char_builtin_05_p2.png", "SET_EVENT_GFX resolves builtin_char _p2 variant")
	_assert(int(seg_states[0]["facing"]) == 0, "SET_EVENT_GFX builtin_char pal=2 preserves facing=0")
	_assert(not bool(seg_states[0].get("ghost_override", false)), "SET_EVENT_GFX pal=2 clears ghost_override")

	seg_states[0]["facing"] = 1
	await EventDirector.set_active_event_gfx("builtin_char", 5, "char_builtin_05_p3.png", 3)
	_assert(String(seg_states[0]["sprite_file"]) == "char_builtin_05_p3.png", "SET_EVENT_GFX keeps builtin_char _p3 variant")
	_assert(int(seg_states[0]["facing"]) == 1, "SET_EVENT_GFX builtin_char pal=3 preserves facing=1")

	seg_states[0]["facing"] = 2
	await EventDirector.set_active_event_gfx("custom_char", 76, "char_custom_4C_Vehicle.png", 0)
	_assert(int(seg_states[0]["facing"]) == 2, "SET_EVENT_GFX custom_char pal=0 preserves facing=2")

	await EventDirector.set_active_event_gfx("builtin_char", 5, "char_builtin_05.png", 0x82)
	_assert(String(seg_states[0]["sprite_file"]) == "char_builtin_05_p2.png", "SET_EVENT_GFX pal=0x82 resolves builtin_char _p2 variant")
	_assert(bool(seg_states[0].get("ghost_override", false)), "SET_EVENT_GFX pal=0x82 sets ghost_override=true")

	await EventDirector.set_active_event_gfx("builtin_char", 5, "char_builtin_05.png", 2)
	_assert(not bool(seg_states[0].get("ghost_override", false)), "SET_EVENT_GFX pal=2 clears ghost_override=false")

	EventDirector.set("_active_event_stack", seg_prev_stack)
	seg_map.queue_free()
	await get_tree().process_frame

	# 15. Seamless same-BGM map transitions (dungeon data & intro events) + smooth tempo ramps
	var bgm_events: Array[int] = []
	var on_bgm_changed := func(bid: int) -> void:
		bgm_events.append(bid)
	AudioDirector.bgm_changed.connect(on_bgm_changed)
	var saved_map_dir: Dictionary = GameRegistry.map_directory.duplicate(true)
	var bgm_test_defs: Array = [
		{"id": 910, "name": "BgmMapA", "bgm_id": 7, "intro": ""},
		{"id": 911, "name": "BgmMapB", "bgm_id": 7, "intro": ""},
		{"id": 912, "name": "BgmMapC", "bgm_id": 4, "intro": "\tAudioDirector.play_bgm(17)\n"},
		{"id": 913, "name": "BgmMapD", "bgm_id": 8, "intro": "\tAudioDirector.play_bgm(17)\n"},
		{"id": 914, "name": "BgmMapE", "bgm_id": 4, "intro": ""},
		{"id": 915, "name": "BgmMapF", "bgm_id": 0, "intro": "\tAudioDirector.play_bgm(4)\n"},
		{"id": 916, "name": "BgmMapG", "bgm_id": 4, "intro": ""},
		{"id": 917, "name": "BgmMapH", "bgm_id": 8, "intro": ""},
		{"id": 918, "name": "BgmMapI", "bgm_id": 4, "intro": "\tAudioDirector.play_bgm(0)\n"},
	]
	for bdef in bgm_test_defs:
		var bid_map := int(bdef["id"])
		var bname := String(bdef["name"])
		var bpath := "res://_test_%s.tscn" % bname
		var bnode := Node2D.new()
		bnode.name = bname
		var bscr := GDScript.new()
		bscr.source_code = "extends Node2D\n@export var map_width: int = 8\n@export var map_height: int = 6\n@export var bgm_id: int = %d\nfunc get_event_defs() -> Array:\n\treturn []\nfunc run_intro() -> void:\n%s\tpass\n" % [int(bdef["bgm_id"]), String(bdef["intro"])]
		_assert(bscr.reload() == OK, "Synthetic BGM map script reloaded: " + bname)
		bnode.set_script(bscr)
		var bpacked := PackedScene.new()
		_assert(bpacked.pack(bnode) == OK, "Packed synthetic BGM map: " + bname)
		_assert(ResourceSaver.save(bpacked, bpath) == OK, "Saved synthetic BGM map: " + bname)
		bnode.free()
		GameRegistry.map_directory[bid_map] = {"map_id": bid_map, "name": bname, "scene_path": bpath, "bgm_id": int(bdef["bgm_id"])}

	# Map A (bgm=7) -> Map B (bgm=7, no intro BGM): uninterrupted
	AudioDirector.play_bgm(0)
	bgm_events.clear()
	await MapDirector.change_map(910, Vector2i(1, 1), -1, 2, true)
	_assert(AudioDirector.current_bgm_id == 7 and bgm_events == [7], "Map A starts BGM 7")
	var gen_after_a := int(AudioDirector.get("_bgm_transition_gen"))
	bgm_events.clear()
	await MapDirector.change_map(911, Vector2i(1, 1), -1, 2, true)
	_assert(AudioDirector.current_bgm_id == 7, "Map B keeps BGM 7")
	_assert(bgm_events.is_empty(), "Map A -> Map B same dungeon BGM emits no bgm_changed (got %s)" % [str(bgm_events)])
	_assert(int(AudioDirector.get("_bgm_transition_gen")) == gen_after_a, "Map A -> Map B does not restart BGM")

	# Map C (bgm=4, intro=17) -> Map D (bgm=8, intro=17): never switches to 4/8 or restarts 17
	bgm_events.clear()
	await MapDirector.change_map(912, Vector2i(1, 1), -1, 2, true)
	_assert(AudioDirector.current_bgm_id == 17 and bgm_events == [17], "Map C intro starts BGM 17 directly without touching 4 (got %s)" % [str(bgm_events)])
	var gen_after_c := int(AudioDirector.get("_bgm_transition_gen"))
	bgm_events.clear()
	await MapDirector.change_map(913, Vector2i(1, 1), -1, 2, true)
	_assert(AudioDirector.current_bgm_id == 17, "Map D intro keeps BGM 17")
	_assert(bgm_events.is_empty(), "Map C -> Map D same intro BGM emits no bgm_changed (got %s)" % [str(bgm_events)])
	_assert(int(AudioDirector.get("_bgm_transition_gen")) == gen_after_c, "Map C -> Map D does not restart BGM 17")

	# Map E (bgm=4) -> Map F (bgm=0, intro=4) -> Map G (bgm=4, no intro): uninterrupted
	bgm_events.clear()
	await MapDirector.change_map(914, Vector2i(1, 1), -1, 2, true)
	_assert(AudioDirector.current_bgm_id == 4 and bgm_events == [4], "Map E starts BGM 4")
	var gen_after_e := int(AudioDirector.get("_bgm_transition_gen"))
	bgm_events.clear()
	await MapDirector.change_map(915, Vector2i(1, 1), -1, 2, true)
	_assert(AudioDirector.current_bgm_id == 4 and bgm_events.is_empty() and int(AudioDirector.get("_bgm_transition_gen")) == gen_after_e, "Map E -> Map F intro BGM 4 continues uninterrupted")
	await MapDirector.change_map(916, Vector2i(1, 1), -1, 2, true)
	_assert(AudioDirector.current_bgm_id == 4 and bgm_events.is_empty() and int(AudioDirector.get("_bgm_transition_gen")) == gen_after_e, "Map F -> Map G dungeon BGM 4 continues uninterrupted")

	# Map G (bgm=4) -> Map H (bgm=8): switches cleanly to 8
	await MapDirector.change_map(917, Vector2i(1, 1), -1, 2, true)
	_assert(AudioDirector.current_bgm_id == 8 and bgm_events == [8], "Map G -> Map H switches cleanly to BGM 8 (got %s)" % [str(bgm_events)])

	# Map H (bgm=8) -> Map I (bgm=4, intro=0): stops directly to 0 without starting 4
	bgm_events.clear()
	await MapDirector.change_map(918, Vector2i(1, 1), -1, 2, true)
	_assert(AudioDirector.current_bgm_id == 0 and bgm_events == [0], "Map H -> Map I intro stops directly to 0 without starting 4 (got %s)" % [str(bgm_events)])

	# Same BGM requested while _fade_mode == "in" must not restart
	AudioDirector.play_bgm(10)
	var gen_fade_in := int(AudioDirector.get("_bgm_transition_gen"))
	AudioDirector.set("_fade_mode", "in")
	bgm_events.clear()
	AudioDirector.play_bgm(10)
	_assert(bgm_events.is_empty() and int(AudioDirector.get("_bgm_transition_gen")) == gen_fade_in, "play_bgm(same_id) during fade-in does not restart")
	AudioDirector.set("_fade_mode", "")

	# Bug 2: Tempo adjustments apply instantly in-place without restarting or shifting pitch
	var bgm_pl := AudioDirector.get("_bgm_player") as AudioStreamPlayer
	var sfx_pls: Array = AudioDirector.get("_sfx_players")
	var bidx := AudioServer.get_bus_index(AudioDirector.BGM_BUS_NAME)
	_assert(bidx >= 0, "ShinbunBGM audio bus exists")
	_assert(bgm_pl != null and bgm_pl.bus == AudioDirector.BGM_BUS_NAME, "BGM player routed to ShinbunBGM bus")
	_assert(not sfx_pls.is_empty() and (sfx_pls[0] as AudioStreamPlayer).bus == "Master", "SFX players stay on Master bus")
	var eidx := int(AudioDirector.get("_bgm_pitch_effect_idx"))
	var peff := AudioDirector.get("_bgm_pitch_effect") as AudioEffectPitchShift
	_assert(eidx >= 0 and peff != null, "AudioEffectPitchShift attached to ShinbunBGM bus")
	_assert(peff.fft_size == AudioEffectPitchShift.FFT_SIZE_1024, "Pitch-shift uses safe default FFT_SIZE_1024")
	_assert(peff.oversampling >= 4, "Pitch-shift oversampling is valid (>= 4)")

	bgm_events.clear()
	AudioDirector.play_bgm(10)
	_assert(not AudioServer.is_bus_effect_enabled(bidx, eidx), "Pitch-shift effect bypassed at default tempo 1.0 and pitch 1.0")
	var gen_before_tempo := int(AudioDirector.get("_bgm_transition_gen"))

	# Tempo up (index 14 = 140%): instant speed change, compensated pitch = 1.0, no restart
	AudioDirector.set_bgm_tempo_index(14)
	_assert(is_equal_approx(AudioDirector.current_bgm_rate, 1.4), "Tempo index 14 applies immediately (1.4)")
	_assert(is_equal_approx(bgm_pl.pitch_scale, 1.4), "BGM player speed set to 1.4")
	_assert(AudioServer.is_bus_effect_enabled(bidx, eidx), "Pitch-shift effect enabled when tempo != 1.0")
	_assert(is_equal_approx(peff.pitch_scale, 1.0 / 1.4), "Pitch-shift compensates tempo 1.4 (got %f)" % peff.pitch_scale)
	_assert(is_equal_approx(bgm_pl.pitch_scale * peff.pitch_scale, 1.0), "Net pitch stays 1.0 at tempo 1.4")
	_assert(bgm_events.is_empty() and int(AudioDirector.get("_bgm_transition_gen")) == gen_before_tempo, "Tempo up does not restart track")

	# Redundant play_bgm(same_id) must preserve current rate and pitch compensation
	AudioDirector.play_bgm(10)
	_assert(is_equal_approx(AudioDirector.current_bgm_rate, 1.4), "Redundant play_bgm(same_id) preserves current tempo rate")
	_assert(bgm_events.is_empty() and int(AudioDirector.get("_bgm_transition_gen")) == gen_before_tempo, "Redundant play_bgm(same_id) does not restart track")

	# Tempo down (index 6 = 75%): instant speed change, compensated pitch = 1.0, no restart
	AudioDirector.set_bgm_tempo_index(6)
	_assert(is_equal_approx(AudioDirector.current_bgm_rate, 0.75), "Tempo index 6 applies immediately (0.75)")
	_assert(is_equal_approx(bgm_pl.pitch_scale, 0.75), "BGM player speed set to 0.75")
	_assert(AudioServer.is_bus_effect_enabled(bidx, eidx), "Pitch-shift effect enabled at tempo 0.75")
	_assert(is_equal_approx(peff.pitch_scale, 1.0 / 0.75), "Pitch-shift compensates tempo 0.75 (got %f)" % peff.pitch_scale)
	_assert(is_equal_approx(bgm_pl.pitch_scale * peff.pitch_scale, 1.0), "Net pitch stays 1.0 at tempo 0.75")
	_assert(bgm_events.is_empty() and int(AudioDirector.get("_bgm_transition_gen")) == gen_before_tempo, "Tempo down does not restart track")

	# Slowest tempo (index 0 = 5%): track keeps playing (not stopped) at original pitch 1.0
	AudioDirector.set_bgm_tempo_index(0)
	_assert(AudioDirector.current_bgm_id == 10 and int(AudioDirector.get("_active_stream_bgm_id")) == 10, "Slowest tempo index 0 does not stop track")
	_assert(bgm_events.is_empty() and int(AudioDirector.get("_bgm_transition_gen")) == gen_before_tempo, "Slowest tempo index 0 does not restart track")
	_assert(is_equal_approx(AudioDirector.current_bgm_rate, 0.05), "Tempo index 0 reaches 0.05 (got %f)" % AudioDirector.current_bgm_rate)
	_assert(is_equal_approx(bgm_pl.pitch_scale, 0.05), "BGM player pitch_scale reaches 0.05 (got %f)" % bgm_pl.pitch_scale)
	_assert(AudioServer.is_bus_effect_enabled(bidx, eidx), "Pitch-shift effect enabled at tempo 0.05")
	_assert(is_equal_approx(peff.pitch_scale, 20.0), "Pitch-shift compensates tempo 0.05 with 20.0 (got %f)" % peff.pitch_scale)
	_assert(is_equal_approx(bgm_pl.pitch_scale * peff.pitch_scale, 1.0), "Net pitch stays 1.0 at slowest tempo 0.05")

	# Explicit pitch adjustment stacks independently from tempo
	AudioDirector.set_bgm_tempo_index(3) # 0.5x
	AudioDirector.set_bgm_pitch_scale(1.5)
	_assert(is_equal_approx(bgm_pl.pitch_scale, 0.5), "Explicit pitch change preserves tempo speed 0.5")
	_assert(AudioServer.is_bus_effect_enabled(bidx, eidx), "Pitch-shift enabled for combined tempo 0.5 and pitch 1.5")
	_assert(is_equal_approx(peff.pitch_scale, 3.0), "Pitch-shift sets 1.5 / 0.5 = 3.0 (got %f)" % peff.pitch_scale)
	_assert(is_equal_approx(bgm_pl.pitch_scale * peff.pitch_scale, 1.5), "Net pitch equals explicit target 1.5")

	# Reset back to default tempo 1.0 and pitch 1.0 bypasses the effect again
	AudioDirector.set_bgm_tempo_index(10)
	AudioDirector.set_bgm_pitch_scale(1.0)
	_assert(not AudioServer.is_bus_effect_enabled(bidx, eidx), "Pitch-shift bypassed again after resetting tempo and pitch to 1.0")

	# Verify exact PS1 21-step tempo table, out-of-range fallback to 100% (index 10 / step 11),
	# 1-based set_bgm_tempo_step(), and Inspector-customizable bgm_tempo_pct_table.
	var expected_tempo_pct: Array[int] = [
		5, 25, 40, 50, 60, 70, 75, 80, 85, 90, 100, 110, 120, 130, 140, 150, 160, 170, 180, 190, 200
	]
	_assert(AudioDirector.DEFAULT_BGM_TEMPO_PCT == expected_tempo_pct, "DEFAULT_BGM_TEMPO_PCT matches PS1 ROM table")
	_assert(Array(AudioDirector.bgm_tempo_pct_table) == expected_tempo_pct, "bgm_tempo_pct_table export matches PS1 ROM table")
	for bad_idx in [-1, 21, 99]:
		_assert(int(AudioDirector.get_bgm_tempo_pct(bad_idx)) == 100, "Out-of-range tempo index %d falls back to 100%%" % bad_idx)
		AudioDirector.set_bgm_tempo_index(bad_idx)
		_assert(is_equal_approx(AudioDirector.current_bgm_rate, 1.0), "Out-of-range tempo index %d sets rate 1.0" % bad_idx)
	AudioDirector.set_bgm_tempo_step(1)
	_assert(is_equal_approx(AudioDirector.current_bgm_rate, 0.05), "set_bgm_tempo_step(1) sets 0.05")
	AudioDirector.set_bgm_tempo_step(4)
	_assert(is_equal_approx(AudioDirector.current_bgm_rate, 0.50), "set_bgm_tempo_step(4) sets 0.50")
	AudioDirector.set_bgm_tempo_step(11)
	_assert(is_equal_approx(AudioDirector.current_bgm_rate, 1.0), "set_bgm_tempo_step(11) sets 1.0")
	AudioDirector.set_bgm_tempo_step(21)
	_assert(is_equal_approx(AudioDirector.current_bgm_rate, 2.0), "set_bgm_tempo_step(21) sets 2.0")
	var orig_tempo_tbl: PackedInt32Array = AudioDirector.bgm_tempo_pct_table.duplicate()
	AudioDirector.bgm_tempo_pct_table = PackedInt32Array([50, 100, 150])
	AudioDirector.set_bgm_tempo_index(0)
	_assert(is_equal_approx(AudioDirector.current_bgm_rate, 0.5), "Custom bgm_tempo_pct_table idx 0 sets 0.5")
	AudioDirector.set_bgm_tempo_index(99)
	_assert(is_equal_approx(AudioDirector.current_bgm_rate, 1.0), "Custom bgm_tempo_pct_table out-of-range falls back to middle entry")
	AudioDirector.bgm_tempo_pct_table = orig_tempo_tbl
	AudioDirector.set_bgm_tempo_index(10)

	# Verify EventInspectorDock formats set_bgm_tempo_index as 1-based PS1 step + percentage
	var dock_script := ResourceLoader.load("res://addons/shinbun_runtime/editor/EventInspectorDock.gd") as GDScript
	var dock_inst: Control = dock_script.new() as Control
	var fmt_idx3 := String(dock_inst.call("_humanize_line", "AudioDirector.set_bgm_tempo_index(3)"))
	var fmt_idx10 := String(dock_inst.call("_humanize_line", "AudioDirector.set_bgm_tempo_index(10)"))
	var fmt_oob := String(dock_inst.call("_humanize_line", "AudioDirector.set_bgm_tempo_index(99)"))
	dock_inst.free()
	_assert(fmt_idx3.contains("4/21") and fmt_idx3.contains("50%"), "EventInspectorDock formats idx 3 as 4/21 (50%%), got: %s" % fmt_idx3)
	_assert(fmt_idx10.contains("11/21") and fmt_idx10.contains("100%"), "EventInspectorDock formats idx 10 as 11/21 (100%%), got: %s" % fmt_idx10)
	_assert(fmt_oob.contains("11/21") and fmt_oob.contains("100%"), "EventInspectorDock formats OOB idx as 11/21 (100%%), got: %s" % fmt_oob)

	# Real-time SPU wavetable sequencer: tempo changes alter ONLY the sequencer clock
	# without altering voice pitch_scale or enabling AudioEffectPitchShift.
	var spu_bank: Resource = (ResourceLoader.load("res://addons/shinbun_runtime/resources/SpuBgmBank.gd") as GDScript).new()
	var pcm := PackedByteArray()
	var wav_len := 256
	pcm.resize(wav_len * 2)
	for si in range(wav_len):
		var sv := int(round(sin(TAU * float(si) / float(wav_len)) * 20000.0))
		pcm.encode_s16(si * 2, sv)
	spu_bank.set("bgm_id", 99)
	spu_bank.set("bpm", 120.0)
	spu_bank.set("ppqn", 480)
	spu_bank.set("duration_sec", 4.0)
	spu_bank.set("loop_start_sec", 0.0)
	spu_bank.set("loop_end_sec", 4.0)
	spu_bank.set("norm_gain", 1.0)
	spu_bank.set("vags", {"1": {"off": 0, "len": wav_len, "loop": true, "ls": 0, "le": wav_len}})
	spu_bank.set("programs", {"0": {"vol": 127, "tones": [{"min": 0, "max": 127, "vag": 1, "vol": 127, "pan": 64, "center": 60, "shift": 0, "pbmin": 0, "pbmax": 0, "adsr1": 0x80FF, "adsr2": 0x5FC8}]}})
	spu_bank.set("events", [[0.0, 3.0, 60, 120, 0, 127, 127, 64, 0.0]])
	spu_bank.set("pcm_b64", Marshalls.raw_to_base64(pcm))
	var spu_cache: Dictionary = AudioDirector.get("_spu_bank_cache")
	spu_cache[99] = spu_bank
	var spu_pl: Node = AudioDirector.get("_spu_player")
	_assert(spu_pl != null, "SpuBgmPlayer child exists on AudioDirector")
	AudioDirector.play_bgm(99)
	bgm_events.clear()
	_assert(bool(AudioDirector.get("_spu_active")), "AudioDirector activates SPU sequencer when SpuBgmBank exists")
	_assert(not AudioServer.is_bus_effect_enabled(bidx, eidx), "PitchShift bypassed in SPU mode at tempo 1.0")
	var streams_before: Dictionary = spu_pl.get("_streams")
	_assert(streams_before.has("1"), "SPU bank stream 1 built")
	var wav1 := streams_before["1"] as AudioStreamWAV
	var wav1_frames := wav1.data.size() / 2
	_assert(wav1_frames >= 256 + 64, "SPU AudioStreamWAV padded with guard frames (got %d)" % wav1_frames)
	_assert(wav1.loop_begin < wav1.loop_end and wav1.loop_end <= wav1_frames - 64, "SPU loop_end strictly inside padded buffer")
	var spu_voices: Array = spu_pl.get("_voices")
	_assert(int(spu_pl.call("get_active_voice_count")) >= 1, "SPU sequencer triggered note at t=0")
	var v0_pl: AudioStreamPlayer = (spu_voices[0] as Dictionary)["player"]
	var base_ps := v0_pl.pitch_scale
	_assert(is_equal_approx(base_ps, 1.0), "SPU voice starts at pitch_scale 1.0 (got %f)" % base_ps)

	spu_pl.call("step_simulation", 0.1)
	var pos_after_100 := float(spu_pl.call("get_playback_position"))
	_assert(is_equal_approx(pos_after_100, 0.1), "SPU clock advances 0.1s at 100%% tempo (got %f)" % pos_after_100)

	# Tempo 8 (85%), 3 (50%), 0 (5%), 15 (150%): clock scales, voice pitch stays 1.0, PitchShift stays OFF
	for tidx in [8, 3, 0, 15]:
		AudioDirector.set_bgm_tempo_index(tidx)
		_assert(not AudioServer.is_bus_effect_enabled(bidx, eidx), "PitchShift stays bypassed in SPU mode at tempo idx %d" % tidx)
		_assert(is_equal_approx(v0_pl.pitch_scale, base_ps), "SPU voice pitch stays constant at tempo idx %d (got %f)" % [tidx, v0_pl.pitch_scale])
		_assert(int(spu_pl.call("get_active_voice_count")) >= 1, "SPU sustained voice stays active at tempo idx %d" % tidx)
		_assert(bgm_events.is_empty(), "SPU tempo change idx %d does not restart track" % tidx)

	# Slowest tempo (index 0 = 5%) advances sequencer clock at 0.05x
	AudioDirector.set_bgm_tempo_index(0)
	var p_before_slow := float(spu_pl.call("get_playback_position"))
	spu_pl.call("step_simulation", 0.2)
	var p_delta_slow := float(spu_pl.call("get_playback_position")) - p_before_slow
	_assert(absf(p_delta_slow - 0.01) < 0.001, "SPU clock advances 0.01s for 0.2s real time at 5%% tempo (got %f)" % p_delta_slow)

	# Redundant play_bgm(99) leaves SPU position and tempo uninterrupted
	var pos_before_dup := float(spu_pl.call("get_playback_position"))
	AudioDirector.play_bgm(99)
	_assert(is_equal_approx(AudioDirector.current_bgm_rate, 0.05), "Redundant play_bgm preserves SPU tempo")
	_assert(is_equal_approx(float(spu_pl.call("get_playback_position")), pos_before_dup), "Redundant play_bgm preserves SPU position")

	# Explicit pitch adjustment shifts active SPU voices without enabling PitchShift
	AudioDirector.set_bgm_pitch_scale(1.5)
	_assert(is_equal_approx(v0_pl.pitch_scale, 1.5), "Explicit pitch shifts active SPU voice to 1.5 (got %f)" % v0_pl.pitch_scale)
	_assert(not AudioServer.is_bus_effect_enabled(bidx, eidx), "Explicit pitch in SPU mode does not enable PitchShift")

	# Re-playing the same SPU bank reuses cached padded AudioStreamWAV instances
	var cached_wav1: AudioStreamWAV = wav1
	AudioDirector.play_bgm(0)
	AudioDirector.play_bgm(99)
	var streams_after: Dictionary = spu_pl.get("_streams")
	_assert(streams_after.get("1") == cached_wav1, "SPU bank AudioStreamWAV reused from cache across play_bgm calls")
	spu_cache.erase(99)

	# AudioDirector._load_wav_from_disk parses RIFF/WAVE PCM16 mono 44100 Hz and pads tail silence
	var test_wav_path := "user://_test_sfx_load.wav"
	var wav_pcm := PackedByteArray()
	var n_test_samps := 32
	wav_pcm.resize(n_test_samps * 2)
	for si in range(n_test_samps):
		wav_pcm.encode_s16(si * 2, int(round(sin(float(si) * 0.4) * 16000.0)))
	var wav_hdr := PackedByteArray()
	wav_hdr.resize(44)
	wav_hdr[0] = 82; wav_hdr[1] = 73; wav_hdr[2] = 70; wav_hdr[3] = 70 # RIFF
	wav_hdr.encode_u32(4, 36 + wav_pcm.size())
	wav_hdr[8] = 87; wav_hdr[9] = 65; wav_hdr[10] = 86; wav_hdr[11] = 69 # WAVE
	wav_hdr[12] = 102; wav_hdr[13] = 109; wav_hdr[14] = 116; wav_hdr[15] = 32 # fmt 
	wav_hdr.encode_u32(16, 16)
	wav_hdr.encode_u16(20, 1) # PCM
	wav_hdr.encode_u16(22, 1) # mono
	wav_hdr.encode_u32(24, 44100)
	wav_hdr.encode_u32(28, 88200)
	wav_hdr.encode_u16(32, 2)
	wav_hdr.encode_u16(34, 16)
	wav_hdr[36] = 100; wav_hdr[37] = 97; wav_hdr[38] = 116; wav_hdr[39] = 97 # data
	wav_hdr.encode_u32(40, wav_pcm.size())
	var wf := FileAccess.open(test_wav_path, FileAccess.WRITE)
	_assert(wf != null, "Create temp WAV file for _load_wav_from_disk test")
	wf.store_buffer(wav_hdr)
	wf.store_buffer(wav_pcm)
	wf.close()
	var loaded_wav: AudioStreamWAV = AudioDirector.call("_load_wav_from_disk", test_wav_path)
	_assert(loaded_wav != null, "_load_wav_from_disk returns AudioStreamWAV")
	_assert(loaded_wav.format == AudioStreamWAV.FORMAT_16_BITS, "Loaded WAV is 16-bit")
	_assert(loaded_wav.mix_rate == 44100, "Loaded WAV mix_rate is 44100")
	_assert(not loaded_wav.stereo, "Loaded WAV is mono")
	_assert(loaded_wav.data.size() == wav_pcm.size() + AudioDirector.SFX_WAV_TAIL_PAD_SAMPLES * 2, "Loaded WAV appends guard silence tail when unpadded")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_wav_path))

	# Verify play_sfx advances round-robin index without error on valid stream cache
	var rr_before := int(AudioDirector.get("_sfx_rr_idx"))
	AudioDirector.play_sfx(4, 10)
	_assert(int(AudioDirector.get("_sfx_rr_idx")) >= rr_before, "play_sfx runs cleanly with round-robin pool")

	AudioDirector.play_bgm(0)
	AudioDirector.bgm_changed.disconnect(on_bgm_changed)
	GameRegistry.map_directory = saved_map_dir
	for bdef in bgm_test_defs:
		var rm_path := "res://_test_%s.tscn" % String(bdef["name"])
		if FileAccess.file_exists(rm_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(rm_path))
	await MapDirector.change_map(1, Vector2i(1, 1), -1, 2, false)
	await get_tree().process_frame

	# Verify _ScreenEffectPlayer.setup() does not trigger non-equal anchor size warnings
	var fx_container := ScreenFX.get("_fx_container") as Control
	_assert(fx_container != null, "ScreenFX._fx_container exists")
	var fx_player: Control = ScreenFX._ScreenEffectPlayer.new()
	fx_container.add_child(fx_player)
	fx_player.setup(5, 0, Vector2(100.0, 100.0), Vector2.ZERO, Vector2(312.0, 204.0), {})
	fx_container.remove_child(fx_player)
	fx_player.free()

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
            "enum DisplayMode",
            "func set_display_mode(",
            "func has_connected_joypad(",
            '"shinbun_menu"',
            '"shinbun_drop"',
            '"shinbun_l1"',
            '"shinbun_r1"',
        ):
            self.assertIn(sym, tc_text)

        pg_text = (RUNTIME_DIR / "project.godot").read_text(encoding="utf-8")
        self.assertIn('TouchControls="*res://addons/shinbun_runtime/autoloads/TouchControls.gd"', pg_text)
        self.assertIn('TitleSaveMenu="*res://addons/shinbun_runtime/autoloads/TitleSaveMenu.gd"', pg_text)
        emitter_text = GODOT_EMITTER.read_text(encoding="utf-8")
        self.assertIn('TouchControls="*res://addons/shinbun_runtime/autoloads/TouchControls.gd"', emitter_text)
        self.assertIn('TitleSaveMenu="*res://addons/shinbun_runtime/autoloads/TitleSaveMenu.gd"', emitter_text)

        tsm_text = (ADDON_DIR / "autoloads" / "TitleSaveMenu.gd").read_text(encoding="utf-8")
        self.assertNotIn("scripts/custom/", tsm_text)
        self.assertNotIn("_cached_world_screenshot", tsm_text)
        self.assertNotIn("_on_event_started", tsm_text)
        self.assertIn("res://addons/shinbun_runtime/ui/SaveSlotHelper.gd", tsm_text)
        self.assertIn("func set_enabled(", tsm_text)
        helper_path = ADDON_DIR / "ui" / "SaveSlotHelper.gd"
        self.assertTrue(helper_path.is_file(), "SaveSlotHelper.gd must exist under addons/shinbun_runtime/ui/")
        self.assertIn("DebugBadge", helper_path.read_text(encoding="utf-8"))

        reg_text = (ADDON_DIR / "autoloads" / "GameRegistry.gd").read_text(encoding="utf-8")
        for sym in (
            "var active_save_slot: int = 0",
            "func get_slot_summary(",
            "func has_any_save(",
            "func find_most_recent_slot(",
            "func delete_save_slot(",
            "func save_slot_thumbnail(",
            "func load_slot_thumbnail(",
            "func is_menu_action_pressed(",
            "func is_drop_action_pressed(",
            "func is_l1_action_pressed(",
            "func is_r1_action_pressed(",
            "func resize_save_thumbnail(",
        ):
            self.assertIn(sym, reg_text)

        for autoload_path in sorted((ADDON_DIR / "autoloads").glob("*.gd")):
            autoload_lines = autoload_path.read_text(encoding="utf-8").splitlines()
            for lineno, line in enumerate(autoload_lines, start=1):
                self.assertFalse(
                    line.lstrip().startswith("static func "),
                    f"{autoload_path.name}:{lineno} must not declare static func on an autoload singleton",
                )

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
            "func commit_save_and_close(",
            "func show_status_toast(",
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
        for sym in (
            "func is_title_overlay_active(",
            "func paginate_message_banner(",
            "func set_message_banner_page(",
            "func fade_out_message_banner_text(",
            "func finish_banner_fade_in(",
            "@export var banner_edge_fade_px:",
            "@export var banner_text_align:",
            "@export var banner_center_headings:",
            "@export var banner_max_lines_per_page:",
            "@export var banner_text_fade_in_sec:",
            "@export var banner_text_fade_out_sec:",
            "func is_banner_heading_line(",
            "func compute_spotlight_apex_y(",
            "func is_message_banner_open(",
            "func transition_message_banner(",
            "func hide_message_banner_immediate(",
        ):
            self.assertIn(sym, sfx_text)

        battle_text = (ADDON_DIR / "autoloads" / "BattleSystem.gd").read_text(encoding="utf-8")
        self.assertIn("func _handle_turn_limit_interrupt(", battle_text)
        for sym in (
            "hb.create_tween()",
            "lbl.create_tween()",
            "flash.create_tween()",
            "sd_flash.create_tween()",
            "tween_callback(hb.queue_free)",
            "tween_callback(lbl.queue_free)",
            "tween_callback(flash.hide)",
            "tween_callback(sd_flash.hide)",
        ):
            self.assertIn(sym, battle_text)
        self.assertNotIn("size = vp_size", sfx_text)

        ev_text = (ADDON_DIR / "autoloads" / "EventDirector.gd").read_text(encoding="utf-8")
        self.assertIn("func _can_event_step_to(", ev_text)

        audio_text = (ADDON_DIR / "autoloads" / "AudioDirector.gd").read_text(encoding="utf-8")
        for sym in (
            "const BGM_BUS_NAME:",
            "const SPU_BUS_NAME:",
            "func _ensure_bgm_bus(",
            "AudioEffectPitchShift",
            "bgm_pitch_shift_fft_size",
            "FFT_SIZE_1024",
            "bgm_tempo_pct_table",
            "func get_bgm_tempo_pct(",
            "func set_bgm_tempo_step(",
            "func _load_spu_bank(",
            "func set_pending_map_bgm(",
            "func commit_pending_map_bgm(",
        ):
            self.assertIn(sym, audio_text)
        self.assertNotIn("FFT_SIZE_4096", audio_text)
        self.assertTrue((ADDON_DIR / "resources" / "SpuBgmBank.gd").is_file())
        spu_player_path = ADDON_DIR / "audio" / "SpuBgmPlayer.gd"
        self.assertTrue(spu_player_path.is_file())
        self.assertIn("WAV_TAIL_PAD_SAMPLES", spu_player_path.read_text(encoding="utf-8"))

        main_text = (ADDON_DIR / "scenes" / "Main.gd").read_text(encoding="utf-8")
        self.assertIn("AudioDirector.set_pending_map_bgm(", main_text)

        self.assertIn("@export var field_item_event_delay_sec:", menu_text)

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
            pg_text += (
                "\n[debug]\n\n"
                "gdscript/warnings/exclude_addons=false\n"
                "gdscript/warnings/static_called_on_instance=2\n"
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
                    timeout=45,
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
            self.assertNotIn("STATIC_CALLED_ON_INSTANCE", proc.stdout)
            self.assertNotIn("non-equal opposite anchors", proc.stdout)
            self.assertNotIn("Lambda capture at index 0 was freed", proc.stdout)
            self.assertNotIn("VERIFY_FAIL:", proc.stdout)
        finally:
            if sandbox_dir.exists():
                shutil.rmtree(sandbox_dir)

    def test_emitter_emits_clone_master_index(self) -> None:
        from converter.mcr_transcoder.godot_emitter import _emit_map_scene, _emit_map_script

        map_data = {
            "map_id": 10,
            "name": "Grind",
            "width": 20,
            "height": 20,
            "bgm_id": 1,
            "tileset_atlas": "tileset_rec_000.png",
            "layer1": [[0] * 20 for _ in range(20)],
            "layer2": [[0] * 20 for _ in range(20)],
            "layer2_above": [[False] * 20 for _ in range(20)],
            "intro_event": [],
            "events": [
                {
                    "is_clone": False,
                    "master_index": -1,
                    "event_id": 80,
                    "x": 12,
                    "y": 31,
                    "is_treasure": False,
                    "is_overlay": False,
                    "pages": [],
                },
                {
                    "is_clone": True,
                    "master_index": 0,
                    "event_id": 80,
                    "x": 14,
                    "y": 31,
                    "is_treasure": False,
                    "is_overlay": False,
                    "pages": [],
                },
            ],
        }
        gd = _emit_map_script(map_data)
        self.assertNotIn("EVENT_DEFS", gd)
        self.assertNotIn("get_event_defs", gd)

        tscn = _emit_map_scene(map_data, "res://scripts/maps/map_10_Grind_events.gd")
        self.assertIn("is_clone = true", tscn)
        self.assertIn("master_index = 0", tscn)


if __name__ == "__main__":
    unittest.main()
