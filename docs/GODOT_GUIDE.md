# Godot 4 Editing & Customization Guide

Once `shinbun convert` finishes, `build/<game_title>/` is a complete, self-contained **Godot 4.3+** project. Nothing is compiled into an opaque binary blob—every map is a Godot scene, every event script is typed GDScript 2.0, and every database entry and engine behavior is exposed for editing.

---

## 1. Generated Project Layout

```text
build/<game_title>/
├── project.godot                   # Configured for 312x224 native viewport (936x672 window), 60 FPS, Nearest filter
├── icon.svg
├── addons/shinbun_runtime/         # Self-contained Godot 4 plugin & runtime framework
│   ├── plugin.cfg / plugin.gd      # Registers the "Shinbun Events" dock & EditorDebugBridge
│   ├── audio/SpuBgmPlayer.gd       # Real-time PS1 SPU wavetable BGM sequencer
│   ├── debug/PlaytestDebugUI.gd    # Editor Playtest Debug Menu & compact HUD overlay
│   ├── editor/                     # EventInspectorDock.gd, EditorDebugBridge.gd
│   ├── autoloads/                  # GameRegistry, ScreenFX, AudioDirector, PartyCaterpillar,
│   │                               # BattleSystem, MenuStack, EventDirector, MapDirector, TouchControls, TitleSaveMenu
│   ├── nodes/                      # ShinbunEvent.gd, EncounterZone2D.gd, FlagListener.gd,
│   │                               # AnimationCutsceneHook.gd, PhysicsTriggerBridge.gd
│   ├── resources/                  # SystemDatabaseResource.gd, HeroData.gd, ClassData.gd, ItemData.gd,
│   │                               # MagicData.gd, MonsterData.gd, FlagRegistryResource.gd, FlagDefinition.gd,
│   │                               # ShinbunEventPage.gd, SpuBgmBank.gd
│   ├── ui/                         # SaveSlotHelper.gd (thumbnail save-slot card helpers)
│   └── scenes/                     # Main.tscn, Main.gd, BattleScene.tscn
│       └── events/                 # ShinbunEvent.tscn, WarpDoor.tscn, TreasureChest.tscn,
│                                   # SimpleNPC.tscn, ShopEvent.tscn, InnEvent.tscn, SavePoint.tscn
├── scenes/maps/                    # Map_<id>_<name>.tscn (TileMapLayer, EncounterZones, instanced event scenes)
├── scripts/
│   ├── game_ids.gd                 # class_name GameIds (Items, Heroes, Monsters, Magics, Classes, Maps, Flags...)
│   └── maps/                       # map_<id>_<name>_events.gd (INTRO_DEFS & deduplicated async cutscene handlers)
├── resources/
│   ├── system_database.tres        # Editable SystemDatabaseResource referencing typed .tres arrays
│   ├── flag_registry.tres          # Editable FlagRegistryResource (scopes, keys, descriptions)
│   ├── heroes/ classes/ items/ magics/ monsters/   # Individual typed .tres database resources
│   └── tilesets/                   # Native Godot TileSet .tres files (collision + animated CLUT tiles)
├── assets/                         # Extracted RTP + Anime Maker PNGs (tilesets, sprites, UI, titles, effects)
├── audio/                          # SPU ADPCM .wav SFX, .mid sequences, synthesized .ogg BGM, manifest.json
└── data/                           # JSON exports (system.json, engine_tables.json, maps/*.json)
```

---

## 2. The "Shinbun Events" Creator Studio Dock & Editor Tools

Project Shinbun enables its editor plugin (`res://addons/shinbun_runtime/plugin.cfg`) automatically in every generated project. When you open any map scene (`scenes/maps/Map_*.tscn`) in the Godot Editor, look at the bottom panel for **Shinbun Events**:

