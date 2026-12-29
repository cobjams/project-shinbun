# Godot-Native Architecture Plan

Detailed design and handoff reference for the `godot-native-architecture` feature branch in `project-shinbun`.

---

## 1. Branch, Output & Workflow Conventions

- **Active branch:** `godot-native-architecture` (PS1-faithful baseline on `main` tagged `v1-ps1-faithful`).
- **Side-by-side output directory:** `build_godot_native/` (gitignored). Use `shinbun convert --out build_godot_native/<game>` so v1 builds under `build/` stay intact for side-by-side comparison.
- **Bug-fix rule:** Fix PS1-fidelity / v1 bugs on `main` first (verify, sync `build/`, commit, and push to `origin main` + `shinbun-build`), then pull them into this branch with `git checkout godot-native-architecture && git merge main`. Only commit Godot-native emitter/component work directly on this branch.
- **Compatibility:** Keep Python modules compatible with Python 3.8+ (`from __future__ import annotations`, no backslashes in f-string expressions, no `match`/`case`) and keep all source/docs 100% game-agnostic (`tests/unit/test_no_hardcoded_game.py`).

---

## 2. Design Principles & Guardrails

- **Layer on top of verified Stages 1–5:** Keep `iso_reader.py`, `exe_tables.py`, `comdata_extractor.py`, `audio_extractor.py`, `bgm_synth.py`, `mcr_reader.py`, `anime_extractor.py`, and `data_exporter.py` untouched. Layer semantic analysis, idiomatic Godot emission, and runtime bridge components on top.
- **Deterministic output:** Running `shinbun convert` twice on the same inputs must produce byte-identical output files.
- **Native Godot idioms, not a cloned RPG Maker UI:** Translate RPG Maker concepts (switches, event pages, triggers, databases, encounter zones) into native Godot `Resource` classes, `@export` properties, SceneTree composition, signals, and lightweight Editor dock enhancements.
- **Preserve PS1 runtime semantics by default:** Keep 24×24 tile-locked grid movement, caterpillar follower trails, `CALL_EVENT` page takeover, clone lockstep, deferred page refresh during active event chains, and the isolated `treasure_switches` bitset (`is_treasure == true`). Expose modern Godot physics, lighting, particles, and `AnimationPlayer` timelines via opt-in bridge components rather than replacing the grid engine.

---

## 3. Phase Tracker

| Phase | Title | Status |
| :--- | :--- | :--- |
| **Phase 1** | Semantic Flag Registry & Named Constants | Completed |
| **Phase 2** | Typed Database Resources & Visual Map Metadata | Completed |
| **Phase 3** | Decentralized Reusable Event Scenes | Completed |
| **Phase 4** | Godot Composition & Escape-Hatch Components | Completed |

> **Status:** All four phases of the Godot-native architecture are implemented and verified, and core project docs (`README.md`, `docs/GODOT_GUIDE.md`, `docs/ARCHITECTURE.md`, `AGENTS.md`) have been updated accordingly.

---

## 4. Phase 1 Detailed Specification — Semantic Flag Registry & Named Constants

### 4.1 Converter: `converter/mcr_transcoder/semantic_analyzer.py` (new, Python 3.8+)
Pure static-analysis pass taking `(system_json, maps_payloads)` returned by `export_game_data()`.

- **Switch reference sources (scan all 4):**
  1. `maps[].intro_pages[]` — conditions (`switch_on`, `switch_off`) and commands (`SET_SWITCH`, `CLEAR_SWITCH`, `SET_SWITCH_RANGE`, `CLEAR_SWITCH_RANGE`).
  2. `maps[].events[].pages[]` — conditions and commands. Separate `is_treasure == true` page conditions into the isolated `"treasure"` namespace; standard conditions and switch commands belong to the `"switch"` namespace.
  3. `system_json["classes"][].req_switch_id` (skip `<= 0`).
  4. `system_json["field_maps"][]` — `towns[].appear_switch`, `paths[].appear_switch`, `paths[].move_switch` (skip `<= 0`).
- **Scope classification rules:**
  - `treasure` — any entry in the isolated `"treasure"` namespace (PS1 `treasure_switches` bitset).
  - `event_local` — referenced on exactly one map and exactly one placed event, and **not** referenced by map intro pages, classes, field maps, or cross-event switch ranges.
  - `map_local` — referenced on exactly one map across multiple events or intro pages, and **not** referenced by classes or field maps.
  - `global` — referenced across multiple maps, by a class `req_switch_id`, or by any field map town/path entry.
