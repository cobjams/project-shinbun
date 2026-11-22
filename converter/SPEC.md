# `project-shinbun` Binary Format Specification (`SPEC.md`)

This specification documents all verified PlayStation 1 RPG Maker (`SLUS-00640` / `BASLUS-00640`) disc, executable, audio, graphics, and Memory Card (`.mcr`) formats decoded by `/converter` and replicated in `/runtime`.

---

## 1. CD-ROM Image & ISO-9660 Format

- **Supported Release**: `RPG Maker (USA)` (`SLUS_006.40` in `/SYSTEM.CNF`), reference `/RPG3/RPG3.EXE` SHA-256 `c362a00cd5f51e9a9790188adf1e39e1fdec5621bb48de68402d7066db1d42b4`.
- **Raw Sector Size**: `2,352` bytes/sector.
  - **Mode 2 / Form 1 (Data Sectors)**:
    - `+0x00..0x0B` (`12` B): CD sync pattern `00 FF FF FF FF FF FF FF FF FF FF 00`
    - `+0x0C..0x0F` (`4` B): MSF address + mode (`0x02` = Mode 2)
    - `+0x10..0x17` (`8` B): XA Subheader (2×4 bytes)
    - `+0x18..0x817` (`2,048` B): ISO-9660 user data payload
    - `+0x818..0x81B` (`4` B): EDC
    - `+0x81C..0x92F` (`276` B): ECC (P/Q parity)
  - **Mode 2 / Form 2 (XA Video/Audio Streams, e.g. `.STR`)**:
    - `+0x18..0x92B` (`2,324` B): Raw XA payload + `4`-byte EDC.
- **Cooked ISO Size**: `2,048` bytes/sector (no sync/subheader/ECC).
- **ISO-9660 Volume Descriptor**: Primary Volume Descriptor (PVD) at LBA `16`, signature `\x01CD001\x01`, root directory record at offset `156..189` (`<I` extent LBA at `+2`, `<I` data length at `+10`).

---

## 2. PlayStation 1 Executable (`PS-X EXE`) & `RPG3.EXE` / `COMDATA.BIN` Tables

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
  - `c1` is the Layer 1 tile count (`0..c1 - 1`); Layer 2 tiles start at `p_i = c1` and are referenced as map L2 tile IDs `tid >= 200` (`p_i = c1 + (tid - 200)`).
  - Global L2 object tiles (`tid < 200`, `0..193`) come from `COMDATA[683..684]` + CLUT `COMDATA[687]`.
- **`0x4B6C`**: Secondary Object Sub-Tileset Table (`26` entries of `<4H`: `dims, tim_idx, pal_idx, map_idx`)
- **`0x0CF40` (`0x8001C740`)**: MIPS map object composer (`0x00..0x7E`):
  - `0x00..0x55`: `1×1` (`24×24`) frame `b2 + 1`
  - `0x56..0x71`: `1×2` (`24×48`) frames `[(b2 - 0x56)*2 + 87, +88]`
  - `0x72`: `2×1` (`48×24`) frames `[143, 144]`
  - `0x73..0x7E`: `2×2` (`48×48`) frames `[f0..f0+3]` where `f0 = (b2 - 0x73)*4 + 145`
- **`0x8468C`**: `24`-entry signed semitone SFX pitch table (`int8[24]`)
- **`0x846A4`**: `35`-entry BGM table (`<5H`: `vh_snd_idx, vb_snd_idx, seq_snd_idx, ...`)
- **`0x84804`**: `78`-entry SFX table (`6` bytes/entry: `prog, tone, base_note, unk, vol, max_pitch`)
- **`0x7E968` (`0x8008E168` RAM) / `0x8C1A4` (`0x8009BA24`) / `0x8C1BC` (`0x8009BA3C`)**: Sony `libsnd` `note2pitch` routine + `12`-entry `u16` semitone table (`0x8000..0xF1A1`) + `128`-entry `u16` fine pitch table (`0x8000..0x878C`). Adds unsigned `VagAtr.shift` (`0..127`) as `(note - center) + (shift + fine) / 128` and clamps pitch at `0x3FFF` (`+24` semitones / `4.0x`).
- **`0x849F8` (`0x80094278` RAM)**: Event bytecode command length table (`92` entries = `0x5C` bytes; `0` = variable length `0x10, 0x32, 0x35, 0x36`)
- **`0x84C3C` (`0x800944BC` RAM)**: Global L2 passability metadata (`194` entries)
- **`0x859E8` (`0x80095268` RAM)**: Event opcode MIPS jump table (`92` `uint32` handler pointers `0x800365A4..0x80043B8C`, including `0x1D..0x23` `CHANGE_STAT` @ `0x8004109C`)
  - Disassembled ROM-only opcodes stubbed safely across `/converter` and `/runtime`:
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