- **Live Scene & Selection Sync:** Selecting any `ShinbunEvent` or reusable event node (`WarpDoor`, `TreasureChest`, `SimpleNPC`, `ShopEvent`, `InnEvent`, `SavePoint`) in the Scene tree automatically selects that event in the dock and opens the **Shinbun Events** panel.
- **Filter & Browse:** Search events by ID, grid coordinates `(x, y)`, trigger type, event tag, or sprite name; map intro scripts appear right alongside placed events.
- **Multi-Page & Semantic Inspection:** Switch between event pages (`Page 1`, `Page 2`, ...) to inspect typed `EventCondition` resources (with semantic flag `key`, `scope`, and `description` from `res://resources/flag_registry.tres`), sprite previews, movement type, facing, reusable event type tags, and Inspector summary lines.
- **Readable vs. Raw Script View:** Toggle between a human-friendly decoded summary of commands and the generated GDScript lines, or click the script button to jump directly to that exact function line in Godot's Script editor. Reusable event scenes without a map script handler keep Inspector focus on the node itself so you can edit their properties directly.
- **Native Event Signals & Named Flags:** All event nodes emit native Godot signals (`event_triggered`/`event_finished`, `warped`, `opened`, `talked`, `shop_opened`/`shop_closed`, `rested`, `save_menu_opened`/`save_menu_closed`) so you can wire lights, particles, or custom scripts directly from Godot's **Node → Signals** tab. Reusable events also expose `set_flag_key` / `clear_flag_key` for human-readable custom flags with no PS1 integer switch ID required.
- **Visual 2D Viewport Authoring:**
  - Live `@tool` sprite previews render NPCs, chests, and map objects directly on the 2D canvas, updating as you change sprite or facing properties.
  - Selecting an `EncounterZone2D` reveals interactive corner/edge drag handles snapped to `24×24` tiles and backed by `EditorUndoRedoManager` (`Ctrl+Z` / `Ctrl+Shift+Z`).
  - Selecting a `WarpDoor` draws a destination callout (`→ Map XX: Name (x, y)` or field map target) and enables the **Jump to Target Map** button in the dock.
- **Smart Inspector Pickers & Audio Auditioning:** `ShinbunInspectorPlugin` attaches searchable pickers for flags/switches (including custom flags), maps/field maps (with inline **Open Map**), visual sprite thumbnail selection, and SFX/BGM dropdowns with inline `▶` / `■` editor audio previewing.
- **Creator Studio Workflows:**
  - **`Add Event ▾` Palette:** One-click menu to spawn `SimpleNPC`, `TreasureChest`, `WarpDoor`, `ShopEvent`, `InnEvent`, `SavePoint`, `Generic Event (ShinbunEvent)`, `EncounterZone2D`, `FlagListener`, `AnimationCutsceneHook`, or `PhysicsTriggerBridge` snapped to the `24×24` grid near the 2D viewport center with full Undo/Redo support.
  - **`Flags` Browser Tab:** Project-wide searchable browser grouped by scope (`global`, `map_local`, `event_local`, `treasure`, `custom`). Rename flag keys, edit descriptions, add or delete custom flags (`id = -1`), and double-click any map/event reference (combined from `flag_registry.tres` and live scene/script scanning) to open the target map and select that event.
  - **`Sync DB` Button:** Available in both the dock toolbar and the `SystemDatabaseResource` Inspector header. Scans `resources/{heroes,classes,items,magics,monsters}/` and `scenes/maps/`, assigns the next free ID to new/colliding `.tres` files without overwriting existing IDs, registers new maps in `map_directory`, and sorts deterministically for idempotency.
  - **`New Map...` Wizard:** Creates a ready-to-paint `scenes/maps/Map_XX_<Name>.tscn` (with `GroundLayer1`, `ObjectLayer2`, `YSortLayer2`, `OverheadLayer2`, `EncounterZones`, `Events`, and `24×24` snap metadata) plus a starter `scripts/maps/map_xx_<name>_events.gd` and registers it in `system_database.tres`.

---

## 3. Playtest Debug Mode

When you launch a project from the Godot Editor (`OS.has_feature("editor")` or `EngineDebugger.is_active()`), `shinbun_runtime` automatically enables **Playtest Debug Mode**. In exported game builds (`template` / `standalone` without `editor`), all Playtest Debug options, hotkeys, and menus are strictly disabled.