- **Generated metadata per flag:**
  - `id` (`int`), `namespace` (`"switch"` | `"treasure"`), `key` (deterministic slug, e.g. `map_01.ev_004.opened` or `global.sw_042`), `scope`, `owner_map_id`, `owner_event_id`, `description` (auto-generated context summary listing writers/readers and related item/map/class names), and structured `references` array.
- **Named constant sanitizer (`UPPER_SNAKE_CASE`):**
  - Generate deterministic, valid GDScript identifiers for `Items`, `Heroes`, `Monsters`, `Magics`, `Classes`, `Maps`, `FieldMaps`, `Flags`, and `TreasureFlags`.
  - Handle empty names, punctuation, leading digits, duplicate names (append `_<ID>` deterministically), and GDScript reserved keywords.

### 4.2 Runtime: `runtime/addons/shinbun_runtime/`
- **New resource `resources/FlagDefinition.gd`** (`@tool class_name FlagDefinition extends Resource`):
  - `@export var id: int = -1`
  - `@export_enum("switch", "treasure") var flag_namespace: String = "switch"` (`namespace` is reserved in GDScript 4.3)
  - `@export var key: String = ""`
  - `@export_enum("event_local", "map_local", "global", "treasure") var scope: String = "global"`
  - `@export var owner_map_id: int = -1`
  - `@export var owner_event_id: int = -1`
  - `@export_multiline var description: String = ""`
  - `@export var references: Array = []`
- **New resource `resources/FlagRegistryResource.gd`** (`@tool class_name FlagRegistryResource extends Resource`):
  - `@export var flags: Array[FlagDefinition] = []`
  - Lookup helpers by `key` and by `(id, is_treasure)` (building cached dictionaries on demand with invalidation helper for editor edits).
- **Updates to `autoloads/GameRegistry.gd`:**
  - Optional auto-load of `res://resources/flag_registry.tres` (no error if absent, keeping `runtime/` demo and v1 projects working seamlessly).
  - Add `signal flag_changed(flag_key: String, value: bool)`.
  - Add `get_flag(key: String) -> bool` and `set_flag(key: String, value: bool) -> void`:
    - If `key` resolves to a registered `"switch"` or `"treasure"` `FlagDefinition`, route through `get_switch`/`set_switch` or `get_treasure_switch`/`set_treasure_switch` and emit `flag_changed`.
    - Otherwise read/write `custom_flags: Dictionary` (for brand-new user-created named flags without PS1 integer IDs) and emit `flag_changed`.
  - Emit `flag_changed` when integer `set_switch` / `set_treasure_switch` / `set_switch_range` mutate a registered flag.
  - Persist `custom_flags` in `save_slot_*.json` with full backward compatibility for existing saves lacking that key.

### 4.3 Emitter: `converter/mcr_transcoder/godot_emitter.py`
- Invoke `semantic_analyzer` during `emit_godot_project()` (deterministic output order).
- Emit `resources/flag_registry.tres` (serialized `FlagRegistryResource`).
- Emit `scripts/game_ids.gd` (`class_name GameIds` containing nested classes/constants for `Items`, `Heroes`, `Monsters`, `Magics`, `Classes`, `Maps`, `FieldMaps`, `Flags`, `TreasureFlags`).
- Update generated `scripts/maps/map_*_events.gd` calls to reference `GameIds.*` constants while keeping runtime integer values identical:
  - `set_switch`, `set_switch_range`
  - `add_item`, `take_item`
  - `change_map`, `enter_field_map`
  - `add_hero_by_id`, `remove_party_member`
  - `learn_magic`, `change_hero_skill`
  - (Keep fallback integer literals if an ID has no matching constant.)

### 4.4 Editor & Debug Integration
- When `res://resources/flag_registry.tres` is present, display flag `key`, `scope`, and `description` in:
  - `runtime/addons/shinbun_runtime/editor/EventInspectorDock.gd`
  - `runtime/addons/shinbun_runtime/debug/PlaytestDebugUI.gd` switch lists

### 4.5 Phase 1 Verification Gate
1. Add unit tests `tests/unit/test_semantic_analyzer.py` covering scope classification (`treasure`, `event_local`, `map_local`, `global`), all 4 reference sources, range handling, deterministic slug/constant sanitization (collisions, leading digits, keywords), and `GameRegistry` named/custom flag + save compatibility.
2. Run existing unit test suite:
   `python3 -m unittest tests/unit/test_no_hardcoded_game.py tests/unit/test_binary_parsers.py tests/unit/test_playtest_debug_mode.py tests/unit/test_runtime_upgrades.py tests/unit/test_semantic_analyzer.py`
