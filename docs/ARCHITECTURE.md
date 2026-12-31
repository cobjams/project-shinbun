# Architecture & CLI Reference

This document describes the technical architecture of **Project Shinbun**, its CLI commands, the transcoder pipeline, and the Godot 4 `shinbun_runtime` plugin. For low-level PlayStation 1 binary offsets, sector layouts, and MIPS addresses, see [`converter/SPEC.md`](../converter/SPEC.md).

---

## 1. End-to-End Pipeline

```mermaid
flowchart LR
    ROM["PS1 ROM (.bin/.cue or .iso)<br/>SLUS-00640"] --> ISO["iso_reader.py<br/>Mode 2 / Form 1 & 2"]
    MCR["Memory Cards (.mcr)<br/>RMSYS + RMSCE + Anime Maker"] --> MCRR["mcr_reader.py<br/>LZ/RLE & Pair Matching"]

    ISO --> EXE["exe_tables.py<br/>Opcodes, Formulas, Audio Tables"]
    ISO --> COM["comdata_extractor.py<br/>TIM Tilesets, Sprites, Fonts, UI"]
    ISO --> AUD["audio_extractor.py + bgm_synth.py<br/>SPU ADPCM .wav + pQES .mid/.ogg"]

    MCRR --> ANIME["anime_extractor.py<br/>LZSS C_*/M_*/B_*/P_* PNGs"]
    MCRR --> EXP["data_exporter.py + text_formatter.py<br/>DBs, Maps, Encounters, Bytecode"]
    EXE --> EXP

    COM --> EMIT["godot_emitter.py"]
    AUD --> EMIT
    ANIME --> EMIT
    EXP --> SEM["semantic_analyzer.py<br/>Flag Scopes & GameIds"]
    EXP --> CLS["event_classifier.py<br/>Reusable Event Scenes"]
    SEM --> EMIT
    CLS --> EMIT
    RT["runtime/addons/shinbun_runtime"] --> EMIT

    EMIT --> OUT["Standalone Godot 4.3+ Project<br/>build/<game_title>/"]
```

---

## 2. CLI Reference (`shinbun` / `python3 -m converter`)

Installed via `pip install -e .` as the `shinbun` console script (`converter.cli:main`), or invoked directly without installation as `python3 -m converter`.

### `shinbun inspect-rom`
Validates a PlayStation 1 RPG Maker disc image and generates a catalog markdown file.
- `--rom <path>` — Path to `.bin` or `.iso` image (auto-discovers inside `input/rom/` if omitted).
- `--out <path>` — Output markdown path (default: `converter/ROM_INVENTORY.md`).

### `shinbun list-saves`
Scans all `.mcr` files in a directory, pairs matching `RMSYS*` and `RMSCE*` saves via their 16-byte pairing signature, and lists Anime Maker assets (`C_*`, `M_*`, `B_*`, `P_*`).
- `--mcr-dir <dir>` — Directory containing `.mcr` files (default: `input/memory_cards/`).
- `--include-deleted` — Include recoverable deleted (`0xA1`) save slots.
- `--report-out <path>` — Optional path to write a detailed card-by-card markdown report.

### `shinbun convert`
Runs the 6-stage deterministic transcoder pipeline and outputs a standalone Godot 4.3+ project.
- `--rom <path>` — Path to `.bin` or `.iso` image (auto-discovers inside `input/rom/` if omitted).
- `--mcr-dir <dir>` — Directory containing `.mcr` files (default: `input/memory_cards/`).
- `--out <dir>` — Target Godot 4 project directory (default: `build/<game_title>/`).
- `--game <title>` — Filter by game title when cards contain multiple paired games.
- `--slot <letter_or_index>` — Select by slot letter (e.g., `A`) or 1-based index.
- `--audit-out <path>` — Path for the opcode coverage log (default: `converter/unhandled_opcodes_audit.md`).
- `--sample-game` — Transcode the disc's built-in sample RPG (`COMDATA[800..801]`) directly from the ROM without requiring `.mcr` memory cards.
- `--no-bgm-synth` — Skip SPU wavetable BGM `.ogg` synthesis and emit `.mid` sequences only.
- `--render-maps` — Render composite full-map PNGs into `<out>/maps_rendered/`.
- `--renderer {compatibility,mobile,forward_plus}` — Godot 4 rendering backend (default: `compatibility`).

