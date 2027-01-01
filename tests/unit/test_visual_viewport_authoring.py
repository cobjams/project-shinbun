"""Unit and headless Godot 4.3 tests for Phase 6 visual 2D viewport authoring."""

from __future__ import annotations

import os
import re
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

from PIL import Image

from converter.mcr_transcoder.godot_emitter import emit_godot_project

ROOT = Path(__file__).resolve().parent.parent.parent
RUNTIME_DIR = ROOT / "runtime"
ADDON_DIR = RUNTIME_DIR / "addons" / "shinbun_runtime"


def _sample_phase6_data():
    system_json = {
        "game_title": "Phase 6 Viewport Test",
        "engine": "PS1 RPG Maker (USA) [SLUS-00640]",
        "terminology": {"currency": "Gold"},
        "startup": {"map_id": 1, "x": 1, "y": 1, "facing": 2, "initial_party_hero_ids": [1]},
        "heroes": [{"id": 1, "name": "Hero", "base_stats": {"hp": 50, "mp": 10}}],
        "classes": [{"id": 1, "name": "Fighter", "req_switch_id": 0}],
        "items": [{"id": 1, "name": "Potion", "price": 10}],
        "magics": [],
        "monsters": [{"id": 1, "name": "Slime"}],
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
        # 0: Map WarpDoor -> Map 02: Keep (3, 4)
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
                    "conditions": [],
                    "commands": [
                        {"op": "TELEPORT", "map_id": 2, "x": 3, "y": 4, "transition": 0},
                        {"op": "END"},
                    ],
                }
            ],
        },
        # 1: Field WarpDoor -> Field #1 (Town #0)
        {
            "event_id": 2,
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
                    "trigger_kind": "touch",
                    "trigger_byte": 1,
                    "trigger_dir_mask": 0,
                    "required_item_id": 0,
                    "conditions": [],
                    "commands": [
                        {"op": "TELEPORT", "is_field": True, "field_id": 1, "town_idx": 0, "transition": 0},
                        {"op": "END"},
                    ],
                }
            ],
        },
        # 2: SimpleNPC facing Right (flip_h = true) with synthetic char sprite
        {
            "event_id": 3,
            "x": 6,
            "y": 3,
            "is_treasure": False,
            "is_overlay": False,
            "is_clone": False,
            "master_index": -1,
            "pages": [
                {
                    "page_index": 0,
                    "sprite_type": "builtin_char",
                    "sprite_id": 1,
                    "sprite_file": "test_char.png",
                    "initial_facing": 1,
                    "move_type": 0,
                    "fixed_facing": False,
                    "is_ghost": False,
                    "trigger_kind": "check",
                    "trigger_byte": 2,
                    "trigger_dir_mask": 0,
                    "required_item_id": 0,
                    "conditions": [],
                    "commands": [
                        {"op": "MESSAGE", "style": 0, "lines": ["Hello traveler."]},
                        {"op": "END"},
                    ],
                }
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
            "intro": [],
            "events": events_m1,
            "encounter_zones": [],
        },
        2: {
            "map_id": 2,
            "name": "Keep",
            "width": 12,
            "height": 10,
            "layer1": [[0] * 12 for _ in range(10)],
            "layer2": [[-1] * 12 for _ in range(10)],
            "layer2_above": [[0] * 12 for _ in range(10)],
            "intro": [],
            "events": [],
            "encounter_zones": [],
        },
    }
    return system_json, maps_payloads


