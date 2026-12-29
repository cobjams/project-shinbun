"""Unit and headless Godot 4.3 tests for Phase 4 composition bridge components."""

from __future__ import annotations

import re
import hashlib
import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path
from typing import Dict

from converter.mcr_transcoder.godot_emitter import emit_godot_project

ROOT = Path(__file__).resolve().parent.parent.parent
RUNTIME_DIR = ROOT / "runtime"
NODES_DIR = RUNTIME_DIR / "addons" / "shinbun_runtime" / "nodes"


def _tree_hashes(root: Path) -> Dict[str, str]:
    out: Dict[str, str] = {}
    for p in sorted(root.rglob("*")):
        if p.is_dir() or ".godot" in p.parts:
            continue
        rel = p.relative_to(root).as_posix()
        out[rel] = hashlib.sha256(p.read_bytes()).hexdigest()
    return out


def _sample_phase4_data():
    system_json = {
        "game_title": "Phase 4 Bridge Test",
        "engine": "PS1 RPG Maker (USA) [SLUS-00640]",
        "terminology": {"currency": "Gold"},
        "startup": {"map_id": 1, "x": 1, "y": 1, "facing": 2, "initial_party_hero_ids": [1]},
        "heroes": [
            {"id": 1, "name": "Hero", "base_stats": {"hp": 50, "mp": 10}},
        ],
        "classes": [
            {"id": 1, "name": "Fighter", "req_switch_id": 0},
        ],
        "items": [
            {"id": 1, "name": "Potion", "price": 10},
        ],
        "magics": [],
        "monsters": [],
        "field_maps": [],
        "map_directory": [
            {"map_id": 1, "name": "Courtyard", "width": 10, "height": 10},
        ],
    }
    maps_payloads = {
        1: {
            "map_id": 1,
            "name": "Courtyard",
            "width": 10,
            "height": 10,
            "bgm_id": 0,
            "layer1": [[0] * 10 for _ in range(10)],
            "layer2": [[0] * 10 for _ in range(10)],
            "intro_pages": [],
            "events": [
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
                            "trigger_kind": "check",
                            "trigger_byte": 2,
                            "trigger_dir_mask": 0,
                            "required_item_id": 0,
                            "conditions": [],
                            "commands": [
                                {"op": "SET_SWITCH", "switch_id": 10},
                                {"op": "END"},
                            ],
                        }
                    ],
                }
            ],
        }
    }
    return system_json, maps_payloads


