"""Unit and headless Godot 4.3 tests for Phase 2 typed database resources and EncounterZone2D."""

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


def _sample_phase2_data():
    system_json = {
        "game_title": "Typed DB Test RPG",
        "engine": "PS1 RPG Maker (USA) [SLUS-00640]",
        "terminology": {"currency": "Gold"},
        "startup": {"map_id": 1, "x": 1, "y": 1, "facing": 2, "initial_party_hero_ids": [1]},
        "heroes": [
            {
                "id": 1,
                "physical_index": 1,
                "name": "Knight",
                "sprite_id": 1,
                "sprite_file": "char_builtin_01.png",
                "palette_var": 0,
                "initial_level": 3,
                "class_id": 1,
                "class_name": "Vanguard",
                "base_stats": {"str": 16, "def": 14, "sta": 42, "hp": 42, "int": 10, "mp": 10, "agi": 8, "luck": 5, "mdef": 7},
                "growth": [2, 2, 4, 1, 1, 1, 1],
                "initial_equip_ids": [0, 0, 1, 0, 0, 0],
                "initial_equip_slots": {"head": 0, "body": 0, "rhand": 1, "lhand": 0, "acc1": 0, "acc2": 0},
                "initial_equip_names": ["Potion"],
                "initial_magic_ids": [1],
                "learn_table": [{"magic_id": 1, "magic_name": "Spark", "level": 1}],
            }
        ],
        "classes": [
            {
                "id": 1,
                "physical_index": 1,
                "name": "Vanguard",
                "ability_id": 1,
                "stat_mods": [1, 1, 2, 0, 0, 0, 0],
                "s_atk_learns": [1],
                "s_atk_learns_by_lv": [1, 0, 0, 0, 0, 0, 0, 0],
                "req_level": 1,
                "req_stats": [0] * 7,
                "req_item_id": 0,
                "req_prev_skill_id": 0,
                "req_switch_id": 0,
                "eligible_hero_mask": 1,
                "raw_params": [1, 2, 3],
            }
        ],
        "items": [
            {
                "id": 1,
                "physical_index": 1,
                "name": "Potion",
                "slot_kind": "consumable",
                "price": 25,
                "power": 30,
                "item_type": 10,
                "sub_type": 1,
                "type": 0x2A,
                "break_rate_idx": 2,
                "break_rate_pct": 5,
                "equip_mask": 0,
                "can_sell": True,
                "can_drop": True,
                "show_stats": False,
                "cursed": False,
                "attack_hits": 1,
                "attack_range": 0,
                "magic_class": 0,
                "attached_magic_id": 1,
                "raw_params": [4, 5, 6],
            },
            {
                "id": 2,
                "physical_index": 2,
                "name": "Potion",  # duplicate name tests collision safety
                "slot_kind": "consumable",
                "price": 60,
                "power": 75,
                "item_type": 10,
                "sub_type": 1,
                "type": 10,
                "break_rate_idx": 0,
                "break_rate_pct": 0,
                "equip_mask": 0,
                "can_sell": True,
                "can_drop": True,
                "show_stats": False,
                "cursed": False,
                "attack_hits": 1,
                "attack_range": 0,
                "magic_class": 0,
                "attached_magic_id": 0,
                "raw_params": [],
            },
        ],
        "magics": [
            {
                "id": 1,
                "physical_index": 1,
                "name": "Spark",
                "magic_mode": "attack",
                "mp_cost": 4,
                "power": 18,
                "effect_id": 1,
                "effect_name": "attack",
                "effect_type": 5,
                "target_flags": 6,
                "range": 2,
                "magic_class": 1,
                "element": 1,
                "is_special_attack": True,
                "is_heal": False,
                "is_satk": True,
                "verb_id": 0,
                "verb_template": "Cast %s!",
                "anim_stages": [{"fx": 1, "frames": 6}],
                "anim_stages_hex": "0106",
                "raw_params": [7, 8, 9],
            }
        ],
        "monsters": [
            {
                "id": 1,
                "physical_index": 1,
                "name": "Slime",
                "gfx_id": 1,
                "sprite_file": "",
                "palette_idx": 0,
                "width": 48,
                "height": 48,
                "is_extra_large": False,
                "is_custom": False,
                "is_empty": False,
                "reverse_180": False,
                "attack_sub_type": 10,
                "hp": 20,
                "mp": 0,
                "atk": 6,
                "def": 2,
                "agi": 4,
                "mdef": 1,
                "magic_class": 0,
                "magic_resist": [0, 50, 100, 0],
                "exp": 12,
                "gold": 15,
                "drop_item_id": 1,
                "drop_item_name": "Potion",
                "drop_rate_idx": 3,
                "drop_rate_pct": 25,
                "abilities_mask": 0x12,
                "actions_per_turn": 2,
                "no_crit": False,
                "crit_up": True,
                "miss_half": False,
                "magic_2x": False,
                "auto_ai": False,
                "actions": [1, 0, 0, 0, 0, 0, 0, 0],
                "action_probs": [100, 0, 0, 0, 0, 0, 0, 0],
                "action_entries": [{"action_id": 1, "prob": 100}],
            },
            {
                "id": 2,
                "physical_index": 2,
                "name": "Beetle",
                "gfx_id": 2,
                "sprite_file": "",
                "palette_idx": 0,
                "width": 64,
                "height": 64,
                "is_extra_large": False,
                "is_custom": False,
                "is_empty": False,
                "reverse_180": False,
                "attack_sub_type": 10,
                "hp": 35,
                "mp": 5,
                "atk": 9,
                "def": 5,
                "agi": 3,
                "mdef": 3,
                "magic_class": 1,
                "magic_resist": [0, 0, 0, 0],
                "exp": 22,
                "gold": 30,
                "drop_item_id": 0,
                "drop_item_name": "None",
                "drop_rate_idx": 0,
                "drop_rate_pct": 0,
                "abilities_mask": 0,
                "actions_per_turn": 1,
                "no_crit": False,
                "crit_up": False,
                "miss_half": False,
                "magic_2x": False,
                "auto_ai": False,
                "actions": [],
                "action_probs": [],
                "action_entries": [],
            },
        ],
        "encounter_zones": [
            {
                "sys_index": 1,
                "map_name": "Meadow",
                "battle_bgm_id": 7,
                "zones": [
                    {
                        "x": 2,
                        "y": 3,
                        "w": 4,
                        "h": 3,
                        "is_auto": False,
                        "monster_ids": [1, 2],
                        "monster_names": ["Slime", "Beetle"],
                        "enabled": True,
                        "prob_level": 5,
                    },
                    {
                        "x": 0,
                        "y": 0,
                        "w": 1,
                        "h": 1,
                        "is_auto": True,
                        "monster_ids": [2],
                        "monster_names": ["Beetle"],
                        "enabled": True,
                        "prob_level": 2,
                    },
                ],
            }
        ],
        "map_directory": [
            {"map_id": 1, "sys_index": 1, "name": "Meadow", "width": 12, "height": 10},
        ],
    }

    maps_payloads = {
        1: {
            "map_id": 1,
            "sys_index": 1,
            "name": "Meadow",
            "width": 12,
            "height": 10,
            "bgm_id": 1,
            "layer1": [[0] * 12 for _ in range(10)],
            "layer2": [[-1] * 12 for _ in range(10)],
            "layer2_above": [[0] * 12 for _ in range(10)],
            "encounter_zone": system_json["encounter_zones"][0],
            "intro_event": [],
            "events": [],
        }
    }
    return system_json, maps_payloads