### `shinbun render-maps`
Renders composite PNGs from an already-transcoded Godot project's `data/` and `assets/`.
- `--project-dir <dir>` *(required)* — Path to a generated Godot project directory.
- `--out <dir>` — Output directory for PNGs (default: `<project-dir>/maps_rendered/`).

### `shinbun update-runtime`
Refreshes only `addons/shinbun_runtime/` inside an already-converted Godot project without touching edited maps, scripts, `.tres` resources, assets, or synthesized `audio/bgm/*.ogg` files.
- `--project-dir <dir>` *(required)* — Path to an existing Shinbun Godot project directory.
- `--dry-run` — List files that would be updated or removed without writing.
- `--keep-stale` — Do not delete obsolete files under `addons/shinbun_runtime/`.

### `shinbun gui` (or `shinbun-gui`)
Launches the zero-dependency `tkinter` desktop wizard for picking inputs, selecting a game pair, running `run_transcode()` in a background thread with live progress/logs, and opening/playing the output in Godot 4.
- `--rom <path>` — Optional pre-populated `.bin`/`.iso` disc image path.
- `--mcr-dir <dir>` — Optional pre-populated `.mcr` memory card folder.
- `--out <dir>` — Optional pre-populated output Godot project directory.
- `--sample-game` — Pre-select the built-in ROM sample game source (`COMDATA[800..801]`).

*(You can also invoke `python3 converter/transcode.py` directly with matching flags.)*

---

## 3. Repository & Module Structure

### `/converter` (Python Transcoder)
- `converter/cli.py` & `converter/transcode.py` — Unified CLI and 6-step orchestration pipeline (with optional fine-grained progress/log callbacks, including per-track BGM/jingle/SFX updates, and explicit `.mcr` file list support).
- `converter/app_paths.py` — Shared source/PyInstaller-frozen path helpers (`sys._MEIPASS` bundle root vs. writable user config/output dirs), GitHub Releases URLs, and `plugin.cfg` version reader.
- `converter/gui_core.py` & `converter/gui.py` — Pure-Python desktop launcher backend (environment detection, ROM validation with fast `COMDATA[800..801]` sample-game slicing, `.mcr` scanning, JSON settings persistence, non-blocking GitHub Releases update checker, runtime-only project updater, external launcher & headless Godot pre-import helpers with ANSI stripping, stdout-capturing job runner) and compact tabbed `tkinter`/`ttk` UI with a dismissible update banner, **Update Runtime...** button, pulsing activity indicator, and elapsed timer.
- `packaging/shinbun_launcher.py`, `packaging/shinbun.spec`, `scripts/generate_icons.py`, & `.github/workflows/release.yml` — Standalone PyInstaller build spec, generated PNG/ICO/ICNS icons (`packaging/icons/`), and tag-triggered Windows/macOS/Linux GitHub Release workflow.
- `Launch Shinbun.bat`, `Launch Shinbun.command`, & `scripts/launch_shinbun.sh` — Double-clickable OS launcher wrappers with guided first-time `.venv` and optional FFmpeg setup prompts.
- `converter/binary_structs.py` — Little-endian struct definitions, `RMSYS` dynamic layout parser, Shift-JIS/custom RPG Maker text decoding, and deterministic PNG writer (`save_png_if_changed`).
- `converter/rom_extractor/`
  - `iso_reader.py` — Raw 2352-byte CD-ROM (Mode 2 / Form 1 & Form 2) and 2048-byte ISO-9660 reader + `RPG3.EXE` SHA-256 validation.
  - `exe_tables.py` — Extracts the 92-entry opcode length/jump tables, tileset tables, CLUT cycling tables, EXP/encounter/battle formulas, and audio pitch/BGM/SFX tables from `RPG3.EXE`.
  - `comdata_extractor.py` — Decodes `COMDATA.BIN` TIM images, dungeon & 381-tile field tilesets, animated CLUT strips, Global L2 objects, `68` character sheets, `100` monsters, dual-plane 2bpp UI/title bitmap fonts, speech balloons, 9-slice window skins, and screen/battle effects.
  - `audio_extractor.py` & `bgm_synth.py` — Extracts `SOUND0.BIN` SPU ADPCM `.wav` SFX, `pQES` MIDI sequences, and synthesizes loop-aware `.ogg` BGM tracks using `numpy` + `ffmpeg`.
