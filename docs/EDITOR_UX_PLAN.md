# Godot Editor UX & Creator Ergonomics Plan (Phases 5–8)

Detailed design and handoff reference for the next stage of work on the `godot-native-architecture` feature branch in `project-shinbun`.

The goal of Phases 5–8 is to balance two creator mindsets inside Godot 4:
- **RPG Maker-style familiarity:** Visual maps, point-and-click event conditions, readable quest flags, searchable pickers, inline audio auditioning, one-click event creation, and a project-wide Flag Browser.
- **Idiomatic Godot 4 architecture:** Typed `Resource` classes, native node signals, `@tool` gizmos, `EditorInspectorPlugin`, `EditorUndoRedoManager`, custom `@icon` SVGs, and zero-lock-in SceneTree composition.

For the completed Phases 1–4 specification and verification gates, see [`docs/GODOT_NATIVE_PLAN.md`](GODOT_NATIVE_PLAN.md).

---

## 1. Branch, Output & Workflow Conventions

- **Active feature branch:** `godot-native-architecture` (kept on the same branch for GitHub sync convenience).
  - Phases 1–4 are merged to `main` and tagged **`v2-godot-native`**.
  - Original PS1-faithful baseline on `main` is tagged **`v1-ps1-faithful`**.
- **Side-by-side output directory:** `build_godot_native/` (gitignored). Use `shinbun convert --out build_godot_native/<game>` so v1 builds under `build/` stay intact for side-by-side comparison.
- **Bug-fix rule:** Fix core/PS1-fidelity/runtime regressions on `main` first if needed and merge them into `godot-native-architecture` (`git checkout godot-native-architecture && git merge main`). Commit Phases 5–8 editor/ergonomics work directly on `godot-native-architecture`.
- **Compatibility & Guardrails:**
  - Keep Python modules compatible with **Python 3.8+** (`from __future__ import annotations`, no backslashes in f-string expressions, no `match`/`case`).
  - Keep all source, tests, icons, and docs **100% game-agnostic** (`tests/unit/test_no_hardcoded_game.py`).
  - Maintain **deterministic output** across repeated `shinbun convert` runs.
  - Guard all editor-only rendering, caching, and audio preview code behind `Engine.is_editor_hint()` so there is **zero runtime overhead** in gameplay/exported builds.
  - Wrap editor scene mutations (node creation, handle drags, deletions) in **`EditorUndoRedoManager`** so `Ctrl+Z` / `Ctrl+Shift+Z` work natively.
  - Cleanly unregister all custom plugins, docks, signals, and overlays in `plugin._exit_tree()`.

---

## 2. Phase Tracker

| Phase | Title | RPG Maker UX Win | Godot 4 Idiom | Status |
| :--- | :--- | :--- | :--- | :--- |
| **Phase 5** | Event Authoring Ergonomics | Point-and-click conditions, readable quest flags, scannable icons, 24×24 snap | Native Node signals, typed `EventCondition` `Resource`, `@icon` SVGs | Completed |
| **Phase 6** | Visual 2D Viewport Authoring | See NPCs/chests on the map, drag-resize encounter zones, jump across warps | `@tool` live sprite rendering, `EditorPlugin` canvas handles & UndoRedo | Completed |
| **Phase 7** | Smart Inspector Pickers & Auditioning | Pick flags, maps, sprites, and SFX/BGM by name/preview—no memorizing IDs | `EditorInspectorPlugin` custom property editors + editor audio preview | Completed |
| **Phase 8** | Creator Studio Dock & New-Content Workflows | One-click event palette, project-wide Flag Browser, New Map & DB sync wizards | Non-intrusive dock tabs, `EditorUndoRedoManager`, `.tres` auto-registration | Completed |

---

## 3. Phase 5 Detailed Specification — Event Authoring Ergonomics

### 3.1 Native Signals on Reusable Event Nodes
Add native Godot signals so creators can wire particles, lights, custom audio, or scripts directly from Godot's **Node → Signals** tab with zero boilerplate:

- **`runtime/addons/shinbun_runtime/nodes/ShinbunEvent.gd`** (emitted by `EventDirector.gd` around execution so both generic and reusable event nodes fire them):
  - `signal event_triggered(page_index: int)`
  - `signal event_finished(page_index: int)`