3. Verify runtime headlessly:
   `godot --headless --path ./runtime --quit`
4. Transcode into `build_godot_native/<game>`, verify with:
   `godot --headless --path build_godot_native/<game> --quit`
5. Run a second transcode to confirm byte-identical output across both runs.

---

## 5. Phase 2 Specification — Typed Database Resources & Visual Map Metadata

### 5.1 Runtime Resources: `runtime/addons/shinbun_runtime/resources/`
Five `@tool` typed `Resource` classes replace untyped nested dictionaries inside `SystemDatabaseResource`:
- `HeroData.gd` (`class_name HeroData`, `initial_class_name` maps to `"class_name"` in `to_dict()`)
- `ClassData.gd` (`class_name ClassData`)
- `ItemData.gd` (`class_name ItemData`, `raw_type_byte` maps to `"type"` in `to_dict()`)
- `MagicData.gd` (`class_name MagicData`, `target_range` maps to `"range"` in `to_dict()`)
- `MonsterData.gd` (`class_name MonsterData`, `exp_reward` maps to `"exp"` in `to_dict()`)

Each class exposes grouped `@export` properties for Inspector editing and a lossless `to_dict() -> Dictionary` helper. `SystemDatabaseResource.gd` preloads those classes and exports typed arrays (`Array[_HeroData]`, `Array[_ClassData]`, `Array[_ItemData]`, `Array[_MagicData]`, `Array[_MonsterData]`).

### 5.2 Visual Encounter Zones: `runtime/addons/shinbun_runtime/nodes/EncounterZone2D.gd`
- `@tool class_name EncounterZone2D extends Node2D` with `@export` properties (`enabled`, `is_auto`, `tile_size`, `zone_tiles`, `prob_level`, `battle_bgm_id`, `monsters: Array[_MonsterData]`, `monster_ids: Array[int]`, editor fill/border colors).
- Draws translucent rectangles and compact labels in the Godot Editor only (`Engine.is_editor_hint()`).
- Provides `get_origin_tile()`, `contains_tile(tile_pos)`, and `get_resolved_monster_ids()` (resource IDs first, fallback to `monster_ids`).
- `Main.gd` resolves encounters from `EncounterZones` / `EncounterZone2D` nodes via `_resolve_encounter_at_tile()` without falling back to `GameRegistry.encounter_zones_by_sys` when a scene manages its own zone nodes.

### 5.3 Runtime Consumers & Emitter
- `GameRegistry.gd` maintains parallel `*_resources_by_id` dictionaries and `get_*_resource(id)` getters while populating lossless `*_by_id` dicts via `to_dict()`.
- `EventInspectorDock.gd` indexes both `Resource` and `Dictionary` database entries cleanly.
- `godot_emitter.py` writes deterministic individual `.tres` files under `resources/{heroes,classes,items,magics,monsters}/`, updates `resources/system_database.tres` to reference them as typed `ExtResource(...)` arrays, removes `@export var encounter_zone` from `scripts/maps/map_*_events.gd`, and emits visual `EncounterZones/EncounterZone_*` nodes on `scenes/maps/Map_*.tscn`.

### 5.4 Phase 2 Verification Gate
1. Unit & headless tests in `tests/unit/test_typed_database_and_zones.py`.
2. Full test suite:
   `python3 -m unittest tests/unit/test_no_hardcoded_game.py tests/unit/test_binary_parsers.py tests/unit/test_playtest_debug_mode.py tests/unit/test_runtime_upgrades.py tests/unit/test_semantic_analyzer.py tests/unit/test_typed_database_and_zones.py`
3. Headless checks on `./runtime` and freshly emitted `build_godot_native/<game>` (both before and after `--import --quit`).
4. Double transcode determinism check across all non-`.godot` files.

---

## 6. Phase 3 Specification — Decentralized Reusable Event Scenes

