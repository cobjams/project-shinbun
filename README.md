# Project Shinbun

**Project Shinbun** is an open-source, deterministic transcoder that frees PlayStation 1 **RPG Maker (USA)** (`SLUS-00640`) games from PS1 hardware limits and turns them into standalone, editable **Godot 4.3+** projects.

Supply your own legal PS1 RPG Maker disc dump and `.mcr` memory card save files, and `shinbun` extracts your maps, events, scripts, databases, custom **Anime Maker** sprites/monsters/backgrounds, and authentic PS1 audio into a human-readable Godot 4 project powered by the self-contained `shinbun_runtime` addon.

---

## Requirements

- **Python 3.8+** (`Pillow>=7.0` and `numpy>=1.17`, installed automatically via `pip install -e .`)
- **FFmpeg** (`ffmpeg` on `PATH`, required to synthesize PS1 VAB/SEQ BGM tracks into Godot-ready `.ogg` files; when absent, `shinbun` falls back to `.wav` SFX + `.mid` BGM)
- **Godot 4.3+** (for opening, editing, exporting, and running headless verification)

---

## Installation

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

**Manual (any OS):** install `ffmpeg` via your package manager, then run `pip install -e .` (or invoke directly without installation via `python3 -m converter ...`).

---

## Quick Start

### 1. Place Your Input Files
Put your unpacked ROM and memory cards under [`input/`](input/README.md) (gitignored):

- `input/rom/` — Unpacked `RPG Maker (USA)` (`SLUS_006.40`) `.bin` + `.cue` or `.iso` image (extract `.7z`/`.zip` archives first).
- `input/memory_cards/` — Your `.mcr` PlayStation memory card image(s) containing `RMSYS*`, `RMSCE*`, and optional Anime Maker (`BASLUS-00640C_*` / `M_*` / `B_*` / `P_*`) saves.

### 2. Inspect Saves & ROM
Run directly with Python or install the `shinbun` command (`pip install -e .`):

```bash
# List paired games and Anime Maker assets across your memory cards
python3 -m converter list-saves

# Validate your ROM image and inspect RPG3.EXE / COMDATA.BIN / SOUND0.BIN tables
python3 -m converter inspect-rom
```

### 3. Transcode to Godot 4
```bash
python3 -m converter convert
```
If your memory cards hold multiple games, select one with `--slot <LETTER_OR_INDEX>` or `--game <TITLE>`:
```bash
python3 -m converter convert --slot A --render-maps
```

By default, output is written deterministically to `build/<game_title>/` using Godot's **GL Compatibility** renderer so generated projects export directly to Desktop, Web, and Mobile (override with `--renderer mobile|forward_plus`). Open `build/<game_title>/project.godot` in **Godot 4.3+** to play, customize scenes/resources, or export.

### Optional: Render Composite Map PNGs
```bash
python3 -m converter render-maps --project-dir build/<game_title>
```

---

## Generated Project Structure

- `addons/shinbun_runtime/` — Self-contained Godot 4 plugin/runtime framework (`GameRegistry`, `ScreenFX`, `AudioDirector`, `PartyCaterpillar`, `BattleSystem`, `MenuStack`, `EventDirector`, `MapDirector`, `Main.tscn`, `BattleScene.tscn`, `SystemDatabaseResource`).
- `scenes/maps/` & `scripts/maps/` — Per-map Godot `TileMapLayer` scenes and readable `await`-based GDScript 2.0 event scripts.
- `resources/tilesets/` & `resources/system_database.tres` — Native Godot `TileSet` resources (collision + PS1 passability/overhead metadata) and editable database resource.
- `assets/` & `audio/` — Extracted built-in RTP + custom Anime Maker PNGs, SPU ADPCM `.wav` SFX, `.mid` sequences, and synthesized `.ogg` BGM (when `numpy` + `ffmpeg` are available).
- `data/` — JSON exports (`system.json`, `scenario.json`, `engine_tables.json`, `maps/*.json`).

---

## Reverse-Engineering Status & Verification

- **Format Specification:** [`converter/SPEC.md`](converter/SPEC.md)
- **Opcode Coverage & Known Approximations:** [`converter/unhandled_opcodes_audit.md`](converter/unhandled_opcodes_audit.md)

Run the test suite and standalone runtime check:

```bash
python3 -m unittest discover -s tests -v
godot --headless --path ./runtime --quit
```
