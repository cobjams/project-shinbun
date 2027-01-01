<p align="center">
  <img src="docs/images/ps1-rpg-maker-to-godot.png" alt="PlayStation 1 RPG Maker to Godot 4" width="760">
</p>

<h1 align="center">Project Shinbun</h1>

<p align="center">
  <a href="https://github.com/cobjams/project-shinbun/actions/workflows/ci.yml"><img src="https://github.com/cobjams/project-shinbun/actions/workflows/ci.yml/badge.svg" alt="CI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="License: MIT"></a>
  <img src="https://img.shields.io/badge/Godot-4.3%2B-478CBF?logo=godotengine&logoColor=white" alt="Godot 4.3+">
  <img src="https://img.shields.io/badge/Python-3.8%2B-3776AB?logo=python&logoColor=white" alt="Python 3.8+">
  <a href="converter/unhandled_opcodes_audit.md"><img src="https://img.shields.io/badge/PS1%20Opcodes-92%2F92%20Mapped-2ea44f" alt="92/92 Opcodes Mapped"></a>
</p>

**Project Shinbun** is an open-source, deterministic transcoder that turns your PlayStation 1 **RPG Maker (USA)** (`SLUS-00640`) memory card games into standalone, editable **Godot 4.3+** projects.

Supply your own legal PlayStation 1 RPG Maker disc image and `.mcr` memory card save files, and `shinbun` extracts your maps, events, scripts, databases, custom **Anime Maker** artwork, and authentic PS1 audio into a clean Godot 4 project powered by the self-contained `shinbun_runtime` plugin.

> **Legal & Copyright Notice:** Project Shinbun does **not** include or distribute any copyrighted PlayStation BIOS, game disc images, RTP assets, or personal save files. You must supply your own legal `RPG Maker (USA)` disc dump and `.mcr` memory cards. Your original files are never modified.

---

## Free Your Game

Project Shinbun aims to preserve how your RPG felt on original PlayStation 1 hardware while removing the console's memory, slot, and editing ceilings.

| Authentic PS1 Feel (Preserved) | Open Godot 4 Freedom (Unlocked) |
| :--- | :--- |
| All **92 event commands** (`0x00..0x5B`) mapped cleanly to readable `await`-based GDScript 2.0 | Standard Godot 4.3+ `.tscn` map scenes (`TileMapLayer`), reusable Inspector-driven event scenes (`WarpDoor`, `TreasureChest`, `SimpleNPC`, `ShopEvent`, `InnEvent`, `SavePoint`), and focused `GameIds`-named GDScript scripts |
| **312×224** native playfield with stepped fades, 6 teleport transitions, screen flashes/shakes, and 12 screen effects | Built-in **Shinbun Events** Godot Editor dock, **Playtest Debug Mode** (`F9`/`F10`/`F8`), and opt-in composition bridge nodes (`FlagListener`, `AnimationCutsceneHook`, `PhysicsTriggerBridge`) for Godot lighting, particles, `AnimationPlayer`, physics, or 3D/HD-2D extensions |
| **CLUT-animated tiles**, multi-layer map rendering (including Y-sorted and overhead tiles), and **381-tile Field/World maps** | Typed `.tres` database resources (`HeroData`, `ClassData`, `ItemData`, `MagicData`, `MonsterData`), semantic `FlagRegistry`, and visual `EncounterZone2D` nodes editable directly in the Inspector |
| Custom **Anime Maker** characters, monsters, backgrounds, and palettes paired automatically across `.mcr` cards | No fixed party cap, stat cap, or PS1 memory card limits (optional PS1 limits remain toggleable) |
| Authentic **SPU ADPCM `.wav` SFX**, **`.mid` sequences**, and synthesized **`.ogg` BGM** with PSX pitch/loop tables | Ships with **GL Compatibility** renderer by default for Desktop, Web (HTML5), and Mobile exports |

---

## Requirements

- **Python 3.8+** (`Pillow>=7.0` and `numpy>=1.17`, installed automatically via `pip install -e .`)
- **FFmpeg** (`ffmpeg` on `PATH` — recommended so `shinbun` can synthesize PS1 VAB/SEQ music into looping `.ogg` BGM tracks; if FFmpeg is missing, `shinbun` automatically falls back to `.wav` SFX + `.mid` BGM)
- **Godot 4.3+** (standard or headless build for opening, editing, exporting, and verifying generated projects)

---

## Quick Start

### 1. Install Project Shinbun

**Linux / macOS:**
```bash
./scripts/install.sh
source .venv/bin/activate
```

**Windows (PowerShell):**
```powershell
winget install Gyan.FFmpeg
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -e .
```