VERIFY_PHASE6_GD = '''extends Node

var _failed: bool = false

func _assert(cond: bool, msg: String) -> void:
	if not cond:
		push_error("PHASE6_FAIL: " + msg)
		_failed = true

func _ready() -> void:
	var SpriteHelper := preload("res://addons/shinbun_runtime/editor/SpritePreviewHelper.gd")
	var OverlayHelper := preload("res://addons/shinbun_runtime/editor/ViewportOverlayHelper.gd")
	var EventPageRes := preload("res://addons/shinbun_runtime/resources/ShinbunEventPage.gd")
	var ShinbunEventScr := preload("res://addons/shinbun_runtime/nodes/ShinbunEvent.gd")
	var SimpleNPCScr := preload("res://addons/shinbun_runtime/scenes/events/SimpleNPC.gd")
	var TreasureChestScr := preload("res://addons/shinbun_runtime/scenes/events/TreasureChest.gd")
	var WarpDoorScr := preload("res://addons/shinbun_runtime/scenes/events/WarpDoor.gd")
	var DockScr := preload("res://addons/shinbun_runtime/editor/EventInspectorDock.gd")

	# 0. Runtime safety check
	_assert(not Engine.is_editor_hint(), "Running in non-editor runtime mode")

	# 1. SpritePreviewHelper path resolution & char facing math
	_assert(SpriteHelper.resolve_sprite_path("") == "", "Empty sprite path resolves empty")
	_assert(SpriteHelper.resolve_sprite_path("hero.png") == "res://assets/sprites/hero.png", "Relative sprite path prefixed")
	_assert(SpriteHelper.resolve_sprite_path("res://custom/a.png") == "res://custom/a.png", "res:// sprite path preserved")
	_assert(SpriteHelper.resolve_sprite_path("user://mod/a.png") == "user://mod/a.png", "user:// sprite path preserved")

	var f_up: Dictionary = SpriteHelper.compute_char_src_rect_and_flip(0)
	var f_right: Dictionary = SpriteHelper.compute_char_src_rect_and_flip(1)
	var f_down: Dictionary = SpriteHelper.compute_char_src_rect_and_flip(2)
	var f_left: Dictionary = SpriteHelper.compute_char_src_rect_and_flip(3)
	_assert((f_up["src_rect"] as Rect2) == Rect2(24.0, 64.0, 24.0, 32.0) and not bool(f_up["flip_h"]), "Facing Up rect/flip")
	_assert((f_right["src_rect"] as Rect2) == Rect2(24.0, 32.0, 24.0, 32.0) and bool(f_right["flip_h"]), "Facing Right rect/flip")
	_assert((f_down["src_rect"] as Rect2) == Rect2(24.0, 0.0, 24.0, 32.0) and not bool(f_down["flip_h"]), "Facing Down rect/flip")
	_assert((f_left["src_rect"] as Rect2) == Rect2(24.0, 32.0, 24.0, 32.0) and not bool(f_left["flip_h"]), "Facing Left rect/flip")

	# 2. SpritePreviewHelper texture loading, caching, offsets, ghost alpha, missing texture, inspector texture
	var cached_tex_a: Texture2D = SpriteHelper.load_sprite_texture("test_char.png")
	var cached_tex_b: Texture2D = SpriteHelper.load_sprite_texture("test_char.png")
	_assert(cached_tex_a != null and cached_tex_a == cached_tex_b, "SpritePreviewHelper caches loaded Texture2D strongly")
	var char_prev: Dictionary = SpriteHelper.resolve_preview_data("builtin_char", "test_char.png", 1, 1, false)
	_assert(bool(char_prev["valid"]), "Char preview valid for test_char.png")
	_assert((char_prev["src_rect"] as Rect2) == Rect2(24.0, 32.0, 24.0, 32.0), "Char preview src_rect")
	_assert((char_prev["dest_rect"] as Rect2) == Rect2(0.0, -8.0, 24.0, 32.0), "Char preview dest_rect offset (0, -8)")
	_assert(bool(char_prev["flip_h"]), "Char preview flip_h true for facing Right")
	_assert((char_prev["modulate"] as Color) == Color.WHITE, "Non-ghost modulate white")
	var insp_char_tex := SpriteHelper.make_inspector_texture(char_prev)
	_assert(insp_char_tex is AtlasTexture, "Inspector char preview is AtlasTexture")
	if insp_char_tex is AtlasTexture:
		_assert((insp_char_tex as AtlasTexture).region == Rect2(24.0, 32.0, 24.0, 32.0), "AtlasTexture region matches")

	var ghost_prev: Dictionary = SpriteHelper.resolve_preview_data("builtin_char", "test_char.png", 2, 1, true)
	_assert(absf((ghost_prev["modulate"] as Color).a - 0.55) < 0.01, "Ghost alpha 0.55")

	var obj_prev: Dictionary = SpriteHelper.resolve_preview_data("map_object", "test_obj_tall.png", 0, 5, false)
	_assert(bool(obj_prev["valid"]), "Tall map_object preview valid")
	_assert((obj_prev["src_rect"] as Rect2) == Rect2(0.0, 0.0, 24.0, 48.0), "Tall map_object src_rect 24x48")
	_assert((obj_prev["dest_rect"] as Rect2) == Rect2(0.0, -24.0, 24.0, 48.0), "Tall map_object dest_rect offset (0, -24)")
	_assert(not bool(obj_prev["flip_h"]), "map_object flip_h false")
	var insp_obj_tex := SpriteHelper.make_inspector_texture(obj_prev)
	_assert(insp_obj_tex != null and not (insp_obj_tex is AtlasTexture), "Inspector map_object texture is raw Texture2D")

	var missing_prev: Dictionary = SpriteHelper.resolve_preview_data("builtin_char", "does_not_exist_xyz.png", 2, 0, false)
	_assert(not bool(missing_prev["valid"]), "Missing texture returns valid=false")
	_assert(SpriteHelper.make_inspector_texture(missing_prev) == null, "Missing preview inspector texture is null")

	var none_prev: Dictionary = SpriteHelper.resolve_preview_data("none", "test_char.png", 2, 0, false)
	_assert(not bool(none_prev["valid"]), "sprite_type=none returns valid=false")

	# 3. ShinbunEvent preview page selection & runtime safety
	var npc := SimpleNPCScr.new()
	npc.sprite_type = "builtin_char"
	npc.sprite_file = "test_char.png"
	npc.initial_facing = 3
	add_child(npc)
	var npc_prev: Dictionary = npc.resolve_editor_sprite_preview()
	_assert(bool(npc_prev["valid"]) and not bool(npc_prev["flip_h"]), "SimpleNPC resolves valid preview")
	npc.sprite_type = "none"
	_assert(not bool(npc.resolve_editor_sprite_preview()["valid"]), "SimpleNPC with none resolves invalid")
	npc.queue_free()

	var chest := TreasureChestScr.new()
	chest.opened_sprite_type = "map_object"
	chest.opened_sprite_file = "test_obj_tall.png"
	chest.closed_sprite_type = "builtin_char"
	chest.closed_sprite_file = "test_char.png"
	chest.closed_facing = 2
	add_child(chest)
	var chest_pg: Dictionary = chest.get_editor_preview_page_dict()
	_assert(String(chest_pg.get("sprite_file", "")) == "test_char.png", "TreasureChest prefers closed base page sprite")
	chest.queue_free()

	var mp_ev := ShinbunEventScr.new()
	var p0 := EventPageRes.new()
	p0.page_index = 0
	p0.sprite_type = "map_object"
	p0.sprite_file = "test_obj_tall.png"
	var p1 := EventPageRes.new()
	p1.page_index = 1
	p1.sprite_type = "none"
	p1.sprite_file = ""
	mp_ev.pages = [p0, p1]
	add_child(mp_ev)
	_assert(String(mp_ev.get_editor_preview_page_dict().get("sprite_file", "")) == "test_obj_tall.png", "Multi-page falls back to earlier visible page when base is none")
	p1.sprite_type = "builtin_char"
	p1.sprite_file = "test_char.png"
	_assert(String(mp_ev.get_editor_preview_page_dict().get("sprite_file", "")) == "test_char.png", "Multi-page prefers base page when visible")
	_assert(not p0.changed.is_connected(mp_ev._on_page_resource_changed), "Runtime mode skips editor page signal connections")
	mp_ev.queue_free()

	# 4. ViewportOverlayHelper EncounterZone2D handles & hit-testing
	var H = OverlayHelper.HandleId
	var handles: Dictionary = OverlayHelper.get_zone_handle_local_positions(Vector2i(3, 2), 24)
	_assert(handles[H.TOP_LEFT] == Vector2(0.0, 0.0), "Handle TOP_LEFT")
	_assert(handles[H.TOP] == Vector2(36.0, 0.0), "Handle TOP")
	_assert(handles[H.TOP_RIGHT] == Vector2(72.0, 0.0), "Handle TOP_RIGHT")
	_assert(handles[H.RIGHT] == Vector2(72.0, 24.0), "Handle RIGHT")
	_assert(handles[H.BOTTOM_RIGHT] == Vector2(72.0, 48.0), "Handle BOTTOM_RIGHT")
	_assert(handles[H.BOTTOM] == Vector2(36.0, 48.0), "Handle BOTTOM")
	_assert(handles[H.BOTTOM_LEFT] == Vector2(0.0, 48.0), "Handle BOTTOM_LEFT")
	_assert(handles[H.LEFT] == Vector2(0.0, 24.0), "Handle LEFT")

	var id_xform := Transform2D.IDENTITY
	_assert(OverlayHelper.hit_test_zone_handles(Vector2i(3, 2), 24, id_xform, Vector2(72.0, 48.0)) == H.BOTTOM_RIGHT, "Hit BOTTOM_RIGHT")
	_assert(OverlayHelper.hit_test_zone_handles(Vector2i(3, 2), 24, id_xform, Vector2(36.0, 0.0)) == H.TOP, "Hit TOP edge")
	_assert(OverlayHelper.hit_test_zone_handles(Vector2i(3, 2), 24, id_xform, Vector2(500.0, 500.0)) == H.NONE, "Miss outside radius")
	# 1x1 zone corner priority (between TOP_LEFT (0,0) and TOP (12,0), within radius 9 of corner)
	_assert(OverlayHelper.hit_test_zone_handles(Vector2i(1, 1), 24, id_xform, Vector2(6.0, 0.0), 9.0) == H.TOP_LEFT, "1x1 zone prioritizes corner over edge")

	# 5. Resize math across all 8 handles
	var sp := Vector2(48.0, 48.0)
	var st := Vector2i(3, 2) # tiles [2..5) x [2..4), right=120, bottom=96
	var r_br: Dictionary = OverlayHelper.compute_resized_zone(sp, st, 24, H.BOTTOM_RIGHT, Vector2(168.0, 120.0))
	_assert(r_br["position"] == Vector2(48.0, 48.0) and r_br["zone_tiles"] == Vector2i(5, 3), "BOTTOM_RIGHT grow")
	var r_br_shrink: Dictionary = OverlayHelper.compute_resized_zone(sp, st, 24, H.BOTTOM_RIGHT, Vector2(96.0, 72.0))
	_assert(r_br_shrink["position"] == Vector2(48.0, 48.0) and r_br_shrink["zone_tiles"] == Vector2i(2, 1), "BOTTOM_RIGHT shrink")
	var r_br_clamp: Dictionary = OverlayHelper.compute_resized_zone(sp, st, 24, H.BOTTOM_RIGHT, Vector2(-100.0, -100.0))
	_assert(r_br_clamp["position"] == Vector2(48.0, 48.0) and r_br_clamp["zone_tiles"] == Vector2i(1, 1), "BOTTOM_RIGHT clamp min 1x1")

	var r_tl_neg: Dictionary = OverlayHelper.compute_resized_zone(sp, st, 24, H.TOP_LEFT, Vector2(-24.0, -48.0))
	_assert(r_tl_neg["position"] == Vector2(-24.0, -48.0) and r_tl_neg["zone_tiles"] == Vector2i(6, 6), "TOP_LEFT negative coordinates")
	var r_tl_clamp: Dictionary = OverlayHelper.compute_resized_zone(sp, st, 24, H.TOP_LEFT, Vector2(300.0, 300.0))
	_assert(r_tl_clamp["position"] == Vector2(96.0, 72.0) and r_tl_clamp["zone_tiles"] == Vector2i(1, 1), "TOP_LEFT past opposite edge clamps 1x1 anchored at right/bottom")

	var r_tr: Dictionary = OverlayHelper.compute_resized_zone(sp, st, 24, H.TOP_RIGHT, Vector2(144.0, 24.0))
	_assert(r_tr["position"] == Vector2(48.0, 24.0) and r_tr["zone_tiles"] == Vector2i(4, 3), "TOP_RIGHT resize")
	var r_bl: Dictionary = OverlayHelper.compute_resized_zone(sp, st, 24, H.BOTTOM_LEFT, Vector2(24.0, 120.0))
	_assert(r_bl["position"] == Vector2(24.0, 48.0) and r_bl["zone_tiles"] == Vector2i(4, 3), "BOTTOM_LEFT resize")
	var r_l: Dictionary = OverlayHelper.compute_resized_zone(sp, st, 24, H.LEFT, Vector2(24.0, 999.0))
	_assert(r_l["position"] == Vector2(24.0, 48.0) and r_l["zone_tiles"] == Vector2i(4, 2), "LEFT single-axis")
	var r_r: Dictionary = OverlayHelper.compute_resized_zone(sp, st, 24, H.RIGHT, Vector2(144.0, 999.0))
	_assert(r_r["position"] == Vector2(48.0, 48.0) and r_r["zone_tiles"] == Vector2i(4, 2), "RIGHT single-axis")
	var r_t: Dictionary = OverlayHelper.compute_resized_zone(sp, st, 24, H.TOP, Vector2(999.0, 24.0))
	_assert(r_t["position"] == Vector2(48.0, 24.0) and r_t["zone_tiles"] == Vector2i(3, 3), "TOP single-axis")
	var r_b: Dictionary = OverlayHelper.compute_resized_zone(sp, st, 24, H.BOTTOM, Vector2(999.0, 120.0))
	_assert(r_b["position"] == Vector2(48.0, 48.0) and r_b["zone_tiles"] == Vector2i(3, 3), "BOTTOM single-axis")

	# 6. WarpDoor target resolution (map, missing DB entry, named & unnamed field)
	var w_map := WarpDoorScr.new()
	w_map.is_field_warp = false
	w_map.target_map_id = 2
	w_map.target_tile = Vector2i(3, 4)
	var t_map: Dictionary = OverlayHelper.resolve_warp_target(w_map)
	_assert(String(t_map["callout_text"]) == "→ Map 02: Keep (3, 4)", "Map warp callout: " + String(t_map["callout_text"]))
	_assert(String(t_map["scene_path"]) == "res://scenes/maps/Map_02_Keep.tscn", "Map warp scene_path: " + String(t_map["scene_path"]))
	_assert(bool(t_map["can_jump"]), "Map warp can_jump true")

	w_map.target_map_id = 99
	w_map.target_tile = Vector2i(1, 2)
	var t_miss: Dictionary = OverlayHelper.resolve_warp_target(w_map)
	_assert(String(t_miss["callout_text"]) == "→ Map 99 (1, 2)", "Missing DB map warp fallback: " + String(t_miss["callout_text"]))
	_assert(not bool(t_miss["can_jump"]), "Missing DB map warp can_jump false")

	var w_field := WarpDoorScr.new()
	w_field.is_field_warp = true
	w_field.field_id = 1
	w_field.town_idx = 0
	var t_field: Dictionary = OverlayHelper.resolve_warp_target(w_field)
	_assert(String(t_field["callout_text"]) == "→ Field #1: Overworld (Town #0)", "Named field warp callout: " + String(t_field["callout_text"]))
	_assert(not bool(t_field["can_jump"]), "Field warp can_jump false")

	w_field.field_id = 2
	w_field.town_idx = 3
	var t_field_un: Dictionary = OverlayHelper.resolve_warp_target(w_field)
	_assert(String(t_field_un["callout_text"]) == "→ Field #2 (Town #3)", "Unnamed field warp callout: " + String(t_field_un["callout_text"]))
	w_map.free()
	w_field.free()

	# 7. EventInspectorDock integration: Jump to Target Map button & SpritePreviewHelper
	var map_scene := ResourceLoader.load("res://scenes/maps/Map_01_Square.tscn") as PackedScene
	var map_node := map_scene.instantiate() as Node2D
	add_child(map_node)

	var dock := DockScr.new()
	add_child(dock)
	var jumped_paths: Array[String] = []
	dock.connect("open_scene_requested", func(path: String): jumped_paths.append(path))

	var jump_btn: Button = dock.get("_jump_map_btn") as Button
	var spr_rect: TextureRect = dock.get("_sprite_preview") as TextureRect
	_assert(jump_btn != null and spr_rect != null, "Dock exposes _jump_map_btn and _sprite_preview")

	# Event 0: Map WarpDoor
	dock.call("inspect_context", map_node, 0, false)
	_assert(jump_btn.visible and not jump_btn.disabled, "Map WarpDoor shows enabled Jump to Target Map button")
	jump_btn.pressed.emit()
	_assert(jumped_paths.size() == 1 and jumped_paths[0] == "res://scenes/maps/Map_02_Keep.tscn", "Jump button emitted open_scene_requested with Map_02_Keep.tscn")

	# Event 1: Field WarpDoor
	dock.call("inspect_context", map_node, 1, false)
	_assert(jump_btn.visible and jump_btn.disabled, "Field WarpDoor shows disabled Jump to Target Map button")

	# Event 2: SimpleNPC facing Right with test_char.png
	dock.call("inspect_context", map_node, 2, false)
	_assert(not jump_btn.visible, "SimpleNPC hides Jump to Target Map button")
	_assert(spr_rect.texture is AtlasTexture, "SimpleNPC sprite preview uses AtlasTexture")
	if spr_rect.texture is AtlasTexture:
		_assert((spr_rect.texture as AtlasTexture).region == Rect2(24.0, 32.0, 24.0, 32.0), "SimpleNPC sprite preview region matches facing Right")
	_assert(spr_rect.flip_h, "SimpleNPC sprite preview flip_h true for facing Right")

	dock.queue_free()
	map_node.queue_free()
	await get_tree().process_frame

	if _failed:
		get_tree().quit(1)
		return
	print("PHASE6_VERIFY_OK")
	get_tree().quit(0)
'''