- **`runtime/addons/shinbun_runtime/scenes/events/WarpDoor.gd`:**
  - `signal warped(target_map_id: int, target_tile: Vector2i, is_field_warp: bool)`
- **`runtime/addons/shinbun_runtime/scenes/events/TreasureChest.gd`:**
  - `signal opened(reward_item: Resource, reward_gold: int)`
- **`runtime/addons/shinbun_runtime/scenes/events/SimpleNPC.gd`:**
  - `signal talked(dialogue_lines: PackedStringArray)`
- **`runtime/addons/shinbun_runtime/scenes/events/ShopEvent.gd`:**
  - `signal shop_opened(shop_mode: String)`
  - `signal shop_closed(shop_mode: String)`
- **`runtime/addons/shinbun_runtime/scenes/events/InnEvent.gd`:**
  - `signal rested(cost: int)`
- **`runtime/addons/shinbun_runtime/scenes/events/SavePoint.gd`:**
  - `signal save_menu_opened()`
  - `signal save_menu_closed()`

### 3.2 Named `flag_key` Support on Reusable Events
Allow creators authoring new quests to use human-readable flag keys (e.g., `"quest.bridge_repaired"`) without reserving unused PS1 integer switch IDs:

- Add optional `@export_group("Effects & Flags")` (or extend the existing group) on `WarpDoor`, `TreasureChest`, `SimpleNPC`, `ShopEvent`, `InnEvent`, and `SavePoint`:
  - `@export var set_flag_key: String = ""`
  - `@export var clear_flag_key: String = ""`
- During `execute_page()`, execute `GameRegistry.set_flag(set_flag_key, true)` / `GameRegistry.set_flag(clear_flag_key, false)` when non-empty, alongside legacy `set_switch_id` / `clear_switch_id`. Default to `""` so existing transcoded events behave identically.
- Update `get_inspector_summary_lines()` and `get_referenced_switches()` on reusable nodes—plus `EventDirector.get_current_map_referenced_switches()` / `GameRegistry` scanning where relevant—to surface named flag keys cleanly (and resolve registered flag keys to their legacy integer IDs when applicable).

### 3.3 Typed `EventCondition` Resource (`runtime/addons/shinbun_runtime/resources/EventCondition.gd`)
Replace untyped condition dictionaries (`{"type": "switch_on", "switch_id": 12}`) with a typed Inspector-editable resource:

- `@tool class_name EventCondition extends Resource` preloading `ItemData.gd` and `HeroData.gd`.
- `@export` properties:
  - `@export_enum("switch_on", "switch_off", "flag_on", "flag_off", "has_item", "not_has_item", "hero_in_party", "hero_not_in_party", "gold_gte", "gold_lt", "party_size_eq", "party_size_ne", "system_flag_on", "system_flag_off") var condition_type: String = "switch_on"`
  - `@export var switch_id: int = 0`
  - `@export var flag_key: String = ""`
  - `@export var item: _ItemData = null`
  - `@export var item_id: int = 0`
  - `@export var hero: _HeroData = null`
  - `@export var hero_id: int = 0`
  - `@export var amount: int = 0`
  - `@export_enum("Magic:0", "Level:1", "Head:2", "Body:3", "R Hand:4", "L Hand:5", "Access1:6", "Access2:7", "Skill:8", "Gold:9", "Monster:10") var system_flag: int = 0`
- Methods:
  - `to_dict() -> Dictionary` — returns the lossless canonical dict consumed by `EventDirector`, preferring `item.id` / `hero.id` when the resource reference is set (falling back to `item_id` / `hero_id`).
  - `static func from_dict(d: Dictionary) -> EventCondition` — converts legacy condition dicts into typed `EventCondition` instances.
