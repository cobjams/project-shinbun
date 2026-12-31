"""Unit and headless Godot 4.3 tests for Phase 8 Creator Studio dock & workflows."""

from __future__ import annotations

import os
import re
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
RUNTIME_DIR = ROOT / "runtime"
ADDON_DIR = RUNTIME_DIR / "addons" / "shinbun_runtime"


def _copy_addon(dst_project: Path) -> None:
    dst_addon = dst_project / "addons" / "shinbun_runtime"
    shutil.copytree(
        ADDON_DIR,
        dst_addon,
        ignore=shutil.ignore_patterns("__pycache__", ".godot", "*.import"),
    )


def _write_minimal_project_godot(project_dir: Path, name: str = "Phase8Test") -> None:
    (project_dir / "project.godot").write_text(
        f"""; Engine configuration file.
config_version=5

[application]
config/name="{name}"
config/features=PackedStringArray("4.3", "GL Compatibility")

[autoload]

GameRegistry="*res://addons/shinbun_runtime/autoloads/GameRegistry.gd"
ScreenFX="*res://addons/shinbun_runtime/autoloads/ScreenFX.gd"
AudioDirector="*res://addons/shinbun_runtime/autoloads/AudioDirector.gd"
PartyCaterpillar="*res://addons/shinbun_runtime/autoloads/PartyCaterpillar.gd"
BattleSystem="*res://addons/shinbun_runtime/autoloads/BattleSystem.gd"
MenuStack="*res://addons/shinbun_runtime/autoloads/MenuStack.gd"
EventDirector="*res://addons/shinbun_runtime/autoloads/EventDirector.gd"
MapDirector="*res://addons/shinbun_runtime/autoloads/MapDirector.gd"
TouchControls="*res://addons/shinbun_runtime/autoloads/TouchControls.gd"
TitleSaveMenu="*res://addons/shinbun_runtime/autoloads/TitleSaveMenu.gd"
""",
        encoding="utf-8",
    )


def _run_godot_script(project_dir: Path, gd_source: str, label: str = "test_runner") -> subprocess.CompletedProcess:
    script_path = project_dir / f"_{label}.gd"
    script_path.write_text(gd_source, encoding="utf-8")
    try:
        env = dict(os.environ)
        env.setdefault("HOME", "/root")
        res = subprocess.run(
            ["godot", "--headless", "--path", str(project_dir), "--script", str(script_path)],
            capture_output=True,
            text=True,
            timeout=120,
            env=env,
        )
        return res
    finally:
        if script_path.exists():
            script_path.unlink()


