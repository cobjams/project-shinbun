# PS1 RPG Maker (`SLUS-00640`) Reverse Engineering Notes

This document captures all binary format specifications, memory card inventories, compression algorithms, and asset layouts discovered while reverse-engineering **Project Shinbun (`- W A R R I O R -`)**.

---

## 1. Memory Card Inventory (`input/*.mcr`)

Standard PS1 Memory Cards are `131,072` bytes (`16` blocks × `8,192` bytes). Block `0` holds `128`-byte directory frames for slots `1..15`:
- `state == 0x51`: Active first block (`0x52` middle block, `0x53` end block)
- `state == 0xA1`: Deleted first block (`0xA2` middle, `0xA3` end — fully recoverable if unoverwritten)

### Card 2 (`mednafen_psx_libretro_shared.2.mcr`) — Custom Anime Maker Assets
| Slot File | Blocks | State | Shift-JIS Title | Description |
| :--- | :---: | :---: | :--- | :--- |
| `card2_BASLUS-00640M_M_Cut.bin` | `[1]` | Active | `ANIME MAKER/MONSTER M Cut` | Custom monster/cut graphic |
| `card2_BASLUS-00640M_S_P-3.bin` | `[2]` | Active | `ANIME MAKER/MONSTER S P-3` | Custom monster graphic |
| `card2_BASLUS-00640M_L_Dean.bin` | `[3]` | Active | `ANIME MAKER/MONSTER L Dean/P` | Custom monster/portrait graphic |
| `card2_BASLUS-00640M_LLHord.bin` | `[4]` | Active | `ANIME MAKER/MONSTER LLHord` | Custom monster graphic |
| `card2_BASLUS-00640C_Tim.bin` | `[5]` | Active | `ANIME MAKER/CHARACTOR Tim` | Custom character sprite sheet (Tim) |
| `card2_BASLUS-00640C_Jim.bin` | `[6]` | Active | `ANIME MAKER/CHARACTOR Jim` | Custom character sprite sheet (Jim) |
| `card2_BASLUS-00640C_740.bin` | `[7]` | Active | `ANIME MAKER/CHARACTOR 740` | Custom character/machine sprite (740) |
| `card2_BASLUS-00640C_Vend.bin` | `[8]` | Active | `ANIME MAKER/CHARACTOR Vend` | Custom vending machine sprite (Vend) |
| `card2_BASLUS-00640C_James.bin` | `[9]` | Active | `ANIME MAKER/CHARACTOR James` | Custom character sprite sheet (James) |
| `card2_BASLUS-00640C_Colby.bin` | `[10]` | Active | `ANIME MAKER/CHARACTOR Colby` | Custom character sprite sheet (Colby) |
| `card2_BASLUS-00640C_Craig.bin` | `[11]` | Active | `ANIME MAKER/CHARACTOR Craig` | Custom character sprite sheet (Craig) |
| `card2_BASLUS-00640C_Cart.bin` | `[12]` | Active | `ANIME MAKER/CHARACTOR Cart` | Custom cart sprite sheet (Cart) |
| `card2_BASLUS-00640B_Title.bin` | `[13]` | Active | `ANIME MAKER/BACKGROUND Title /P` | Custom title screen background |
| `card2_del_BASLUS-00640P_Map1.bin` | `[14]` | Deleted | `ANIME MAKER/PARTS Map1` | Custom map tile parts |
| `card2_BASLUS-00640C_840.bin` | `[15]` | Active | `ANIME MAKER/CHARACTOR 840` | Custom character/machine sprite (840) |

### Card 3 (`mednafen_psx_libretro_shared.3.mcr`) — System Data & Deleted Backups
| Slot File | Blocks | State | Compressed | Decompressed | Description |
| :--- | :---: | :---: | :---: | :---: | :--- |
| `card3_BASLUS-00640RMSYSA.bin` | `[1..7]` | Active | `0x0d628` | `0x1615f` (`90,463` B) | **Primary System Save** (`- W A R R I O R -`) |
| `card3_del_BASLUS-00640RMGATB.bin` | `[8]` | Deleted | `0x01e00` | — | Deleted in-game play save slot B |
| `card3_del_BASLUS-00640RMGATC.bin` | `[9]` | Deleted | `0x01e00` | — | Deleted in-game play save slot C |
| `card3_del_BASLUS-00640RMSYSB.bin` | `[10..15]` | Deleted | `0x0b8a0` | `0x14628` (`83,496` B) | Older deleted System Save backup |