VERIFY_PHASE4_GD = r'''extends Node

const FlagListenerScript := preload("res://addons/shinbun_runtime/nodes/FlagListener.gd")
const AnimationCutsceneHookScript := preload("res://addons/shinbun_runtime/nodes/AnimationCutsceneHook.gd")
const PhysicsTriggerBridgeScript := preload("res://addons/shinbun_runtime/nodes/PhysicsTriggerBridge.gd")
const ShinbunEventScript := preload("res://addons/shinbun_runtime/nodes/ShinbunEvent.gd")
const FlagDefinitionScript := preload("res://addons/shinbun_runtime/resources/FlagDefinition.gd")
const FlagRegistryScript := preload("res://addons/shinbun_runtime/resources/FlagRegistryResource.gd")

var _method_calls: Array[String] = []


class _PropTarget extends Node2D:
	var mood: String = ""
	var power: float = 0.0
	var count: int = 0
	var flag_ok: bool = false
	var tint: Color = Color.WHITE
	var calls: Array[String] = []

	func activate_cb() -> void:
		calls.append("on")

	func deactivate_cb() -> void:
		calls.append("off")


class _CustomEv extends ShinbunEvent:
	var run_count: int = 0

	func has_custom_page_execution(_p_idx: int) -> bool:
		return true

	func execute_page(_p_idx: int, _map_node: Node2D) -> void:
		run_count += 1


class _MockMap extends Node2D:
	var map_width: int = 10
	var map_height: int = 10


func _ready() -> void:
	call_deferred("_run_tests")


func _fail(msg: String) -> void:
	printerr("PHASE4_FAIL: " + msg)
	get_tree().quit(1)


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_fail(msg)


func _make_anim(length_sec: float, include_method_track: bool = false, hook_path: NodePath = NodePath("..")) -> Animation:
	var anim := Animation.new()
	anim.length = length_sec
	var vtrack := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(vtrack, NodePath(".:position"))
	anim.track_insert_key(vtrack, 0.0, Vector2(0.0, 0.0))
	anim.track_insert_key(vtrack, length_sec, Vector2(40.0, 0.0))
	if include_method_track:
		var mtrack := anim.add_track(Animation.TYPE_METHOD)
		anim.track_set_path(mtrack, hook_path)
		anim.track_insert_key(mtrack, 0.02, {"method": &"set_flag", "args": ["anim_track_flag", true]})
		anim.track_insert_key(mtrack, 0.03, {"method": &"set_switch", "args": [77, true]})
		anim.track_insert_key(mtrack, 0.04, {"method": &"play_sfx", "args": [1, 10]})
		anim.track_insert_key(mtrack, 0.05, {"method": &"flash_screen", "args": [Color.WHITE, 0.05]})
	return anim


func _run_tests() -> void:
	await get_tree().process_frame

	# Register a synthetic FlagDefinition so switch_id <-> flag_key deduplication is tested.
	var fdef := FlagDefinitionScript.new()
	fdef.id = 42
	fdef.flag_namespace = "switch"
	fdef.key = "map_01.gate_open"
	fdef.scope = "map_local"
	var freg := FlagRegistryScript.new()
	freg.flags = [fdef]
	GameRegistry.flag_registry = freg
	GameRegistry.switches.clear()
	GameRegistry.treasure_switches.clear()
	GameRegistry.custom_flags.clear()

	# Confirm default grid movement flag is enabled.
	_assert(MapDirector.grid_movement_enabled == true, "grid_movement_enabled defaults to true")

	# ---------------------------------------------------------
	# 1. FlagListener tests
	# ---------------------------------------------------------
	_assert(FlagListenerScript.parse_property_value("true") == true, "parse bool true")
	_assert(FlagListenerScript.parse_property_value("42") == 42, "parse int")
	_assert(is_equal_approx(float(FlagListenerScript.parse_property_value("1.5")), 1.5), "parse float")
	_assert(FlagListenerScript.parse_property_value("Color(1, 0, 0, 1)") == Color(1, 0, 0, 1), "parse Color")
	_assert(FlagListenerScript.parse_property_value("hello_world") == "hello_world", "parse raw string fallback")
	_assert(FlagListenerScript.parse_property_value("null") == null, "parse null")

	var fl_host := Node2D.new()
	add_child(fl_host)

	# 1a. FLAG_KEY + TOGGLE_VISIBLE + additional_targets + signal deduplication
	var vis_a := Node2D.new()
	var vis_b := Node2D.new()
	fl_host.add_child(vis_a)
	fl_host.add_child(vis_b)
	var fl_vis := FlagListenerScript.new()
	fl_vis.source_mode = FlagListenerScript.SourceMode.FLAG_KEY
	fl_vis.flag_key = "map_01.gate_open"
	fl_vis.action_mode = FlagListenerScript.ActionMode.TOGGLE_VISIBLE
	fl_vis.target_node = NodePath("../" + vis_a.name)
	fl_vis.additional_targets = [NodePath("../" + vis_b.name)]
	var sig_count := [0]
	var last_ev := [false]
	var t_count := [0]
	var f_count := [0]
	fl_vis.state_changed.connect(func(v: bool) -> void:
		sig_count[0] += 1
		last_ev[0] = v
	)
	fl_vis.became_true.connect(func() -> void: t_count[0] += 1)
	fl_vis.became_false.connect(func() -> void: f_count[0] += 1)
	fl_host.add_child(fl_vis)
	_assert(not vis_a.visible and not vis_b.visible, "TOGGLE_VISIBLE initial false")
	_assert(sig_count[0] == 1 and f_count[0] == 1, "Initial emit_signals_on_ready fires once")

	# Setting switch 42 emits BOTH switch_changed and flag_changed; listener must deduplicate.
	GameRegistry.set_switch(42, true)
	_assert(vis_a.visible and vis_b.visible, "TOGGLE_VISIBLE turns true via switch_id mapped to flag_key")
	_assert(sig_count[0] == 2 and t_count[0] == 1 and last_ev[0] == true, "Deduplicated state_changed on switch+flag")
	_assert(fl_vis.get_referenced_switches()["switches"] == [42], "FlagListener reports resolved switch_id")

	# 1b. SWITCH_ID + invert + TOGGLE_ENABLED across native 2D/3D node types
	var pt_light := PointLight2D.new()
	var particles := GPUParticles2D.new()
	var area2d := Area2D.new()
	var col_shape := CollisionShape2D.new()
	var omni := OmniLight3D.new()
	for n in [pt_light, particles, area2d, col_shape, omni]:
		fl_host.add_child(n)
	var fl_en := FlagListenerScript.new()
	fl_en.source_mode = FlagListenerScript.SourceMode.SWITCH_ID
	fl_en.switch_id = 42
	fl_en.invert = true
	fl_en.action_mode = FlagListenerScript.ActionMode.TOGGLE_ENABLED
	fl_en.target_node = NodePath("../" + pt_light.name)
	fl_en.additional_targets = [
		NodePath("../" + particles.name),
		NodePath("../" + area2d.name),
		NodePath("../" + col_shape.name),
		NodePath("../" + omni.name),
	]
	fl_host.add_child(fl_en)
	# Switch 42 is true, inverted -> active = false
	_assert(not pt_light.enabled, "PointLight2D disabled when inverted")
	_assert(not particles.emitting, "GPUParticles2D stopped when inverted")
	_assert(not area2d.monitoring, "Area2D monitoring off when inverted")
	_assert(col_shape.disabled, "CollisionShape2D disabled=true when inverted")
	_assert(not omni.visible, "OmniLight3D hidden via visible fallback when inverted")
	GameRegistry.set_switch(42, false)
	_assert(pt_light.enabled and particles.emitting and area2d.monitoring and not col_shape.disabled and omni.visible, "TOGGLE_ENABLED restores all targets")

	# 1c. TREASURE_SWITCH_ID + TOGGLE_PROCESS_MODE
	var proc_node := Node.new()
	fl_host.add_child(proc_node)
	var fl_tr := FlagListenerScript.new()
	fl_tr.source_mode = FlagListenerScript.SourceMode.TREASURE_SWITCH_ID
	fl_tr.switch_id = 9
	fl_tr.action_mode = FlagListenerScript.ActionMode.TOGGLE_PROCESS_MODE
	fl_tr.target_node = NodePath("../" + proc_node.name)
	fl_host.add_child(fl_tr)
	_assert(proc_node.process_mode == Node.PROCESS_MODE_DISABLED, "Treasure flag false disables process_mode")
	GameRegistry.set_treasure_switch(9, true)
	_assert(proc_node.process_mode == Node.PROCESS_MODE_INHERIT, "Treasure flag true enables process_mode")
	_assert(fl_tr.get_referenced_switches()["treasure_switches"] == [9], "FlagListener reports treasure switch")

	# 1d. SET_PROPERTY & CALL_METHODS & PLAY_ANIMATION
	var prop_target := _PropTarget.new()
	fl_host.add_child(prop_target)
	var fl_str := FlagListenerScript.new()
	fl_str.source_mode = FlagListenerScript.SourceMode.FLAG_KEY
	fl_str.flag_key = "custom_mood"
	fl_str.action_mode = FlagListenerScript.ActionMode.SET_PROPERTY
	fl_str.target_node = NodePath("../" + prop_target.name)
	fl_str.target_property = &"mood"
	fl_str.value_when_true = "lit"
	fl_str.value_when_false = "dark"
	fl_host.add_child(fl_str)

	var fl_col := FlagListenerScript.new()
	fl_col.source_mode = FlagListenerScript.SourceMode.FLAG_KEY
	fl_col.flag_key = "custom_mood"
	fl_col.action_mode = FlagListenerScript.ActionMode.SET_PROPERTY
	fl_col.target_node = NodePath("../" + prop_target.name)
	fl_col.target_property = &"tint"
	fl_col.value_when_true = "Color(0, 1, 0, 1)"
	fl_col.value_when_false = "Color(1, 0, 0, 1)"
	fl_host.add_child(fl_col)

	var fl_cb := FlagListenerScript.new()
	fl_cb.source_mode = FlagListenerScript.SourceMode.FLAG_KEY
	fl_cb.flag_key = "custom_mood"
	fl_cb.action_mode = FlagListenerScript.ActionMode.CALL_METHODS
	fl_cb.target_node = NodePath("../" + prop_target.name)
	fl_cb.method_when_true = &"activate_cb"
	fl_cb.method_when_false = &"deactivate_cb"
	fl_host.add_child(fl_cb)

	var anim_node := Node2D.new()
	fl_host.add_child(anim_node)
	var fl_ap := AnimationPlayer.new()
	var fl_lib := AnimationLibrary.new()
	fl_lib.add_animation(&"open", _make_anim(0.05))
	fl_lib.add_animation(&"close", _make_anim(0.05))
	fl_ap.add_animation_library(&"", fl_lib)
	anim_node.add_child(fl_ap)
	var fl_anim := FlagListenerScript.new()
	fl_anim.source_mode = FlagListenerScript.SourceMode.FLAG_KEY
	fl_anim.flag_key = "custom_mood"
	fl_anim.action_mode = FlagListenerScript.ActionMode.PLAY_ANIMATION
	fl_anim.target_node = NodePath("../" + anim_node.name + "/" + fl_ap.name)
	fl_anim.anim_when_true = &"open"
	fl_anim.anim_when_false = &"close"
	fl_host.add_child(fl_anim)

	_assert(prop_target.mood == "dark" and prop_target.tint == Color(1, 0, 0, 1), "Initial SET_PROPERTY false")
	_assert(prop_target.calls == ["off"], "Initial CALL_METHODS false")
	_assert(fl_ap.assigned_animation == &"close", "Initial PLAY_ANIMATION close")
	GameRegistry.set_flag("custom_mood", true)
	_assert(prop_target.mood == "lit" and prop_target.tint == Color(0, 1, 0, 1), "SET_PROPERTY true")
	_assert(prop_target.calls == ["off", "on"], "CALL_METHODS true")
	_assert(fl_ap.assigned_animation == &"open", "PLAY_ANIMATION open")

	# game_loaded re-sync without emitting flag_changed
	GameRegistry.custom_flags["custom_mood"] = false
	GameRegistry.game_loaded.emit(0)
	_assert(prop_target.mood == "dark", "FlagListener re-syncs on game_loaded")

	# ---------------------------------------------------------
	# 2. AnimationCutsceneHook tests
	# ---------------------------------------------------------
	var cs_root := Node2D.new()
	add_child(cs_root)
	var actor_2d := Node2D.new()
	actor_2d.name = "Actor2D"
	cs_root.add_child(actor_2d)
	var ap := AnimationPlayer.new()
	ap.name = "AP"
	actor_2d.add_child(ap)
	var hook := AnimationCutsceneHookScript.new()
	hook.name = "Hook"
	hook.hook_id = "intro_pan"
	hook.animation_player = NodePath("..")
	hook.animation_name = &"pan"
	hook.lock_player_input = true
	hook.wait_for_completion = true
	hook.hide_party_during_cutscene = true
	hook.release_camera_clamp_during_cutscene = true
	hook.play_once = true
	hook.set_flag_on_complete = "cutscene_done"
	hook.set_switch_on_complete = 55
	ap.add_child(hook)

	var lib := AnimationLibrary.new()
	lib.add_animation(&"pan", _make_anim(0.10, true, NodePath("AP/Hook")))
	ap.add_animation_library(&"", lib)

	PartyCaterpillar.set_hero_visible(true)
	MapDirector.set_camera_clamp_enabled(true)
	var started_names: Array[StringName] = []
	var finished_names: Array[StringName] = []
	var skipped_names: Array[StringName] = []
	var cancelled_names: Array[StringName] = []
	hook.cutscene_started.connect(func(n: StringName) -> void: started_names.append(n))
	hook.cutscene_finished.connect(func(n: StringName) -> void: finished_names.append(n))
	hook.cutscene_skipped.connect(func(n: StringName) -> void: skipped_names.append(n))
	hook.cutscene_cancelled.connect(func(n: StringName) -> void: cancelled_names.append(n))

	var ok_cs := await EventDirector.play_cutscene_hook("intro_pan", &"", cs_root)
	_assert(ok_cs, "play_cutscene_hook completed")
	_assert(not EventDirector.is_busy(), "External cutscene lock released after completion")
	_assert(PartyCaterpillar.hero_visible == true, "Party visibility restored after cutscene")
	_assert(MapDirector.get_camera_clamp_enabled() == true, "Camera clamp restored after cutscene")
	_assert(GameRegistry.get_flag("cutscene_done"), "set_flag_on_complete applied")
	_assert(GameRegistry.get_switch(55), "set_switch_on_complete applied")
	_assert(GameRegistry.get_flag("anim_track_flag"), "AnimationPlayer Call Method track set_flag ran")
	_assert(GameRegistry.get_switch(77), "AnimationPlayer Call Method track set_switch ran")
	_assert(started_names == [&"pan"] and finished_names == [&"pan"], "Cutscene started/finished signals fired")

	# play_once skips and seeks to end
	actor_2d.position = Vector2.ZERO
	var second_ok := await hook.play_cutscene()
	_assert(not second_ok and skipped_names.size() == 1, "play_once skips replay")
	_assert(actor_2d.position.x > 39.0, "seek_end_when_skipped poses end frame")

	# skip_if_flag_key check
	hook.reset_played()
	hook.play_once = false
	hook.skip_if_flag_key = "skip_it"
	GameRegistry.set_flag("skip_it", true)
	actor_2d.position = Vector2.ZERO
	var third_ok := await hook.play_cutscene()
	_assert(not third_ok and skipped_names.size() == 2, "skip_if_flag_key skips cutscene")

	# cancel_cutscene cleans lock, party visibility, and camera clamp
	hook.skip_if_flag_key = ""
	hook.wait_for_completion = false
	var started_c := await hook.play_cutscene()
	_assert(started_c and EventDirector.is_busy(), "Non-blocking cutscene locks EventDirector")
	_assert(not PartyCaterpillar.hero_visible, "hide_party_during_cutscene active while playing")
	hook.cancel_cutscene()
	_assert(not EventDirector.is_busy(), "cancel_cutscene releases EventDirector lock")
	_assert(PartyCaterpillar.hero_visible, "cancel_cutscene restores party visibility")
	_assert(cancelled_names == [&"pan"], "cutscene_cancelled emitted")

	# ON_FLAG_MATCH auto-trigger + seek_end_if_already_triggered_on_ready
	var auto_actor := Node2D.new()
	cs_root.add_child(auto_actor)
	var auto_ap := AnimationPlayer.new()
	var auto_lib := AnimationLibrary.new()
	auto_lib.add_animation(&"rise", _make_anim(0.08))
	auto_ap.add_animation_library(&"", auto_lib)
	auto_actor.add_child(auto_ap)
	GameRegistry.set_flag("already_on", true)
	var auto_hook := AnimationCutsceneHookScript.new()
	auto_hook.animation_player = NodePath("..")
	auto_hook.animation_name = &"rise"
	auto_hook.auto_trigger_mode = AnimationCutsceneHookScript.AutoTriggerMode.ON_FLAG_MATCH
	auto_hook.trigger_flag_key = "already_on"
	auto_hook.seek_end_if_already_triggered_on_ready = true
	auto_ap.add_child(auto_hook)
	_assert(auto_actor.position.x > 39.0 and auto_hook.has_played(), "ON_FLAG_MATCH seeks end when already matched on ready")

	# ON_EVENT_STARTED & ON_EVENT_FINISHED auto-triggers
	var ev_ap := AnimationPlayer.new()
	var ev_lib := AnimationLibrary.new()
	ev_lib.add_animation(&"ev_anim", _make_anim(0.05))
	ev_ap.add_animation_library(&"", ev_lib)
	cs_root.add_child(ev_ap)
	var ev_s_hook := AnimationCutsceneHookScript.new()
	ev_s_hook.animation_player = NodePath("..")
	ev_s_hook.animation_name = &"ev_anim"
	ev_s_hook.lock_player_input = false
	ev_s_hook.wait_for_completion = false
	ev_s_hook.auto_trigger_mode = AnimationCutsceneHookScript.AutoTriggerMode.ON_EVENT_STARTED
	ev_s_hook.trigger_event_id = 33
	ev_ap.add_child(ev_s_hook)
	EventDirector.event_started.emit(33, 0)
	_assert(ev_s_hook.is_cutscene_playing(), "ON_EVENT_STARTED triggers cutscene")
	ev_s_hook.cancel_cutscene()

	var ev_f_hook := AnimationCutsceneHookScript.new()
	ev_f_hook.animation_player = NodePath("..")
	ev_f_hook.animation_name = &"ev_anim"
	ev_f_hook.lock_player_input = false
	ev_f_hook.wait_for_completion = false
	ev_f_hook.auto_trigger_mode = AnimationCutsceneHookScript.AutoTriggerMode.ON_EVENT_FINISHED
	ev_f_hook.trigger_event_id = 33
	ev_ap.add_child(ev_f_hook)
	EventDirector.event_finished.emit(33)
	_assert(ev_f_hook.is_cutscene_playing(), "ON_EVENT_FINISHED triggers cutscene")
	ev_f_hook.cancel_cutscene()

	# ---------------------------------------------------------
	# 3. PhysicsTriggerBridge tests
	# ---------------------------------------------------------
	var ph_root := Node2D.new()
	add_child(ph_root)

	# 3a. Area2D multi-occupant pressure plate driving a FlagListener
	var plate_area := Area2D.new()
	ph_root.add_child(plate_area)
	var plate_light := PointLight2D.new()
	plate_light.enabled = false
	ph_root.add_child(plate_light)
	var plate_fl := FlagListenerScript.new()
	plate_fl.source_mode = FlagListenerScript.SourceMode.FLAG_KEY
	plate_fl.flag_key = "plate_down"
	plate_fl.action_mode = FlagListenerScript.ActionMode.TOGGLE_ENABLED
	plate_fl.target_node = NodePath("../" + plate_light.name)
	ph_root.add_child(plate_fl)

	var bridge_2d := PhysicsTriggerBridgeScript.new()
	bridge_2d.source_area = NodePath("..")
	bridge_2d.required_group = &"heavy"
	bridge_2d.trigger_mode = PhysicsTriggerBridgeScript.TriggerMode.ON_ENTER
	bridge_2d.trigger_action = PhysicsTriggerBridgeScript.TriggerAction.SET_FLAG
	bridge_2d.action_flag_key = "plate_down"
	bridge_2d.action_switch_id = 61
	bridge_2d.enter_flag_value = true
	bridge_2d.reset_flag_on_exit = true
	plate_area.add_child(bridge_2d)

	var crate_1 := RigidBody2D.new()
	crate_1.add_to_group(&"heavy")
	var crate_2 := CharacterBody2D.new()
	crate_2.add_to_group(&"heavy")
	var ignored_node := Node2D.new()
	ph_root.add_child(crate_1)
	ph_root.add_child(crate_2)
	ph_root.add_child(ignored_node)

	bridge_2d.notify_entered(ignored_node)
	_assert(not bridge_2d.is_occupied() and not plate_light.enabled, "required_group filters non-matching node")
	bridge_2d.notify_entered(crate_1)
	_assert(bridge_2d.get_occupant_count() == 1 and plate_light.enabled and GameRegistry.get_switch(61), "Pressure plate turns flag/light on")
	bridge_2d.notify_entered(crate_2)
	_assert(bridge_2d.get_occupant_count() == 2, "Second occupant tracked")
	bridge_2d.notify_exited(crate_1)
	_assert(bridge_2d.get_occupant_count() == 1 and plate_light.enabled, "Plate stays ON while second crate remains")
	bridge_2d.notify_exited(crate_2)
	_assert(bridge_2d.get_occupant_count() == 0 and not plate_light.enabled and not GameRegistry.get_switch(61), "Plate resets OFF when last crate leaves")

	# 3b. Area3D + TOGGLE_FLAG + required_flag_key guard + one_shot
	var area_3d := Area3D.new()
	ph_root.add_child(area_3d)
	var bridge_3d := PhysicsTriggerBridgeScript.new()
	bridge_3d.source_area = NodePath("..")
	bridge_3d.trigger_action = PhysicsTriggerBridgeScript.TriggerAction.TOGGLE_FLAG
	bridge_3d.action_flag_key = "door_3d"
	bridge_3d.required_flag_key = "has_badge"
	bridge_3d.one_shot = true
	area_3d.add_child(bridge_3d)
	var body_3d := CharacterBody3D.new()
	ph_root.add_child(body_3d)
	_assert(not bridge_3d.trigger_now(body_3d), "required_flag_key blocks trigger when false")
	GameRegistry.set_flag("has_badge", true)
	_assert(bridge_3d.trigger_now(body_3d) and GameRegistry.get_flag("door_3d"), "Area3D bridge toggles flag")
	_assert(not bridge_3d.trigger_now(body_3d), "one_shot blocks second activation")
	bridge_3d.reset_one_shot()
	_assert(bridge_3d.trigger_now(body_3d) and not GameRegistry.get_flag("door_3d"), "reset_one_shot allows toggle back")

	# 3c. ignore_when_event_busy guard
	var tok := EventDirector.begin_external_cutscene()
	_assert(not bridge_2d.trigger_now(crate_1), "ignore_when_event_busy blocks trigger")
	EventDirector.end_external_cutscene(tok)

	# 3d. EXECUTE_EVENT_NODE & PLAY_CUTSCENE_HOOK actions
	var custom_ev := _CustomEv.new()
	ph_root.add_child(custom_ev)
	var bridge_ev := PhysicsTriggerBridgeScript.new()
	bridge_ev.source_area = NodePath("..")
	bridge_ev.trigger_action = PhysicsTriggerBridgeScript.TriggerAction.EXECUTE_EVENT_NODE
	bridge_ev.target_event_node = NodePath("../../" + custom_ev.name)
	plate_area.add_child(bridge_ev)
	bridge_ev.trigger_now(crate_1)
	_assert(custom_ev.run_count == 1, "EXECUTE_EVENT_NODE invokes ShinbunEvent")

	var bridge_cs := PhysicsTriggerBridgeScript.new()
	bridge_cs.source_area = NodePath("..")
	bridge_cs.trigger_action = PhysicsTriggerBridgeScript.TriggerAction.PLAY_CUTSCENE_HOOK
	bridge_cs.target_cutscene_hook = NodePath("../../../" + cs_root.name + "/" + ev_ap.name + "/" + ev_s_hook.name)
	plate_area.add_child(bridge_cs)
	ev_s_hook.reset_played()
	bridge_cs.trigger_now(crate_1)
	_assert(ev_s_hook.is_cutscene_playing(), "PLAY_CUTSCENE_HOOK starts AnimationCutsceneHook")
	ev_s_hook.cancel_cutscene()

	# 3e. Player Physics Sync (2D & 3D) + grid_movement_enabled save/restore
	PartyCaterpillar.reset_trail(Vector2i(0, 0), 2)
	var step_events: Array[Vector2i] = []
	var on_step := func(tp: Vector2i, _fc: int) -> void: step_events.append(tp)
	PartyCaterpillar.step_completed.connect(on_step)

	var p2d := CharacterBody2D.new()
	p2d.position = Vector2(48.0, 24.0)
	p2d.velocity = Vector2(100.0, 0.0)
	ph_root.add_child(p2d)
	var sync_2d := PhysicsTriggerBridgeScript.new()
	sync_2d.sync_party_grid_from_body = true
	sync_2d.disable_grid_movement_while_active = true
	sync_2d.grid_tile_size = 24.0
	p2d.add_child(sync_2d)
	_assert(MapDirector.grid_movement_enabled == false, "sync_party_grid_from_body disables grid movement")
	_assert(sync_2d.sync_body_to_party_now(), "2D physics sync detects tile change")
	_assert(PartyCaterpillar.leader_tile == Vector2i(2, 1) and PartyCaterpillar.leader_facing == 1, "2D sync updates leader tile & facing right")
	_assert(step_events.size() == 1 and step_events[0] == Vector2i(2, 1), "2D sync emits step_completed")
	p2d.remove_child(sync_2d)
	sync_2d.queue_free()
	_assert(MapDirector.grid_movement_enabled == true, "Removing sync bridge restores grid_movement_enabled")

	var p3d := CharacterBody3D.new()
	p3d.position = Vector3(3.2, 0.0, 5.7)
	p3d.velocity = Vector3(0.0, 0.0, -4.0)
	ph_root.add_child(p3d)
	var sync_3d := PhysicsTriggerBridgeScript.new()
	sync_3d.sync_party_grid_from_body = true
	sync_3d.world_3d_tile_size = 1.0
	p3d.add_child(sync_3d)
	_assert(sync_3d.sync_body_to_party_now(), "3D physics sync detects tile change")
	_assert(PartyCaterpillar.leader_tile == Vector2i(3, 5) and PartyCaterpillar.leader_facing == 0, "3D sync maps X/Z and facing up")
	PartyCaterpillar.step_completed.disconnect(on_step)

	# ---------------------------------------------------------
	# 4. EventDirector flag_on/flag_off conditions & bridge switch discovery
	# ---------------------------------------------------------
	GameRegistry.set_flag("cond_flag", true)
	_assert(EventDirector.eval_page_conditions({"conditions": [{"type": "flag_on", "flag_key": "cond_flag"}]}), "flag_on true")
	_assert(not EventDirector.eval_page_conditions({"conditions": [{"type": "flag_off", "flag_key": "cond_flag"}]}), "flag_off false")
	_assert(not EventDirector.eval_page_conditions({"conditions": [{"type": "flag_on", "flag_key": ""}]}), "empty flag_on false")

	var map_mock := _MockMap.new()
	var b_fl := FlagListenerScript.new()
	b_fl.source_mode = FlagListenerScript.SourceMode.SWITCH_ID
	b_fl.switch_id = 88
	map_mock.add_child(b_fl)
	var b_hk := AnimationCutsceneHookScript.new()
	b_hk.set_switch_on_complete = 89
	map_mock.add_child(b_hk)
	add_child(map_mock)
	EventDirector.bind_map(map_mock)
	var refs := EventDirector.get_current_map_referenced_switches(Vector2i.ZERO)
	var sw_list: Array = refs["switches"]
	_assert(sw_list.has(88) and sw_list.has(89), "EventDirector collects switch refs from bridge nodes")
	EventDirector.bind_map(null)

	map_mock.queue_free()
	ph_root.queue_free()
	cs_root.queue_free()
	fl_host.queue_free()
	await get_tree().process_frame

	print("PHASE4_VERIFY_OK")
	get_tree().quit(0)
'''


