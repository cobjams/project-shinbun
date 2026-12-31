"""Unit and headless Godot 4.3 tests for Phase 7 smart inspector pickers and audio auditioning."""

from __future__ import annotations

import json
import os
import re
import shutil
import struct
import subprocess
import tempfile
import unittest
import wave
from pathlib import Path

from PIL import Image

from converter.mcr_transcoder.godot_emitter import emit_godot_project

ROOT = Path(__file__).resolve().parent.parent.parent
RUNTIME_DIR = ROOT / "runtime"
ADDON_DIR = RUNTIME_DIR / "addons" / "shinbun_runtime"


def _write_synthetic_wav(path: Path, sample_rate: int = 22050, num_frames: int = 1024) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sample_rate)
        frames = bytearray()
        for i in range(num_frames):
            sample = 8000 if (i // 16) % 2 == 0 else -8000
            frames.extend(struct.pack("<h", sample))
        wf.writeframes(bytes(frames))


def _sample_phase7_data():
    system_json = {
        "game_title": "Phase 7 Picker Test",
        "engine": "PS1 RPG Maker (USA) [SLUS-00640]",
        "terminology": {"currency": "Coins"},
        "startup": {"map_id": 1, "x": 1, "y": 1, "facing": 2, "initial_party_hero_ids": [1]},
        "heroes": [{"id": 1, "name": "Hero", "base_stats": {"hp": 50, "mp": 10}}],
        "classes": [{"id": 1, "name": "Fighter", "req_switch_id": 0}],
        "items": [{"id": 1, "name": "Potion", "price": 10}],
        "magics": [{"id": 1, "name": "Spark", "mp_cost": 4}],
        "monsters": [{"id": 1, "name": "Slime"}],
        "field_maps": [
            {
                "field_id": 1,
                "name": "Overworld",
                "towns": [{"town_idx": 0, "name": "Village", "dest_map_id": 1, "dest_x": 1, "dest_y": 1}],
                "paths": [],
            }
        ],
        "map_directory": [
            {"map_id": 1, "name": "Square", "width": 12, "height": 10},
            {"map_id": 2, "name": "Keep", "width": 12, "height": 10},
        ],
    }
    events_m1 = [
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
                        {"op": "SWITCH", "switch_id": 5, "value": True},
                        {"op": "TELEPORT", "map_id": 2, "x": 3, "y": 4, "transition": 0},
                        {"op": "END"},
                    ],
                }
            ],
        },
        {
            "event_id": 2,
            "x": 4,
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
                    "conditions": [{"type": "switch_on", "switch_id": 3}],
                    "commands": [{"op": "END"}],
                },
                {
                    "page_index": 1,
                    "sprite_type": "map_object",
                    "sprite_id": 4,
                    "sprite_file": "obj_04.png",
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
                        {"op": "ITEM", "item_id": 1, "delta": 1},
                        {"op": "END"},
                    ],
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
            "layer2": [[0] * 12 for _ in range(10)],
            "events": events_m1,
            "intro_events": [],
            "encounter_zones": [],
        },
        2: {
            "map_id": 2,
            "name": "Keep",
            "width": 12,
            "height": 10,
            "layer1": [[0] * 12 for _ in range(10)],
            "layer2": [[0] * 12 for _ in range(10)],
            "events": [],
            "intro_events": [],
            "encounter_zones": [],
        },
    }
    return system_json, maps_payloads