- Runtime & Node updates:
  - Update `ShinbunEventPage.gd` and all 6 reusable event scripts (`WarpDoor`, `TreasureChest`, `SimpleNPC`, `ShopEvent`, `InnEvent`, `SavePoint`) to export typed `Array[_EventCondition]` (e.g., `conditions`, `opened_extra_conditions`, `closed_conditions`), plus a `static func conditions_to_dicts(...)` helper in `ShinbunEvent.gd` and `set_conditions_from_dicts()` convenience helper.
  - Ensure `EventDirector._eval_page_conditions()` accepts both `EventCondition` resources and legacy `Dictionary` entries (keeping full backward compatibility for `EVENT_DEFS` / `INTRO_DEFS`).
- Emitter updates (`converter/mcr_transcoder/godot_emitter.py`):
  - Emit deterministic `EventCondition` sub-resources on `Map_*.tscn` event pages and reusable event nodes, linking existing `ItemData` / `HeroData` `ExtResource` references when available.

### 3.4 Custom `@icon(...)` SVGs (`runtime/addons/shinbun_runtime/icons/`)
Create crisp, deterministic 16×16 SVG icons (using simple shapes, high contrast on Godot's dark editor theme) and attach `@icon("res://addons/shinbun_runtime/icons/<name>.svg")` to all 11 Shinbun node classes:

- `ShinbunEvent`
- `WarpDoor`
- `TreasureChest`
- `SimpleNPC`
- `ShopEvent`
- `InnEvent`
- `SavePoint`
- `EncounterZone2D`
- `FlagListener`
- `AnimationCutsceneHook`
- `PhysicsTriggerBridge`

Ensure `godot_emitter.py` copies `icons/` cleanly with `addons/shinbun_runtime/`.

### 3.5 Default `24×24` 2D Grid Snap on Emitted Map Scenes
- Verify Godot 4.3's exact scene/editor 2D grid-snap metadata keys (confirm how Godot 4.3 serializes snap settings on `CanvasItem`/`Node2D` scenes or editor settings) and emit `24×24` default snap on generated `Map_*.tscn` scenes so dragging events and encounter zones snaps cleanly to tiles out of the box.
- Add an optional editor-only snap helper on `ShinbunEvent` / `EncounterZone2D` only if Godot 4.3 does not persist per-scene 2D grid snap directly in `.tscn`.
- **Verification note (Godot 4.3):** Inspecting `CanvasItemEditor` in the Godot 4.3.stable binary confirms that `grid_snap_active`, `primary_grid_step`, and `grid_offset` live in editor state (not `.tscn` `_edit_*` node metadata). Emitted `Map_*.tscn` root nodes therefore store `metadata/shinbun_grid_step = Vector2i(24, 24)` and `metadata/shinbun_grid_snap = true`, paired with opt-in `Engine.is_editor_hint()`-guarded `snap_position_to_grid()` / `NOTIFICATION_LOCAL_TRANSFORM_CHANGED` snap helpers on `ShinbunEvent` and `EncounterZone2D` (zero runtime overhead).

### 3.6 Phase 5 Verification Gate
1. Add `tests/unit/test_event_ergonomics.py` covering:
   - All native signals exist and fire during execution (`event_triggered`/`event_finished`, `warped`, `opened`, `talked`, `shop_opened`/`shop_closed`, `rested`, `save_menu_opened`/`save_menu_closed`).
   - Named `set_flag_key` / `clear_flag_key` execution via `GameRegistry.set_flag()`, summary lines, and referenced flag reporting.
   - `EventCondition` round-trip (`from_dict` / `to_dict`) across all 14 condition types, resource priority (`item.id`/`hero.id`), and legacy `Dictionary` fallback in `EventDirector`.
   - All 11 `@icon` SVG files exist, parse as valid SVG, and match their script `@icon(...)` paths.
   - `godot_emitter.py` emits deterministic `EventCondition` sub-resources and grid-snap defaults across double transcodes.
2. Run the full unit test suite:
   `python3 -m unittest discover -s tests/unit -v`
3. Verify `./runtime` headlessly:
   `godot --headless --path ./runtime --quit`
4. Transcode into `build_godot_native/<game>`, verify headlessly (both before and after `--import --quit`), and confirm double-transcode byte-level determinism across all non-`.godot` files.

---

## 4. Phase 6 Specification — Visual 2D Viewport Authoring

### 4.1 Live `@tool` In-Viewport Sprite Previews on `ShinbunEvent`
- Factor out a shared editor-safe sprite preview helper (e.g., `runtime/addons/shinbun_runtime/editor/SpritePreviewHelper.gd` or static helper on `ShinbunEvent.gd`) reusing the frame/facing/flip logic currently in `EventInspectorDock.gd` (`builtin_char`, `custom_char`, and `map_object` textures).
- Render each event's active/base page sprite right on the 2D map canvas inside `_draw()` (guarded by `Engine.is_editor_hint()`), updating immediately via Inspector setters when `sprite_type`, `sprite_file`, `sprite_id`, or `initial_facing` changes.
- Keep the tinted `24×24` box + letter badge for invisible triggers (`WarpDoor`, cutscene hosts) and switch to a clean sprite render with a subtle corner badge/selection outline for visible events.

### 4.2 Interactive 2D Drag Handles for `EncounterZone2D`
- Implement `_handles`, `_edit`, `_forward_canvas_draw_over_viewport`, and `_forward_canvas_gui_input` in `plugin.gd` (or a delegated helper) when an `EncounterZone2D` is selected.
- Render corner/edge drag handles in viewport space; dragging snaps to `tile_size` (24 px), resizes `zone_tiles` (and adjusts `position` for top/left edges, clamping minimum size to `1×1`), and commits via `EditorUndoRedoManager`.

### 4.3 Warp Destination Callouts & Quick Navigation
- When a `WarpDoor` is selected in the 2D viewport, draw a clean destination callout (`→ Map XX: Name (x, y)` or `→ Field #N (Town #T)`) resolved from `system_database.tres` when available.
- Add a **"Jump to Target Map"** button in `EventInspectorDock.gd` (shown when inspecting a `WarpDoor`) that opens the target `Map_*.tscn` scene via `EditorInterface.open_scene_from_path()`.

### 4.4 Phase 6 Verification Gate
- Headless tests verifying sprite-frame resolution (valid & missing textures), `EncounterZone2D` drag-handle resize math (including negative/top-left dragging and minimum clamp), and `WarpDoor` target lookup.
- Verify zero runtime overhead when `not Engine.is_editor_hint()`.
- Full unit suite + headless `./runtime` and `build_godot_native/<game>` checks.

---

## 5. Phase 7 Specification — Smart Inspector Pickers & Audio Auditioning

### 5.1 Shared Editor Data Cache (`editor/ShinbunEditorCache.gd`)
- Lightweight `@tool` index loading and caching:
  - `res://resources/system_database.tres` (maps, field maps, items, heroes, classes, magics, monsters)
  - `res://resources/flag_registry.tres` (keys, IDs, namespaces, scopes, descriptions)
  - `res://audio/manifest.json` (SFX and BGM IDs, names, paths)
  - `res://assets/sprites/` (categorized `builtin_char`, `custom_char`, and `map_object` textures)
- Invalidate and refresh cleanly when resources change or when the dock's `↻` button is pressed.

### 5.2 Custom `EditorInspectorPlugin` (`editor/ShinbunInspectorPlugin.gd`)
Register/unregister cleanly in `plugin.gd` (`add_inspector_plugin` / `remove_inspector_plugin`) to attach custom `EditorProperty` pickers without changing underlying exported types:

- **Flag Picker** (`flag_key`, `set_flag_key`, `clear_flag_key`, `switch_id`, `treasure_switch_id` on Shinbun nodes and `EventCondition`): Searchable popup listing every `FlagRegistryResource` entry with scope badge + description, plus inline entry for brand-new custom flag keys.
- **Map & Field Map Picker** (`target_map_id`, `field_id` on `WarpDoor`, `PhysicsTriggerBridge`, etc.): Displays `#04 — <Map Name>` instead of bare `4`, paired with an inline **Open Map** button.
- **SFX & BGM Picker with Inline Audition** (`warp_sfx_id`, `open_sfx_id`, `save_sfx_id`, `battle_bgm_id`, `shop_bgm_id`, `inn_bgm_id`): Searchable dropdown backed by `audio/manifest.json` with a compact `▶` / `■` preview button driving a single editor-only `AudioStreamPlayer` (stopped cleanly on deselection or `_exit_tree()`).
- **Visual Sprite Thumbnail Picker** (`sprite_file` / `sprite_id` on `ShinbunEvent` subclasses and `ShinbunEventPage`): Thumbnail grid popup browsing extracted `builtin_char`, `custom_char`, and `map_object` sprites that sets `sprite_type`, `sprite_id`, and `sprite_file` together in one click.

### 5.3 Phase 7 Verification Gate
- Unit & headless tests verifying `ShinbunEditorCache` parsing (including graceful handling when `flag_registry.tres` or `audio/manifest.json` is absent), property-matching rules for `ShinbunInspectorPlugin`, and clean unload in `plugin._exit_tree()`.
- Full unit suite + headless `./runtime` and `build_godot_native/<game>` checks.

---

## 6. Phase 8 Specification — Creator Studio Dock & New-Content Workflows

### 6.1 One-Click "Add Event ▾" Palette in `EventInspectorDock.gd`
- Compact toolbar dropdown (`MenuButton`) to instance any of:
  - Reusable events: `SimpleNPC`, `TreasureChest`, `WarpDoor`, `ShopEvent`, `InnEvent`, `SavePoint`, `Generic Event` (`ShinbunEvent`)
  - Map metadata: `EncounterZone2D`
  - Composition bridges: `FlagListener`, `AnimationCutsceneHook`, `PhysicsTriggerBridge`
- Places nodes under `Events` (or `EncounterZones` / map root as appropriate), assigns the next free `event_index`, snaps to the `24×24` grid near the current 2D viewport center, sets `owner = edited_scene_root`, selects the new node, and wraps the entire operation in `EditorUndoRedoManager`.

### 6.2 Project-Wide "Flags" Tab in the Bottom Dock
- Add a tab bar switching between **Events** (existing inspector) and **Flags**:
  - Searchable/filterable view of `resources/flag_registry.tres` grouped by scope (`global`, `map_local`, `event_local`, `treasure`, `custom`).
  - Rename keys and edit descriptions in place (persisting safely via `ResourceSaver.save()`).
  - Add brand-new custom flags without PS1 integer IDs.
  - Display every map/event reference reading or writing each flag; clicking a reference opens that `Map_*.tscn` and selects the target event.

### 6.3 Database Auto-Sync & "New Map" Wizard
- **Sync Database Resources** button (in the dock and/or `SystemDatabaseResource` Inspector):
  - Scans `resources/{heroes,classes,items,magics,monsters}/` and `scenes/maps/`.
  - Assigns the next free ID to any newly created `.tres` asset (never overwriting existing IDs), registers it in `system_database.tres` (and `map_directory`), and sorts deterministically so repeated syncs are idempotent.
- **New Map Wizard:**
  - Lightweight `ConfirmationDialog` prompting for map name, optional tileset `.tres`, and map dimensions.
  - Creates a ready-to-paint `scenes/maps/Map_XX_<Name>.tscn` with standard hierarchy (`GroundLayer1`, `ObjectLayer2`, `YSortLayer2`, `OverheadLayer2`, `EncounterZones`, `Events`, `24×24` grid snap) plus a starter `scripts/maps/map_xx_<name>_events.gd` and registers the new map in `system_database.tres` (`map_directory`).

### 6.4 Refresh Standalone `runtime/` Demo Scene & Docs
- Update `runtime/scenes/maps/Map_01_Demo.tscn` to showcase the modern Godot-native node set (`SimpleNPC`, `EncounterZone2D`, typed `EventCondition`, `FlagListener`) so opening `./runtime` and running CI exercises Phases 1–8 directly (legacy `EVENT_DEFS` compatibility stays covered by unit tests).
- Update `docs/GODOT_GUIDE.md`, `docs/ARCHITECTURE.md`, `README.md`, and `AGENTS.md` to document the new editor tools and workflows.

### 6.5 Phase 8 Verification Gate
- Unit & headless tests for UndoRedo-safe node creation, `FlagRegistryResource` in-place edits, DB/map auto-sync idempotency & determinism, and New Map Wizard scene validity.
- Full unit suite + headless `./runtime` and `build_godot_native/<game>` checks + double-transcode determinism check.