### Opening & Hotkeys
- **Debug Menu:** Open via **Title Screen → Debug**, **Pause Menu → System → Playtest Debug...**, or press **`F9`** (`shinbun_debug_menu`) at any time outside cutscenes and battles.
- **Compact HUD Overlay:** Press **`F10`** (`shinbun_debug_hud`) or toggle **Debug HUD** in the Debug Menu to show live Map ID/name, `(X, Y)` tile, facing, active BGM ID, encounter step count / zone probability, and active debug flags.
- **Live Event Inspection:** Press **`F8`** (`shinbun_debug_inspect`) on any map—or use **Inspect Event (Editor)** inside the Debug Menu—to inspect the event in front of or under the player (or pick any event on the map). Through `EditorDebugBridge.gd` (`EngineDebugger` + local IPC fallback), Godot automatically opens the map scene, selects the `Ev_*` node, opens the **Shinbun Events** bottom dock on the active page tab, and opens the map script at the target function line.
- **Noclip Traversal:** Hold **`Ctrl`** or **`R1`** (`shinbun_debug_noclip` / `shinbun_r1` on gamepad or mobile onscreen `R1`), or toggle **Noclip** in the Debug Menu, to walk through walls and bypass **all** map events (blocking touch, step-on touch, overlap, and autonomous NPC touch) while staying clamped within map bounds. The party renders translucent above objects (`z_index = 11`) while Noclip is active.

### Debug Menu Tools
- **Map Selection / Warp:** Warp to any dungeon/town map using automatically discovered in-game entry locations (game start, field map towns, incoming `change_map` warps, escape points) or custom `(X, Y)` coordinates, or jump directly to any Field/World Map.
- **Encounters (Session Override):** Toggle random encounters ON/OFF for the current session without modifying the underlying saved `encounters_enabled` flag.
- **Party, Level & Skills:** Add/remove roster heroes, change party leader, full heal/revive, set any hero's level (`1..99`, recalculating stats/EXP/spells up or down), adjust Skill Levels, and learn Skills—checking hero eligibility, level, previous skill, and stat requirements while automatically adding any required weapon/item and activating any required switch.
- **Items & Currency:** Add/remove any database item (with `All / Weapon / Armor / Med / Key` category filters and `±1` / `+10` steps) and adjust currency using the game's configured currency term.
- **Switches & Variables:** Inspect and toggle **Near SW** (current map switches & treasure switches sorted by proximity to the player), **By Map** (switches grouped by map with the current map first), **All SW** (all Event Switches), **Treasures** (all Treasure Switches), **Vars** (Variables), and **Disabled** (per-map Disabled Events). When `res://resources/flag_registry.tres` is present, switch lists display each flag's semantic `key`, `scope`, and `description` alongside its numeric ID.
- **Battle Test & Battle Debug:** Build a 1–6 monster formation (respecting extra-large monsters) and BGM to run a non-destructive battle test (`BattleSystem.run_battle_test()`). Party HP/MP/status, inventory, and currency are restored afterward, and defeat never triggers Game Over. **Battle God Mode** and **Battle One-Hit KO** can be toggled from either the Debug Menu or mid-battle via **Battle → Config**.
- **Walk Speed:** Cycle `1x`, `2x`, and `4x` overworld walking speed.
- **`[DEBUG]` Save Slot Tagging:** Save files track `"debug_tainted": true` **only** once a gameplay-altering debug action/cheat is used during the run (read-only tools like the Debug HUD, Inspect Event, and non-destructive Battle Tests do not taint saves). Tainted slots display a clear `DEBUG` badge on the right side of the slot card in the Save/Load slot picker, and loading a tainted save preserves the flag until a clean New Game is started.

---

## 4. Editing Maps, Events, and Databases