- `converter/mcr_transcoder/`
  - `mcr_reader.py` — Parses 128 KB `.mcr` cards, pairs `RMSYS*`/`RMSCE*` blocks, and decompresses the 16-bit word-aligned LZ/RLE stream.
  - `anime_extractor.py` — Extracts Anime Maker `C_*`/`M_*`/`B_*`/`P_*` assets (including Okumura LZSS `／Ｐ` streams).
  - `data_exporter.py` & `text_formatter.py` — Decodes databases, Field/World maps, dungeon maps, encounter zones, event pages/conditions, and all 92 event opcodes, logging any unmapped opcodes to `unhandled_opcodes_audit.md`.
  - `semantic_analyzer.py` — Statically analyzes switches across map intros, events, classes, and field maps to classify scopes (`event_local`, `map_local`, `global`, `treasure`) with usage context, and builds deterministic `GameIds` constant names.
  - `event_classifier.py` — Pattern-classifies events into reusable Inspector-driven scenes (`warp_door`, `treasure_chest`, `simple_npc`, `shop`, `inn`, `save_point`, or `generic`) and plans minimal deduplicated handler methods for complex/clone events.
  - `godot_emitter.py` — Emits `project.godot`, `resources/flag_registry.tres`, `scripts/game_ids.gd`, individual typed database `.tres` files under `resources/{heroes,classes,items,magics,monsters}/`, `resources/system_database.tres`, `resources/tilesets/*.tres` (with physics collision and animated atlas rows), `scenes/maps/Map_*.tscn` (with `EncounterZone2D` nodes and instanced reusable event scenes), focused `scripts/maps/map_*_events.gd` handlers, and copies `addons/shinbun_runtime/`.
- `converter/inspect/render_maps.py` — Offline Pillow composite map renderer.

### `/runtime` (Godot 4.3+ Plugin & Reference Project)
`runtime/` is a standalone Godot project hosting `addons/shinbun_runtime/` and a minimal `Map_01_Demo.tscn` for headless verification.