VERIFY_PHASE2_GD = r'''extends Node

var _failed: bool = false

func _ready() -> void:
	call_deferred("_run")

func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_failed = true
		printerr("PHASE2_FAIL: " + msg)

func _run() -> void:
	await get_tree().process_frame
	_assert(GameRegistry.load_system_database("res://resources/system_database.tres"), "load_system_database succeeded")

	# 1. Typed resource instances and lossless to_dict() round-trip
	var hero_res: Resource = GameRegistry.get_hero_resource(1)
	var cls_res: Resource = GameRegistry.get_class_resource(1)
	var item_res: Resource = GameRegistry.get_item_resource(1)
	var item2_res: Resource = GameRegistry.get_item_resource(2)
	var mag_res: Resource = GameRegistry.get_magic_resource(1)
	var mon_res: Resource = GameRegistry.get_monster_resource(1)
	_assert(hero_res != null and hero_res is HeroData, "hero_res is HeroData")
	_assert(cls_res != null and cls_res is ClassData, "cls_res is ClassData")
	_assert(item_res != null and item_res is ItemData, "item_res is ItemData")
	_assert(item2_res != null and item2_res is ItemData, "item2_res is ItemData (duplicate name preserved)")
	_assert(mag_res != null and mag_res is MagicData, "mag_res is MagicData")
	_assert(mon_res != null and mon_res is MonsterData, "mon_res is MonsterData")

	var hd: Dictionary = GameRegistry.heroes_by_id.get(1, {})
	var id1: Dictionary = GameRegistry.items_by_id.get(1, {})
	var mgd: Dictionary = GameRegistry.magics_by_id.get(1, {})
	var mnd: Dictionary = GameRegistry.monsters_by_id.get(1, {})
	_assert(String(hd.get("class_name", "")) == "Vanguard", "HeroData to_dict preserves class_name")
	_assert(int((hd.get("base_stats", {}) as Dictionary).get("str", 0)) == 16, "HeroData preserves base_stats")
	_assert((hd.get("learn_table", []) as Array).size() == 1, "HeroData preserves learn_table")
	_assert(int(id1.get("type", 0)) == 0x2A, "ItemData to_dict preserves raw type byte")
	_assert(int(mgd.get("range", 0)) == 2, "MagicData to_dict preserves range")
	_assert((mgd.get("anim_stages", []) as Array).size() == 1, "MagicData preserves anim_stages")
	_assert(int(mnd.get("exp", 0)) == 12, "MonsterData to_dict preserves exp")
	_assert((mnd.get("magic_resist", []) as Array)[2] == 100, "MonsterData preserves magic_resist")
	_assert((mnd.get("action_entries", []) as Array).size() == 1, "MonsterData preserves action_entries")

	# 2. EventInspectorDock reads typed resources cleanly
	var dock_scr := ResourceLoader.load("res://addons/shinbun_runtime/editor/EventInspectorDock.gd") as GDScript
	var dock: Control = dock_scr.new() as Control
	dock.call("_ensure_db_loaded", true)
	var items_map: Dictionary = dock.get("_items_by_id")
	var heroes_map: Dictionary = dock.get("_heroes_by_id")
	var monsters_map: Dictionary = dock.get("_monsters_by_id")
	_assert(String(items_map.get(1, "")) == "Potion", "EventInspectorDock resolved ItemData name")
	_assert(String(heroes_map.get(1, "")) == "Knight", "EventInspectorDock resolved HeroData name")
	_assert(String(monsters_map.get(1, "")) == "Slime", "EventInspectorDock resolved MonsterData name")
	dock.free()

	# 3. Map scene visual EncounterZone2D nodes
	var map_ps := ResourceLoader.load("res://scenes/maps/Map_01_Meadow.tscn") as PackedScene
	_assert(map_ps != null, "Map_01_Meadow.tscn loaded")
	var map_inst: Node2D = map_ps.instantiate() as Node2D
	_assert(map_inst != null, "Map_01_Meadow instantiated")
	add_child(map_inst)
	var ez_root := map_inst.get_node_or_null("EncounterZones")
	_assert(ez_root != null, "EncounterZones container exists on map")
	var z0 := ez_root.get_node_or_null("EncounterZone_00") as Node2D
	var z1 := ez_root.get_node_or_null("EncounterZone_01") as Node2D
	_assert(z0 != null and z0 is EncounterZone2D, "EncounterZone_00 is EncounterZone2D")
	_assert(z1 != null and z1 is EncounterZone2D, "EncounterZone_01 is EncounterZone2D")
	_assert(bool(z0.call("contains_tile", Vector2i(2, 3))), "z0 contains origin tile (2,3)")
	_assert(bool(z0.call("contains_tile", Vector2i(5, 5))), "z0 contains far corner (5,5)")
	_assert(not bool(z0.call("contains_tile", Vector2i(6, 3))), "z0 excludes tile (6,3)")
	_assert(bool(z1.call("contains_tile", Vector2i(9, 9))), "z1 is_auto covers whole map")

	var z0_mids: Array = z0.call("get_resolved_monster_ids")
	_assert(z0_mids.size() == 2 and int(z0_mids[0]) == 1 and int(z0_mids[1]) == 2, "z0 resolved MonsterData resource IDs")

	# Dragging z0 shifts tile bounds dynamically
	z0.position = Vector2(144.0, 24.0) # tile (6, 1)
	_assert(not bool(z0.call("contains_tile", Vector2i(2, 3))), "Dragging z0 removed old tile (2,3)")
	_assert(bool(z0.call("contains_tile", Vector2i(6, 1))), "Dragging z0 moved bounds to tile (6,1)")

	# Main._resolve_encounter_at_tile / get_encounter_zone_debug_info reads live nodes
	var main_scr := ResourceLoader.load("res://addons/shinbun_runtime/scenes/Main.gd") as GDScript
	var fake_main: Node2D = main_scr.new() as Node2D
	fake_main.current_map_node = map_inst
	GameRegistry.current_map_id = 1
	GameRegistry.steps_since_battle = 10
	var dbg_dragged: Dictionary = fake_main.get_encounter_zone_debug_info(Vector2i(6, 1))
	_assert(int(dbg_dragged.get("prob_level", 0)) == 5 and int(dbg_dragged.get("monster_count", 0)) == 2, "Main debug info sees dragged z0")
	var dbg_auto: Dictionary = fake_main.get_encounter_zone_debug_info(Vector2i(0, 0))
	_assert(int(dbg_auto.get("prob_level", 0)) == 2 and int(dbg_auto.get("monster_count", 0)) == 1, "Main debug info falls through to auto z1")

	# Disabling all scene zones must NOT fall back to GameRegistry.encounter_zones_by_sys
	z0.set("enabled", false)
	z1.set("enabled", false)
	var dbg_none: Dictionary = fake_main.get_encounter_zone_debug_info(Vector2i(6, 1))
	_assert(int(dbg_none.get("prob_level", -1)) == 0 and int(dbg_none.get("monster_count", -1)) == 0, "Disabled scene zones do not leak to encounter_zones_by_sys")

	# Fallback to monster_ids when monsters resource array is cleared
	z0.set("enabled", true)
	z0.set("monsters", Array([], TYPE_OBJECT, "Resource", preload("res://addons/shinbun_runtime/resources/MonsterData.gd")))
	z0.set("monster_ids", Array([2], TYPE_INT, "", null))
	var z0_fb: Array = z0.call("get_resolved_monster_ids")
	_assert(z0_fb.size() == 1 and int(z0_fb[0]) == 2, "get_resolved_monster_ids falls back to monster_ids")

	fake_main.free()
	if _failed:
		get_tree().quit(1)
		return
	print("PHASE2_VERIFY_OK")
	get_tree().quit(0)
'''