### 6.1 Runtime Resources, Base Node & Reusable Scenes (`runtime/addons/shinbun_runtime/`)
- **`resources/ShinbunEventPage.gd`** (`@tool class_name ShinbunEventPage extends Resource`): typed per-page metadata (`page_index`, appearance, trigger, `conditions`, `handler_method`) with `resolve_trigger_byte()` and `to_dict()`.
- **`nodes/ShinbunEvent.gd`** (`@tool class_name ShinbunEvent extends Area2D`): base scene-tree event node deriving live grid position from `position`, exposing `to_event_def()`, `has_custom_page_execution()`, `execute_page()`, `get_referenced_switches()`, `get_inspector_summary_lines()`, and editor-only badge drawing.
- **Reusable scenes & scripts under `scenes/events/`:**
  - `ShinbunEvent.tscn` (generic / multi-page / cutscene event host)
  - `WarpDoor.tscn` + `WarpDoor.gd` (map/field warp, transition, optional `SET_SWITCH`, `CLEAR_SWITCH`, SFX)
  - `TreasureChest.tscn` + `TreasureChest.gd` (isolated `treasure_switch_id`, typed `ItemData` reward + gold + switch, SFX before/after messages, opened/closed appearance)
  - `SimpleNPC.tscn` + `SimpleNPC.gd` (single-page single-style dialogue NPC / sign)
  - `ShopEvent.tscn` + `ShopEvent.gd` (item/skill/trade shop linked to typed `ItemData`/`ClassData` arrays, optional BGM & greeting/farewell messages)
  - `InnEvent.tscn` + `InnEvent.gd` (inn cost, optional BGM & greeting/farewell messages)
  - `SavePoint.tscn` + `SavePoint.gd` (direct or Yes/No save prompt with optional SFX)

### 6.2 Classifier & Emitter (`converter/mcr_transcoder/`)
- **`event_classifier.py`** (pure, deterministic, Python 3.8+): classifies events into `warp_door`, `treasure_chest`, `simple_npc`, `shop`, `inn`, `save_point`, or `generic`, strips trailing `END`, rejects unhandled opcodes, and plans minimal deduplicated handler methods (omitting 0-command stubs and sharing identical clone handlers).
- **`godot_emitter.py`**: emits instanced event scenes on `Map_*.tscn` with `ShinbunEventPage` sub-resources for generic events and typed `ItemData`/`ClassData` `ExtResource` links on `TreasureChest`/`ShopEvent`; retires `EVENT_DEFS` and `get_event_defs()` from `scripts/maps/map_*_events.gd`.

### 6.3 Runtime & Editor Integration
- **`EventDirector.gd`**: binds scene `ShinbunEvent` nodes (with dense index remapping for clones and backward-compatible legacy `EVENT_DEFS` fallback), executes custom node pages / node-local methods / map-script handlers, applies `CALL_EVENT` page takeover even on 0-command pages, and collects switches from both event nodes and deduplicated clone handlers.
- **`GameRegistry.gd`**: scans `Map_*.tscn` for `WarpDoor` destinations and event switches/treasure switches alongside script regex scans.
- **`EventInspectorDock.gd` & `plugin.gd`**: discover `ShinbunEvent` nodes, display reusable scene tags and Inspector summary lines, and keep editor focus on reusable nodes when inspecting without a map script handler.

### 6.4 Phase 3 Verification Gate
1. Unit & headless tests in `tests/unit/test_decentralized_events.py` (plus updated `tests/unit/test_semantic_analyzer.py`).
2. Full test suite:
   `python3 -m unittest tests/unit/test_no_hardcoded_game.py tests/unit/test_binary_parsers.py tests/unit/test_playtest_debug_mode.py tests/unit/test_runtime_upgrades.py tests/unit/test_semantic_analyzer.py tests/unit/test_typed_database_and_zones.py tests/unit/test_decentralized_events.py`
3. Headless checks on `./runtime` and freshly emitted `build_godot_native/<game>` (before and after `--import --quit`, plus binding every `Map_*.tscn`).
4. Double transcode determinism check across all non-`.godot` files.

---

## 7. Phase 4 Specification — Godot Composition & Escape-Hatch Components

### 7.1 Opt-in Bridge Nodes (`runtime/addons/shinbun_runtime/nodes/`)
All three components are `@tool` scripts extending `Node` (compatible with 2D, 3D/HD-2D, and Control scene trees), guard runtime autoload connections with `Engine.is_editor_hint()`, resolve autoloads safely via `get_node_or_null("/root/...")`, expose Inspector configuration warnings, and report switch references via `get_referenced_switches()`.

