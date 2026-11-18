# AGENTS.md — Project Shinbun (`- W A R R I O R -` KEEN FINE Edition)

This guide provides complete technical context for AI agents and developers working on **Project Shinbun**, the reverse-engineering, asset recovery, and modern playable port of the original PlayStation 1 RPG Maker (`SLUS-00640` / `BASLUS-00640`) game **"- W A R R I O R -" (KEEN FINE Edition)** created by **molasses prod.** (*Colby Shenkle, James Coburn, Matt Olsen*).

---

## 1. Quick-Start Bootstrap Command

To verify all source files (`input/*.mcr` and `input/RPG Maker (USA).7z`), unpack `input/unpacked/` (which is gitignored due to its ~109 MB size), and regenerate 100% of extracted assets, audio, JSON databases, map renders, and playable ports from scratch:

```bash
python3 tools/bootstrap.py
```

---

## 2. Pipeline Scripts (`tools/`)

| Script | Responsibility | Key Outputs |
| :--- | :--- | :--- |
| `tools/bootstrap.py` | Verifies SHA-256 hashes of `input/` and runs the entire 7-stage pipeline end-to-end. | All `input/unpacked/` and `output/` artifacts |
| `tools/dump_saves.py` | Parses raw 128 KB PS1 Memory Card images (`input/*.mcr`), recovers active (`0x51`) and deleted (`0xA1`) save files, and decompresses Okumura LZSS saves (`RMSYSA`, `RMSYSB`, `RMSCEA`). | `input/unpacked/saves/*.dec` |
| `tools/iso_extract.py` | Unpacks `input/RPG Maker (USA).7z` (`py7zr`) and extracts raw 2352-byte Mode 2/Form 1 sectors from the ISO9660 filesystem. | `input/unpacked/iso/RPG3/RPG3.EXE`, `COMDATA.BIN`, `SOUND0.BIN` |
| `tools/extract_anime_maker.py` | Decodes all 15 custom **Anime Maker** assets from Memory Card 2 (`9` custom character sheets `72×96`, `4` custom LZSS-compressed monster sprites, `1` custom title screen `288×208`, and `1` deleted palette `P_Map1`). | `input/unpacked/anime_maker/*.png`, `docs/assets/` |
| `tools/extract_comdata.py` | Extracts built-in & custom graphics from `RPG3/COMDATA.BIN` + `RPG3/RPG3.EXE`: `17` primary dungeon tilesets, visually aligned Global L2 tileset (`tileset_global_l2.png` `240×504` + `tile_coords`), `26` secondary room sub-tilesets, `45` exact palette-matched monster graphics, `68` built-in + `9` custom character sheets (`72×96`), `127` map object sprites (`0x00..0x7E` + aligned `map_objects_atlas.png` `240×528`), and `11` battle/title backgrounds. | `output/assets/{tilesets,monsters,sprites,backgrounds,ui}/` |
| `tools/extract_audio.py` | Extracts all `35` BGM tracks (`pQES` `.seq` -> `.mid`, PS1-sampled `.ogg`, and `bgm_notes.json`) and `78` PS1 SPU ADPCM sound effects (`.wav` from `SND[0..1]`, plus `RPG3.EXE` pitch table `0x84804` in `manifest.json`) from `RPG3/SOUND0.BIN`. | `output/audio/bgm/*.ogg`, `output/audio/midi/*.mid`, `output/audio/sfx/*.wav`, `output/audio/manifest.json` |
| `tools/export_game_data.py` | Exports 100% of `RMSYSA.dec` (`90,463` B) and `RMSCEA.dec` (`122,211` B) into structured JSON (`system.json` including `global_l2_coords` & `map_objects`, `scenario.json`, `33` map files / `1,380` events / `2,863` pages) and renders full-resolution composite PNGs of all `33` active maps. | `output/data/`, `output/maps/*.png`, `docs/assets/maps_overview.png` |
| `tools/build_ports.py` | Builds the playable HTML5/Canvas RPG port + 4-tab reverse-engineering inspector (`output/web/index.html` + `game_bundle.js`) and Godot 4 project (`output/godot_project/project.godot`, `scenes/Main.tscn`, `scripts/GameMain.gd` with in-game F5 editor). | `output/web/`, `output/godot_project/` |