### Card 4 (`mednafen_psx_libretro_shared.4.mcr`) — Scenario Data
| Slot File | Blocks | State | Compressed | Decompressed | Description |
| :--- | :---: | :---: | :---: | :---: | :--- |
| `card4_BASLUS-00640RMSCEA.bin` | `[1..15]` | Active | `0x1c8f0` | `0x1dd63` (`122,211` B) | **Primary Scenario Save** (maps, events, dialogue) |

---

## 2. RPG Maker System (`RMSYS*`) & Scenario (`RMSCE*`) Compression

Multi-block RPG Maker saves (`RMSYSA`, `RMSYSB`, `RMSCEA`) store a contiguous stream across blocks (without per-block headers after Block 1).

### Save Header (`0x000..0x1FF`)
- `0x000..0x0FF`: Standard PS1 Memory Card `SC` title frame + 16×16 4bpp icon (`1`–`3` frames).
- `0x180` (`uint32 LE`): Checksum / magic (`0x8539e070` in `RMSYSA`, `0x7a33bc33` in `RMSCEA`).
- `0x184` (`uint32 LE`): `csize` — compressed byte length starting at `0x200` (includes trailing 4-byte `00 00 00 00` sentinel).
- `0x188` (`uint32 LE`): `usize` — exact uncompressed byte length.
- `0x19C..0x1AF`: Producer/Author string (`"molasses prod.    "`).
- `0x1B0..0x1C3`: Game Title string (`"- W A R R I O R - "`).
- `0x200`: Start of compressed payload.

### Decompression Algorithm (`tools/dump_saves.py`)
The stream at `0x200` is a **16-bit word-aligned LZ/RLE** format:
1. Read `<HH` (`a, b`) at offset `p`, advance `p += 4`.
2. If `a == 0 and b == 0`: end of stream.
3. If `b == 0` (**Literal Run**):
   - Copy `n = a * 2` raw bytes from `data[p : p + n]` to `out`, advance `p += n`.
4. If `b > 0` (**Backreference / RLE**):
   - Length in bytes: `ln = (a - 1) * 2`
   - Lookback distance in bytes: `dist = b * 4` (32-bit word stride!)
   - Copy `ln` bytes byte-by-byte from `out[-dist]` (overlapping RLE repeats when `ln > dist`, e.g. `b == 1` repeats the last 4 bytes).
5. Truncate output to `usize` (handles odd `usize` such as `0x1dd63` and `0x1615f`).

Verified `100%` byte-exact (`consumed + 4 == csize`) across `RMSYSA`, `RMSYSB`, and `RMSCEA`.

---

## 3. Custom Anime Maker Formats (Card 2)

### Character Sheets (`BASLUS-00640C_*`, 1 block = `8,192` bytes)
- `0x000..0x05F`: `SC` header + Shift-JIS title (`ANIME MAKER/CHARACTOR <Name>`).
- `0x060..0x07F`: Icon 16-color BGR555 CLUT.
- `0x080..0x0FF`: Icon 16×16 4bpp bitmap.
- `0x100..0x11F`: **Sprite 16-color BGR555 CLUT** (`16 × uint16 LE`; index `0` with value `0x0000` is transparent).
- `0x120..0x131F`: **Primary 96×96 4bpp Sprite Sheet** (`4,608` bytes):
  - Arranged as a `4 × 3` grid of `24 × 32` pixel character frames (`96` px wide = `48` bytes per scanline).
- `0x1320..0x1FFF`: Secondary animation frames / metadata (`3,296` bytes).

See [docs/assets/anime_char_probe.png](assets/anime_char_probe.png) for rendered probes of `Colby`, `James`, and `Cart`.

### Monster (`BASLUS-00640M_*`) & Background (`BASLUS-00640B_Title`) Files
- `0x100..`: Contains custom palette + RLE/packed 8bpp/4bpp graphics (notice `0xFF` / `0x00` markers and `0x0F..0xDF` ramp patterns in `L_Dean` and `Title`).

