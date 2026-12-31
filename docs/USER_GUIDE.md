# Project Shinbun User Guide

Welcome! This guide walks you through turning an old PlayStation 1 **RPG Maker** memory card game into a playable, editable PC/Web/Mobile game in **Godot 4**—no reverse-engineering background required.

---

## Quick Glossary (Plain English)

If you haven't worked with PlayStation emulation or Godot before, here is what the terms in this guide mean:

- **Disc Image (`.bin`/`.cue` or `.iso`):** A digital copy of your original *RPG Maker (USA)* PlayStation 1 game disc. Project Shinbun needs this once to extract the built-in tiles, character sprites, monsters, sound effects, music, and fonts.
- **Memory Card File (`.mcr`):** A 128 KB digital PlayStation 1 memory card file exported from an emulator or memory card reader.
- **System & Scenario Saves (`RMSYS*` and `RMSCE*`):** RPG Maker PS1 splits every game into two linked saves—`RMSYS` (your game's title, heroes, items, magic, monsters, and map layouts) and `RMSCE` (your NPCs, chests, cutscenes, and starting location). Project Shinbun automatically finds and pairs them, even if they live on different `.mcr` files.
- **Anime Maker Saves (`C_*`, `M_*`, `B_*`, `P_*`):** Custom characters, monsters, title/battle backgrounds, and palettes drawn in the companion *Anime Maker* mode on the disc. Project Shinbun finds these across all `.mcr` files in your folder and wires them into your game automatically.
- **FFmpeg:** A free audio/video tool. When installed, Project Shinbun uses it alongside `numpy` to convert PS1 synthesizer music into looping `.ogg` audio tracks.
- **Godot 4:** A free, open-source game engine used to play, edit, and export your converted RPG to Windows, macOS, Linux, Web, or Mobile.

---

## Step 1: Install the Tools

### Option A: Linux or macOS (Recommended)
Run the included setup script from the repository root:

```bash
./scripts/install.sh
source .venv/bin/activate
```

This creates a local Python virtual environment (`.venv`), installs `Pillow`, `numpy`, and the `shinbun` command, and installs `ffmpeg` if it isn't already on your system. Pass `--skip-ffmpeg` if you prefer to install `ffmpeg` yourself later.

### Option B: Windows (PowerShell)
```powershell
winget install Gyan.FFmpeg
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -e .
```

### Option C: Manual / No Virtual Environment
Make sure **Python 3.8+** is installed, install `ffmpeg` via your OS package manager, and run:

```bash
pip install -e .
```

*(If you skip `pip install -e .`, you can replace `shinbun` in every command below with `python3 -m converter`, provided `Pillow` and `numpy` are installed.)*

### Installing Godot 4.3+
Download **Godot 4.3 or newer** (Standard edition—not the .NET edition required, though .NET also works) from [godotengine.org](https://godotengine.org/) and make sure you can launch it from your desktop or terminal (`godot --version`).

---

## Step 2: Gather Your Disc Image & Memory Cards

Inside the repository's [`input/`](../input/README.md) folder (which is gitignored so your personal files stay private):

1. **Disc Image → `input/rom/`**
   - Copy your unpacked **RPG Maker (USA)** (`SLUS-00640` / `SLUS_006.40`) `.bin` + `.cue` files (or `.iso`) into `input/rom/`.
   - **Important:** If your dump is inside a `.7z`, `.zip`, or `.rar` archive, extract it first.
   - Currently, only the **USA** release (`SLUS_006.40`) is supported.

2. **Memory Cards → `input/memory_cards/`**
   - Copy all relevant `.mcr` memory card files into `input/memory_cards/`.
   - If your `RMSYS` save is on Card 1, your `RMSCE` save is on Card 2, and your custom Anime Maker sprites are on Card 3, put all three `.mcr` files in `input/memory_cards/`. Project Shinbun scans every `.mcr` in that folder together.

---

## Optional: Use the Desktop GUI Launcher

The easiest way to get started without typing commands is to run the double-clickable launcher script for your operating system (it guides you through setting up `.venv`, Python dependencies, and optional FFmpeg on first launch):

- **Windows:** Double-click **`Launch Shinbun.bat`** in the project folder
- **macOS:** Double-click **`Launch Shinbun.command`** in the project folder
- **Linux:** Run **`./scripts/launch_shinbun.sh`**

If your environment is already set up, you can also launch it directly from a terminal:

```bash
shinbun gui
# or:
python3 -m converter gui
```

The compact tabbed launcher lets you browse for your ROM, pick a `.mcr` folder, select individual memory card files, or switch to **Built-in ROM Sample Game (no .mcr needed)**, choose a detected game slot, toggle BGM `.ogg` synthesis or map PNG previews, watch live track-by-track progress and logs, and jump straight into **Open Output Folder**, **Open in Godot Editor**, or **Play in Godot** (which automatically runs a one-time headless asset import if the project hasn't been imported yet).

> **Linux note:** If `shinbun gui` reports that `tkinter` is missing, install your distribution's Tk package (for example, `sudo apt install python3-tk` on Debian/Ubuntu).

---

## Step 3: Check What's on Your Memory Cards

Before converting, inspect your memory cards to see which games and custom assets were found:

```bash
shinbun list-saves
```

Useful options:
- **See deleted saves that are still recoverable:**
  ```bash
  shinbun list-saves --include-deleted
  ```
- **Save a full slot-by-slot report to a text/markdown file:**
  ```bash
  shinbun list-saves --report-out build/save_report.md
  ```

You can also verify your disc image at any time:

```bash
shinbun inspect-rom
```

---

## Step 4: Convert Your Game to Godot 4

### Converting When You Have One Game
```bash
shinbun convert
```

### Converting When You Have Multiple Games
Use `--slot` (using the slot letter or 1-based number shown by `shinbun list-saves`) or `--game` (matching the game title):

```bash
shinbun convert --slot A
# or
shinbun convert --game "MyRPG"
```

### Helpful Conversion Flags
| Flag | What It Does |
| :--- | :--- |
| `--out build/CustomFolder` | Write the Godot project to a custom folder instead of `build/<game_title>/` |
| `--sample-game` | Transcode the built-in sample RPG (`COMDATA[800..801]`) directly from the ROM without needing `.mcr` memory cards |
| `--render-maps` | Also export full-resolution composite PNG images of every map into `<project>/maps_rendered/` |
| `--no-bgm-synth` | Skip `.ogg` music synthesis and emit `.mid` sequences only (useful if you don't have `ffmpeg`) |
| `--renderer <name>` | Choose Godot renderer: `compatibility` (default, best for Desktop/Web/Mobile), `mobile`, or `forward_plus` |

You can also render composite map PNGs later for any already-converted project:

```bash
shinbun render-maps --project-dir build/<game_title>
```

> **Note:** Running `shinbun convert` again with the same inputs produces identical output files, so re-converting after an update to Project Shinbun is safe and deterministic. (If you have already started editing the generated Godot project, use `--out` to write into a separate folder so you don't overwrite your manual edits.)

---

## Step 5: Play Your Game in Godot 4

1. Launch **Godot 4.3+**.
2. Click **Import**, browse to `build/<game_title>/project.godot`, and click **Import & Edit** (or **Run**).
3. Press **F5** (Play Project) to start on the Title Screen.

### Controls

| Context | Action | Keyboard / Mouse |
| :--- | :--- | :--- |
| **Title Screen** | Open Start Menu / Navigate options | Any button from attract loop; `Up` / `Down` / `Left` / `Right` |
| **Title Screen** | Confirm selection / Return | `Enter`, `Space`, or Left Click; `Esc` returns to attract loop |
| **Overworld / Field Map** | Walk / Move between towns | Arrow keys (`Up` / `Down` / `Left` / `Right`) or Gamepad D-Pad |
| **Overworld / Field Map** | Talk / Check / Enter town | `Enter` or `Space` |
| **Overworld / Field Map** | Open Pause Menu | `Esc` or `M` (`shinbun_menu` / Gamepad `Start` or `Y`) |
| **Dialogue / Choices** | Advance text / Confirm choice | `Enter`, `Space`, or Left Mouse Click |
| **Save / Load Slots** | Select / Confirm / Erase slot | `Up`/`Down`, `Enter`/`Space` (or Click), `X`/`Delete` (`shinbun_drop`) to erase |
| **Pause Menu (Main)** | Switch tabs / Move cursor / Confirm | Arrow keys + `Enter` / `Space` |
| **Pause Menu (Item / Equip tabs)** | Drop item / Unequip slot | `X` or `Delete` (`shinbun_drop`) |
| **Pause Menu (Item tab)** | Sort inventory | `S` or `Tab` |
| **Pause Menu (Magic / S ATK / Equip / Status)** | Switch party member | `Left` / `Right` |
| **Pause Menu (Any sub-tab)** | Return to main pause menu / Close | `Esc` or `M` (`shinbun_menu`) |
| **Battle** | Navigate commands & targets | Arrow keys |
| **Battle** | Confirm / Advance battle log | `Enter`, `Space` (or Left Mouse Click on battle log prompts) |
| **Battle** | Cancel sub-menu | `Esc` |
| **Editor Playtest Debug** | Open Playtest Debug Menu | `F9` (also on Title Screen and **Pause → System**) |
| **Editor Playtest Debug** | Toggle compact Debug HUD | `F10` |
| **Editor Playtest Debug** | Inspect facing/under event in Godot Editor | `F8` |
| **Editor Playtest Debug** | Noclip (walk through walls & bypass events) | Hold `Ctrl` or `R1` (or toggle in Debug Menu) |

On mobile devices (Android, iOS, or mobile Web) or when Godot's touch emulation is enabled, **TouchControls** automatically displays a transparent multi-touch D-pad, 4-button diamond (`OK`, `BACK`, `MENU`, `DROP`), and `L1`/`R1` shoulder buttons inside centered widescreen pillarboxes. You can set **Touch Pad** / **Touch Controls** to `Auto`, `On`, or `Off` in Settings/Options; in `Auto` mode it automatically hides when a connected/Bluetooth controller or physical keyboard is used.

### Where Are In-Game Saves Stored?
When you save inside the Godot game (at Save Points or via the Pause Menu's Save option, when enabled), Godot supports 3 save slots by default (`user://save_slot_0.json` through `user://save_slot_2.json`, plus per-slot `user://save_slot_<N>_thumb.png` thumbnails) in your operating system's standard Godot user-data folder. Saves created after using Playtest Debug cheats are automatically labeled with a `DEBUG` badge on the right side of the slot card in the Save/Load slot picker so they are easy to tell apart from clean playthrough saves. Your original `.mcr` memory card files are **never** touched.

---

## Troubleshooting & FAQ

**`No .mcr files found in input/memory_cards`**
Make sure your memory card files end in `.mcr` and are placed directly inside `input/memory_cards/`.

**`RPG Maker` ROM not found or rejected**
Check that your disc image is extracted (not `.7z`/`.zip`) and is the **USA** edition (`SLUS_006.40`). Place both `.bin` and `.cue` (or `.iso`) in `input/rom/`.

**`BGM .ogg synthesis disabled ...`**
Either `ffmpeg` isn't on your `PATH` or `numpy` isn't installed in your active Python environment. Sound effects (`.wav`) and `.mid` tracks are still exported, and you can re-run `shinbun convert` once `ffmpeg` is installed to get synthesized `.ogg` music.

**Multiple games on my cards—how do I pick one?**
Run `shinbun list-saves` to see every paired game's title and slot letter, then pass `--slot <LETTER>` or `--game "<TITLE>"` to `shinbun convert`.

**Text or tiles look blurry in Godot?**
Generated projects set `default_texture_filter=0` (Nearest-neighbor crisp pixel rendering) and a `312×224` viewport scaled `3×` to `936×672`. If you change project settings manually, keep texture filtering on **Nearest** for authentic pixels.

**`editor/inspector/editor_resource_preview.cpp:283 - Condition "!cache.has(p_path)" is true` on first Godot open**
This is a harmless Godot 4.3 editor preview-cache message that can appear once while Godot builds its initial `.godot/imported` cache for a newly generated project. Once the import finishes, it goes away on subsequent opens. (Using **Play in Godot** from the launcher also primes `.godot/imported` headlessly before opening the game.)

**Can I customize the game after converting it?**
Yes! Head over to the [Godot Editing Guide](GODOT_GUIDE.md) to learn how to browse events visually, edit stats and dialogue, adjust PS1-vs-modern UI toggles, and export standalone builds.