### Map Scenes (`scenes/maps/Map_*.tscn`)
Each map scene contains dedicated `TileMapLayer` nodes matching PS1 RPG Maker's rendering order:
- `SubGroundLayer0` *(present on maps using a sub-layer)* — Base background layer (`z_index = -1`).
- `GroundLayer1` — Primary Layer 1 ground tiles.
- `ObjectLayer2` — Standard Layer 2 object tiles.
- `YSortLayer2` — Layer 2 tiles that depth-sort dynamically with actors (`z_index = 2`, `y_sort_enabled = true`).
- `OverheadLayer2` — Layer 2 roof/canopy tiles drawn above actors (`z_index = 10`).
- `EncounterZones` — Optional container holding visual `EncounterZone2D` nodes drawn directly in the Godot Editor with translucent rectangles and compact labels. Edit `enabled`, `is_auto`, `zone_tiles`, `prob_level`, `battle_bgm_id`, and drag-and-drop `monsters: Array[MonsterData]` directly in the Inspector.
- `Events` — Y-sorted `Node2D` container holding instanced event scenes:
  - **Reusable Inspector-driven scenes** (`addons/shinbun_runtime/scenes/events/`): `WarpDoor`, `TreasureChest`, `SimpleNPC`, `ShopEvent`, `InnEvent`, and `SavePoint` — configure destinations, rewards, linked `ItemData`/`ClassData` resources, dialogue, prices, SFX, and switches right in the Inspector without touching GDScript.
  - **Generic `ShinbunEvent` nodes:** Used for multi-page, cutscene, or custom events, carrying editable `ShinbunEventPage` sub-resources and optional handler method references.

Tilesets under `resources/tilesets/` are standard Godot `TileSet` resources with physics collision polygons and multi-frame animated atlas tiles for PS1 CLUT-cycling water, torches, and effects. You can paint new tiles directly in Godot's TileMap editor or expand maps beyond original PS1 dimensions.

### Event Scripts (`scripts/maps/map_*_events.gd`) & `scripts/game_ids.gd`
Common events (`WarpDoor`, `TreasureChest`, `SimpleNPC`, `ShopEvent`, `InnEvent`, `SavePoint`) execute directly from their Inspector properties with no script boilerplate. Per-map scripts (`scripts/maps/map_*_events.gd`) are now compact and focused, holding only `INTRO_DEFS` and deduplicated `async`/`await` handlers for complex or cutscene events (reusing identical handlers across clones and retiring legacy `EVENT_DEFS` bloat).

Generated handlers reference readable named constants from `scripts/game_ids.gd` (`class_name GameIds`):
- `GameIds.Items`, `GameIds.Heroes`, `GameIds.Monsters`, `GameIds.Magics`, `GameIds.Classes`
- `GameIds.Maps`, `GameIds.FieldMaps`, `GameIds.Flags`, `GameIds.TreasureFlags`

### Semantic Flag Registry (`resources/flag_registry.tres`)
Every switch referenced across maps, intro pages, classes, and field maps is statically classified into `event_local`, `map_local`, `global`, or isolated `treasure` scope inside `res://resources/flag_registry.tres` (`FlagRegistryResource` of `FlagDefinition` entries). Each entry stores its numeric `id`, `flag_namespace` (`"switch"` or `"treasure"`), human-readable `key`, `scope`, owner IDs, auto-generated `description`, and `references`.

In GDScript, use `GameRegistry.get_flag(key)` / `GameRegistry.set_flag(key, value)` and connect to `GameRegistry.flag_changed(flag_key, value)`—unknown keys are stored automatically in `GameRegistry.custom_flags` and persisted in save files, so you can invent new named quest flags without reserving PS1 integer switch IDs.

### Typed Game Database (`resources/system_database.tres` & `resources/*/*.tres`)
Each database entry is emitted as its own typed Godot `Resource` file for direct Inspector editing and drag-and-drop reuse:
- `resources/heroes/*.tres` (`HeroData`)
- `resources/classes/*.tres` (`ClassData`)
- `resources/items/*.tres` (`ItemData`)
- `resources/magics/*.tres` (`MagicData`)
- `resources/monsters/*.tres` (`MonsterData`)

Open `res://resources/system_database.tres` in Godot's **Inspector** to browse or reorder those typed arrays alongside `terminology`, `title_edit`, `gameplay_edit`, `startup`, `credits`, `config`, `field_maps`, `encounter_zones`, `map_directory`, and `engine_formulas`. `GameRegistry.load_system_database("res://resources/system_database.tres")` loads the resource and populates typed `get_*_resource(id)` lookups at startup, so Inspector edits take effect immediately when you press **F5**.

---

## 5. Customizing Fidelity vs. Freedom (Autoload Inspector Settings)

Because `shinbun_runtime` registers its 10 autoloads in `project.godot`, you can tweak engine rules, visuals, and timings without touching converter code—either in code or by attaching/inspecting the autoload scripts.