---

## 4. ISO Disc Image (`RPG Maker (USA).7z` / `SLUS_006.40`)

The raw CD image (`RPG Maker (USA).bin`) uses `2352`-byte Mode 2 sectors (`24`-byte sync/header + `2048`-byte payload for Form 1 data files).

### Key Files on Disc
- `/SLUS_006.40` (`389,120` B): Main PS-X EXE binary.
- `/RPG3/*.EXE` (`BTL.EXE`, `FIELD.EXE`, `MENU.EXE`, `SHOP.EXE`, ` title.EXE`, `EDIT*.EXE`, `ANIME.EXE`): Overlay executables for runtime and editor modes.
- `/RPG3/COMDATA.BIN` (`8,243,200` B): Master asset container holding **371 Sony TIM images** plus non-TIM tables/scripts in the gaps between TIMs.

### `RPG3/COMDATA.BIN` TIM Asset Breakdown
- **Tilesets (`0x0001000..0x0534FFF`)**:
  - `240×240`, `240×216`, `240×168`, `240×144`, `240×120` 4bpp TIMs.
  - Some carry embedded `64×N` CLUTs; others (`clut=None`) share palettes from adjacent TIMs or palette blocks (`285..332` are `4×4` 4bpp palette-carrier TIMs).
  - See [docs/assets/tile_palettes.png](assets/tile_palettes.png).
- **Monster & Battle Graphics (`0x0552080..0x069DFFF`)**:
  - 8bpp TIMs (`144×120`, `120×120`, `240×120`, `72×96`, `72×120`, `72×72`, `48×72`, `48×48`).
- **Built-in Field Character & Monster Sprite Pages (`0x069E800..0x06DCFFF`)**:
  - `7` pages of `256×256` 4bpp TIMs (`#276..#282`), each containing `10 × 8` grids of `24×32` sprites (built-in heroes, NPCs, monsters, vehicles, effects).
  - See [docs/assets/field_pages.png](assets/field_pages.png).
- **UI, Battle FX, and System Font (`0x071E780..0x07D6FFF`)**:
  - Spell/attack icons, weapon slash animations, 8×8 / 8×16 ASCII + symbol fonts, and small `24×24` 4bpp cursor/icon frames.
  - See [docs/assets/tim_contact_sheet.png](assets/tim_contact_sheet.png).

---

## 5. Implementation Status (Completed)

All binary formats discovered in Sections 1–4 are now decoded in `tools/` and documented in Sections 6–8:
1. **System & Scenario Databases**: Parsed `RMSYSA.dec` (`7` heroes, `11` classes, `142` items, `62` magics, `45` monsters, `33` encounter zones, `34` map records) and `RMSCEA.dec` (`32` scenario blocks, `1,380` events, `2,863` pages) via `tools/export_game_data.py`.
2. **Card 2 Anime Maker Assets**: Decoded all `9` custom characters, `4` LZSS-compressed custom monsters (`M_Cut`, `S_P-3`, `L_Dean`, `LLHord`), `1` custom title screen (`B_Title`), and deleted `P_Map1` palette via `tools/extract_anime_maker.py`.
3. **Playable Web & Godot 4 Ports**: Generated `output/web/index.html` (+ `game_bundle.js`) and `output/godot_project/` (`scripts/GameMain.gd` + F5 Map & Event Editor) via `tools/build_ports.py`.

---

## 6. Custom **Anime Maker** Save Formats (`Memory Card 2`)

Memory Card 2 (`input/mednafen_psx_libretro_shared.2.mcr`) contains 14 active and 1 deleted **Anime Maker** save slots (`BASLUS-00640C_*`, `M_*`, `B_*`, `P_*`), extracted by `tools/extract_anime_maker.py`:

1. **Custom Character Sprite Sheets (`BASLUS-00640C_*`, 1 Block = `8,192` B)**:
   - `0x0E0..0x0FF` (`32` B): 16-color BGR555 CLUT (color 0 = transparent).
   - `0x100..0xE7F` (`3,456` B): Raw 4bpp pixel bitmap (`72×96` pixels = `3` columns × `3` rows of `24×32` frames: Row 0 = Down, Row 1 = Left, Row 2 = Up).
   - Referenced in `RMSYSA.dec` at `0x0028..0x0093` as Sprite IDs `0x45..0x4D` (`b2 = 0xC5..0xCD` in Event Pages):
     `0x45: Tim`, `0x46: James`, `0x47: Vend`, `0x48: 740`, `0x49: Jim`, `0x4A: Colby`, `0x4B: Craig`, `0x4C: Cart`, `0x4D: 840`.
2. **Custom Monster Sprites (`BASLUS-00640M_*`, 1–3 Blocks)**:
   - `0x080..0x0FF` (`128` B): 64-color BGR555 CLUT (`4` sub-palettes of 16 colors).
   - When the Shift-JIS title in `0x004..0x043` ends with `／Ｐ` (`81 5E 82 6F`), `0x100..0x103` holds `<I` `uncompressed_size` (`width * height` bytes) and `0x104..EOF` is an **Okumura LZSS** bitstream (`N=4096, F=18, r=0xFEE, init=0x00`) decompressing to an 8bpp pixel buffer (`M_Cut` `72×120`, `S_P-3` `48×120`, `L_Dean` `144×120`, `LLHord` `240×120`).
   - Referenced in `RMSYSA.dec` at `0x0094..0x00C3` as Monster Graphic IDs `0x64..0x67`.
3. **Custom Full-Screen Background (`BASLUS-00640B_Title`, 3 Blocks = `24,576` B)**:
   - `0x080..0x27F` (`512` B): 256-color BGR555 CLUT.
   - `0x284..EOF`: Okumura LZSS bitstream (`uncompressed_size = 59,904` B at `0x280`) decompressing to a `288×208` 8bpp bitmap (the blood-dripping red `"NSK"` title screen).

---

## 7. Built-In Graphics & Audio Tables (`RPG3.EXE`, `COMDATA.BIN`, `SOUND0.BIN`)

- **COMDATA Directory Table (`RPG3.EXE` at file offset `0x089C`)**:
  `899` entries of `8` bytes (`<II`: `byte_offset, byte_size` into `RPG3/COMDATA.BIN`).
- **Primary Dungeon & Template Map Tileset Table (`RPG3.EXE` at file offset `0x37F8`)**:
  `249` entries (`Rec[0..248]`) of `20` bytes (`<10H`):
  `(dims, c1, c2, tim_p0, tim_p1, tim_p2, pal_meta_idx, l1_comdata_idx, l2_comdata_idx, pass_meta_idx)`.
  - `c1` is the count of Layer 1 tiles (`0 .. c1 - 1`). Layer 2 tiles are stored starting at `p_i = c1` (`c1 .. num_tiles - 1`) and are always referenced in map Layer 2 (`L2`) as tile IDs `tid >= 200` (`p_i = c1 + (tid - 200)`).
  - Global L2 object tiles (`tid < 200`, `0..193`) come from `COMDATA[683..684]` + CLUT `COMDATA[687]` and are exported in `tileset_global_l2.png` (`240×504`) with `global_l2_coords` aligning `1×2`, `2×1`, and `2×2` multi-tile objects cleanly top-above-bottom without row wraps.
- **Built-In Monster Graphics (`COMDATA[688..787]`)**:
  Each entry contains four 64-color BGR555 palettes at `pal_idx * 0x220 + 20` (`pal_idx = (monster_rec[32] >> 1) & 3`) and an 8bpp TIM bitmap at `0x880`.
- **Built-In Character Sprite Sheets (`COMDATA[789..795]` + `COMDATA[796]`)**:
  `68` characters (`Sprite IDs 0x01..0x44`, `b2 = 0x81..0xC4`), stored as `68 × 9 = 612` sequential `23×32` 4bpp frames (`11` columns × `8` rows per `256×256` TIM sheet) and `68` 16-color palettes (`17` palettes × `4` rows in `COMDATA[796]`).