class TestTypedDatabaseAndZones(unittest.TestCase):
    def test_emit_typed_resources_zones_and_determinism(self) -> None:
        system_json, maps_payloads = _sample_phase2_data()
        with tempfile.TemporaryDirectory() as tmp:
            out1 = Path(tmp) / "run1"
            out2 = Path(tmp) / "run2"
            emit_godot_project(out1, RUNTIME_DIR, system_json, maps_payloads, {})
            emit_godot_project(out2, RUNTIME_DIR, system_json, maps_payloads, {})

            self.assertEqual(_tree_hashes(out1), _tree_hashes(out2))

            self.assertTrue((out1 / "resources" / "heroes" / "hero_001_Knight.tres").is_file())
            self.assertTrue((out1 / "resources" / "classes" / "class_001_Vanguard.tres").is_file())
            self.assertTrue((out1 / "resources" / "items" / "item_001_Potion.tres").is_file())
            self.assertTrue((out1 / "resources" / "items" / "item_002_Potion.tres").is_file())
            self.assertTrue((out1 / "resources" / "magics" / "magic_001_Spark.tres").is_file())
            self.assertTrue((out1 / "resources" / "monsters" / "monster_001_Slime.tres").is_file())
            self.assertTrue((out1 / "resources" / "monsters" / "monster_002_Beetle.tres").is_file())

            sys_tres = (out1 / "resources" / "system_database.tres").read_text(encoding="utf-8")
            self.assertIn("res://resources/heroes/hero_001_Knight.tres", sys_tres)
            self.assertIn("res://resources/items/item_001_Potion.tres", sys_tres)
            self.assertIn("res://resources/items/item_002_Potion.tres", sys_tres)
            self.assertIn("res://resources/monsters/monster_001_Slime.tres", sys_tres)
            self.assertIn('heroes = Array[ExtResource("2_hero_cls")](', sys_tres)

            map_gd = (out1 / "scripts" / "maps" / "map_01_Meadow_events.gd").read_text(encoding="utf-8")
            self.assertNotIn("@export var encounter_zone", map_gd)

            map_tscn = (out1 / "scenes" / "maps" / "Map_01_Meadow.tscn").read_text(encoding="utf-8")
            self.assertIn('[node name="EncounterZones" type="Node2D" parent="."]', map_tscn)
            self.assertIn('[node name="EncounterZone_00" type="Node2D" parent="EncounterZones"]', map_tscn)
            self.assertIn('[node name="EncounterZone_01" type="Node2D" parent="EncounterZones"]', map_tscn)
            self.assertIn("position = Vector2(48, 72)", map_tscn)
            self.assertIn("zone_tiles = Vector2i(4, 3)", map_tscn)
            self.assertIn("is_auto = true", map_tscn)
            self.assertIn("prob_level = 5", map_tscn)
            self.assertIn("battle_bgm_id = 7", map_tscn)
            self.assertIn('monsters = Array[ExtResource("4_moncls")](', map_tscn)

    def test_headless_godot_typed_database_and_encounter_zones(self) -> None:
        godot_bin = shutil.which("godot") or shutil.which("godot4")
        if not godot_bin:
            self.skipTest("Godot binary not available in PATH")

        env = os.environ.copy()
        env.setdefault("HOME", "/tmp")
        system_json, maps_payloads = _sample_phase2_data()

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

            # Import class cache for global class_name checks in verify script
            res_imp = subprocess.run(
                [godot_bin, "--headless", "--path", str(proj_dir), "--import", "--quit"],
                capture_output=True,
                text=True,
                timeout=60,
                env=env,
            )
            comb_imp = (res_imp.stdout or "") + "\n" + (res_imp.stderr or "")
            self.assertEqual(res_imp.returncode, 0, comb_imp)

            v_gd = proj_dir / "_verify_p2.gd"
            v_tscn = proj_dir / "_verify_p2.tscn"
            v_gd.write_text(VERIFY_PHASE2_GD, encoding="utf-8")
            v_tscn.write_text(
                '[gd_scene load_steps=2 format=3]\n'
                '[ext_resource type="Script" path="res://_verify_p2.gd" id="1"]\n'
                '[node name="VerifyP2" type="Node"]\n'
                'script = ExtResource("1")\n',
                encoding="utf-8",
            )
            res_v = subprocess.run(
                [godot_bin, "--headless", "--path", str(proj_dir), "res://_verify_p2.tscn", "--quit-after", "300"],
                capture_output=True,
                text=True,
                timeout=60,
                env=env,
            )
            comb_v = (res_v.stdout or "") + "\n" + (res_v.stderr or "")
            self.assertEqual(res_v.returncode, 0, comb_v)
            self.assertIn("PHASE2_VERIFY_OK", comb_v)
            self.assertNotIn("PHASE2_FAIL:", comb_v)
            self.assertNotIn("SCRIPT ERROR:", comb_v)
            self.assertNotIn("Parse Error:", comb_v)


if __name__ == "__main__":
    unittest.main()