> You can also run commands without installing into a virtual environment using `python3 -m converter ...` (as long as `Pillow` and `numpy` are available). See the [User Guide](docs/USER_GUIDE.md) for details.

### 2. Add Your Disc Image & Memory Cards

Place your unpacked files inside [`input/`](input/README.md) (gitignored so personal saves and disc dumps are never committed):

- `input/rom/` — Your unpacked **RPG Maker (USA)** (`SLUS_006.40`) `.bin` + `.cue` or `.iso` image (extract `.7z`/`.zip`/`.rar` archives first).
- `input/memory_cards/` — One or more `.mcr` PlayStation memory card images containing your `RMSYS*`, `RMSCE*`, and optional Anime Maker (`BASLUS-00640C_*` / `M_*` / `B_*` / `P_*`) saves.

### 3. Inspect Saves & Convert to Godot 4

Prefer a visual window instead of the terminal? Double-click the launcher for your OS (it checks for Python, `.venv` packages, and optional FFmpeg on first launch):

- **Windows:** `Launch Shinbun.bat`
- **macOS:** `Launch Shinbun.command`
- **Linux:** `./scripts/launch_shinbun.sh`

Or launch from an existing terminal:

```bash
shinbun gui
# or:
shinbun-gui
```

Or use the CLI directly:

```bash
# List all games and Anime Maker assets found across your memory cards
shinbun list-saves

# (Optional) Validate your ROM disc image and generate converter/ROM_INVENTORY.md
shinbun inspect-rom

# Transcode your game into build/<game_title>/
shinbun convert
```

If your memory cards contain multiple games, pick one by slot letter, index, or title, and optionally render composite PNG previews of every map:

```bash
shinbun convert --slot A --render-maps
# or:
shinbun convert --game "MyRPG" --out build/MyRPG
# No memory cards handy? Transcode the disc's built-in sample RPG:
shinbun convert --sample-game
```

*(Every `shinbun <command>` can also be run as `python3 -m converter <command>`.)*

<details>
<summary>See sample CLI output</summary>

```text
$ shinbun convert --slot A
[1/6] Reading and validating ROM image: input/rom/RPG Maker (USA).bin
[2/6] Discovering and pairing .mcr saves (2 cards)...
Selected game 'MyRPG' (slot=A, sig=00100080...) -> build/MyRPG
[3/6] Extracting RPG3.EXE opcode, overlay, audio, and formula tables...
[4/6] Extracting Anime Maker assets and COMDATA.BIN graphics (17 referenced tilesets)...
[5/6] Extracting SOUND0.BIN SPU ADPCM SFX & pQES MIDI/BGM audio...
[6/6] Exporting databases/maps/opcodes & emitting Godot 4 project...
Done! Transcoded 42 maps, 8 heroes, 60 monsters -> build/MyRPG/project.godot
```

</details>

### 4. Play or Edit in Godot 4

1. Open **Godot 4.3+** and import `build/<game_title>/project.godot`.
2. Press **F5** to play immediately:
   - **Move / Navigate:** Arrow keys (or controller D-Pad / stick)
   - **Confirm / Talk / Interact:** `Enter` or `Space` (Left Mouse Click works on menus, dialogue, choices, and battle prompts)
   - **Pause Menu / Cancel / Back:** `Esc` or `M`
   - **Editor Playtest Debug Tools:** `F9` (Debug Menu), `F10` (HUD overlay), `F8` (Inspect Event in Editor), hold `Ctrl` / `L1` (Noclip)
3. Want to customize your game? Open any map under `scenes/maps/` to edit reusable event scenes and `EncounterZone2D` nodes, use the **Shinbun Events** bottom dock, or inspect `resources/system_database.tres`, `resources/flag_registry.tres`, and individual typed `.tres` database files. See the [Godot Editing Guide](docs/GODOT_GUIDE.md).

---

## Roadmap