### `GameRegistry` (`addons/shinbun_runtime/autoloads/GameRegistry.gd`)
- `enforce_ps1_party_cap` (`bool`, default `false`) — Leave `false` to allow unlimited party size (`max_party_members = 999`), or enable to enforce PS1's 4-member cap.
- `max_inventory_stack` (`int`, default `9999`) / `max_stat_cap` (`int`, default `9999`)
- `respect_game_system_flags` (`bool`, default `true`) — Honors in-game switches that disable Menu, Save, or Run.
- `enforce_ps1_snapshot_cap` (`bool`, default `false`) / `max_snapshots` (`int`, default `20`)
- `save_slot_count` (`int`, default `3`) & `active_save_slot` (`int`) — Multi-slot save helpers (`get_slot_summary()`, `has_any_save()`, `find_most_recent_slot()`, `delete_save_slot()`) and thumbnail helpers (`save_slot_thumbnail()`, `load_slot_thumbnail()`, `capture_viewport_thumbnail()`), plus `debug_tainted` tracking.
- Semantic flags & typed resources: `get_flag(key)` / `set_flag(key, value)`, `signal flag_changed(flag_key, value)`, `custom_flags` (saved in `save_slot_*.json` with backward compatibility), and `get_hero_resource(id)` / `get_class_resource(id)` / `get_item_resource(id)` / `get_magic_resource(id)` / `get_monster_resource(id)`.
- `force_playtest_debug_mode` (`bool`, default `false`) — Forces Playtest Debug Mode on even in exported builds (`is_playtest_debug_available()`).
- InputMap actions `shinbun_menu` (default `M` / Start / Joypad Y), `shinbun_drop` (default `X` / `Delete` / Joypad X), `shinbun_l1`/`shinbun_r1`, and Playtest Debug actions `shinbun_debug_menu` (`F9`), `shinbun_debug_noclip` (`Ctrl` / Joypad `R1`), `shinbun_debug_hud` (`F10`), and `shinbun_debug_inspect` (`F8`).

### `MenuStack` (`addons/shinbun_runtime/autoloads/MenuStack.gd`)
- `use_psx_window_skin` (`bool`, default `true`) — Toggle between authentic PS1 9-slice window skins and modern flat Godot panels.
- `psx_window_skin_style` (`enum`, default `0`):
  - `0`: `Dark Mosaic (PS1 In-Game)`
  - `1`: `Blue Riveted`
  - `2`: `Silver Granite`
  - `3`: `Classic Bevel (OVL[15])`
- `use_psx_bitmap_font` (`bool`, default `true`) & `psx_bitmap_font_shadow` (`bool`, default `true`)
- Modern fallback colors (`window_bg_color`, `window_border_color`, `highlight_color`) and dialogue speeds (`typewriter_cps`, `message1_scroll_px_per_sec`, `balloon_expand_sec`).
- Multi-slot Save/Load UI (`open_save_menu()`, `open_load_menu()`, with `[DEBUG]` badges on debug-tainted saves) and `game_over_auto_load_save` (reloads `active_save_slot` or `find_most_recent_slot()` across all slots).
- `show_debug_settings` (`bool`, default `false`) — Inspector override to expose Playtest Debug Mode (`open_debug_menu()`, `show_debug_toast()`) outside the Godot Editor.
- Extension hooks for custom Save/Load UIs: `custom_save_load_handler` (`set_custom_save_load_handler()` / `clear_custom_save_load_handler()`), `save_menu_requested(source)` / `load_menu_requested(source)` signals with `claim_save_load_request()` / `complete_save_load_request()`, `close_pause_menu()`, `set_pause_status_message()`, `get_active_mode()`, and `get_cached_save_thumbnail()`.

### `BattleSystem` (`addons/shinbun_runtime/autoloads/BattleSystem.gd`)
- `battle_bg_mode` (`enum`, default `0`):
  - `0`: `Dimmed Map (PS1 Authentic)` — Captures the live map framebuffer and dims it (PS1 `OVL[15]` style).
  - `1`: `Custom Texture` — Uses `custom_battle_bg_texture`.
  - `2`: `Title BG Fallback` — Uses `fallback_title_bg_id`.
