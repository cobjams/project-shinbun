# `project-shinbun` Binary Format & Migration Specification (`SPEC.md`)

This specification documents the repository audit, migration mapping into `/converter` and `/runtime`, and all verified PlayStation 1 RPG Maker (`SLUS-00640` / `BASLUS-00640`) ROM, executable, audio, and Memory Card (`.mcr`) formats.

---

## 1. Existing Codebase Audit & Migration Map

All legacy reverse-engineering knowledge in `tools/` and `docs/REVERSE_ENGINEERING.md` maps directly onto the dual `/converter` + `/runtime` architecture:

| Legacy File | Verified Knowledge / Capabilities | Target Destination |
| :--- | :--- | :--- |
| `tools/iso_extract.py` | Raw 2352-byte Mode 2/Form 1 CD sector reader (`raw[24:2072]`), ISO-9660 PVD & recursive directory walker, Sony TIM header validator & 4/8/16bpp decoder. | `/converter/rom_extractor/` + `/converter/inspect_rom.py` |
| `tools/dump_saves.py` | PS1 Memory Card (`.mcr`) 16-block directory walker (`0x51` active, `0xA1` deleted recovery), chained block assembly, and 16-bit word-aligned LZ/RLE decompressor (`0x180` header, `0x200` stream). | `/converter/mcr_transcoder/` + `/converter/inspect_mcr.py` |
| `tools/extract_anime_maker.py` | Card 2 Anime Maker parser: `BASLUS-00640C_*` (`72x96` 4bpp sheets), `BASLUS-00640M_*` (`S/M/L/LL` 8bpp monsters), `BASLUS-00640B_Title` (`288x208` 8bpp background), `P_*` palettes, and Okumura LZSS decoder (`N=4096, F=18, r=0xFEE`) for `／Ｐ`-suffixed saves. | `/converter/mcr_transcoder/` |
| `tools/extract_comdata.py` | `RPG3.EXE` lookup tables: `0x089C` (`COMDATA.BIN` 899 entries), `0x37F8` (249 tileset records), `0x4B6C` (26 sub-tilesets), `0x0CF40` (map object composer), built-in monsters (`COMDATA[688..787]`), characters (`COMDATA[789..796]`), backgrounds (`COMDATA[867..896]`), UI fonts (`COMDATA[802..803]`), and aligned `tileset_global_l2.png` / `map_objects_atlas.png` assembly. | `/converter/rom_extractor/` |
| `tools/extract_audio.py` | `RPG3.EXE` `0x2538` (`SOUND0.BIN` 110 entries), `0x846A4` (35 BGM `vh/vb/seq` triplets), `0x84804` (78 SFX definitions), `0x8468C` (24-step SFX pitch semitone table), `pBAV` VAB parser, `pQES` SEQ MIDI converter, and PS1 SPU ADPCM decoder with loop points. | `/converter/rom_extractor/` + `/runtime/autoloads/AudioDirector.gd` |
| `tools/export_game_data.py` | Complete `RMSYSA.dec` (`90,463` B) and `RMSCEA.dec` (`122,211` B) parsers, logical-to-physical database remap tables, L1/L2 passability & overhead flags, event page condition decoder (2-byte and 3-byte `gold_gte`/`gold_lt`), and event bytecode disassembler using `RPG3.EXE` `0x80094278`. | `/converter/mcr_transcoder/` |
| `tools/build_ports.py` | Godot 4 project emission & PSX runtime behavior (`GameMain.gd` fade curves, caterpillar steps, P0..P(N-1) evaluation, turn-to-face retention, `48px` object hitboxes, `Message 2` banners). | `/converter/mcr_transcoder/` + `/runtime/autoloads/*` |

---

## 2. CD-ROM Image & ISO-9660 Format (`RPG Maker (USA).bin`)

- **Raw Sector Size**: `2,352` bytes/sector.
  - **Mode 2 / Form 1 (Data Sectors)**:
    - `+0x00..0x0B` (`12` B): CD sync pattern `00 FF FF FF FF FF FF FF FF FF FF 00`
    - `+0x0C..0x0F` (`4` B): MSF address + mode (`0x02` = Mode 2)
    - `+0x10..0x17` (`8` B): XA Subheader (2x4 bytes)
    - `+0x18..0x817` (`2,048` B): ISO-9660 user data payload
    - `+0x818..0x81B` (`4` B): EDC
    - `+0x81C..0x92F` (`276` B): ECC (P/Q parity)
  - **Mode 2 / Form 2 (XA Video/Audio Streams, e.g. `.STR`)**:
    - `+0x18..0x92B` (`2,324` B): Raw XA payload + `4`-byte EDC.
- **Cooked ISO Size**: `2,048` bytes/sector (no sync/subheader/ECC).
- **ISO-9660 Volume Descriptor**: Primary Volume Descriptor (PVD) at LBA `16`, signature `\x01CD001\x01`, root directory record at offset `156..189` (`<I` extent LBA at `+2`, `<I` data length at `+10`).