class TestCompositionBridges(unittest.TestCase):
    def test_bridge_scripts_are_tool_and_typed(self) -> None:
        expected = {
            "FlagListener.gd": "class_name FlagListener",
            "AnimationCutsceneHook.gd": "class_name AnimationCutsceneHook",
            "PhysicsTriggerBridge.gd": "class_name PhysicsTriggerBridge",
        }
        for fname, decl in expected.items():
            path = NODES_DIR / fname
            self.assertTrue(path.is_file(), f"Missing bridge script: {path}")
            src = path.read_text(encoding="utf-8")
            self.assertTrue(src.startswith("@tool\n"), f"{fname} must start with @tool")
            self.assertIn(decl, src)
            self.assertIsNone(
                re.search(r"^\s*@export\b.*:\s*Variant\b", src, re.MULTILINE),
                f"{fname} must not export Variant fields",
            )

    def test_emitter_copies_bridges_and_is_deterministic(self) -> None:
        system_json, maps_payloads = _sample_phase4_data()
        parent_dir = str(ROOT / "build_godot_native") if (ROOT / "build_godot_native").is_dir() else None
        with tempfile.TemporaryDirectory(dir=parent_dir) as tmp:
            out1 = Path(tmp) / "run1"
            out2 = Path(tmp) / "run2"
            emit_godot_project(out1, RUNTIME_DIR, system_json, maps_payloads, {})
            emit_godot_project(out2, RUNTIME_DIR, system_json, maps_payloads, {})
            self.assertEqual(_tree_hashes(out1), _tree_hashes(out2))
            for fname in ("FlagListener.gd", "AnimationCutsceneHook.gd", "PhysicsTriggerBridge.gd"):
                self.assertTrue((out1 / "addons" / "shinbun_runtime" / "nodes" / fname).is_file())

    def test_headless_godot_phase4_bridges(self) -> None:
        godot_bin = shutil.which("godot") or shutil.which("godot4")
        if not godot_bin:
            self.skipTest("Godot binary not available in PATH")

        env = os.environ.copy()
        env.setdefault("HOME", "/tmp")
        system_json, maps_payloads = _sample_phase4_data()
        parent_dir = str(ROOT / "build_godot_native") if (ROOT / "build_godot_native").is_dir() else None

        with tempfile.TemporaryDirectory(dir=parent_dir) as tmp:
            proj_dir = Path(tmp) / "proj"
            emit_godot_project(proj_dir, RUNTIME_DIR, system_json, maps_payloads, {})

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

            res_imp = subprocess.run(
                [godot_bin, "--headless", "--path", str(proj_dir), "--import", "--quit"],
                capture_output=True,
                text=True,
                timeout=60,
                env=env,
            )
            comb_imp = (res_imp.stdout or "") + "\n" + (res_imp.stderr or "")
            self.assertEqual(res_imp.returncode, 0, comb_imp)

            v_gd = proj_dir / "_verify_p4.gd"
            v_tscn = proj_dir / "_verify_p4.tscn"
            v_gd.write_text(VERIFY_PHASE4_GD, encoding="utf-8")
            v_tscn.write_text(
                '[gd_scene load_steps=2 format=3]\n'
                '[ext_resource type="Script" path="res://_verify_p4.gd" id="1"]\n'
                '[node name="VerifyP4" type="Node"]\n'
                'script = ExtResource("1")\n',
                encoding="utf-8",
            )
            res_v = subprocess.run(
                [godot_bin, "--headless", "--path", str(proj_dir), "res://_verify_p4.tscn", "--quit-after", "300"],
                capture_output=True,
                text=True,
                timeout=60,
                env=env,
            )
            comb_v = (res_v.stdout or "") + "\n" + (res_v.stderr or "")
            self.assertEqual(res_v.returncode, 0, comb_v)
            self.assertIn("PHASE4_VERIFY_OK", comb_v)
            self.assertNotIn("PHASE4_FAIL:", comb_v)
            self.assertNotIn("SCRIPT ERROR:", comb_v)
            self.assertNotIn("Parse Error:", comb_v)


if __name__ == "__main__":
    unittest.main()