- `battle_map_dim_color`, `battle_enter_dim_sec`, and battle SFX IDs (`battle_start_sfx`, `battle_victory_sfx`, `battle_flee_sfx`, `choice_confirm_sfx`, `cursor_move_sfx`).
- `run_battle_test(monster_ids, battle_bgm_id)` — Non-destructive battle tester that snapshots/restores party, inventory, and currency and suppresses Game Over on defeat; battle `Config` also exposes God Mode and One-Hit KO toggles during Playtest Debug Mode.

### `ScreenFX` (`addons/shinbun_runtime/autoloads/ScreenFX.gd`)
- `use_ps1_stepped_fade` (`bool`, default `true`) & `ps1_fade_steps` (`int`, default `8`) — Toggle stepped PS1 hardware fades vs. smooth linear fades.
- `use_psx_title_bitmap_font` (`bool`, default `true`) — Uses the `24×24` calligraphic PSX title bitmap font (`COMDATA[802]`).
- Timings: `default_fade_sec` (`1.0`), `teleport_fade_sec` (`40/60`), `color_fade_sec` (`80/60`), `camera_shift_sec_per_tile` (`0.2`), `swing_screen_frames` (`16`).
- `is_title_overlay_active()` — Public check for whether a `DISPLAY_TITLE` cutscene overlay is active.

### `MapDirector` & `Main` (`addons/shinbun_runtime/autoloads/MapDirector.gd`, `scenes/Main.gd`)
- `open_pause_on_cancel` (`bool`, default `true`) — Controls whether `ui_cancel` opens the pause menu on the overworld and field map (`shinbun_menu` always opens it).
- `use_custom_title_screen` (`bool`, default `false`) — Suppresses the stock `TitleScreen` layer and stock title input so a custom title overlay can plug in cleanly.
- Public state/lifecycle API: `title_entered` and `title_exited` signals, `is_on_title()`, `is_in_field_map()`, and `start_new_game()`.
- Camera clamping API: `set_camera_clamp_enabled(enabled, snap_camera)` and `get_camera_clamp_enabled()` (automatically restored on `return_to_title()`).

### `TouchControls` (`addons/shinbun_runtime/autoloads/TouchControls.gd`)
- Automatically activates on mobile platforms (`mobile`, `android`, `ios`, `web_android`, `web_ios`) or when `input_devices/pointing/emulate_touch_from_mouse` is `true`, staying disabled on desktop and headless builds by default.
- Supports user-selectable `Auto`, `On`, and `Off` display modes (`Touch Pad` / `Touch Controls` in Title Options and Pause → System Settings, persisted to `user://touch_controls_settings.json`). In `Auto` mode, the on-screen controller automatically hides when a Bluetooth/connected gamepad or physical keyboard input is detected.
- Renders a safe-area-aware multi-touch D-pad, 4-button diamond (`OK` -> `ui_accept`, `BACK` -> `ui_cancel`, `MENU` -> `shinbun_menu`, `DROP` -> `shinbun_drop`), and shoulder buttons (`L1` -> `shinbun_l1`, `R1` -> `shinbun_r1`) and frames runtime layers inside a centered widescreen `SubViewport`.
- Testing & custom overlay API: `set_force_enabled(enabled)`, `clear_force_enabled()`, `set_display_mode(mode, persist)`, `cycle_display_mode(step, persist)`, `extra_framed_autoloads`, `register_framed_overlay(target)`, and `unregister_framed_overlay(target)`.

### `TitleSaveMenu` & `SaveSlotHelper` (`addons/shinbun_runtime/autoloads/TitleSaveMenu.gd`, `ui/SaveSlotHelper.gd`)
- Enabled by default (`enabled = true`, toggleable via Inspector or `TitleSaveMenu.set_enabled(false)` to fall back to the minimal stock `Main`/`MenuStack` title and slot picker).
- Renders the looping Title Screen attract cycle (`black_hold_sec`, `title_hold_sec`, 2x PS1 fade curves), blurred/dimmed Start Menu (`blur_enabled`, `blur_target_amount`, `blur_target_dim`), 3-slot `Select File` / in-game Save/Load cards with `104×68` screenshot thumbnails and right-side `DEBUG` badges (`ui/SaveSlotHelper.gd`), and Title Options (`Music Vol`, `SFX Vol`, `Audio`, `Battle Msg`, `Window Skin`, `Touch Controls`), plus editor-only **Debug** submenu access.