VERIFY_PHASE7_GD = r'''extends Node

const CacheScr := preload("res://addons/shinbun_runtime/editor/ShinbunEditorCache.gd")
const PreviewerScr := preload("res://addons/shinbun_runtime/editor/EditorAudioPreviewer.gd")
const DockScr := preload("res://addons/shinbun_runtime/editor/EventInspectorDock.gd")
const WarpDoorScr := preload("res://addons/shinbun_runtime/scenes/events/WarpDoor.gd")
const TreasureChestScr := preload("res://addons/shinbun_runtime/scenes/events/TreasureChest.gd")
const SimpleNPCScr := preload("res://addons/shinbun_runtime/scenes/events/SimpleNPC.gd")
const ShopEventScr := preload("res://addons/shinbun_runtime/scenes/events/ShopEvent.gd")
const InnEventScr := preload("res://addons/shinbun_runtime/scenes/events/InnEvent.gd")
const SavePointScr := preload("res://addons/shinbun_runtime/scenes/events/SavePoint.gd")
const ShinbunEventScr := preload("res://addons/shinbun_runtime/nodes/ShinbunEvent.gd")
const EventPageScr := preload("res://addons/shinbun_runtime/resources/ShinbunEventPage.gd")
const EventCondScr := preload("res://addons/shinbun_runtime/resources/EventCondition.gd")
const EZScr := preload("res://addons/shinbun_runtime/nodes/EncounterZone2D.gd")
const FlagListenerScr := preload("res://addons/shinbun_runtime/nodes/FlagListener.gd")
const PhysicsBridgeScr := preload("res://addons/shinbun_runtime/nodes/PhysicsTriggerBridge.gd")
const CutsceneHookScr := preload("res://addons/shinbun_runtime/nodes/AnimationCutsceneHook.gd")
const SystemDbScr := preload("res://addons/shinbun_runtime/resources/SystemDatabaseResource.gd")
const ItemDataScr := preload("res://addons/shinbun_runtime/resources/ItemData.gd")

var _failed: bool = false


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failed = true
		printerr("PHASE7_FAIL: " + msg)


func _ready() -> void:
	# 1. ShinbunEditorCache full parsing
	var cache := CacheScr.new()
	var maps: Array[Dictionary] = cache.get_maps()
	_assert(maps.size() == 2, "Expected 2 maps, got %d" % maps.size())
	_assert(String(maps[0]["display_label"]) == "#01 — Square", "Map 1 display_label mismatch: " + String(maps[0]["display_label"]))
	_assert(String(cache.get_map_by_id(2)["scene_path"]) == "res://scenes/maps/Map_02_Keep.tscn", "Map 2 scene_path mismatch")
	var fields: Array[Dictionary] = cache.get_field_maps()
	_assert(fields.size() == 1 and String(fields[0]["display_label"]) == "#01 — Overworld", "Field map label mismatch")
	_assert(cache.get_currency_term() == "Coins", "Currency term mismatch: " + cache.get_currency_term())
	_assert(cache.get_items().has(1) and cache.get_heroes().has(1) and cache.get_classes().has(1) and cache.get_magics().has(1) and cache.get_monsters().has(1), "DB entity dicts incomplete")

	# Flags
	var all_flags: Array[Dictionary] = cache.get_flags()
	_assert(all_flags.size() >= 1, "Expected at least 1 flag in registry")
	var sw5 := cache.get_flag_by_id(5, false)
	_assert(not sw5.is_empty() and int(sw5["id"]) == 5, "Switch #5 lookup failed")
	var sw5_key := String(sw5["key"])
	_assert(not cache.get_flag_by_key(sw5_key).is_empty(), "Flag lookup by key failed")
	var filtered_sw := cache.filter_flags(sw5_key, "switch")
	_assert(filtered_sw.size() == 1, "filter_flags by key & namespace failed")
	var tr_only := cache.filter_flags("", "treasure")
	for tf in tr_only:
		_assert(String(tf["flag_namespace"]) == "treasure", "Treasure filter leaked non-treasure flag")

	# Audio manifest & WAV loading
	var sfx_list: Array[Dictionary] = cache.get_sfx_entries()
	_assert(sfx_list.size() == 2, "Expected 2 SFX entries, got %d" % sfx_list.size())
	var sfx1 := cache.get_sfx_by_id(1)
	_assert(bool(sfx1.get("has_playable", false)), "SFX 1 should be playable")
	var wav_stream := cache.load_audio_stream_for_path(String(sfx1.get("wav_path", "")))
	_assert(wav_stream is AudioStreamWAV, "SFX 1 did not load as AudioStreamWAV")
	_assert(is_equal_approx(cache.get_sfx_pitch_scale(10), 1.0), "Pitch index 10 should be 1.0")
	_assert(cache.get_sfx_pitch_scale(17) > 1.9, "Pitch index 17 (+12 semitones) should be ~2.0")

	var bgm_list: Array[Dictionary] = cache.get_bgm_entries()
	_assert(bgm_list.size() == 2, "Expected 2 BGM entries, got %d" % bgm_list.size())
	_assert(String(cache.get_bgm_by_id(1).get("display_label", "")).contains("120 BPM"), "BGM 1 label missing BPM")

	# Sprite manifest & variants toggle
	var sprites_primary := cache.get_sprite_entries("", false, false)
	var sprites_all := cache.get_sprite_entries("", false, true)
	_assert(sprites_primary.size() == 3, "Expected 3 primary sprites, got %d" % sprites_primary.size())
	_assert(sprites_all.size() == 4, "Expected 4 total sprites with variant, got %d" % sprites_all.size())
	_assert(cache.get_sprite_entries("builtin_char").size() == 1, "Builtin char category count mismatch")
	_assert(cache.get_sprite_entries("custom_char").size() == 1, "Custom char category count mismatch")
	_assert(cache.get_sprite_entries("map_object").size() == 1, "Map object category count mismatch")
	_assert(cache.filter_sprites("pilot", "custom_char").size() == 1, "Sprite search by name failed")
	var found_obj := cache.find_sprite_entry("obj_04.png")
	_assert(not found_obj.is_empty() and String(found_obj["sprite_type"]) == "map_object" and int(found_obj["sprite_id"]) == 4, "find_sprite_entry failed")
	cache.invalidate()
	_assert(cache.get_maps().size() == 2, "Cache reload after invalidate failed")

	# 2. Graceful empty fallback when paths are missing
	var empty_cache := CacheScr.new({
		"db_path": "res://missing/db.tres",
		"flag_registry_path": "res://missing/flags.tres",
		"audio_manifest_path": "res://missing/manifest.json",
		"audio_root_dir": "res://missing_audio",
		"sprites_dir": "res://missing_sprites",
		"maps_dir": "res://missing_maps",
	})
	_assert(empty_cache.get_maps().is_empty(), "Missing DB should yield empty maps")
	_assert(empty_cache.get_flags().is_empty(), "Missing flag registry should yield empty flags")
	_assert(empty_cache.get_sfx_entries().is_empty(), "Missing audio should yield empty SFX")
	_assert(empty_cache.get_bgm_entries().is_empty(), "Missing audio should yield empty BGM")
	_assert(empty_cache.get_sprite_entries().is_empty(), "Missing sprites should yield empty list")
	_assert(empty_cache.load_audio_stream_for_path("res://missing.wav") == null, "Missing wav should return null")

	# 3. Directory-scan fallback without manifests
	var dir_cache := CacheScr.new({
		"audio_manifest_path": "res://missing/manifest.json",
		"audio_root_dir": "res://audio_fallback",
		"sprites_dir": "res://sprites_fallback",
	})
	_assert(dir_cache.get_sfx_entries().size() == 1 and int(dir_cache.get_sfx_entries()[0]["id"]) == 7, "SFX directory fallback failed")
	_assert(dir_cache.get_bgm_entries().size() == 1 and int(dir_cache.get_bgm_entries()[0]["id"]) == 3, "BGM directory fallback failed")
	var fb_sprites_primary := dir_cache.get_sprite_entries("", false, false)
	var fb_sprites_all := dir_cache.get_sprite_entries("", false, true)
	_assert(fb_sprites_primary.size() == 2, "Sprite dir fallback primary count mismatch: %d" % fb_sprites_primary.size())
	_assert(fb_sprites_all.size() == 3, "Sprite dir fallback total count mismatch: %d" % fb_sprites_all.size())

	# 4. EditorAudioPreviewer SFX play/stop/state signals & missing IDs
	var previewer := PreviewerScr.new()
	add_child(previewer)
	var state_events: Array[Dictionary] = []
	previewer.playback_state_changed.connect(func(kind: String, audio_id: int, playing: bool):
		state_events.append({"kind": kind, "id": audio_id, "playing": playing})
	)
	_assert(not previewer.play_sfx(0, 10, cache), "play_sfx(0) should return false")
	_assert(not previewer.play_sfx(999, 10, cache), "play_sfx(missing) should return false")
	_assert(not previewer.play_bgm(999, cache), "play_bgm(missing) should return false")
	var played_ok: bool = previewer.play_sfx(1, 12, cache)
	_assert(played_ok, "play_sfx(1) should return true")
	_assert(previewer.is_playing() and previewer.is_auditioning("sfx", 1), "Previewer state should show sfx 1 playing")
	previewer.stop()
	_assert(not previewer.is_playing() and not previewer.is_auditioning("sfx", 1), "Previewer state should show stopped")
	_assert(state_events.size() >= 2 and bool(state_events[0]["playing"]) and not bool(state_events[state_events.size() - 1]["playing"]), "playback_state_changed signals mismatch")
	previewer.queue_free()

	# 5. EventInspectorDock refresh emits cache_refresh_requested and invalidates shared cache
	var shared := CacheScr.get_shared()
	shared.get_maps()
	var dock := DockScr.new()
	add_child(dock)
	var refreshed: Array[bool] = [false]
	dock.cache_refresh_requested.connect(func(): refreshed[0] = true)
	dock.call("_on_refresh_pressed")
	_assert(refreshed[0], "Dock refresh must emit cache_refresh_requested")
	dock.queue_free()

	# 6. ShinbunInspectorPlugin matching rules (load if EditorInspectorPlugin is available)
	var insp_scr := load("res://addons/shinbun_runtime/editor/ShinbunInspectorPlugin.gd") as Script
	if insp_scr != null:
		var warp := WarpDoorScr.new()
		var chest := TreasureChestScr.new()
		var npc := SimpleNPCScr.new()
		var shop := ShopEventScr.new()
		var inn := InnEventScr.new()
		var savep := SavePointScr.new()
		var ev := ShinbunEventScr.new()
		var pg := EventPageScr.new()
		var ec := EventCondScr.new()
		var ez := EZScr.new()
		var fl := FlagListenerScr.new()
		var pb := PhysicsBridgeScr.new()
		var ch := CutsceneHookScr.new()
		var plain_node := Node.new()
		var sys_db := SystemDbScr.new()
		var item_res := ItemDataScr.new()

		for supported in [warp, chest, npc, shop, inn, savep, ev, pg, ec, ez, fl, pb, ch]:
			_assert(bool(insp_scr.call("is_supported_object", supported)), "Expected supported object: " + str(supported))
		for unsupported in [plain_node, sys_db, item_res, null]:
			_assert(not bool(insp_scr.call("is_supported_object", unsupported)), "Expected unsupported object: " + str(unsupported))

		# Flag & switch classification
		_assert(String(insp_scr.call("classify_property", warp, TYPE_STRING, "set_flag_key").get("kind", "")) == "flag_key", "set_flag_key mismatch")
		_assert(String(insp_scr.call("classify_property", ec, TYPE_STRING, "flag_key").get("kind", "")) == "flag_key", "EventCondition.flag_key mismatch")
		_assert(String(insp_scr.call("classify_property", ch, TYPE_STRING, "set_flag_on_complete").get("kind", "")) == "flag_key", "set_flag_on_complete mismatch")
		var tr_cls: Dictionary = insp_scr.call("classify_property", chest, TYPE_INT, "treasure_switch_id")
		_assert(String(tr_cls.get("kind", "")) == "switch_id" and String(tr_cls.get("namespace", "")) == "treasure", "treasure_switch_id mismatch")
		fl.source_mode = 1
		var fl_sw: Dictionary = insp_scr.call("classify_property", fl, TYPE_INT, "switch_id")
		_assert(String(fl_sw.get("namespace", "")) == "switch", "FlagListener switch namespace mismatch")
		fl.source_mode = 2
		var fl_tr: Dictionary = insp_scr.call("classify_property", fl, TYPE_INT, "switch_id")
		_assert(String(fl_tr.get("namespace", "")) == "treasure", "FlagListener treasure namespace mismatch")

		# Maps & field maps
		_assert(String(insp_scr.call("classify_property", warp, TYPE_INT, "target_map_id").get("kind", "")) == "map_id", "target_map_id mismatch")
		_assert(String(insp_scr.call("classify_property", pb, TYPE_INT, "target_map_id").get("kind", "")) == "map_id", "PhysicsTriggerBridge.target_map_id mismatch")
		_assert(String(insp_scr.call("classify_property", warp, TYPE_INT, "field_id").get("kind", "")) == "field_id", "field_id mismatch")

		# Audio SFX & BGM
		var wsfx: Dictionary = insp_scr.call("classify_property", warp, TYPE_INT, "warp_sfx_id")
		_assert(String(wsfx.get("kind", "")) == "sfx_id" and String(wsfx.get("pitch_property", "")) == "warp_sfx_pitch", "warp_sfx_id mismatch")
		var osfx: Dictionary = insp_scr.call("classify_property", chest, TYPE_INT, "open_sfx_id")
		_assert(String(osfx.get("kind", "")) == "sfx_id" and String(osfx.get("pitch_property", "")) == "open_sfx_pitch", "open_sfx_id mismatch")
		var ssfx: Dictionary = insp_scr.call("classify_property", savep, TYPE_INT, "save_sfx_id")
		_assert(String(ssfx.get("kind", "")) == "sfx_id" and String(ssfx.get("pitch_property", "")) == "save_sfx_pitch", "save_sfx_id mismatch")
		var bbgm: Dictionary = insp_scr.call("classify_property", ez, TYPE_INT, "battle_bgm_id")
		_assert(String(bbgm.get("kind", "")) == "bgm_id" and not bool(bbgm.get("allow_negative_none", true)), "battle_bgm_id mismatch")
		var sbgm: Dictionary = insp_scr.call("classify_property", shop, TYPE_INT, "shop_bgm_id")
		_assert(String(sbgm.get("kind", "")) == "bgm_id" and bool(sbgm.get("allow_negative_none", false)), "shop_bgm_id mismatch")
		var ibgm: Dictionary = insp_scr.call("classify_property", inn, TYPE_INT, "inn_bgm_id")
		_assert(String(ibgm.get("kind", "")) == "bgm_id" and bool(ibgm.get("allow_negative_none", false)), "inn_bgm_id mismatch")

		# Sprite triplets
		var sp_npc: Dictionary = insp_scr.call("classify_property", npc, TYPE_STRING, "sprite_file")
		_assert(String(sp_npc.get("kind", "")) == "sprite" and String(sp_npc.get("type_property", "")) == "sprite_type", "sprite_file mismatch")
		var sp_closed: Dictionary = insp_scr.call("classify_property", chest, TYPE_STRING, "closed_sprite_file")
		_assert(String(sp_closed.get("id_property", "")) == "closed_sprite_id", "closed_sprite_file mismatch")
		var sp_open: Dictionary = insp_scr.call("classify_property", chest, TYPE_STRING, "opened_sprite_file")
		_assert(String(sp_open.get("id_property", "")) == "opened_sprite_id", "opened_sprite_file mismatch")
		var sp_pg: Dictionary = insp_scr.call("classify_property", pg, TYPE_STRING, "sprite_file")
		_assert(String(sp_pg.get("kind", "")) == "sprite", "ShinbunEventPage.sprite_file mismatch")
		_assert((insp_scr.call("classify_property", fl, TYPE_STRING, "sprite_file") as Dictionary).is_empty(), "FlagListener should not match sprite_file")

		# Unmatched properties
		_assert((insp_scr.call("classify_property", warp, TYPE_INT, "transition") as Dictionary).is_empty(), "transition should not match")
		_assert((insp_scr.call("classify_property", npc, TYPE_STRING, "dialogue_lines") as Dictionary).is_empty(), "dialogue_lines should not match")

		for nd in [warp, chest, npc, shop, inn, savep, ev, ez, fl, pb, ch, plain_node]:
			nd.free()
	else:
		_assert(false, "Failed to load ShinbunInspectorPlugin.gd")

	await get_tree().process_frame
	if _failed:
		get_tree().quit(1)
		return
	print("PHASE7_VERIFY_OK")
	get_tree().quit(0)
'''