class TestCreatorStudioStatic(unittest.TestCase):
    def test_phase8_files_exist(self) -> None:
        required = [
            ADDON_DIR / "editor" / "CreatorStudioHelper.gd",
            ADDON_DIR / "editor" / "FlagBrowserPanel.gd",
            ADDON_DIR / "editor" / "NewMapDialog.gd",
            RUNTIME_DIR / "resources" / "flag_registry.tres",
        ]
        for p in required:
            self.assertTrue(p.exists(), f"Missing Phase 8 file: {p}")

    def test_headless_safe_files_avoid_editor_only_classes(self) -> None:
        editor_only_tokens = [
            "EditorInterface",
            "EditorUndoRedoManager",
            "EditorPlugin",
            "EditorInspectorPlugin",
            "EditorFileSystem",
            "EditorSelection",
            "EditorProperty",
            "EditorDebuggerPlugin",
        ]
        targets = [
            ADDON_DIR / "editor" / "CreatorStudioHelper.gd",
            ADDON_DIR / "editor" / "FlagBrowserPanel.gd",
            ADDON_DIR / "editor" / "NewMapDialog.gd",
            ADDON_DIR / "resources" / "FlagRegistryResource.gd",
            ADDON_DIR / "resources" / "FlagDefinition.gd",
        ]
        for path in targets:
            text = path.read_text(encoding="utf-8")
            # Strip comments so documentation remarks don't trigger false positives.
            code_lines = [ln.split("#", 1)[0] for ln in text.splitlines()]
            code = "\n".join(code_lines)
            for token in editor_only_tokens:
                self.assertIsNone(
                    re.search(rf"\b{token}\b", code),
                    f"Editor-only class '{token}' found in headless-safe script {path.name}",
                )

    def test_plugin_disconnects_phase8_signals_and_frees_dialog(self) -> None:
        src = (ADDON_DIR / "plugin.gd").read_text(encoding="utf-8")
        signals = [
            "add_palette_item_requested",
            "sync_database_requested",
            "new_map_requested",
            "navigate_flag_reference_requested",
            "flag_registry_modified",
        ]
        for sig in signals:
            self.assertIn(f".{sig}.connect(", src, f"plugin.gd should connect {sig}")
            self.assertIn(f".{sig}.disconnect(", src, f"plugin.gd should disconnect {sig}")
        self.assertIn('disconnect("sync_database_requested"', src)
        self.assertIn("_new_map_dialog.queue_free()", src)

    def test_runtime_demo_scene_uses_modern_nodes(self) -> None:
        scene_txt = (RUNTIME_DIR / "scenes" / "maps" / "Map_01_Demo.tscn").read_text(encoding="utf-8")
        for needle in [
            "ShinbunEvent.tscn",
            "SimpleNPC.tscn",
            "EventCondition.gd",
            "EncounterZone2D.gd",
            "FlagListener.gd",
            "metadata/shinbun_grid_step = Vector2i(24, 24)",
            "metadata/shinbun_grid_snap = true",
        ]:
            self.assertIn(needle, scene_txt, f"Map_01_Demo.tscn missing {needle}")