---

## 3. PlayStation 1 Executable (`PS-X EXE`) & `RPG3.EXE` Tables

### A. PS-X EXE Header (`0x0000..0x07FF`, `2,048` B)
- `0x00..0x07`: Magic `"PS-X EXE"`
- `0x10` (`u32`): Initial `PC`
- `0x14` (`u32`): Initial `GP`
- `0x18` (`u32`): `t_addr` (RAM destination base, e.g. `0x80010000` -> `file_off = (vaddr - t_addr) + 0x800`)
- `0x1C` (`u32`): `t_size` (text/data payload size in bytes)
- `0x30` (`u32`): Initial stack base `S_addr`

### B. Discovered `RPG3.EXE` Tables (`SLUS-00640`)
- **`0x089C`**: `COMDATA.BIN` directory (`899` entries of `<II` `offset, size`)
- **`0x2538`**: `SOUND0.BIN` directory (`110` entries of `<II` `offset, size`)
- **`0x28A8` / `0x292C`**: `OVERLAY.BIN` header (`entry_count=25`, CD path `\RPG3\OVERLAY.BIN;1`, source path `C:\PTCL\GAME\OVERLAY\OVERLAY.BIN`) and `25`-entry `<II` `(offset, size)` directory at `0x292C`
- **`0x37F8`**: Primary/Template Tileset Table (`249` entries of `<10H` `dims, c1, c2, tim_p0, tim_p1, tim_p2, pal_meta_idx, l1_comdata, l2_comdata, pass_meta_idx`)
- **`0x4B6C`**: Secondary Object Sub-Tileset Table (`26` entries)
- **`0x0CF40` (`0x8001C740`)**: MIPS map object composer (`0x00..0x7E` -> `1x1`, `1x2`, `2x1`, `2x2` frame compositions)
- **`0x8468C`**: `24`-entry signed semitone SFX pitch table (`int8[24]`)
- **`0x846A4`**: `35`-entry BGM table (`<5H`: `vh_snd_idx, vb_snd_idx, seq_snd_idx, ...`)
- **`0x84804`**: `78`-entry SFX table (`6` bytes/entry: `prog, tone, base_note, unk, vol, max_pitch`)
- **`0x849F8` (`0x80094278` RAM)**: Event bytecode command length table (`92` entries = `0x5C` bytes; `0` = variable length `0x10, 0x32, 0x35, 0x36`)
- **`0x84C3C` (`0x800944BC` RAM)**: Global L2 passability metadata (`194` entries)
- **`0x859E8` (`0x80095268` RAM)**: Event opcode MIPS jump table (`92` `uint32` handler pointers `0x800365A4..0x80043B8C`, including `0x1D..0x23` `CHANGE_STAT` @ `0x8004109C`)
  - Disassembled ROM-only opcodes stubbed safely across `/converter` and `/runtime` (absent from active sample `.mcr`):
    - `0x17` (`3 B`, `0x800365A4` -> `0x80036720`): `CHANGE_CLASS(hero_id, class_id)` — checks `gameplay_edit.use_of_class` bit `0x02` (`+0x66`) and assigns hero class.
    - `0x28` (`1 B`, `0x800413B4`): `INFLICT_PARALYSIS()` — sets status bit `0x02` across party slots `0..3` (`hero[+42]`).
    - `0x29` (`1 B`, `0x800413B4`): `INFLICT_KO()` — sets KO bit `0x04` and clears `0x02` across party slots `0..3` (`hero[+42]`).
    - `0x2F` (`9 B`, `0x8003F780`): `SELL_SHOP(item_1..item_8)` — opens pawn/sell UI (`0x8003C2F0`, tables `0x8003C35C`/`0x8003F838`).
    - `0x3B` (`1 B`, `0x8003B56C`): `RESTORE_MAP_BGM()` — plays active map header `bgm_id` (`map_hdr[+15]`) via `0x80018B38`.
    - `0x3D` (`1 B`, `0x8003B788`): `RECALL_BGM()` — resumes memorized BGM/volume at `state[+111..+113]` via `0x8001D5D0` if `!= 0xFF`.
    - `0x3E` (`1 B`, `0x8003B7E0`): `SNAP_CAMERA_TO_HERO()` — reads leader coordinates (`+52`, `+60`) and snaps camera via `0x800440AC`.
    - `0x4D` (`2 B`, `0x800415F8`): `REMOVE_EQUIP(hero_id)` — iterates hero's 6 equip slots (`+14..+19`), returns non-zero items via `0x800776C8`, clears to `0`.
    - `0x59` (`19 B`, `0x80043304`): `DISPLAY_TEXT_CARD(text[18])` — fades `90` frames, loads `0x8077C000`, renders 18-char card via `0x80071DBC`.