class TestInspectorPickers(unittest.TestCase):
    def test_runtime_safety_and_plugin_registration(self) -> None:
        for helper_name in ("ShinbunEditorCache.gd", "EditorAudioPreviewer.gd"):
            helper_path = ADDON_DIR / "editor" / helper_name
            self.assertTrue(helper_path.exists(), f"Missing {helper_path}")
            src = helper_path.read_text(encoding="utf-8")
            for forbidden in (
                "EditorInterface",
                "EditorPlugin",
                "EditorInspectorPlugin",
                "EditorProperty",
                "EditorUndoRedoManager",
                "EditorInspector",
                "EditorFileSystem",
            ):
                self.assertNotIn(forbidden, src, f"{helper_name} must not reference {forbidden}")

        insp_path = ADDON_DIR / "editor" / "ShinbunInspectorPlugin.gd"
        self.assertTrue(insp_path.exists(), f"Missing {insp_path}")
        insp_src = insp_path.read_text(encoding="utf-8")
        self.assertIsNone(
            re.search(r"^class_name\s+", insp_src, re.MULTILINE),
            "ShinbunInspectorPlugin.gd must not declare a global class_name",
        )

        spu_src = (ADDON_DIR / "audio" / "SpuBgmPlayer.gd").read_text(encoding="utf-8")
        self.assertTrue(spu_src.startswith("@tool"), "SpuBgmPlayer.gd must start with @tool")

        plugin_src = (ADDON_DIR / "plugin.gd").read_text(encoding="utf-8")
        for token in (
            "add_inspector_plugin(_inspector_plugin)",
            "remove_inspector_plugin(_inspector_plugin)",
            "ShinbunEditorCacheScript.clear_shared()",
            "cache_refresh_requested",
            "resources_reimported",
            "_stop_audio_preview()",
        ):
            self.assertIn(token, plugin_src, f"plugin.gd missing {token}")

    def test_headless_phase7_cache_previewer_and_inspector_rules(self) -> None:
        godot_bin = shutil.which("godot")
        if not godot_bin:
            self.skipTest("godot executable not found in PATH")
        system_json, maps_payloads = _sample_phase7_data()
        with tempfile.TemporaryDirectory() as tmp:
            out_dir = Path(tmp) / "proj"
            emit_godot_project(out_dir, RUNTIME_DIR, system_json, maps_payloads, {})

            # Primary audio assets + manifest.json
            _write_synthetic_wav(out_dir / "audio" / "sfx" / "sfx_001.wav")
            _write_synthetic_wav(out_dir / "audio" / "sfx" / "sfx_002.wav")
            (out_dir / "audio" / "manifest.json").write_text(
                json.dumps(
                    {
                        "pitch_table_semitones": [
                            -17, -16, -14, -12, -10, -9, -7, -5, -4, -2,
                            0, 2, 3, 5, 7, 8, 10, 12, 14, 0, 19, 0, 0, 0,
                        ],
                        "sfx_samples": [
                            {"sfx_id": 1, "duration_sec": 0.12, "wav_file": "sfx/sfx_001.wav"},
                            {"sfx_id": 2, "duration_sec": 0.25, "wav_file": "sfx/sfx_002.wav"},
                        ],
                        "bgm_tracks": [
                            {"bgm_id": 1, "hex_id": "0x01", "bpm": 120.0, "ogg_file": None, "spu_file": "spu/bgm_01.tres"},
                            {"bgm_id": 2, "hex_id": "0x02", "bpm": 140.0, "ogg_file": None, "spu_file": None},
                        ],
                    }
                ),
                encoding="utf-8",
            )

            # Primary sprite assets + manifest.json
            sprites_dir = out_dir / "assets" / "sprites"
            sprites_dir.mkdir(parents=True, exist_ok=True)
            for fname, size in (
                ("char_builtin_01.png", (72, 96)),
                ("char_builtin_01_p1.png", (72, 96)),
                ("char_custom_45_Pilot.png", (72, 96)),
                ("obj_04.png", (24, 24)),
            ):
                Image.new("RGBA", size, (100, 180, 240, 255)).save(sprites_dir / fname)
            (sprites_dir / "manifest.json").write_text(
                json.dumps(
                    {
                        "builtin_characters": {
                            "1": {
                                "sprite_id": 1,
                                "file": "char_builtin_01.png",
                                "variant_files": ["char_builtin_01.png", "char_builtin_01_p1.png"],
                                "width": 72,
                                "height": 96,
                            }
                        },
                        "custom_characters": {
                            "69": {
                                "sprite_id": 69,
                                "name": "Pilot",
                                "file": "char_custom_45_Pilot.png",
                                "width": 72,
                                "height": 96,
                            }
                        },
                        "map_objects": {
                            "4": {
                                "sprite_id": 4,
                                "file": "obj_04.png",
                                "width": 24,
                                "height": 24,
                            }
                        },
                    }
                ),
                encoding="utf-8",
            )

            # Fallback directories without manifests
            _write_synthetic_wav(out_dir / "audio_fallback" / "sfx" / "sfx_007.wav")
            (out_dir / "audio_fallback" / "bgm").mkdir(parents=True, exist_ok=True)
            (out_dir / "audio_fallback" / "bgm" / "bgm_03.ogg").write_bytes(b"OggS")
            fb_spr = out_dir / "sprites_fallback"
            fb_spr.mkdir(parents=True, exist_ok=True)
            Image.new("RGBA", (72, 96), (200, 120, 80, 255)).save(fb_spr / "char_builtin_02.png")
            Image.new("RGBA", (72, 96), (200, 120, 80, 255)).save(fb_spr / "char_builtin_02_p1.png")
            Image.new("RGBA", (24, 24), (80, 200, 120, 255)).save(fb_spr / "obj_09.png")
            Image.new("RGBA", (48, 48), (10, 10, 10, 255)).save(fb_spr / "map_objects_atlas.png")

            verify_gd = out_dir / "_verify_phase7.gd"
            verify_gd.write_text(VERIFY_PHASE7_GD, encoding="utf-8")
            verify_tscn = out_dir / "_verify_phase7.tscn"
            verify_tscn.write_text(
                '[gd_scene load_steps=2 format=3]\n\n'
                '[ext_resource type="Script" path="res://_verify_phase7.gd" id="1_v"]\n\n'
                '[node name="VerifyPhase7" type="Node"]\n'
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
                [godot_bin, "--headless", "--path", str(out_dir), "res://_verify_phase7.tscn", "--quit-after", "300"],
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True,
                timeout=60,
                env=env,
            )
            combined = f"{res.stdout}\n{res.stderr}"
            self.assertEqual(res.returncode, 0, f"Godot verification failed:\n{combined}")
            self.assertIn("PHASE7_VERIFY_OK", res.stdout, f"Missing ok marker:\n{combined}")
            self.assertNotIn("PHASE7_FAIL:", combined, f"Assertion failure detected:\n{combined}")
            self.assertNotIn("SCRIPT ERROR", combined, f"Script error detected:\n{combined}")
            self.assertNotIn("Parse Error", combined, f"Parse error detected:\n{combined}")


if __name__ == "__main__":
    unittest.main()