### C. Built-in `COMDATA.BIN` Asset Ranges
- `COMDATA[672..678]`: Field/overworld tileset metadata, TIM pages, and CLUT.
- `COMDATA[682..687]`: Global L2 & map object TIM pages, palette map, passability table, and 4 palette CLUT variants.
- `COMDATA[688..787]`: Built-in monster graphics (four 64-color BGR555 palettes at `pal_idx * 0x220 + 20`, 8bpp TIM bitmap at `0x880`).
- `COMDATA[789..796]`: `68` built-in character sprite sheets (`7` 256×256 4bpp TIM sheets + `4` 16-color CLUT variant sheets).
- `COMDATA[802..803]`: System UI bitmap fonts (`font_large`, `font_small`).
- `COMDATA[852..853]`: Event effects (`18` 8bpp TIMs) and battle magic/slash animations.
- `COMDATA[866]`: UI window borders, digits, badges, cursors, and controller button icons.
- `COMDATA[867..896]`: `10` built-in `288×208` 8bpp battle/title backgrounds (`3` entries each: CLUT, top half, bottom half).
- **`COMDATA.BIN` `0x6ED742`**: Official default `22`-slot terminology table (`Level`, `Equip`, `Magic`, `S ATK`, `Item`, `STR`, `DEF`, `STA`, `INT`, `AGI`, `Luck`, `HP`, `MP`, `Attack`, `Guard`, `MagicA`, `MagicB`, `MagicC`, `None`, `M DEF`, `Gold`, `EXP`).

---

## 3. Sony Asset Containers (`TIM`, `VAB`, `SEQ`, `SPU ADPCM`)

- **Sony TIM (`0x10 00 00 00`)**:
  - `u32` magic (`0x10`), `u32` flag (`bpp_bits = flag & 3`, `has_clut = bool(flag & 8)`).
  - Optional CLUT block (`u32 len, u16 vx, vy, w, h` + BGR555 pixels) followed by Pixel block (`u32 len, u16 vx, vy, w, h`).
- **Sony VAB Header (`pBAV`)**:
  - `32`-byte header (`magic="pBAV"`, `programs_count`, `tones_count`, `vags_count`), `128 × 16`-byte program table, `ps × 512`-byte tone table (sparse active program blocks indexed via active `programs` order and `VagAtr.prog` at `+20`; each `32`-byte `VagAtr` carries `center` `+4`, unsigned `u8 shift` `+5`, `min`/`max` `+6..+7`, `pbmin`/`pbmax` `+12..+13`, `adsr1`/`adsr2` `+16..+19`, `prog` `+20..+21`, `vag` `+22..+23`; multiple matching tones layer simultaneously), and `256 × u16` VAG size table (`size_bytes = val * 8`).
- **Sony SEQ (`pQES`)**:
  - `16`-byte header (`magic="pQES"`, `version`, `ppqn`, `24-bit BE tempo`, `rhythm`) followed by delta-time event stream (`0xFF 0x51` always stores 3 raw BE tempo bytes with no length prefix; `CC 99` values `20`/`30` mark sequence loop start/end).
- **SPU ADPCM (`.vb`)**:
  - `16`-byte blocks (`[shift_filter, flags, 14B nibbles]`); `flags & 4` = loop start, `flags & 2` = repeat flag, `flags & 1` = loop end.

---

## 4. PS1 Memory Card (`.mcr`) & Save Formats

- **Card Geometry**: `131,072` bytes = `16` blocks of `8,192` bytes (`64` frames of `128` bytes per block).
- **Block `0` (`0x0000..0x1FFF`)**:
  - Frame `0` (`0x0000..0x007F`): Card header starting with `"MC"`, ending with XOR checksum byte at `0x7F`.
  - Frames `1..15` (`0x0080..0x07FF`): Directory entries (`state` `<I`: `0x51` active first, `0x52` active mid, `0x53` active end, `0xA0` free, `0xA1` deleted first, `0xA2`/`0xA3` deleted chain; `save_size` `<I`; `next_block` `<H` 0-based slot index `0..14` or `0xFFFF`; `filename` `21` B ASCII; XOR checksum byte at `+0x7F`).