| Component | Role |
| :--- | :--- |
| `GameRegistry` | Loads `system_database.tres` and optional `flag_registry.tres`, exposes typed `get_*_resource(id)` lookups, semantic `get_flag()`/`set_flag()` + `flag_changed` signal + `custom_flags`, tracks party, inventory, switches, gold, system flags, default `shinbun_*` InputMap actions, `active_save_slot`, multi-slot `user://save_slot_*.json` + `_thumb.png` helpers, and Playtest Debug session state (`debug_tainted`, session encounter override, level/skill/map-entry/battle-snapshot helpers) |
| `ScreenFX` | Native `312×224` transitions (6 teleport fade/melt/shimmer modes), stepped fades, tinting, flash, screen shake, Message 2 banners, 12 `SCREEN_EFFECT` modes, `DISPLAY_TITLE` animations, and `is_title_overlay_active()` |
| `AudioDirector` | Looping BGM playback (`bgm_loop_offsets`), volume/tempo ramps, save/recall/restore BGM state, and 8-voice SPU pitch-scaled SFX pool |
| `PartyCaterpillar` | 24 px grid movement, ping-pong 4-step walk cycle, caterpillar follower trail, ghost/disappear states, debug walk-speed scaling, translucent Noclip visuals, and `sync_external_leader_tile()` for external physics controllers |
| `BattleSystem` | `BattleScene.tscn`, dimmed-map `OVL[15]` backdrop, MIPS-derived AGI turn order, physical/magic/skill formulas, drops/breaks, victory/flee/game-over flows, non-destructive `run_battle_test()`, and debug God Mode / One-Hit KO |
| `MenuStack` / `PlaytestDebugUI.gd` | PSX 9-slice window skins & bitmap fonts, speech balloons, scrolling/banner messages, choices, Inn, Item/Skill/Trade shops, built-in 3-slot Save/Load/Overwrite/Erase UI (with `[DEBUG]` badges), Pause menu, custom Save/Load delegation hooks, and the editor-gated Playtest Debug Menu (displaying `flag_registry.tres` keys/scopes/descriptions) + compact HUD overlay |
| `EventDirector` | Binds scene `ShinbunEvent` nodes (plus legacy `EVENT_DEFS` fallback), evaluates page conditions (`0..N-1` highest-to-lowest including `flag_on`/`flag_off`), runs pre-fade intros, `CALL_EVENT` takeover, NPC autonomous movement, touch/check triggers (bypassed during Noclip), token-based external cutscene hooks (`begin_external_cutscene()`/`end_external_cutscene()`, `play_cutscene_hook()`), and live event-inspection helpers |
| `MapDirector` | Coordinates map scene transitions (`Main.tscn` / `Main.gd`), Field/World Map navigation, save reloads, `title_entered`/`title_exited` signals, `use_custom_title_screen`, `open_pause_on_cancel`, `grid_movement_enabled` toggle, and camera-clamp APIs |
| `TouchControls` | Auto-enabled on mobile/emulate-touch (with `Auto`/`On`/`Off` modes and auto-hide on controller/keyboard), frames runtime layers and registered custom overlays inside a centered `SubViewport`, and renders a safe-area multi-touch D-pad + 4-button diamond + `L1`/`R1` |
| `TitleSaveMenu` / `SaveSlotHelper.gd` | Built-in looping Title Screen attract cycle, Start Menu (`Continue`/`Select File`/`Options`/`Debug` or `New Game`/`Options`/`Debug`), Options (`Music Vol`, `SFX Vol`, `Audio`, `Battle Msg`, `Window Skin`, `Touch Controls`), and thumbnail 3-slot Save/Load UI with right-side `DEBUG` badges (`enabled` toggleable back to stock `Main`/`MenuStack`) |
| `Typed Resources` | `@tool` Inspector-editable data classes under `resources/`: `HeroData.gd`, `ClassData.gd`, `ItemData.gd`, `MagicData.gd`, `MonsterData.gd`, `SystemDatabaseResource.gd`, `FlagDefinition.gd`, `FlagRegistryResource.gd`, `ShinbunEventPage.gd`, `EventCondition.gd`, and `SpuBgmBank.gd` |
| `Reusable Event & Map Nodes` | `@tool` base node `nodes/ShinbunEvent.gd` (with native signals and live sprite previews), visual `nodes/EncounterZone2D.gd`, and Inspector-driven scenes under `scenes/events/` (`ShinbunEvent.tscn`, `WarpDoor.tscn`, `TreasureChest.tscn`, `SimpleNPC.tscn`, `ShopEvent.tscn`, `InnEvent.tscn`, `SavePoint.tscn`) with custom `@icon` SVGs |
| `Composition Bridge Nodes` | Opt-in `@tool` escape-hatch nodes under `nodes/`: `FlagListener.gd`, `AnimationCutsceneHook.gd`, and `PhysicsTriggerBridge.gd` for wiring RPG flags/events to native Godot lighting, particles, `AnimationPlayer`, physics bodies/areas, or 3D/HD-2D scenes |
| `Editor Plugin & Creator Studio` | `@tool` `plugin.gd`, `EventInspectorDock.gd` (**Events** + **Flags** tabs, `Add Event ▾` palette, `New Map...`, `Sync DB`), `FlagBrowserPanel.gd`, `NewMapDialog.gd`, `CreatorStudioHelper.gd`, `ShinbunInspectorPlugin.gd`, `ShinbunEditorCache.gd`, `EditorAudioPreviewer.gd`, `SpritePreviewHelper.gd`, `ViewportOverlayHelper.gd`, and `EditorDebugBridge.gd` |

---

## 4. Engineering Guarantees & Contributing

Follow the project standards in [`AGENTS.md`](../AGENTS.md):
1. **Deterministic Output:** Running `shinbun convert` twice on the same inputs must produce byte-identical output files (enforced by `tests/integration/test_transcode_determinism.py`).
2. **No Single-Game Hardcodes:** Never hardcode game-specific names, slots, or workarounds (`tests/unit/test_no_hardcoded_game.py`). Fix patterns in `/converter` and `/runtime`.
3. **Zero Silent Failures:** Unmapped opcodes or data blocks must be logged to `converter/unhandled_opcodes_audit.md` and emitted as `# TODO [UNHANDLED OPCODE: 0xXX]`. Currently **92/92** opcodes (`0x00..0x5B`) are mapped.
4. **Mandatory Verification:** After modifying Python, `.gd`, or `.tscn` files, run:
   ```bash
   python3 -m unittest discover -s tests -v
   godot --headless --path ./runtime --quit
   godot --headless --path build/<game_title> --quit
   ```
   *(Note: `tests/integration/test_transcode_determinism.py` runs an end-to-end transcode and headless Godot check when ROM + `.mcr` inputs are present locally.)*