### Supported Today
- Full deterministic transcoding for **RPG Maker (USA)** (`SLUS-00640`)
- All **92/92** event opcodes, Anime Maker assets (`C_*`, `M_*`, `B_*`, `P_*`), 381-tile Field/World maps, CLUT-animated tiles, SPU audio + `.ogg` BGM synthesis, the **Shinbun Events** Godot Editor dock, and **Playtest Debug Mode**
- **Godot-native architecture:** semantic `FlagRegistry` & `GameIds` named constants, typed `.tres` database resources (`HeroData`, `ClassData`, `ItemData`, `MagicData`, `MonsterData`), typed `EventCondition` resources, native event signals, visual `EncounterZone2D` nodes, decentralized reusable event scenes (`WarpDoor`, `TreasureChest`, `SimpleNPC`, `ShopEvent`, `InnEvent`, `SavePoint`), and opt-in composition bridge nodes (`FlagListener`, `AnimationCutsceneHook`, `PhysicsTriggerBridge`)
- **Creator Studio editor ergonomics:** live `@tool` 2D sprite previews, drag-resize handles for `EncounterZone2D`, `WarpDoor` callouts & quick jump, smart Inspector pickers with inline SFX/BGM auditioning, one-click `Add Event ▾` palette with Undo/Redo, project-wide **Flags** browser, `Sync DB` auto-registration, and a **New Map...** wizard
- **Built-in Sample Game Mode (`--sample-game`):** Transcode the disc's built-in sample RPG (`COMDATA[800..801]`) directly from the ROM without needing any `.mcr` memory card files (supported in both the CLI and Desktop GUI Launcher).
- **Zero-Dependency Desktop GUI Launcher (`shinbun gui` / `shinbun-gui`):** A lightweight `tkinter` wizard to pick your ROM, `.mcr` folder or individual card files, or built-in ROM sample game, watch live conversion logs, and open or play the generated project in Godot 4.
- **In-App Update Checker & Runtime-Only Updater (`shinbun update-runtime`):** Checks GitHub Releases on startup and displays a dismissible update banner when a newer version ships. The **Update Runtime...** button (and `shinbun update-runtime --project-dir <dir>`) refreshes only `addons/shinbun_runtime/` in an existing Godot project without touching edited maps, scripts, `.tres` resources, or synthesized `audio/bgm/*.ogg` files.
- **Standalone Packaged Release Pipeline:** PyInstaller spec (`packaging/shinbun.spec`), cross-platform icons (`packaging/icons/`), and a GitHub Actions release workflow (`.github/workflows/release.yml`) that builds Windows `.exe`, macOS `.app`, and Linux binaries with SHA-256 checksums on every `v*` tag.

### Planned & Exploring
- **Godot 4 HD-2D Conversion Pipeline:** An experimental 3D diorama mode projecting transcoded tile layers and pixel sprites into Godot 3D scenes (`Sprite3D` billboards, extruded wall/floor geometry, tilted camera, depth-of-field, and dynamic lighting).
- **Additional Regional Releases:** Investigating support for Japanese *RPG Tsukūru 3* (`SLPS-01110`).

---

## Documentation

| Guide | Who It's For | What It Covers |
| :--- | :--- | :--- |
| **[User Guide](docs/USER_GUIDE.md)** | Everyone (non-technical friendly) | Plain-English glossary, step-by-step setup, file preparation, controls, save files, and troubleshooting |
| **[Godot Editing Guide](docs/GODOT_GUIDE.md)** | Creators & modders | Generated project layout, the **Shinbun Events** dock, editing databases/maps, Inspector toggles, and exporting |
| **[Architecture & CLI Reference](docs/ARCHITECTURE.md)** | Developers & contributors | Full `shinbun` CLI options, transcoder pipeline, `shinbun_runtime` autoloads, determinism, and tests |
| **[Binary Format Specification](converter/SPEC.md)** | Reverse-engineers | PS1 CD-ROM sectors, `RPG3.EXE` / `OVERLAY.BIN` tables, `COMDATA.BIN`, `SOUND0.BIN`, and `.mcr` layouts |
| **[ROM Inventory](converter/ROM_INVENTORY.md)** | Reference | Catalog of extracted files, executables, TIM dimensions, and audio banks from `SLUS_006.40` |
| **[Opcode Audit](converter/unhandled_opcodes_audit.md)** | Reference | Complete `0x00..0x5B` (92/92) event opcode mapping table and MIPS handler addresses |
| **[Code Signing Policy](docs/CODE_SIGNING_POLICY.md)** | Users & auditors | Windows code-signing scope, SignPath build provenance, team roles, and privacy statement |

---

## Verification & Testing

Run the automated Python test suite and verify the standalone runtime project in Godot 4 headless mode:

```bash
python3 -m unittest discover -s tests -v
godot --headless --path ./runtime --quit
```

To verify a newly generated game project headlessly:

```bash
godot --headless --path build/<game_title> --quit
```

---

## Contributing & License

Contributions, bug reports, and `.mcr` edge-case findings are very welcome—see [`CONTRIBUTING.md`](CONTRIBUTING.md) to get started.

Built with AI-assisted development using **Google Antigravity** (see [`AGENTS.md`](AGENTS.md) for the project's agent engineering standards).

**Code Signing:** Free code signing provided by [SignPath.io](https://signpath.io/), certificate by [SignPath Foundation](https://signpath.org/). See the [Code Signing Policy](docs/CODE_SIGNING_POLICY.md) for scope, build provenance, team roles, and privacy details.

Released under the [MIT License](LICENSE).