class TestVisualViewportAuthoring(unittest.TestCase):
    def test_helper_runtime_safety_and_plugin_hooks(self) -> None:
        for helper_name in ("SpritePreviewHelper.gd", "ViewportOverlayHelper.gd"):
            helper_path = ADDON_DIR / "editor" / helper_name
            self.assertTrue(helper_path.exists(), f"Missing {helper_path}")
            src = helper_path.read_text(encoding="utf-8")
            for forbidden in ("EditorInterface", "EditorPlugin", "EditorUndoRedoManager", "EditorInspector"):
                self.assertNotIn(forbidden, src, f"{helper_name} must not reference {forbidden}")

        plugin_src = (ADDON_DIR / "plugin.gd").read_text(encoding="utf-8")
        for token in (
            "func _handles(",
            "func _edit(",
            "func _make_visible(",
            "func _forward_canvas_draw_over_viewport(",
            "func _forward_canvas_gui_input(",
            "get_undo_redo()",
            "open_scene_from_path(",
            "property_edited.disconnect(",
            "open_scene_requested.disconnect(",
            "_cancel_zone_drag()",
            "func _redraw_open_scene_events()",
        ):
            self.assertIn(token, plugin_src, f"plugin.gd missing {token}")

        ev_src = (ADDON_DIR / "nodes" / "ShinbunEvent.gd").read_text(encoding="utf-8")
        m = re.search(r"func _draw\(\) -> void:\n\tif not Engine\.is_editor_hint\(\):\n\t\treturn", ev_src)
        self.assertIsNotNone(m, "ShinbunEvent._draw() must return immediately when not Engine.is_editor_hint()")
        self.assertIn("var _editor_preview_texture: Texture2D = null", ev_src)
        self.assertIn("func _enter_tree() -> void:", ev_src)

    def test_headless_phase6_viewport_helpers_and_dock(self) -> None:
        godot_bin = shutil.which("godot")
        if not godot_bin:
            self.skipTest("godot executable not found in PATH")
        system_json, maps_payloads = _sample_phase6_data()
        with tempfile.TemporaryDirectory() as tmp:
            out_dir = Path(tmp) / "proj"
            emit_godot_project(out_dir, RUNTIME_DIR, system_json, maps_payloads, {})

            sprites_dir = out_dir / "assets" / "sprites"
            sprites_dir.mkdir(parents=True, exist_ok=True)
            Image.new("RGBA", (72, 96), (120, 180, 240, 255)).save(sprites_dir / "test_char.png")
            Image.new("RGBA", (24, 48), (240, 160, 80, 255)).save(sprites_dir / "test_obj_tall.png")

            verify_gd = out_dir / "_verify_phase6.gd"
            verify_gd.write_text(VERIFY_PHASE6_GD, encoding="utf-8")
            verify_tscn = out_dir / "_verify_phase6.tscn"
            verify_tscn.write_text(
                '[gd_scene load_steps=2 format=3]\n\n'
                '[ext_resource type="Script" path="res://_verify_phase6.gd" id="1_v"]\n\n'
                '[node name="VerifyPhase6" type="Node"]\n'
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
                [godot_bin, "--headless", "--path", str(out_dir), "res://_verify_phase6.tscn", "--quit-after", "300"],
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True,
                timeout=60,
                env=env,
            )
            combined = f"{res.stdout}\n{res.stderr}"
            self.assertEqual(res.returncode, 0, f"Godot verification failed:\n{combined}")
            self.assertIn("PHASE6_VERIFY_OK", res.stdout, f"Missing ok marker:\n{combined}")
            self.assertNotIn("PHASE6_FAIL:", combined, f"Assertion failure detected:\n{combined}")
            self.assertNotIn("SCRIPT ERROR", combined, f"Script error detected:\n{combined}")
            self.assertNotIn("Parse Error", combined, f"Parse error detected:\n{combined}")


if __name__ == "__main__":
    unittest.main()