- **`0x89788`**: Built-in monster graphic lookup table (`100` entries of `<HH` `flags_size, comdata_idx`)

---

## 4. Sony Asset Containers (`TIM`, `VAB`, `SEQ`)

- **Sony TIM (`0x10 00 00 00`)**:
  - `u32` magic (`0x10`), `u32` flag (`bpp_bits = flag & 3`, `has_clut = bool(flag & 8)`).
  - Optional CLUT block (`u32 len, u16 vx, vy, w, h` + BGR555 pixels) followed by Pixel block (`u32 len, u16 vx, vy, w, h`).
- **Sony VAB Header (`pBAV`)**:
  - `32`-byte header (`magic="pBAV"`, `programs_count`, `tones_count`, `vags_count`), `128 x 16`-byte program table, `ps x 512`-byte tone table, and `256 x u16` VAG size table (`size_bytes = val * 8`).
- **Sony SEQ (`pQES`)**:
  - `16`-byte header (`magic="pQES"`, `version`, `ppqn`, `24-bit BE tempo`, `rhythm`) followed by standard MIDI delta-time event stream.
- **SPU ADPCM (`.vb`)**:
  - `16`-byte blocks (`[shift_filter, flags, 14B nibbles]`); `flags & 4` = loop start, `flags & 2` = repeat flag, `flags & 1` = loop end.

---

## 5. PS1 Memory Card (`.mcr`) & Save Formats

- **Card Geometry**: `131,072` bytes = `16` blocks of `8,192` bytes (`64` frames of `128` bytes per block).
- **Block `0` (`0x0000..0x1FFF`)**:
  - Frame `0` (`0x0000..0x007F`): Card header starting with `"MC"`, ending with XOR checksum byte at `0x7F`.
  - Frames `1..15` (`0x0080..0x07FF`): Directory entries (`state` `<I`: `0x51` active first, `0x52` active mid, `0x53` active end, `0xA0` formatted free, `0xA1` deleted first, `0xA2`/`0xA3` deleted chain; `save_size` `<I`; `next_block` `<H` 0-based slot index `0..14` or `0xFFFF`; `filename` `21` B ASCII; XOR checksum byte at `+0x7F`).
- **Save Block Payload Header (`0x0000..0x01FF`)**:
  - `0x0000..0x007F`: `"SC"` title frame (`icon_flag`, `block_count`, `64` B Shift-JIS title, `16`-color BGR555 icon CLUT at `0x60..0x7F`).
  - `0x0080..0x00FF`: `16x16` 4bpp icon frame (`128` bytes; frames 2/3 follow if multi-frame).
  - `0x0180..0x01FF` (in `RMSYS*` / `RMSCE*`): `<I magic`, `<I csize`, `<I usize`, `20` B metadata (`0x18C..0x19F`), producer string (`0x1A0..0x1AF`), game title (`0x1B0..0x1C3`).
- **Compression Algorithms**:
  1. **`RMSYS*` / `RMSCE*` 16-bit Word-Aligned LZ/RLE** (starts at `0x200`):
     - Read `<HH` (`a, b`): `a == 0 and b == 0` ends stream; `b == 0` copies `a * 2` literal bytes; `b > 0` copies `(a - 1) * 2` bytes from `out[-(b * 4)]`.
  2. **Anime Maker `／Ｐ` Okumura LZSS** (starts at `0x104`, `csize` `<I` at `0x100`):
     - `4,096`-byte ring buffer initialized to `0x00`, cursor `r = 0xFEE`, LSB-first flag bits (`1` = literal, `0` = 2-byte `(b1, b2)` reference `offset = b1 | ((b2 & 0xF0) << 4)`, `length = (b2 & 0x0F) + 3`).
- **Decompressed `RMSYS*.dec` (Self-Describing Section Sizes) & `RMSCEA.dec` (`122,211` B)**:
  - `RMSYS*`: Custom Shift-JIS char slots (`0x0028`), custom monster slots (`0x0094`), title credits (`0x0157`), dynamic section byte-sizes + slot counts (`0x0224` magics, `0x0318` items, `0x0420` heroes+header, `0x043C` classes, `0x0458` monsters, `0x0580` SYS map byte span, `0x0584` SYS map block count), `map_to_sys` (`0x0588`), terminology (`0x1530`), DB records starting at `0x15B4` (yielding `0x15B4..0x42EA` in `RMSYSA.dec`), `SYS` map blocks (`0x42EB..0x159E4` in `RMSYSA.dec`), and encounter zones (`0x159E5..0x1615F` in `RMSYSA.dec`).
  - `RMSCEA.dec`: `map_to_sce` (`0x0034`), `32` sequential `SCE` blocks (`0x082C..0x1DD63`), each containing intro pages (`pos + 14`) and placed/cloned event records (`pos + 7 + pt_size .. pos + blen`).