@unittest.skipUnless(shutil.which("godot"), "godot binary not available")
class TestCreatorStudioGodot(unittest.TestCase):
    def test_runtime_demo_scene_ui_and_custom_flags(self) -> None:
        gd_script = r'''extends SceneTree

var _failed: int = 0

func _assert(cond: bool, msg: String) -> void:
	if not cond:
		push_error("ASSERT FAILED: " + msg)
		_failed += 1

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var gr := root.get_node_or_null("GameRegistry")
	_assert(gr != null, "GameRegistry autoload present")
	if gr != null:
		gr.call("load_flag_registry", "res://resources/flag_registry.tres")
		var fdef: Resource = gr.call("get_flag_definition_by_key", "demo.talked_to_guide")
		_assert(fdef != null, "demo.talked_to_guide registered in runtime/resources/flag_registry.tres")
		if fdef != null:
			_assert(int(fdef.get("id")) == -1, "custom flag has id == -1")
			_assert(String(fdef.get("flag_namespace")) == "custom", "custom flag namespace is custom")
		var emitted: Array = []
		var cb := func(k: String, v: bool) -> void:
			emitted.append([k, v])
		gr.connect("flag_changed", cb)
		gr.call("set_flag", "demo.talked_to_guide", true)
		_assert(bool(gr.call("get_flag", "demo.talked_to_guide")), "custom flag reads back true")
		_assert((gr.get("custom_flags") as Dictionary).get("demo.talked_to_guide", false) == true, "custom flag stored in custom_flags")
		_assert(not (gr.get("switches") as Dictionary).has(-1), "custom flag did NOT write switch -1")
		_assert(emitted.size() == 1 and String(emitted[0][0]) == "demo.talked_to_guide" and bool(emitted[0][1]), "flag_changed emitted for custom flag")
		gr.disconnect("flag_changed", cb)

	# Demo scene loads & contains modern Phase 1-8 nodes
	var packed := ResourceLoader.load("res://scenes/maps/Map_01_Demo.tscn") as PackedScene
	_assert(packed != null, "Map_01_Demo.tscn loads")
	if packed != null:
		var inst := packed.instantiate()
		_assert(inst != null, "Map_01_Demo.tscn instantiates")
		_assert(inst.get_node_or_null("EncounterZones/EZ_Demo_Zone") != null, "EZ_Demo_Zone present")
		_assert(inst.get_node_or_null("Events/Ev_000_ID001") != null, "ShinbunEvent Ev_000_ID001 present")
		var guide := inst.get_node_or_null("Events/Ev_001_GuideNPC")
		_assert(guide != null, "SimpleNPC Ev_001_GuideNPC present")
		if guide != null:
			_assert(String(guide.get("set_flag_key")) == "demo.talked_to_guide", "GuideNPC sets custom flag key")
		var sign := inst.get_node_or_null("Events/Ev_002_RewardSign")
		_assert(sign != null, "SimpleNPC Ev_002_RewardSign present")
		if sign != null:
			var conds: Array = sign.get("conditions") as Array
			_assert(conds.size() == 1 and String(conds[0].get("condition_type")) == "flag_on", "RewardSign has typed EventCondition flag_on")
		var fl := inst.get_node_or_null("DemoLantern/FlagListener")
		_assert(fl != null, "FlagListener present on DemoLantern")
		inst.free()

	# Instantiate Creator Studio UI components cleanly
	var DockScr := load("res://addons/shinbun_runtime/editor/EventInspectorDock.gd")
	var BrowserScr := load("res://addons/shinbun_runtime/editor/FlagBrowserPanel.gd")
	var DialogScr := load("res://addons/shinbun_runtime/editor/NewMapDialog.gd")
	var HelperScr := load("res://addons/shinbun_runtime/editor/CreatorStudioHelper.gd")

	var dock: Control = DockScr.new()
	_assert(dock != null, "EventInspectorDock instantiates")
	var menu_btn: MenuButton = dock.call("get_add_event_menu_button")
	_assert(menu_btn != null, "Add Event MenuButton present")
	var palette_count := 0
	var popup := menu_btn.get_popup()
	for i in range(popup.item_count):
		if not popup.is_item_separator(i):
			palette_count += 1
	_assert(palette_count == (HelperScr.PALETTE_ITEMS as Array).size(), "Add Event menu contains all 11 palette items (got %d)" % palette_count)
	dock.call("show_flags_tab")
	var browser: Control = dock.call("get_flag_browser")
	_assert(browser != null and browser.visible, "Flags tab shows FlagBrowserPanel")
	dock.call("show_events_tab")
	_assert(not browser.visible, "Events tab hides FlagBrowserPanel")
	dock.free()

	var standalone_browser: Control = BrowserScr.new()
	standalone_browser.call("refresh", true)
	standalone_browser.free()

	var dlg: ConfirmationDialog = DialogScr.new()
	dlg.call("prepare_for_open")
	dlg.free()

	quit(1 if _failed > 0 else 0)
'''
        res = _run_godot_script(RUNTIME_DIR, gd_script, "phase8_runtime_test")
        self.assertEqual(
            res.returncode,
            0,
            f"Godot runtime Phase 8 test failed:\nSTDOUT:\n{res.stdout}\nSTDERR:\n{res.stderr}",
        )
        self.assertNotIn("ASSERT FAILED", res.stderr + res.stdout)

    def test_palette_undoredo_flags_sync_and_new_map_wizard(self) -> None:
        with tempfile.TemporaryDirectory(prefix="shinbun_phase8_") as tmp:
            proj = Path(tmp)
            _copy_addon(proj)
            _write_minimal_project_godot(proj)

            for sub in ("heroes", "classes", "items", "magics", "monsters", "tilesets"):
                (proj / "resources" / sub).mkdir(parents=True, exist_ok=True)
            (proj / "scenes" / "maps").mkdir(parents=True, exist_ok=True)
            (proj / "scripts" / "maps").mkdir(parents=True, exist_ok=True)

            # Seed one hero, item, monster, class, magic
            (proj / "resources" / "heroes" / "hero_001_Alpha.tres").write_text(
                """[gd_resource type="Resource" script_class="HeroData" load_steps=2 format=3]

[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/HeroData.gd" id="1_s"]

[resource]
script = ExtResource("1_s")
id = 1
name = "Alpha"
""",
                encoding="utf-8",
            )
            (proj / "resources" / "classes" / "class_001_Base.tres").write_text(
                """[gd_resource type="Resource" script_class="ClassData" load_steps=2 format=3]

[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/ClassData.gd" id="1_s"]

[resource]
script = ExtResource("1_s")
id = 1
name = "Base"
""",
                encoding="utf-8",
            )
            (proj / "resources" / "items" / "item_001_Herb.tres").write_text(
                """[gd_resource type="Resource" script_class="ItemData" load_steps=2 format=3]

[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/ItemData.gd" id="1_s"]

[resource]
script = ExtResource("1_s")
id = 1
name = "Herb"
""",
                encoding="utf-8",
            )
            (proj / "resources" / "magics" / "magic_001_Spark.tres").write_text(
                """[gd_resource type="Resource" script_class="MagicData" load_steps=2 format=3]

[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/MagicData.gd" id="1_s"]

[resource]
script = ExtResource("1_s")
id = 1
name = "Spark"
""",
                encoding="utf-8",
            )
            (proj / "resources" / "monsters" / "monster_001_Bat.tres").write_text(
                """[gd_resource type="Resource" script_class="MonsterData" load_steps=2 format=3]

[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/MonsterData.gd" id="1_s"]

[resource]
script = ExtResource("1_s")
id = 1
name = "Bat"
""",
                encoding="utf-8",
            )
            # Seed one tileset .tres for New Map Wizard testing
            (proj / "resources" / "tilesets" / "tileset_test.tres").write_text(
                '[gd_resource type="TileSet" format=3]\n\n[resource]\ntile_size = Vector2i(24, 24)\n',
                encoding="utf-8",
            )

            # Seed SystemDatabaseResource
            (proj / "resources" / "system_database.tres").write_text(
                """[gd_resource type="Resource" script_class="SystemDatabaseResource" load_steps=12 format=3]

[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/SystemDatabaseResource.gd" id="1_sys"]
[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/HeroData.gd" id="2_h"]
[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/ClassData.gd" id="3_c"]
[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/ItemData.gd" id="4_i"]
[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/MagicData.gd" id="5_m"]
[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/MonsterData.gd" id="6_mo"]
[ext_resource type="Resource" path="res://resources/heroes/hero_001_Alpha.tres" id="7_h1"]
[ext_resource type="Resource" path="res://resources/classes/class_001_Base.tres" id="8_c1"]
[ext_resource type="Resource" path="res://resources/items/item_001_Herb.tres" id="9_i1"]
[ext_resource type="Resource" path="res://resources/magics/magic_001_Spark.tres" id="10_m1"]
[ext_resource type="Resource" path="res://resources/monsters/monster_001_Bat.tres" id="11_mo1"]

[resource]
script = ExtResource("1_sys")
game_title = "Phase8 Test"
map_directory = [{"map_id": 1, "name": "Start", "width": 10, "height": 10, "scene_path": "res://scenes/maps/Map_01_Start.tscn", "script_path": "res://scripts/maps/map_01_Start_events.gd"}]
heroes = Array[ExtResource("2_h")]([ExtResource("7_h1")])
classes = Array[ExtResource("3_c")]([ExtResource("8_c1")])
items = Array[ExtResource("4_i")]([ExtResource("9_i1")])
magics = Array[ExtResource("5_m")]([ExtResource("10_m1")])
monsters = Array[ExtResource("6_mo")]([ExtResource("11_mo1")])
""",
                encoding="utf-8",
            )

            # Add brand-new resources: id=0 (unassigned), colliding id=1, unused positive id=5
            (proj / "resources" / "heroes" / "hero_new_zero.tres").write_text(
                """[gd_resource type="Resource" script_class="HeroData" load_steps=2 format=3]

[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/HeroData.gd" id="1_s"]

[resource]
script = ExtResource("1_s")
id = 0
name = "ZeroHero"
""",
                encoding="utf-8",
            )
            (proj / "resources" / "items" / "item_new_collide.tres").write_text(
                """[gd_resource type="Resource" script_class="ItemData" load_steps=2 format=3]

[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/ItemData.gd" id="1_s"]

[resource]
script = ExtResource("1_s")
id = 1
name = "CollidingItem"
""",
                encoding="utf-8",
            )
            (proj / "resources" / "monsters" / "monster_new_five.tres").write_text(
                """[gd_resource type="Resource" script_class="MonsterData" load_steps=2 format=3]

[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/MonsterData.gd" id="1_s"]

[resource]
script = ExtResource("1_s")
id = 5
name = "FiveMonster"
""",
                encoding="utf-8",
            )
            (proj / "resources" / "classes" / "class_new_zero.tres").write_text(
                """[gd_resource type="Resource" script_class="ClassData" load_steps=2 format=3]

[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/ClassData.gd" id="1_s"]

[resource]
script = ExtResource("1_s")
id = 0
name = "ZeroClass"
""",
                encoding="utf-8",
            )
            (proj / "resources" / "magics" / "magic_new_zero.tres").write_text(
                """[gd_resource type="Resource" script_class="MagicData" load_steps=2 format=3]

[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/MagicData.gd" id="1_s"]

[resource]
script = ExtResource("1_s")
id = 0
name = "ZeroMagic"
""",
                encoding="utf-8",
            )

            # Seed Map_01_Start with a named flag & switch reference + script reference
            (proj / "scripts" / "maps" / "map_01_Start_events.gd").write_text(
                """extends Node2D

@export var map_id: int = 1
@export var map_name: String = "Start"
@export var map_width: int = 10
@export var map_height: int = 10
@export var bgm_id: int = 0
@export var tileset_atlas: String = ""

const INTRO_DEFS: Array = []

func run_event_000_id_001_p0() -> void:
\tGameRegistry.set_flag("quest.bridge_open", true)
\tGameRegistry.set_switch(7, true)
""",
                encoding="utf-8",
            )
            (proj / "scenes" / "maps" / "Map_01_Start.tscn").write_text(
                """[gd_scene load_steps=4 format=3]

[ext_resource type="Script" path="res://scripts/maps/map_01_Start_events.gd" id="1_mapev"]
[ext_resource type="PackedScene" path="res://addons/shinbun_runtime/scenes/events/SimpleNPC.tscn" id="2_npc"]
[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/EventCondition.gd" id="3_ec"]

[sub_resource type="Resource" id="EC_1"]
script = ExtResource("3_ec")
condition_type = "flag_on"
flag_key = "quest.bridge_open"

[node name="Map_01_Start" type="Node2D"]
script = ExtResource("1_mapev")

[node name="Events" type="Node2D" parent="."]

[node name="Ev_000_NPC" parent="Events" instance=ExtResource("2_npc")]
event_index = 0
event_id = 1
set_flag_key = "quest.bridge_open"
conditions = Array[ExtResource("3_ec")]([SubResource("EC_1")])
""",
                encoding="utf-8",
            )

            # Seed an unregistered Map_03_Cave
            (proj / "scripts" / "maps" / "map_03_Cave_events.gd").write_text(
                """extends Node2D

@export var map_id: int = 3
@export var map_name: String = "Cave"
@export var map_width: int = 16
@export var map_height: int = 12
@export var bgm_id: int = 2
@export var tileset_atlas: String = ""
""",
                encoding="utf-8",
            )
            (proj / "scenes" / "maps" / "Map_03_Cave.tscn").write_text(
                """[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/maps/map_03_Cave_events.gd" id="1_mapev"]

[node name="Map_03_Cave" type="Node2D"]
script = ExtResource("1_mapev")
""",
                encoding="utf-8",
            )

            # Seed flag_registry.tres with one numeric switch
            (proj / "resources" / "flag_registry.tres").write_text(
                """[gd_resource type="Resource" script_class="FlagRegistryResource" load_steps=4 format=3]

[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/FlagRegistryResource.gd" id="1_reg"]
[ext_resource type="Script" path="res://addons/shinbun_runtime/resources/FlagDefinition.gd" id="2_def"]

[sub_resource type="Resource" id="FlagDefinition_switch_007"]
script = ExtResource("2_def")
id = 7
flag_namespace = "switch"
key = "map_01.sw_007"
scope = "map_local"
owner_map_id = 1
owner_event_id = -1
description = "Original description"
references = []

[resource]
script = ExtResource("1_reg")
flags = Array[ExtResource("2_def")]([SubResource("FlagDefinition_switch_007")])
""",
                encoding="utf-8",
            )

            gd_script = r'''extends SceneTree

var _failed: int = 0

func _assert(cond: bool, msg: String) -> void:
	if not cond:
		push_error("ASSERT FAILED: " + msg)
		_failed += 1

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var Helper := load("res://addons/shinbun_runtime/editor/CreatorStudioHelper.gd")
	var FlagRegScr := load("res://addons/shinbun_runtime/resources/FlagRegistryResource.gd")

	# 1. Palette creation & UndoRedo across all 11 items (including auto-created containers)
	var map_root := Node2D.new()
	map_root.name = "Map_Test"
	map_root.set_meta("shinbun_grid_step", Vector2i(24, 24))
	root.add_child(map_root)

	var ur := UndoRedo.new()
	var added_nodes: Array[Node] = []
	var expected_ev_idx := 0
	var expected_ev_id := 1
	for raw_item in Helper.PALETTE_ITEMS:
		var item: Dictionary = raw_item as Dictionary
		var item_id := String(item["id"])
		var plan: Dictionary = Helper.call("build_palette_node", item_id, map_root, Vector2(37.0, 61.0))
		_assert(bool(plan.get("ok", false)), "build_palette_node ok for " + item_id)
		var added: Node = Helper.call("commit_add_node_with_undo_redo", plan, map_root, ur, map_root)
		_assert(added != null, "commit_add_node_with_undo_redo returned node for " + item_id)
		_assert(added.owner == map_root, "owner set to map_root for " + item_id)
		if added is Node2D:
			_assert((added as Node2D).position == Vector2(48.0, 72.0), "snapped to 24x24 grid for " + item_id)
		if bool(item.get("is_event", false)):
			_assert(int(added.get("event_index")) == expected_ev_idx, "sequential event_index for " + item_id)
			_assert(int(added.get("event_id")) == expected_ev_id, "sequential event_id for " + item_id)
			expected_ev_idx += 1
			expected_ev_id += 1
		added_nodes.append(added)

	_assert(map_root.get_node_or_null("Events") != null, "Events container auto-created")
	_assert(map_root.get_node_or_null("EncounterZones") != null, "EncounterZones container auto-created")
	_assert(map_root.get_node("Events").get_child_count() == 7, "All 7 event types placed under Events")
	_assert(map_root.get_node("EncounterZones").get_child_count() == 1, "EncounterZone2D placed under EncounterZones")

	# Undo all 11 operations and verify clean removal
	for _i in range(added_nodes.size()):
		ur.undo()
	_assert(map_root.get_node_or_null("Events") == null, "Events container removed after full undo")
	_assert(map_root.get_node_or_null("EncounterZones") == null, "EncounterZones container removed after full undo")

	# Redo all 11 operations and verify restoration
	for _i in range(added_nodes.size()):
		ur.redo()
	_assert(map_root.get_node_or_null("Events") != null and map_root.get_node("Events").get_child_count() == 7, "Events restored after full redo")
	_assert(map_root.get_node_or_null("EncounterZones") != null and map_root.get_node("EncounterZones").get_child_count() == 1, "EncounterZones restored after full redo")
	ur.free()
	map_root.free()

	# 2. Flag registry edits, custom flags, persistence, and live reference scanning
	var reg: Resource = ResourceLoader.load("res://resources/flag_registry.tres", "", ResourceLoader.CACHE_MODE_IGNORE)
	_assert(reg != null, "flag_registry.tres loads")
	var add_ok: Dictionary = reg.call("add_custom_flag", "quest.bridge_open", "Opens the bridge", "custom")
	_assert(bool(add_ok.get("ok", false)), "add_custom_flag succeeds")
	var add_dup: Dictionary = reg.call("add_custom_flag", "quest.bridge_open", "dup", "custom")
	_assert(not bool(add_dup.get("ok", false)), "duplicate custom flag rejected")
	var sw7: Resource = reg.call("get_by_id", 7, false)
	_assert(sw7 != null, "switch 7 found")
	_assert(not bool(reg.call("remove_custom_flag", "map_01.sw_007")), "cannot remove numeric switch via remove_custom_flag")
	var ren_res: Dictionary = reg.call("rename_flag_key", sw7, "map_01.gate_lever")
	_assert(bool(ren_res.get("ok", false)), "rename_flag_key succeeds")
	reg.call("set_flag_description", sw7, "Updated lever description")
	var save_err: int = int(Helper.call("save_flag_registry", reg, "res://resources/flag_registry.tres"))
	_assert(save_err == OK, "save_flag_registry succeeds")

	var reg2: Resource = ResourceLoader.load("res://resources/flag_registry.tres", "", ResourceLoader.CACHE_MODE_IGNORE)
	_assert(reg2.call("get_by_key", "map_01.gate_lever") != null, "renamed key persisted across reload")
	_assert(String(reg2.call("get_by_key", "map_01.gate_lever").get("description")) == "Updated lever description", "description persisted across reload")
	_assert(reg2.call("get_by_key", "quest.bridge_open") != null, "custom flag persisted across reload")
	_assert(bool(reg2.call("remove_custom_flag", "quest.bridge_open")), "remove_custom_flag deletes custom flag")

	var live_scan: Dictionary = Helper.call("scan_live_flag_references", {
		"maps_dir": "res://scenes/maps",
		"scripts_dir": "res://scripts/maps",
	})
	_assert((live_scan["by_key"] as Dictionary).has("quest.bridge_open"), "live scan found named flag key")
	_assert(((live_scan["by_key"] as Dictionary)["quest.bridge_open"] as Array).size() >= 3, "live scan found scene prop, EventCondition, and script ref")
	_assert((live_scan["by_switch_id"] as Dictionary).has(7), "live scan found numeric switch 7 in script")

	# 3. Database Auto-Sync idempotency & determinism
	var sync1: Dictionary = Helper.call("sync_database_resources", {"save": true})
	_assert(bool(sync1.get("ok", false)), "sync_database_resources #1 ok")
	_assert(bool(sync1.get("changed", false)), "sync_database_resources #1 reports changed=true")
	_assert((sync1["added_resources"] as Array).size() == 5, "sync_database_resources #1 added 5 new resources")
	_assert((sync1["added_maps"] as Array).size() == 1, "sync_database_resources #1 registered Map_03_Cave")

	var db_after1: Resource = ResourceLoader.load("res://resources/system_database.tres", "", ResourceLoader.CACHE_MODE_IGNORE)
	var h_arr: Array = db_after1.get("heroes") as Array
	var i_arr: Array = db_after1.get("items") as Array
	var mo_arr: Array = db_after1.get("monsters") as Array
	_assert(h_arr.size() == 2 and int(h_arr[0].get("id")) == 1 and int(h_arr[1].get("id")) == 2, "Hero id=0 assigned next free id=2 while preserving id=1")
	_assert(i_arr.size() == 2 and int(i_arr[0].get("id")) == 1 and int(i_arr[1].get("id")) == 2, "Colliding item id=1 reassigned to id=2 while preserving original")
	_assert(mo_arr.size() == 2 and int(mo_arr[0].get("id")) == 1 and int(mo_arr[1].get("id")) == 5, "Monster unused positive id=5 preserved")

	var bytes1 := FileAccess.get_file_as_bytes("res://resources/system_database.tres")
	var sync2: Dictionary = Helper.call("sync_database_resources", {"save": true})
	_assert(bool(sync2.get("ok", false)) and not bool(sync2.get("changed", true)), "sync_database_resources #2 is idempotent (changed=false)")
	var bytes2 := FileAccess.get_file_as_bytes("res://resources/system_database.tres")
	_assert(bytes1 == bytes2, "system_database.tres is byte-identical after second sync")

	# 4. New Map Wizard
	var wiz: Dictionary = Helper.call("create_new_map", {
		"map_name": "Harbor Town",
		"map_id": 0,
		"width": 20,
		"height": 15,
		"tileset_path": "res://resources/tilesets/tileset_test.tres",
		"bgm_id": 4,
		"register_in_db": true,
	})
	_assert(bool(wiz.get("ok", false)), "create_new_map ok: " + str(wiz))
	_assert(int(wiz.get("map_id", 0)) == 4, "next free map_id auto-picked as 4")
	var sp := String(wiz.get("scene_path", ""))
	var sc := String(wiz.get("script_path", ""))
	_assert(FileAccess.file_exists(sp), "new map scene created: " + sp)
	_assert(FileAccess.file_exists(sc), "new map script created: " + sc)

	var new_packed := ResourceLoader.load(sp) as PackedScene
	_assert(new_packed != null, "new map scene loads as PackedScene")
	if new_packed != null:
		var m_inst := new_packed.instantiate()
		_assert(m_inst != null, "new map scene instantiates")
		for expected_child in ["GroundLayer1", "ObjectLayer2", "YSortLayer2", "OverheadLayer2", "EncounterZones", "Events"]:
			_assert(m_inst.get_node_or_null(expected_child) != null, "new map has child " + expected_child)
		_assert(Vector2i(m_inst.get_meta("shinbun_grid_step")) == Vector2i(24, 24), "new map has 24x24 snap metadata")
		_assert(bool(m_inst.get_meta("shinbun_grid_snap")) == true, "new map has grid snap enabled metadata")
		m_inst.free()

	var db_after_wiz: Resource = ResourceLoader.load("res://resources/system_database.tres", "", ResourceLoader.CACHE_MODE_IGNORE)
	var mdir: Array = db_after_wiz.get("map_directory") as Array
	_assert(mdir.size() == 3, "new map registered in system_database map_directory (count=3)")
	var found_m4 := false
	for md in mdir:
		if int((md as Dictionary).get("map_id", 0)) == 4 and String((md as Dictionary).get("scene_path", "")) == sp:
			found_m4 = true
	_assert(found_m4, "map_id 4 entry found in map_directory")

	quit(1 if _failed > 0 else 0)
'''
            res = _run_godot_script(proj, gd_script, "phase8_workflows_test")
            self.assertEqual(
                res.returncode,
                0,
                f"Godot Phase 8 workflows test failed:\nSTDOUT:\n{res.stdout}\nSTDERR:\n{res.stderr}",
            )
            self.assertNotIn("ASSERT FAILED", res.stderr + res.stdout)


if __name__ == "__main__":
    unittest.main()
