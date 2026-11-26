<p align="center">
  <img src="docs/images/ps1-rpg-maker-to-godot.png" alt="PlayStation 1 RPG Maker to Godot 4" width="760">
</p>

# Project Shinbun

**Project Shinbun** is an open-source, deterministic transcoder that turns your PlayStation 1 **RPG Maker (USA)** (`SLUS-00640`) memory card games into standalone, editable **Godot 4.3+** projects.

Supply your own legal PlayStation 1 RPG Maker disc image and `.mcr` memory card save files, and `shinbun` extracts your maps, events, scripts, databases, custom **Anime Maker** artwork, and authentic PS1 audio into a clean Godot 4 project powered by the self-contained `shinbun_runtime` plugin.

> **Legal & Copyright Notice:** Project Shinbun does **not** include or distribute any copyrighted PlayStation BIOS, game disc images, RTP assets, or personal save files. You must supply your own legal `RPG Maker (USA)` disc dump and `.mcr` memory cards. Your original files are never modified.

---

## Emulate the Feel, Not the Cage

Project Shinbun aims to preserve how your RPG felt on original PlayStation 1 hardware while removing the console's memory, slot, and editing ceilings.

| Authentic PS1 Feel (Preserved) | Open Godot 4 Freedom (Unlocked) |
| :--- | :--- |
| All **92 event commands** (`0x00..0x5B`) mapped cleanly to readable `await`-based GDScript 2.0 | Standard Godot 4.3+ `.tscn` map scenes (`TileMapLayer`) and editable `.gd` scripts |
| **312×224** native playfield with stepped fades, 6 teleport transitions, screen flashes/shakes, and 12 screen effects | Built-in **Shinbun Events** Godot Editor dock for browsing events, pages, sprites, and commands visually |
| **CLUT-animated tiles**, multi-layer map rendering (including Y-sorted and overhead tiles), and **381-tile Field/World maps** | Inspector switches to toggle PSX window skins, bitmap fonts, stepped fades, party caps, and battle backdrops |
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
```

*(Every `shinbun <command>` can also be run as `python3 -m converter <command>`.)*

### 4. Play or Edit in Godot 4

1. Open **Godot 4.3+** and import `build/<game_title>/project.godot`.
2. Press **F5** to play immediately:
   - **Move / Navigate:** Arrow keys (or controller D-Pad / stick)
   - **Confirm / Talk / Interact:** `Enter` or `Space` (Left Mouse Click works on menus, dialogue, choices, and battle prompts)
   - **Pause Menu / Cancel / Back:** `Esc` or `M`
3. Want to customize your game? Open any map under `scenes/maps/` and use the **Shinbun Events** bottom dock, or inspect `resources/system_database.tres` and the `shinbun_runtime` autoloads. See the [Godot Editing Guide](docs/GODOT_GUIDE.md).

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
