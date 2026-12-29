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
| **Phase 2** | Typed Database Resources & Visual Map Metadata | Next |
| **Phase 3** | Decentralized Reusable Event Scenes | Planned |
| **Phase 4** | Godot Composition & Escape-Hatch Components | Planned |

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

## 5. Handoff Contracts for Phases 2–4

- **Phase 2 — Typed Database Resources & Visual Map Metadata:**
  - Replace untyped nested dictionaries in `SystemDatabaseResource` with typed Godot `Resource` classes (`HeroData`, `ItemData`, `MonsterData`, `MagicData`, `ClassData`) emitted as individual `.tres` files under `resources/` for Inspector editing and drag-and-drop.
  - Replace inline `encounter_zone` script dictionaries with visual `EncounterZone2D` nodes on map scenes (draggable rectangles with `@export` monster lists, probability level, and battle BGM).
- **Phase 3 — Decentralized Reusable Event Scenes:**
  - Pattern-classify common events during emission into reusable Inspector-driven base scenes (`WarpDoor.tscn`, `TreasureChest.tscn`, `SimpleNPC.tscn`, `ShopEvent.tscn`, `InnEvent.tscn`, `SavePoint.tscn`) and self-contained `ShinbunEvent` nodes (preserving `CALL_EVENT` ID lookup and clone linkage).
  - Retire `EVENT_DEFS` bloat and shrink per-map scripts to focused scripts only for complex/cutscene events.
- **Phase 4 — Godot Composition & Escape-Hatch Components:**
  - Add opt-in `shinbun_runtime` bridge nodes (`FlagListener`, `AnimationCutsceneHook`, `PhysicsTriggerBridge`) so creators can connect RPG flags and events to native Godot nodes (`AnimationPlayer`, `PointLight2D`, `GPUParticles2D`, `CharacterBody2D`/`RigidBody2D`, `Area2D`, or 3D/HD-2D scenes) without breaking the default PS1 grid movement engine.