- **`FlagListener.gd` (`@tool class_name FlagListener extends Node`):**
  - Connects `GameRegistry` flags (`flag_key`), integer `switch_id`, or isolated `treasure_switch_id` (with optional `invert`) to native Godot nodes (`PointLight2D`, `GPUParticles2D`, `Area2D`, `CollisionShape2D`, `OmniLight3D`, shaders, or custom scripts).
  - Supports `SIGNALS_ONLY`, `TOGGLE_VISIBLE`, `TOGGLE_ENABLED` (`emitting` -> `enabled` -> `monitoring` -> inverted `disabled` -> `visible`), `TOGGLE_PROCESS_MODE`, `SET_PROPERTY` (`str_to_var()` string expression with raw-string fallback), `CALL_METHODS`, and `PLAY_ANIMATION` across `target_node` and `additional_targets`.
  - Deduplicates state transitions so simultaneous `switch_changed` and `flag_changed` signals never double-fire actions or signals, and re-syncs automatically on `game_loaded` / `system_loaded`.
- **`AnimationCutsceneHook.gd` (`@tool class_name AnimationCutsceneHook extends Node`):**
  - Connects Godot `AnimationPlayer` timelines to RPG Maker events, flags, and runtime lifecycle controls (`lock_player_input`, `wait_for_completion`, `hide_party_during_cutscene`, `release_camera_clamp_during_cutscene`, `play_once`, `skip_if_flag_key`/`skip_if_switch_id`, `seek_end_when_skipped`).
  - Supports manual calls (`play_cutscene()` / `EventDirector.play_cutscene_hook(hook_id)`) and auto-triggers (`ON_EVENT_STARTED`, `ON_EVENT_FINISHED`, `ON_FLAG_MATCH` with `seek_end_if_already_triggered_on_ready`, `ON_MAP_READY`).
  - Cleans up tokens, signals, party visibility, and camera clamp on completion, cancellation (`cancel_cutscene()`), or `_exit_tree()`.
  - Exposes Call Method track helpers (`set_flag`, `set_switch`, `play_sfx`, `play_bgm`, `flash_screen`, `swing_screen`, `show_message` with pause/resume, `call_map_event`, `change_map`).
- **`PhysicsTriggerBridge.gd` (`@tool class_name PhysicsTriggerBridge extends Node`):**
  - Connects `Area2D`/`Area3D` `body_entered`/`body_exited`/`area_entered`/`area_exited` signals dynamically to `SET_FLAG`, `TOGGLE_FLAG`, `EXECUTE_EVENT_NODE`, `CALL_MAP_EVENT`, `PLAY_CUTSCENE_HOOK`, or `CHANGE_MAP` actions with `required_group`, `one_shot`, `cooldown_sec`, `required_flag_key`/`required_switch_id`, multi-occupant pressure-plate `reset_flag_on_exit`, `ON_INTERACT_INSIDE`, and runtime guards (`ignore_when_event_busy`, `ignore_when_menu_open`, `ignore_when_noclip`).
  - Optional `sync_party_grid_from_body` mode mirrors `Node2D`/`CharacterBody2D` (X/Y) or `Node3D`/`CharacterBody3D` (X/Z) position & velocity into `PartyCaterpillar.sync_external_leader_tile(...)` and can temporarily disable/restore `MapDirector.grid_movement_enabled`.

### 7.2 Supporting Runtime Hooks
- **`EventDirector.gd`:** connects `GameRegistry.flag_changed`, adds token-based `begin_external_cutscene()` / `end_external_cutscene()`, supports `flag_on`/`flag_off` page conditions, adds `find_event_index_for_node()`, `execute_event_node()`, `find_cutscene_hook()`, and `play_cutscene_hook()`, and scans bridge nodes in `get_current_map_referenced_switches()`.
- **`PartyCaterpillar.gd`:** adds `sync_external_leader_tile(tile_pos, facing, emit_step, sync_leader_node_pos)` to keep breadcrumb history and optional `step_completed` touch triggers synchronized with external physics controllers.
- **`Main.gd` & `MapDirector.gd`:** adds `grid_movement_enabled` (default `true`) so 2D/3D physics controllers can opt out of the built-in tile-walk loop while keeping events, menus, battles, and saves intact.

### 7.3 Phase 4 Verification Gate
1. Unit & headless tests in `tests/unit/test_composition_bridges.py`.
2. Full test suite:
   `python3 -m unittest tests/unit/test_no_hardcoded_game.py tests/unit/test_binary_parsers.py tests/unit/test_playtest_debug_mode.py tests/unit/test_runtime_upgrades.py tests/unit/test_semantic_analyzer.py tests/unit/test_typed_database_and_zones.py tests/unit/test_decentralized_events.py tests/unit/test_composition_bridges.py`
3. Headless checks on `./runtime` and synced `build_godot_native/<game>` (before and after `--import --quit`).
4. Double transcode determinism check across all non-`.godot` files.