- **Built-In Map Object Sprites (`COMDATA[683..684]` + `COMDATA[788]` + `COMDATA[687]`)**:
  Decoded from MIPS function `0x8001C740..0x8001C7C4` (`RPG3.EXE` `0x0CF40..0x0CFC4`) for Event Page `gfx_byte < 0x80` (`0x00..0x7E`):
  - `0x00 <= b2 < 0x56`: `1×1` (`24×24`) frame `b2 + 1`
  - `0x56 <= b2 < 0x72`: `1×2` tall (`24×48`) frames `[(b2 - 0x56)*2 + 87, (b2 - 0x56)*2 + 88]`
  - `b2 == 0x72`: `2×1` wide (`48×24`) frames `[143, 144]`
  - `0x73 <= b2 <= 0x7E`: `2×2` large (`48×48`) frames `[f0, f0+1, f0+2, f0+3]` where `f0 = (b2 - 0x73)*4 + 145`.
  - Multi-tile frames are also assembled in an aligned contact sheet at `output/assets/sprites/map_objects_atlas.png` (`240×528`), and `4`-palette CLUT variants in `COMDATA[687]` select object colors (e.g., red blood).
- **Audio Archive (`RPG3/SOUND0.BIN` + `RPG3.EXE` BGM Table at `0x846A4` & Pitch Table at `0x84804`)**:
  `SOUND0.BIN` starts with a 2048-byte sector offset table (`u32_le * 1168`, ending at `0x1240`) and an entry-pair table at `0x2538`. The 35 BGM tracks (`0x01..0x23`) use standard PlayStation `pQES` (`SEQp`) MIDI streams paired with `.vh`/`.vb` SPU instrument banks (synthesized to `.ogg` + `.mid`); `SND[0..1]` holds the `78` SPU ADPCM sound effects (`.wav`), scaled via `RPG3.EXE`'s pitch table (`0x84804`).

---

## 8. Complete `RMSYSA.dec` (`90,463` B) & `RMSCEA.dec` (`122,211` B) Schemas

### A. Logical-to-Physical Database Remap Tables (`RMSYSA.dec`)
- **Magics (`Jukes`, 62 entries)**: `magic_remap = sys[0x022A : 0x022A + 63]` -> `0x15B4 + phys * 40` (`40` B/record)
- **Items (`Stuff`, 142 entries)**: `item_remap = sys[0x031E : 0x031E + 144]` -> `0x1F8C + phys * 24` (`24` B/record)
- **Heroes (`Chara`, 7 entries)**: `hero_remap = sys[0x0426 : 0x0426 + 8]` -> `0x2D88 + phys * 260` (`260` B/record)
- **Classes (`Skill`, 11 entries)**: `class_remap = sys[0x0442 : 0x0442 + 14]` -> `0x35A8 + phys * 52` (`52` B/record)
- **Monsters (`45` entries)**: `monster_remap = sys[0x045E : 0x045E + 46]` -> `0x3880 + phys * 52` (`52` B/record)

### B. Scenario Event Blocks (`RMSCEA.dec` at `0x082C..0x1DD63`)
- `map_to_sce = struct.unpack_from("<100H", sce, 0x0034)` maps `MapID (0..99)` to `SCE[0..31]`.
- Starting at `0x082C`, each `SCE[b]` (`b = 0..31`) has:
  - `+0..1` (`u16_le`): `block_total_size` (`next_block = pos + block_total_size`)
  - `+2..6` (`5` B): block metadata
  - `+7..10` (`u32_le`): `placement_table_size`
  - `pos + 7 + placement_table_size .. pos + block_total_size`: Sequential **Event Records**:
    - `7`-byte Event Header: `<H` `event_len`, `u8` `event_id`, `u8` `x`, `u8` `y`, `u8` `num_pages_or_ref_id`, `u8` `flags` (`(flags & 3) == 2` marks one-shot Treasure events).
    - If `event_len == 7`: Cloned event placement at `(x, y)` referencing `num_pages_or_ref_id`.
    - If `event_len > 7`: Followed by `num_pages` sequential **Event Pages** (`<H` `page_len`, `u8` `gfx_byte`, `u8` `move_byte` where `0x80` is a movement speed/stepping flag rather than fixed facing, `u8` `trigger_byte`, `u8` `extra_byte`, `u8` `cond_header`, `(cond_header >> 4) & 0xFE` bytes of 2-byte conditions, and `page_len - 7 - cond_bytes` bytes of event script bytecode).
