# Project Shinbun — *- W A R R I O R -* (KEEN FINE Edition)

**Project Shinbun** is the complete reverse-engineering, binary archaeology, asset recovery, and modern playable port of **"- W A R R I O R -" (KEEN FINE Edition)** — an original survival-horror/workplace RPG set inside the **NSK bearing factory**, created circa 2000–2001 by **molasses prod.** (**Colby Shenkle**, **James Coburn**, and **Matt Olsen**) using **PlayStation 1 RPG Maker (USA)** (`SLUS-00640` / `BASLUS-00640`).

---

## Visual Showcase — Recovered Assets & Rendered Maps

### 1. Custom Title Screen (`B_Title`) & Custom Character Sheets (`Memory Card 2`)
| Custom Title Screen (`288×208` 8bpp) | All 9 Custom **Anime Maker** Character Sheets (`72×96` 4bpp) |
| :---: | :---: |
| ![NSK Title Screen](docs/assets/card2_BASLUS-00640B_Title_288x208.png) | ![All Custom Characters](docs/assets/all_characters_72x96.png) |

### 2. Custom **Anime Maker** Boss & Enemy Sprites (`Memory Card 2`)
| `M_Cut` (`Cut-Box`, `72×120`) | `S_P-3` (`P-3 Box`, `48×120`) | `L_Dean` (`Steve Huddle` / `Marty Crabs`, `144×120`) | `LLHord` (`Box Hordes`, `240×120`) |
| :---: | :---: | :---: | :---: |
| ![M_Cut](docs/assets/card2_BASLUS-00640M_M_Cut_72x120.png) | ![S_P-3](docs/assets/card2_BASLUS-00640M_S_P-3_48x120.png) | ![L_Dean](docs/assets/card2_BASLUS-00640M_L_Dean_144x120.png) | ![LLHord](docs/assets/card2_BASLUS-00640M_LLHord_240x120.png) |

### 3. Full-Resolution Composite Map Renders (33 Active Maps)
![Maps Overview](docs/assets/maps_overview.png)

| `Map 01: NSK Entrance` (`65×35`) | `Map 02: Cafeteria` (`65×53`) | `Map 03: Office` (`65×47`) |
| :---: | :---: | :---: |
| ![NSK Entrance](docs/assets/map_01_NSK_Entrance.png) | ![Cafeteria](docs/assets/map_02_Cafeteria.png) | ![Office](docs/assets/map_03_Office.png) |

### 4. All 45 Monsters (Palette-Matched Built-in + Custom Sprites)
![All 45 Monsters](docs/assets/all_monsters.png)

### 5. Dungeon Tilesets, Built-in Character Sprites & Battle Backgrounds (`COMDATA.BIN`)
| Primary Dungeon Tilesets (`Rec[0]` Factory & `Rec[1]` Castle) | Built-in Character Sheets (`68 × 72×96`) |
| :---: | :---: |
| ![Tilesets Overview](docs/assets/tilesets_overview.png) | ![Built-in Sprites](docs/assets/builtin_sprites.png) |

---

## Playable Ports & Interactive Reverse-Engineering Suite

### 1. HTML5 / Canvas Playable Port & 4-Tab Inspector (`output/web/index.html`)
Open `output/web/index.html` directly in any modern browser (or serve `output/web/` via `python3 -m http.server 8080`) to access:
- **Tab 1 — Playable Game (`- W A R R I O R -` KEEN FINE Edition)**:
  - Starts at the custom `"NSK"` Title Screen with `title_edit.bgm_id` (`bgm_01.ogg`) playing through `NSK Entrance` (`Map 01`) and the opening event Title sequence (`Ev#2`) until `PLAY_BGM(4)`.
  - Full Layer 1 + aligned Layer 2 (`global_l2_coords` for `24×48`, `48×24`, and `48×48` objects) tile renderer, `48px`-wide interactive object hitboxes, `map_object` passability & 4-color palette variants, animated walking/camera panning, NPC turn-to-face on check, one-shot Treasure events, branching probabilities, borderless `Message 2` banners, dialogue & choice windows, turn-based battles against all 45 monsters, and PS1-sampled `.ogg` BGM + pitch-scaled `.wav` SFX via WebAudio.
  - Built-in debug tools: **Map Warp** (`Map 01..36`), **Fight Any Monster**, **Walk Through Walls**, **Recruit All 7 Heroes**, and **+Jim's Quest Items**.