### `PartyCaterpillar`, `EventDirector`, & `AudioDirector`
- **`PartyCaterpillar.gd`:** `tile_size` (`24`), `hero_step_duration_sec` (`0.2`), `fast_step_duration_sec` (`0.125`), `hero_repeat_interval_ms` (`125`), plus `sync_external_leader_tile()` for external physics controllers.
- **`EventDirector.gd`:** `allow_npc_turn_to_face` (`true`), `npc_step_duration_sec` (`0.2`), `npc_fast_step_duration_sec` (`0.125`), `max_page_loops` (`64`), plus `begin_external_cutscene()`/`end_external_cutscene()`, `execute_event_node()`, `play_cutscene_hook()`, and `flag_on`/`flag_off` page conditions.
- **`AudioDirector.gd`:** `audio_enabled` (`true`), `sfx_pool_size` (`8`), `base_bgm_volume_db` (`-4.0`), `pitch_table_semitones`, `bgm_loop_offsets`.

### Opt-in Composition Bridge Nodes (`addons/shinbun_runtime/nodes/`)
These `@tool` nodes are completely opt-in and preserve the default PS1 tile-grid engine unless attached to a scene:
- **`FlagListener`:** Binds a `FlagRegistry` `flag_key`, `switch_id`, or `treasure_switch_id` to native Godot nodes (`PointLight2D`, `GPUParticles2D`, `Area2D`, `CollisionShape2D`, `OmniLight3D`, `AnimationPlayer`, shaders, or custom scripts) via signals, visibility/enable/process toggles, `str_to_var()` property expressions, method calls, or animation playback.
- **`AnimationCutsceneHook`:** Wraps an `AnimationPlayer` timeline with `EventDirector` input locking, optional party hiding and camera clamp release, `play_once`/skip-flag end-pose seeking, auto-triggers (`ON_EVENT_STARTED`, `ON_EVENT_FINISHED`, `ON_FLAG_MATCH`, `ON_MAP_READY`), and Call Method track helpers (`set_flag`, `set_switch`, `play_sfx`, `play_bgm`, `flash_screen`, `swing_screen`, `show_message`, `call_map_event`, `change_map`).
- **`PhysicsTriggerBridge`:** Connects `Area2D`/`Area3D` overlaps (bodies or areas) to flags (including multi-occupant pressure-plate `reset_flag_on_exit`), `ShinbunEvent` nodes, `CALL_MAP_EVENT`, cutscene hooks, or map warps, with optional `sync_party_grid_from_body` mode to mirror a `CharacterBody2D`/`CharacterBody3D` into `PartyCaterpillar` and toggle `MapDirector.grid_movement_enabled`.

**Quick Recipes:**
- *Dynamic torch/door lighting:* Add a `FlagListener` child to a `PointLight2D` or `GPUParticles2D`, set `flag_key` (or `switch_id`), choose `TOGGLE_ENABLED`, and assign the parent as `target_node`.
- *Timeline cutscene:* Attach an `AnimationCutsceneHook` pointing to an `AnimationPlayer`, set `auto_trigger` to `ON_EVENT_FINISHED` or `ON_FLAG_MATCH`, and call `show_message`/`set_flag`/`play_sfx` directly from an Animation Call Method track.
- *Pressure plate or physics zone:* Add a `PhysicsTriggerBridge` next to an `Area2D`/`Area3D`, set action `SET_FLAG` with `reset_flag_on_exit = true` (supports multiple occupants), or enable `sync_party_grid_from_body` when driving movement with a custom `CharacterBody2D`/`CharacterBody3D`.

---

## 6. Exporting Your Game (Desktop, Web, Mobile)

Generated projects default to Godot's **GL Compatibility** renderer (`--renderer compatibility`), which gives maximum compatibility across:
- **Windows / macOS / Linux** desktops
- **Web (HTML5 / WebGL2)** browser builds
- **Android / iOS** mobile devices

If you are targeting high-end Desktop or Mobile exclusively and want to switch renderers at conversion time, pass `--renderer forward_plus` or `--renderer mobile` to `shinbun convert` (or change the rendering method inside Godot's **Project Settings**).
