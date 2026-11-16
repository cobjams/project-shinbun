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

## 5. Next Steps for Resuming

1. **Parse Structured Tables in `RMSYSA.dec` & `RMSCEA.dec`**:
   - Map exact offsets in `card3_BASLUS-00640RMSYSA.dec` for Hero definitions, Classes, Items (`Simple Green`, `Smurf Urine`, `Lime-Away`, `Lava Soap`, `Altoids`, `Binaca`, `Listerine`), Skills/Jukes (`Wit`, `Keen Wit`, `PiercingWit`, `Reasoning`, `Grizzle`, `Sarcasm`, `Nausea`, `Migraine`), Enemies, and System Switches/Variables.
   - Map exact offsets in `card4_BASLUS-00640RMSCEA.dec` for Map headers, Tile ID grids, Event placement tables, and Event script opcodes.
2. **Decode Remaining Card 2 Anime Maker Formats**:
   - Decode the packed monster/background graphics (`card2_BASLUS-00640M_L_Dean.bin`, `LLHord.bin`, `M_Cut.bin`, `S_P-3.bin`, and `card2_BASLUS-00640B_Title.bin`).
3. **Godot Project Generator (`output/godot_project/`)**:
   - Build a converter script that exports decoded maps, tilesets, built-in + custom Anime Maker sprites, database tables, and event scripts into a playable Godot project.