- **Tab 2 — Map & Event Inspector (All 33 Maps)**:
  - Interactive pan/zoom canvas with toggleable Layer 1, Layer 2, Collision overlay, and Event `#ID` markers. Click any event on any map to inspect all of its pages, conditions, sprite graphics, and disassembled bytecode.
- **Tab 3 — Database & Monster Gallery**:
  - Browse all **45 Monsters**, **7 Heroes**, **142 Stuff (Items)**, **62 Jukes (Skills/Magic)**, and **11 Classes/Ranks**.
- **Tab 4 — Dialogue & Script Search**:
  - Instant full-text search across all **1,380 events** and **2,863 event pages** with one-click **Inspect** and **Warp Here** buttons.

### 2. Godot 4 Project (`output/godot_project/project.godot`)
Open `output/godot_project/project.godot` in **Godot 4.2+** to run, customize, or build the native GDScript 2.0 port (`scripts/GameMain.gd`, mounted on `scenes/Main.tscn`), which directly loads `res://data/system.json`, `res://data/maps/map_XX_*.json`, `res://assets/`, and `res://audio/`.
- Includes the complete runtime plus a built-in **F5 Map & Event Editor** for painting tiles, selecting aligned Global L2 / Primary tiles, and editing event pages/scripts.
- You can make final touches to graphics (`assets/`), sound/music (`audio/`), or UI/gameplay directly in the Godot Editor (note that re-running `tools/bootstrap.py` or `tools/build_ports.py` regenerates `scripts/GameMain.gd`).

---

## Reproducing the Full Pipeline from Scratch

All source files (`input/*.mcr` and `input/RPG Maker (USA).7z`) are verified via SHA-256 and processed end-to-end by `tools/bootstrap.py`:

```bash
python3 tools/bootstrap.py
```

### Repository Structure
- `input/` — Original PS1 Memory Card images (`mednafen_psx_libretro_shared.2..4.mcr`) and `RPG Maker (USA).7z` (`SLUS-00640`).
- `tools/` — Complete Python reverse-engineering, asset/audio extraction, data export, and port generation scripts:
  - `tools/bootstrap.py` — End-to-end SHA-256 verification and pipeline runner.
  - `tools/dump_saves.py` — PS1 Memory Card parser (including deleted slot recovery) & Okumura LZSS decompressor.
  - `tools/iso_extract.py` — Mode 2/Form 1 raw CD-ROM sector extractor (`RPG3/RPG3.EXE`, `COMDATA.BIN`, `SOUND0.BIN`).
  - `tools/extract_anime_maker.py` — Custom Anime Maker character, monster, palette, and background decoder.
  - `tools/extract_comdata.py` — Built-in & custom tileset (aligned `tileset_global_l2.png` + `map_objects_atlas.png`), monster, sprite, map object, background, and font extractor.
  - `tools/extract_audio.py` — PS1 `pQES` `.seq` to MIDI & PS1-sampled `.ogg` synthesizer plus SPU ADPCM `.wav` sound effect + pitch-table extractor.
  - `tools/export_game_data.py` — Full `RMSYSA.dec` & `RMSCEA.dec` JSON exporter (`system.json`, `scenario.json`, `maps/*.json`) & full-resolution map renderer.
  - `tools/build_ports.py` — HTML5/Canvas playable port + inspector (`output/web/`) and Godot 4 project (`output/godot_project/`) builder.
- `output/` — All extracted assets (`output/assets/`), audio (`output/audio/`), structured JSON data (`output/data/`), full-resolution rendered maps (`output/maps/`), playable Web port (`output/web/`), and Godot 4 project (`output/godot_project/`).
- `docs/REVERSE_ENGINEERING.md` — Comprehensive binary format specification and reverse-engineering reference.
- `AGENTS.md` — Technical onboarding guide for developers and AI agents.