---

## 3. Binary Formats & Exact Memory Offsets

### A. Okumura LZSS Compression (`RMSYSA`, `RMSYSB`, `RMSCEA`, and Custom Monsters `／Ｐ`)
- **Ring Buffer**: `4096` bytes (`0x1000`), initialized to `0x00`, write cursor `r = 0xFEE` (`4078`).
- **Control Byte**: LSB-first (`bit 0 .. bit 7`):
  - `1`: Literal byte -> copy to output and `ring[r]`.
  - `0`: 2-byte reference `(b1, b2)` -> `offset = b1 | ((b2 & 0xF0) << 4)`, `length = (b2 & 0x0F) + 3`.
- **Save Header**: `RMSYSA` / `RMSCEA` start decompression at file offset `0x208` (`<I` uncompressed size at `0x204`). Custom Monster saves with Shift-JIS title suffix `／Ｐ` (`81 5E 82 6F`) start decompression at `0x104` (`<I` uncompressed size at `0x100`).

### B. `card3_BASLUS-00640RMSYSA.dec` (`90,463` B = `0x1615F`)
- **`0x0000..0x0027`**: Header (`"- W A R R I O R -"` at `0x06..0x17`).
- **`0x0028..0x0093` (`9 × 12` B)**: Custom Character Sprite Slot Table (`0x45..0x4D` = `b2 0xC5..0xCD`):
  `0x45: Tim`, `0x46: James`, `0x47: Vend`, `0x48: 740`, `0x49: Jim`, `0x4A: Colby`, `0x4B: Craig`, `0x4C: Cart`, `0x4D: 840`.
- **`0x0094..0x00C3` (`4 × 12` B)**: Custom Monster Slot Table (`0x64..0x67`):
  `0x64: M_Cut`, `0x65: S_P-3`, `0x66: L_Dean`, `0x67: LLHord`.
- **`0x0157..0x01E7`**: Custom Title Screen (`B_Title`) & Credits (`molasses prod.`, `Colby Shenkle`, `James Coburn`, `Matt Olsen`).
  - `title_edit.bgm_id` (`1` = `bgm_01.ogg`) plays on the Title Screen and carries continuously into `Map 01` (`bgm_id: 0`) through the opening event Title sequence (`Ev#2`) until `PLAY_BGM(4)`.
- **Logical ID -> Physical Record Index Remap Tables**:
  - **Magics (`Jukes`)**: `63` bytes at `0x022A..0x0268` -> physical records at `0x15B4 + phys_id * 40`
  - **Items (`Stuff`)**: `144` bytes at `0x031E..0x03AD` -> physical records at `0x1F8C + phys_id * 24`
  - **Heroes (`Chara`)**: `8` bytes at `0x0426..0x042D` -> physical records at `0x2D88 + phys_id * 260`
  - **Classes (`Skill`)**: `14` bytes at `0x0442..0x044F` -> physical records at `0x35A8 + phys_id * 52`
  - **Monsters**: `46` bytes at `0x045E..0x048B` -> physical records at `0x3880 + phys_id * 52`