- **Save Block Payload Header (`0x0000..0x01FF`)**:
  - `0x0000..0x007F`: `"SC"` title frame (`icon_flag`, `block_count`, `64` B Shift-JIS title, `16`-color BGR555 icon CLUT at `0x60..0x7F`).
  - `0x0080..0x00FF`: `16×16` 4bpp icon frame (`128` bytes; additional frames follow if multi-frame).
  - `0x0180..0x01FF` (in `RMSYS*` / `RMSCE*`): `<I magic`, `<I csize`, `<I usize`, `20` B metadata (`0x18C..0x19F`, where `0x190..0x19F` holds a `16`-byte game pairing signature shared by matching `RMSYS` and `RMSCE` saves), `16` B producer string (`0x1A0..0x1AF`), `20` B game title (`0x1B0..0x1C3`).
- **Compression Algorithms**:
  1. **`RMSYS*` / `RMSCE*` 16-bit Word-Aligned LZ/RLE** (starts at `0x200`):
     - Read `<HH` (`a, b`): `a == 0 and b == 0` ends stream; `b == 0` copies `a * 2` literal bytes; `b > 0` copies `(a - 1) * 2` bytes from `out[-(b * 4)]`.
  2. **Anime Maker `／Ｐ` Okumura LZSS** (starts at `0x104`, `csize` `<I` at `0x100`):
     - `4,096`-byte ring buffer initialized to `0x00`, cursor `r = 0xFEE`, LSB-first flag bits (`1` = literal, `0` = 2-byte `(b1, b2)` reference `offset = b1 | ((b2 & 0xF0) << 4)`, `length = (b2 & 0x0F) + 3`).
- **Anime Maker Save Slots (`BASLUS-00640C_*`, `M_*`, `B_*`, `P_*`)**:
  - `C_*` (Characters, `72×96` 4bpp): `0x100..0x11F` 16-color BGR555 CLUT, `0x120..0xE9F` `3×3` grid of `24×32` frames.
  - `M_*` (Monsters, `8bpp`): `0x60` size class (`0`: `48×120`, `1`: `72×120`, `2`: `144×120`, `3`: `240×120`), `0x100..0x17F` 64-color CLUT, `0x180..` pixels (LZSS-packed at `0x104` if title ends with `／Ｐ`).
  - `B_*` (Backgrounds, `288×208` 8bpp): `0x100..0x2FF` 256-color CLUT, `0x300..0xECFF` pixels.
  - `P_*` (Palettes): `0x100..0x11F` 16-color BGR555 CLUT.
- **Decompressed `RMSYS*` Layout (Self-Describing Section Sizes)**:
  - `0x0006..0x0017` (`18` B): Game title ASCII.
  - `0x0018..0x0027` (`16` B): Game pairing signature matching `RMSCE +0x0004` and header `0x190`.
  - `0x0028` (`9 × 12` B): Shift-JIS custom character slot names mapped to sprite IDs `0x45..0x4D` (`b2 = 0xC5..0xCD`).
  - `0x0094` (`15 × 12` B): Shift-JIS custom monster slot names mapped to monster graphic IDs `0x64..0x72`.
  - `0x0157` (`12` B): Shift-JIS custom title screen background slot name.
  - `0x0163..0x0174` (`18` B): Title screen text; `0x01A5` (`4 × 18` B): credit values.
  - Dynamic section byte-sizes + slot counts: `0x0224`/`0x0228` magics, `0x0318`/`0x031C` items, `0x0420`/`0x0424` heroes (`+0x7C` header), `0x043C`/`0x0440` classes, `0x0458`/`0x045C` monsters, `0x0580`/`0x0584` SYS map byte span & block count.
  - Remap tables: `0x022A` magics, `0x031E` items, `0x0426` heroes, `0x0442` classes, `0x045E` monsters.
  - `0x0588` (`100 × <H`): `map_to_sys`; `0x1514`: title edit flags; `0x1524`: audio/SFX config; `0x152C`: gameplay flags; `0x1530` (`22 × 6` B): custom terminology.
  - `0x15B4..`: Variable-length DB tables -> `sys_start = world_off + 0x113` -> sequential `SYS` map blocks (`mode == 2` template `19` B, else custom `32 + L1 + L2`) -> sequential `58`-byte encounter zones.
- **Decompressed `RMSCE*` Layout**:
  - `0x0004..0x0013` (`16` B): Pairing signature; `0x0014..0x0025` (`18` B): Game title; `0x002C` (`u32_le`): SCE blocks byte span; `0x0032` (`u16_le`): SCE block count.
  - `0x0034` (`100 × <H`): `map_to_sce`; `0x07F8`: startup `map_id` (`u16`), `0x07FB`: `(x, y, facing)`, `0x0807..0x080A`: initial party IDs.
  - `0x082C..`: Sequential `SCE` blocks (`<H block_total_size`, `5 B meta`, `<I pt_size`, `u8`, `<H num_intro_pages`), containing intro pages (`pos + 14`) and placed/cloned event records (`pos + 7 + pt_size .. pos + block_total_size`).