- **`0x0588..0x064F` (`100 × u16_le`)**: Logical `MapID (0..99)` -> `SYS_block (0..33)` table.
- **`0x1530..0x15B3` (`22 × 6` B)**: Custom Terminology strings (`Level`, `Equip`, `Moves`, `S ATK`, `Stuff`, `STR`, `DEF`, `STA`, `INT`, `AGI`, `Mojo`, `HP`, `MP`, `Attack`, `Juke`, `Grease`, `Flame`, `Soap`, `None`, `M DEF`, `Change`, `Whimsy`).
- **`0x42EB..0x159E4` (`71,418` B)**: `34` sequential Dungeon Map Records (`SYS[0..33]`, where `rec[12] == 2` is a 19-byte Template Map referencing `RPG3.EXE` `0x37F8 + rec[16]*20`, and `rec[12] == 0` is a 32-byte header + Layer 1 + Layer 2 Custom Map).
  - **Layer 2 Tile Index Rule**: In any tileset `Rec[rec_id]`, `c1` (`u16` at `+2`) is the number of Layer 1 tiles (`0 .. c1 - 1`), and Layer 2 tiles start at `p_i = c1`. In map Layer 2 (`L2`), tile IDs `tid >= 200` reference `p_i = c1 + (tid - 200)`, while `tid < 200` (`0..193`) reference the shared Global L2 sheet via `system.json["global_l2_coords"][tid]`.
  - **Aligned Global L2 / Object Atlases**: [`extract_comdata.py`](tools/extract_comdata.py) arranges `1×2` (`87..142`), `2×1` (`143..144`), and `2×2` (`145..192`) multi-tile objects top-above-bottom without row-wrapping in `tileset_global_l2.png` (`240×504`) and `map_objects_atlas.png` (`240×528`), keeping logical `tid` IDs intact via `global_l2_coords`.
- **`0x159E5..0x1615F` (`33 × 58` B)**: `33` Monster Encounter Zone records for `SYS[1..33]`.

### C. `card4_BASLUS-00640RMSCEA.dec` (`122,211` B = `0x1DD63`)
- **`0x0034..0x00FB` (`100 × u16_le`)**: Logical `MapID (0..99)` -> `SCE_block (0..31)` table.
- **`0x082C..0x1DD63` (`120,119` B)**: `32` sequential Scenario Event Blocks (`SCE[0..31]`):
  - Each `SCE[b]` block starts with a `7`-byte block header (`<H` `block_total_size` at `+0..1`, metadata at `+2..6`), followed at `+7` by `<I` `placement_table_size`, followed at `pos + 7 + placement_table_size` by sequential Event Records up to `pos + block_total_size`.
  - **Event Record**: `7`-byte header (`<H` `event_len`, `u8` `event_id`, `u8` `x`, `u8` `y`, `u8` `num_pages_or_ref_id`, `u8` `flags`).
    - When `event_len == 7`: Cloned/linked event placement at `(x, y)` referencing event `num_pages_or_ref_id`.
    - When `event_len > 7`: Followed by `num_pages` sequential **Event Pages**.
    - **Treasure Events**: `(flags & 3) == 2` (`is_treasure: true`) mark one-shot treasure events that trigger once and self-disable.
  - **Event Page**: `<H` `page_len`, `u8` `gfx_byte` (`0x80` = none, `0x81..0xC4` = built-in char `1..68`, `0xC5..0xCD` = custom char `0x45..0x4D`, `0x00..0x7E` = built-in map object `0..126`), `u8` `move_byte`, `u8` `trigger_byte`, `u8` `extra_byte`, `u8` `cond_header` (`(cond_header >> 4) & 0xFE` bytes of 2-byte page conditions), followed by `page_len - 7 - cond_bytes` bytes of event script bytecode.
  - **Event Runtime Parity Notes**:
    - `move_byte & 0x80` is a movement-speed/stepping flag (`move_speed_flag`), **not** a direction lock (`fixed_facing` defaults to `false`), so checked NPCs turn to face the player and retain that facing through dialogue even across mid-dialogue page switches.
    - Map object graphics with `width >= 48` (`sprite_id >= 0x72`) expand the event footprint to `2` tiles wide (`48px`), honoring per-tile passability and `4`-palette color selection.
    - `MESSAGE` style `4` (`Message 2`) renders as a borderless dark translucent horizontal banner (`~33%` viewport height) with centered text.
  - **Page Evaluation Order**: Pages are evaluated from `Page 0` (`P0`, most specific conditional state) down to `Page N-1` (`P(N-1)`, default unconditional state), picking the **first** page whose conditions are all satisfied.
