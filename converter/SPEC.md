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
- **`0x4C48` / `0x5138` / `0x85DCA` (`0x800144C8` / `0x800149B8` / `0x8009564A` RAM)**: 4bpp CLUT palette-cycling tile animation tables (`0x4C48` = `249` Primary `u32` pointers; `0x5138` = `27` Sub-Tileset `u32` pointers; `0x85DCA` = `12`-entry Global L2 direct record; `0x4C44` is 4-byte zero padding). Each record starts with `<BB` `(count, flag)` followed by `count` × 5-byte `<BBbBB` entries `(pal_idx, frame_delay, direction, start_color, num_colors)`, dispatched by `0x80044A44`/`0x80044A94` to `task[9]` (`0x800467E8`) and rotated via `0x80046A98` (`direction != 0` = left shift, `direction == 0` = right shift, step every `frame_delay` @ 60Hz).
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
- **`0x84C3C` (`0x800944BC` RAM)**: Global L2 & `map_objects` passability metadata (`194` entries; `bit 7` = solid)
- **`0x859E8` (`0x80095268` RAM)**: Event opcode MIPS jump table (`92` `uint32` handler pointers `0x800365A4..0x80043B8C`, including `0x1D..0x23` `CHANGE_STAT` @ `0x8004109C`)
  - All `92` opcodes (`0x00..0x5B`) are mapped across `/converter` and `/runtime` (`0` stubbed opcodes) per `exe_tables.KNOWN_EVENT_OPCODES`:
    - `0x01`: `TELEPORT` (dungeon map or Field Map when `raw_map & 0x8000`)
    - `0x07`/`0x08`: `SHIFT_SCREEN` / `DEFAULT_SCREEN`; `0x09`/`0x0A`: `FLASH_SCREEN` / `SWING_SCREEN`
    - `0x0B..0x0E`: `CHANGE_COLOR_FADE` / `CHANGE_COLOR_INSTANT` / `DEFAULT_COLOR_FADE` / `DEFAULT_COLOR_INSTANT`
    - `0x17`: `INN`; `0x18`/`0x19`: `GAME_SYSTEM_ON` / `GAME_SYSTEM_OFF` (flags `0..10`)
    - `0x27..0x2A`: `INFLICT_POISON` / `INFLICT_PARALYSIS` / `INFLICT_PETRIFY` / `RESTORE_STATUS`; `0x2C`: `CHANGE_SKILL`
    - `0x2D..0x2F`: `ITEM_SHOP` / `SKILL_SHOP` / `TRADE_SHOP`
    - `0x30`/`0x31`: `BATTLE` / `TURN_LIMIT_BATTLE` (battle BGM + turn limit); `0x34`: `CHOICE_WIN_LOSS`
    - `0x3B..0x3F`: `RESTORE_MAP_BGM` / `FADE_SCREEN` / `RECALL_BGM` / `LOOP_EVENT` / `SAVE_POINT`
    - `0x40..0x44`: `PARTY_DISAPPEAR` / `PARTY_DEFAULT` / `FLASH_PARTY` / `SET_HERO_GFX` / `PARTY_GHOST`
    - `0x4C`/`0x4D`: `GATHER_PARTY` / `REMOVE_EQUIP`
    - `0x55..0x5B`: `UNABLE_TO_EXECUTE` / `GAME_OVER` / `DISPLAY_TITLE` / `PROHIBIT_ESCAPE` / `NEXT_SCENARIO` / `ENDING` / `SNAPSHOT`
- **`RPG3.EXE` Engine Lookup Tables & Display Hardware (`exe_tables.py`)**:
  - `0x80030BC4` / `0x80017CCC` / `0x800550D0` (`SetDefDispEnv`): native PS1 display mode is `320×240`, while `0x80017C6C..0x80017CA0` (`SetDefDrawEnv(4, 8, 312, 224)`) clips the active playfield to **`312×224`** (`13` tiles wide × `9.333` tiles tall).
  - `0x8009935C`: EXP table (`23` uint32 entries for Levels `0..22`, `[0, 0, 10, 25, ..., 94846]`, then `+32768` EXP per level after Level 22).
  - `0x80094418`: Random encounter probability table (`9 × 18` step thresholds; battle check via `0x80077458`).
  - `0x800942D4`: Walk velocity table (`2 px/frame` @ 60fps = `0.2s/tile`, fast `0.125s/tile`) and `0x80094314`: 4-step ping-pong walk animation frame cycle (`[1, 0, 1, 2]` across 3 sprite columns, advancing once per tile); `0x800942F4`: Camera shift offsets (`24px`/tile). `SHIFT_SCREEN` (`0x8003A9FC`) and `DEFAULT_SCREEN` (`0x8003AD34`) pan relatively at `2 px/frame` @ 60fps (`12 frames/tile` = `0.2s/tile`), snapping immediately during pre-fade intro mode (`0x800CDC10 == 2`).
  - `0x80043098` / `0x8006C144` / `0x8006C388` / `0x8006C394`: `DISPLAY_TITLE` fades to black, fades in title background (`60` frames = `1.0s`), animates title text, and on dismiss fades out both title visuals (`60` frames) and BGM simultaneously (`0x80018EC8`). `0x80038AB4` / `0x80094EB8..0x80094F14` / `0x2A38` / `0x80012618`: Teleport fade = `80` frames (`40` out + `40` in, `40/60s` per phase) across `6` transition methods (`0`: `Black`, `1`: `White`, `2`: `Black Melt` via `0x8002FBF0` piecewise quarter-sine column offsets + `0x80030620`, `3`: `White Melt`, `4`: `Black Shimmer` via `0x80030C08`, `5`: `White Shimmer`). Map intro events execute in pre-fade intro mode (`0x800CDC10 == 2`, `0x80038CA4` / `0x8003B3BC` / `0x8003B8D8` / `0x80044128`) while the screen stays covered in the transition's black/white color—applying `CHANGE_COLOR` / `SHIFT_SCREEN` / `PARTY_DISAPPEAR` immediately ahead of render—and trigger fade-in upon `CALL_EVENT` or intro completion.
  - `0x80029488..0x80029F40`: Map Layer 2 passability-byte composition (evaluated independently of `0x80` impassable bit): `(p2 & 0x20)` -> `OverheadLayer2` (above actors), `(p2 & 0x10)` -> `YSortLayer2` (Y-sorted at tile `y*24 - 8` / PSX `y*24 + 16`), otherwise `ObjectLayer2`.
  - `0x8001F3E4..0x8001F434`, `0x80028534`, `0x8002A60C..0x8002AC48`, `0x80028B8C..0x80028B94`, & `0x8002AC6C..0x8002ADDC`: When `sub_mode == 1`, the engine loads sub-tileset `sub_id` from `0x800143EC` (`13×10` grid / `312×240` px) as layer type `3` and renders it once in fixed screen space behind Layer 1 with no camera scrolling or world-space tiling, modulated by map `CHANGE_COLOR` RGB (`0x8002A9A0` / `0x8002AB5C`); Layer 1 skips drawing tile ID `0` (`beq v0, zero, 0x80028c0c`) so the wallpaper shows through, and passability defaults to `0` (impassable) unless a Layer 2 tile supplies `bridge_override` (`pass_byte & 0x40` with `pass_byte & 0x80 == 0`).
  - `0x8001B56C` / `0x8001B908` / `0x8001D5D0`: Event page selector evaluates `0..N-1` highest-to-lowest while skipping any conditionless higher page (`i < N-1`, callable only via `CALL_EVENT`), checks all active party equip slots (`head..acc2`) for `has_item`/`not_has_item`, and treats `CALL_EVENT` (`0x0F`) as target page takeover + control-flow transfer.
  - `0x8001C5C4..0x8001C664` / `0x8001CE60` / `0x80020178..0x80020238` / `0x80023EC4..0x80024318`: Valid character-sprite events (`builtin_char`/`custom_char`) unconditionally set solid cell flag `0xA8` (`0x80` solid, `0x20` interactive, `0x08` active) regardless of `trigger_byte & 7` unless Ghost (`b4 & 0x80` -> `actor+103 |= 0x10`); field `use_item` (`0x800240C8`) checks `player_tile` then `front_tile`, enforces enabled state and `trigger_dir_mask` (`(b4 >> 3) & 0xF` vs `0x800943A4[facing]`), and turns character-sprite targets to face the player (`0x800943A8[facing*4]` -> `actor+102`) before bytecode execution.
  - `0x800365A4` / `0x800382D8` / `0x80023244` / `0x80023298` / `0x80038528`: Dialogue & Speech Balloon renderer:
    - Style `1` (Main Character) and Style `2` (Event) anchor at sprite top-center `(x+12, y-8)` (`x+24, y-24` for `48×48` objects), flip below speaker if `y < 40`, clamp within `320×240`, expand over ~5 frames, and draw `COMDATA[866] TIM[2]` (`8×80`: `y=0..20` left cap, `y=24..44` tiled body, `y=48..55` tail, `y=56..76` right cap).
    - Style `3` (`MESSAGE` scrolling) and Style `4` (`MESSAGE` banner) dispatch to `0x80038528` and `0x80038650`.
    - `0x80036EC4..0x80037074` (`0x80037024` lookahead): When a Style `0` `MESSAGE` (`0x10`) finishes its last page, the engine peeks at the next opcode and keeps the dialogue window open without closing/reopening whenever another Style `0` `MESSAGE` immediately follows.
  - `0x8002431C` (`play_system_config_sfx(kind)`): Reads `RMSYS 0x1526..0x1528` (`kind=0`: `collision_sfx`, `kind=1`: `message_sfx`, `kind=2`: `level_up_sfx`) and calls `0x800187F4` (`play_sfx_default`, silent when `0`). Display Message dismiss (`0x80036E98`, `0x80037C88`, `0x80038404`, `0x800706EC`) and event Choice confirm (`0x80037314`, `0x800377C4`) invoke `0x8002431C(1)`.
  - **`RPG3.EXE` Shop (`0x8003C21C..0x80040600`) & `OVL[17]` In-Game Menu / Equip / Item Overlay (`OVERLAY.BIN` offset `0xC2000`, size `0xDA1C`, RAM `0x80104000`)**:
    - Menu/Shop UI SFX via `0x800187F4`: `1` = Cancel / Back, `2` = Cursor Move, `3` = Error / Denied, `4` = Confirm / Buy / Sell / Trade / Learn / Equip / Unequip.
    - `0x801100D0..0x801103E4` (`OVL[17] +0x0C0D0`): Food (`item_type == 10`) reads signed `i16` `power` (`lh +16`) and applies it across `sub_type 0..7` (`STR`, `DEF`, `STA/maxHp`, `INT/maxMp`, `AGI`, `Luck`, `M DEF`, `EXP`), allowing negative penalties clamped to `[0, 9999]` (with `STA >= 1`).
    - `0x8011B4CC` / `0x8011BB70` (`OVL[17]` Equip/Unequip): Equipping removes `1` copy from inventory (`0x80077750`) and returns the displaced slot item to inventory (`0x800776C8`); Unequipping returns the slot item (`0x800776C8`), blocked if the equipped item has `cursed` (`flags_b21 & 0x80`) set. Weapons (`item_type == 1`) and Shields (`item_type == 3`) may be equipped in either `R Hand` or `L Hand`.
  - `0x80015A34`: Skill Abilities table; `0x80015A74`: Accessory Effects table; `0x800780E4` / jump table `0x80015D3C`: Medicine (`item_type == 7`) `sub_type` `0..9` Cure Effects table (`0`=HP, `1`=MP, `2`=Cure Poison `0x01`, `3`=Cure Silence `0x08`, `4`=Cure Confuse `0x20`, `5`=Cure Sleep `0x10`, `6`=Cure Paralyze `0x02`, `7`=Cure Petrify `0x04`, `8`=Revive, `9`=Cure All `0x3F`); `0x80038DD0`: Field/World Map Town (`21` B) & Path (`7` B) navigator.
  - `0x800298E8..0x80029B5C` & `0x80021534..0x800217C4` (with frame order `0x8002F6EC..0x8002F724`, object renderer `0x80021B8C..0x80021D44`, and cell flags `0x8001C6C8..0x8001C748`): Layer 2 `pass_byte & 0x10` tiles and character sprites insert into the same OT (`0x800E450C`) at `screen_y + 16`; map objects insert into `OT[screen_y + 20]` (`FloorEvents`, `z_index = 1`, `y_sort_enabled = true`) when `(cell_pass_byte & 0x10) == 0`, or into `OT[screen_y + 277]` (same Y-sort band, submitted BEFORE `YSortLayer2` and characters) when `(cell_pass_byte & 0x10) != 0` so `AddPrim` draws `0x10` map objects in front of `YSortLayer2` at the same tile row (mapped in Godot 4.3 by `YSortLayer2` `y_sort_origin = -11` at `row*24 + 1` and `0x10` `map_object` nodes nudged `+2` in Y with `-2` sprite/collider offset so Characters `y*24` < `YSortLayer2` `y*24+1` < `0x10` Objects `y*24+2` < next-row Characters `(y+1)*24`).
  - `0x8004193C` / `0x80068758` / `0x8006B594` / `0x800985A4`: `SCREEN_EFFECT` (`0x32`) renders `12` effect sub-modes using `COMDATA[852]` (`18` 8bpp TIMs: `tim[0]` `48×48` Skeleton `y=483`; `tim[1..3]` `24×24` Bird `y=484`; `tim[4..6]` `48×32` Explosion/BigExp `y=485`/`491`; `tim[7]` `24×24` Light Ball `y=486`; `tim[8]` `48×24` Light `y=487`; `tim[9..14]` `24×24` Lightning `y=488`; `tim[15]` `72×24` + `tim[16]` `144×48` full-screen Gas `y=489` over `180` frames; `tim[17]` `72×72` Dragon `y=490`). Table `0x800985A4` + `0x8006B594` defines 60Hz CLUT palette rotation (`direction=-1`, step every 2 frames) for `tim[4..5]` (`start=4, num=9`), `tim[6]` (`start=1, num=15`), `tim[7]` (`start=1, num=12`), and `tim[8]` (`start=1, num=14`); PS1 two-pass `abr=1`+`abr=2` translucency corresponds to standard alpha mix (`BLEND_MODE_MIX`) on subs `0, 1, 2, 3, 6, 10, 11`, opaque on `4, 7, 8`, and additive (`BLEND_MODE_ADD`) on `9` (Lightning) and Spotlight (`5`) inner glow. `0x80069924` (`sub == 5` Spotlight, `0x80069984..0x800699A8`) computes `apex_y_psx = min(0, cy_psx - 180)` with visible screen top `y = 8`, mapping to `apex_y = min(-8, cy_vp - 180)` in Godot viewport coordinates so the spotlight apex is always strictly above the top edge of the screen.
  - `0x8006DB9C`: `DISPLAY_TITLE` `effect 5` ("Left & Right") splits the title text into interlaced even/odd scanline strips sliding simultaneously from `-312px` and `+312px` to converge at center over `60` frames.
  - `0x8006F720..0x8006F848` & `0x800156C0`: Game Over screen renders `"Game Over"` using `COMDATA[802]` (`font_large`) CLUT `3` (metallic blue) at `y=108` on a black backdrop, enters with `effect 7` (foreground zoom-in over `120` frames), waits for confirm, and exits with `effect 5` (even/odd scanline L/R split over `60` frames).
  - **`0x5A ENDING` (`0x80043198`) & Task 52 (`0x8006E9D8..0x8006F5B4`)**: Clears open dialogue windows (`0x800444CC`), fades to black over `60` frames (`0x80024ED0`), stops/starts BGM (`bgm_id`, skipped when `255`), loads `COMDATA[802]` (`font_large_p0..p3`, `24×24` metallic font CLUT `0=Green`/`1=Gold`/`2=Silver`/`3=Blue`) and `COMDATA[803]` (`font_small`) via `0x8006BF20`, and interprets the `482`-word ending script at `0x800986E8..0x80098E70`:
    - Opcodes `0..7` (jump table `0x8001565C`): `0`=`END_CREDITS`, `1`=`CLEAR_ALL_TEXT`, `2`=`CLEAR_SUB_TEXT_KEEP_HEADER` (keeps slot `0` Gold role header while fading slots `1..N-1`), `3`=`WAIT_ENTER_AND_HOLD_240F` (`240f` = `4.0s`), `4`=`WAIT_ENTER_ONLY`, `5`=`NEXT_SNAPSHOT` (`37` occurrences), `6`=`FADE_OUT_SNAPSHOT` (`30f`), `7`=`SET_ANIM_PARAMS` (1 arg word: `in_fx=(w>>24)&0xF`, `in_frames=(w>>16)&0xFF`, `out_fx=(w>>8)&0xFF`, `out_frames=w&0xFF`).
    - Words `>= 8` are 2-word `TEXT` spawns (`0x8006F3C4`): `w0` packs `x=w0&0xFF`, `y=(w0>>8)&0xFF`, `width=(w0>>15)&0x1FE` (`312`), `color=(w0>>24)&0xF`; `w1` is a C string pointer or special ID (`0x09`=game title, `0x0A..0x0D`=4 creator credit authors at `RMSYS 0x01A5`, `0x0E..0x11`=4 creator credit roles at `RMSYS 0x0175`). Uses `in_fx` `1` (Fade In), `4` (Slide from Right), `6` (Zoom from Background), and `out_fx` `1` (Fade Out). Strings wider than `312px` are horizontally compressed (`char_w = min(24, box_w / strlen)`, `0x8006CA80`).
  - **`0x5B SNAPSHOT` (`0x80043B8C` / `0x8001DE7C`) & Ending Snapshot Playback (`0x8006F028`, `0x800243A8..0x800246E4`)**: PS1 captures up to `20` gameplay scenes (`save_state+0x510`). On each `NEXT_SNAPSHOT` (`slide_idx = 1..37`), `new_snap = (slide_idx * snap_count + 36) // 37` (1-indexed, `0` when no snapshots exist). On change, the previous snapshot fades to black (`30f`), the new snapshot loads and fades in to `100%` brightness (`30f`), holds at full brightness (`60f` = `1.0s`), and dims to `50%` brightness (`30f`) before credit text enters.
  - `0x80067F48..0x80067FA4` & `0x80098568`: `24`-byte lookup table mapping `COMDATA[853] TIM[1]` (`battle_slashes.png`) `32×32` cells `0..23` (`pattern_id 32..55`) to 16-color CLUT index `0..8` (`[0,0,0,0,0,0,1,1, 2,2,2,3,3,3,4,5, 6,7,7,7,8,8,8,0]`, VRAM `cx = 832 + (idx & 3)*16, cy = 480 + (idx >> 2)`).
  - `0x88E00` (`0x80098680` RAM): Built-in Title Screen Background `COMDATA` index tables (`3` parallel 10-entry `u16` tables `[0, 867, 870, ..., 891]` loaded by `0x8006C830` for Title Edit backgrounds `1..9`).
  - Monster Drop Rate table (`[0, 1, 5, 10, 30, 50, 80, 100]%`) and Item Break Rate table (`[0, 1, 5, 10, 30, 50, 80, 100]%` per `RPG3.EXE 0x800777D4..0x8007785C`). `RPG3.EXE 0x80077654` (`roll_item_break`) is invoked only on Skill Shop learning (`RPG3.EXE 0x8003F0B4` for `req_item_id`), Battle Item usage (`OVL[15]+0x10D08` bag / `+0x110F0` equipped), and Field Pause Menu item usage (`OVL[17] 0x801103FC` called at `0x8010DE1C` field `use_item` event triggers matching `0x8010FB90`, `0x8010DEFC` escape, and `0x8010EAAC`/`0x8010F208`/`0x8011005C` medicine/food/magic); it is never called on physical attacks or taking hits.
  - `0x8002D674` / `0x80094D40` / `0x8009656C` / `0x80096714..0x800969FC`: PSX Window Skin & UI Font setup:
    - `COM[866] TIM[3..5]` (`32×32` 4bpp tiled fills `ui_window_blue/green/grey`) pair with `8`-entry `4×4` 4bpp border groups in `COM[804..851]` in order `[TL, T, TR, R, BR, B, BL, L]` (`COM[804..811]` for Blue, `COM[820..827]` for Silver `TIM[4]`, `COM[812..819]` for Dark `TIM[5]` / Theme 1).
    - `RPG3.EXE 0x80027718` & `0x80074420..0x80074548`: Character-to-UV mapper (`row = ch >> 4, col = ch & 0xF`) and `DrawString` / `DrawChar` reading `COM[681]` (`VRAM (512, 256)`, `CLUT (512, 496..511)`).
- **`OVL[15]` Battle Overlay Tables & Formulas (`OVERLAY.BIN` `OVL[15]`, file offset `0xA7800`, size `0x19610`, RAM base `0x80117000`..`0x80117098`)**:
  - `+0x016EC..+0x018F8` (`MoveImage` `0x80081DDC`), `+0x01950..+0x01B20`, and `+0x01494..+0x01650`: Battle scenes do **not** use `COM[867..896]`; on battle entry, the active `312×224` map framebuffer is copied to VRAM `(0, 256)`, dimmed from `RGB=(128,128,128)` to `RGB=(64,64,64)` (50% brightness), and redrawn behind battle sprites & the Theme 1 / beveled dark battle window (`+0x0122C` `jal 0x8002D674(1)`, `+0x7B88..+0x7CC0`).
  - `0x80118B80..0x80118CEC` & `0x8011E654`: Battle entry slides party cards in sequentially (`0x80118C48..0x80118D14`, from `y=+120px` at `30f` with `SFX 34`), then drops enemies into centered formation (`0x80119370`) over `16` frames with alpha fade-in and `SFX 34` per enemy.
  - `0x8012AD88` / `0x8012ADD4` / `0x80117C4C`: `30`-frame (`0.50s` @ 60fps) `POLY_FT4` semi-transparent (`SetSemiTrans(1)`, `abr=1` additive blend) monster dissolve/stretch effect across modes `0..4`, fading brightness `((30 - f) * 128) / 30`: Mode `0` (`0x8012B0C0`) = normal defeat (`0x8012A5E0` / `0x8012D2AC` + `SFX 39`) and monster flee (`0x80129FCC`, stationary fade-out); Mode `1` (`0x8012AFA4`) = critical-hit defeat (`flags & 0x1`, `+ SFX 39`, bottom edge anchored while top edge stretches upward by `1×` height -> `2×` total `scale.y` while fading out); Mode `2` (`0x8012AFFC`) = hero defeat card fade; Mode `3` (`0x8012B044`) = hero flee fade-in; Mode `4` (`0x8012B0B8`) = enemy re-appear.
  - `0x8012A210..0x8012A630`, `0x80127910..0x80127950`, & `0x8011E6EC`: Vertical-only hit recoil (no full-screen shake): hit hero cards (`slots 0..3`) jolt down `+16px` (`8 px/f`) then spring up (`4 px/f`), while hit monsters (`slots 4..9`) jolt up `-16px` then drop back; critical hits (`flags & 0x1`) multiply recoil magnitude by `3×` and flash `"Critical Hit!"` (`0x8011799C` via `0x8012674c` -> `0x80127880`) **before** slash/recoil (`0x80126798` -> `0x80126930`), while `0x801273b8` suppresses random crit rolls on Charge Attack (`sub_cmd == 1` / action `232`).
  - **Action-Strip Message Rules (`0x8011D6C0`)**: `OVL[15]` banners never display numeric damage/heal/poison/miss/evade text (communicated via `0x8012a210`/`0x8012a644` numeric popups), Watch (`238`), ongoing Sleep/Paralyze/Confuse skips, or monster defeat text (`0x8012a578` restricts `"Has Been Defeated!"` to hero slots `< 4`, whereas defeated monsters stay visible until `0x8012ad88` dissolve + `SFX 39`).
  - `0x8011EAAC..0x8011ED10` & `0x801191C0..0x80119284`: Party member cards (`4` slots max on screen, `y=176` in PS1 `312×224` space) render as full 4-sided 2-tone beveled boxes (`RGB(191)` TL / `RGB(63)` BR; `71×55px` 4-row with Magic enabled, `71×43px` 3-row when Magic disabled), stepping up `-8px` when acting.
  - `0x80117C94`: `36` Magic Effect IDs; **`Magic rec[18..38]` (`RPG3.EXE 0x80065D70..0x80068314`)**: `3 × 7`-byte animation stages `[b0..b6]` per spell:
    - `b0`: `sfx_id`.
    - `b1 & 0x07`: `arrange_mode` (`0`=Skip, `1`=1 copy, `2`=2H `±sz/2`, `3`=3H `-sz,0,+sz`, `4`=2V `±sz/2`, `5`=3V `-sz,0,+sz`).
    - `b2 & 0x3F`: `pattern_id` (`0`=Skip, `1..30`=`COMDATA[853] TIM[0]` `magic_patterns.png` cell `id-1`, `32..55`=`COMDATA[853] TIM[1]` `battle_slashes.png` cell `id-32`).
    - `b3`: `start_size_idx = b3 & 7`, `end_size_idx = (b3 >> 3) & 7`, indexed into `(800, 400, 200, 100, 50)%` (`100` = `32px`).
    - `b4`: `start_pos = b4 & 0xF`, `end_pos = (b4 >> 4) & 0xF` (`0`=Above, `1`=Center, `2`=Below, `3`=Top, `4`=Bottom, `5`=Left, `6`=Right, `7..11`=relative/offscreen).
    - `b5`: `motion_mode = b5 & 0xF` (`0`=None `20f`, `1`=Shake Vert `24f`, `2`=Sway `24f`, `3`=Turn `24f`, `4`=Turn Out `24f`, `5`=Turn In `24f`, `6..10`=`m-5`f, `11`=`15f`) and `fade_mode = (b5 >> 4) & 7` (`0`=Opaque, `1`=Fade In, `2`=Fade Out, `3`=Flash `2f`, `4`=Fall Apart `16×16` quadrants).
    - `b6 & 0x07`: `rotate_mode` (`0`=None, `1`=Vert 3D flip, `2`=Horiz 3D spin, `3`=2D Z-spin, `4`=Horiz mirror).
  - **Weapon `rec[21..22]` & SubType Animation/SFX Table (`RPG3.EXE 0x80076C8C`, `0x80077610`, `0x80099200`)**:
    - `rec[21] & 0x0F`: `sub_type` (`0`=Unarmed, `1`=Sword [`32..34`, SFX `47`], `2`=Spear/Axe [`35..37`, SFX `48`], `3`=Blunt [`38..39`, SFX `49`], `4`=Whip [`40..42`, SFX `50`], `5`=Bow [`43..45`, SFX `57`], `6`=Boomerang [`46` fly/hit, SFX `51->52`], `7`=Thrown [`47` fly/hit, SFX `42->53`], `8`=Gun [`48` fly/hit, SFX `54->68`], `9`=Claw [`49..51`, SFX `55`], `10`=Monster Special [`52..54`, SFX `56`]) indexing `COMDATA[853] TIM[1]` (`battle_slashes.png` cells `pattern_id - 32`).
    - `rec[22]` (`extra_b22`): `bit 0` = `attack_hits` (`2` if set else `1`), `bits 1..2` = `attack_range` (`0`=Single, `1`=Group of same `monster_id`, `2`=All enemies), `bits 3..4` = `magic_class`.
    - **Weapon Item Description Bar (`RPG3.EXE 0x80077A8C..0x80077B50`, `0x80078528`)**: Formats as `"Weapon: <term[13] Attack>:<±power> <Single|Double> Atk:<Single|Group|All>"` (e.g. `"Weapon: Attack:+8 Single Atk:Single"`).
  - **Skill / Class `rec[19]` Ability Table (`RPG3.EXE 0x88330`, `18`-B stride; `OVL[15] 0x8011BD98..0x8011BEA4` / `0x801301B4`)**:
    - `0`=`None`, `1`=`First Attack`, `2`=`Treasure Find UP`, `3`=`1/2 MP Cost` (`mp` term), `4`=`2 x Magic Damage` (`magic` term), `5`=`Critical Hit UP`, `6`=`Battle Heal`, `7`=`Counter Attack`, `8`=`Attack +1`, `9`=`Reflect Attack`, `10`=`HP Drain`, `11`=`EXP UP` (`exp` term), `12`=`No Class`, `13`=`Random Ability`, `14`=`AI`, `15`=`Resist Magic`.
  - **Monster `rec[34..50]` Abilities, AI Rolling, & Attack SubType (`OVL[15] 0x80130048`, `0x8011D0D0`, `0x80124ED0`, `0x80125FDC`, `0x801279B0`)**:
    - `rec[34]` (`abilities_mask`): `0x01`=`NO CRT`, `0x02`=`CRT UP` (`16%` vs `6%` base), `0x04`=`Miss1/2` (`50%` base miss vs `5%`), `0x08`=`MG 2×` (`2×` magic damage), `0x10`=`ATK 2×` (`2` actions/turn), `0x20`=`ATK 3×` (`3` actions/turn), `0x40`=`Auto` (smart HP/MP/spell eligibility).
    - `rec[35..42]` (`actions[8]`) & `rec[43..50]` (`probs[8]`): rolled via weighted sum of currently eligible actions (`241` Self-Destruct ineligible while `hp > maxHp/2`; if sum `== 0`, falls back to `238` Watch).
    - `0x80117814` & `0x80117874`: Action `1..230` = Magic/Skill; `231` = Normal Attack (`sub_cmd 0`); `232` = Critical/Charge Blow (`sub_cmd 1`, full `atk-def` damage, SFX `19`); `233..236` = Status Attacks (`233`=Poison `sub_cmd 3`, `234`=Paralyze `sub_cmd 5`, `235`=Sleep `sub_cmd 4`, `236`=Petrify `sub_cmd 6`; SFX `45`); `237` = Deadly Blow (`sub_cmd 2`, SFX `45`); `238` = Watch; `239` = Guard (SFX `58`); `240` = Flee (`0x80129EEC`, 50% flee roll, SFX `26`, clears slot presence via `0x8012a04c`/`0x8007727c` so fled monsters grant `0` EXP/Gold/Drops in `0x8012ee64`); `241` = Self-Destruct (`0x801287B8`, SFX `21`); `242` = Steal MP (`0x80128658`, SFX `76`); `243` = Hide (`0x80129C2C` / `0x80129AC0`, bit `0x80`, 25% per-turn reappear while other visible enemies remain).
    - `0x80125f18` (`check_battle_end`): Counts enemy slots `4..9` with `present != 0` and `(status & 0x8C) == 0` (`0x80`=Hide, `0x08`=Dead, `0x04`=Petrify); immediately ends battle in Victory when zero visible enemies remain. `0x80125244`/`0x801252c4`/`0x80125d38`/`0x80125ed4` also exclude hidden monsters (`0x80`) from targeting.
    - `0x80130048`: `100`-entry table mapping built-in `gfx_id (0..99)` to `attack_sub_type` (`0..10`; custom `gfx_id >= 100` -> `10`).
    - **Verified Battle SFX (`OVL[15]`)**: `17`=Enemy hit, `18`=Hero hit, `19`=Critical hit, `21`=Self-Destruct, `23`=Miss, `24`=Ally Defeated, `25`=Hero Hurt, `26`=Flee, `29`=First Attack, `30`=Ambush/Unable to Flee, `34`=Enemy Drop-In, `39`=Enemy Defeated, `45`=Status Inflict/Deadly Blow, `46`=Status Cured, `47..57`/`68`=Weapon/Monster Slash SubTypes, `58`=Guard, `65`=Magic Cast, `76`=Charge Power.
  - Exact MIPS-derived turn ordering (AGI + First Attack), dual-wield handedness, physical hit/crit/miss/guard/class-multiplier, magic defense (`mdef`) & magic resistance, flee chance, drop/break rolls, 5-level Battle Message Speed (`RPG3.EXE 0x800991EC` + `OVL[15] 0x8011D6C0..0x8011D960`: `0`=Confirm, `1`=Slow `90f`, `2`=Normal `60f`, `3`=Fast `30f`, `4`=No Messages), 10-bit per-hero Battle Plan (`RPG3.EXE 0x80075240..0x800756C0`, default `0x3FF`), Auto Battle AI priority (`OVL[15] 0x80121B80..0x80124D40`: finish-off offense `>=95%` -> Cure -> Aid -> Offense -> Guard), and `25%` per-turn natural recovery for Sleep (`OVL[15] 0x801293C0`), Confuse (`0x80129598`, 50/50 random ally/enemy physical attack), and Paralyze (`0x801298A4`).
  - **`0x875D0` (`0x80096E50` RAM)**: `20`-entry Magic Summon/Cast verb template table (`Summon`, `Enchant`, `Invoke`, ..., `Release`, ..., `Ignite`, `<name>!`), indexed via `Magic rec[17] & 0x1F` by `OVL[15] 0x80128AE8` and `0x801291E4`.
  - **`0x89788`**: Built-in monster graphic lookup table (`100` entries of `<HH` `flags_size, comdata_idx`); `RPG3.EXE 0x800792D0` caps total enemy sprite width per battle at `<= 312px` (`2px` spacing), keeping extra-large `240px` monsters solo.

### C. Built-in `COMDATA.BIN` Asset Ranges (`899` entries total)
- `COMDATA[0..671]`: Primary/Template dungeon tileset TIM pages, palette metadata, passability metadata, and template L1/L2 tilemaps (`COM[353..359]`, `652..657`, `663..665`, `670..671` store unreferenced/extra template tileset/map blocks).
- `COMDATA[672..681]`: Field/overworld tileset metadata (`672` `381`-byte pal_meta, `673` `381`-byte pass_meta), 4 TIM pages (`674..677`, full `381` tiles), CLUTs (`678..679`), tile map (`680`), and `256×240` dual-plane 2bpp UI/Field bitmap font sheet (`681`: 16×15 grid of `16×16` cells; `CLUT[5]` = standard `8×12` dialogue/menu font, `CLUT[13]` = compact `5×12..8×12` battle/HUD font; `0xA6` = opening double quote `"`).
- `COMDATA[682..687]`: Global L2 & map object TIM pages, palette map, passability table, and 4 palette CLUT variants (`686` extra object metadata).
- `COMDATA[688..787]`: Built-in monster graphics (four 64-color BGR555 palettes at `pal_idx * 0x220 + 20`, 8bpp TIM bitmap at `0x880`).
- `COMDATA[788..799]`: Character animation frame map (`788`), `68` built-in character sprite sheets (`789..795`, `7` `256×256` 4bpp TIM sheets), and `4` 16-color CLUT variant sheets (`796..799`).
- `COMDATA[800..801]`: Built-in Sample Game (`RMSCE` at `800`, `RMSYS` at `801` with `0x200` save header).
- `COMDATA[802..803]`: Display Title `24×24` calligraphic bitmap font (`802`, `240×240` 10×10 grid ASCII `0x20..0x7E`, 4 CLUTs Green/Gold/Silver/Blue) and extended glyph sheet (`803`, `240×120`).
- `COMDATA[804..851]`: `48` `4×4` 4bpp PSX window frame corner/edge tiles (`6` sets of `8` `[TL, T, TR, R, BR, B, BL, L]` paired with `COMDATA[866] TIM[3..5]`).
- `COMDATA[852..853]`: Event effects (`18` 8bpp TIMs) and battle magic/slash animations.
- `COMDATA[854..862]`: `9` sample `20×14` (`280`-byte) Field/World map templates.
- `COMDATA[863..865]`: On-screen keyboard character tables (`863`) and editor cursor/UI tables (`864..865`).
- `COMDATA[866]`: `9` UI TIMs (`ui_digits`, `ui_badges`, `ui_speech_balloon` `8×80`, `ui_window_blue/green/grey`, `ui_bg_tex0/1`, `ui_buttons`).
- `COMDATA[867..896]`: `10` built-in `288×208` 8bpp Title Screen / backdrop graphics (`3` entries each: CLUT, top half, bottom half; `1..9` = Title Edit backgrounds).
- `COMDATA[897..898]`: Two `9`-frame `24×24` 4bpp animated effect/sprite TIM streams.
- **`COMDATA.BIN` `0x6ED742`**: Official default `22`-slot terminology table (`Level`, `Equip`, `Magic`, `S ATK`, `Item`, `STR`, `DEF`, `STA`, `INT`, `AGI`, `Luck`, `HP`, `MP`, `Attack`, `Guard`, `MagicA`, `MagicB`, `MagicC`, `None`, `M DEF`, `Gold`, `EXP`).

---

## 3. Sony Asset Containers (`TIM`, `VAB`, `SEQ`, `SPU ADPCM`)

- **Sony TIM (`0x10 00 00 00`)**:
  - `u32` magic (`0x10`), `u32` flag (`bpp_bits = flag & 3`, `has_clut = bool(flag & 8)`).
  - Optional CLUT block (`u32 len, u16 vx, vy, w, h` + BGR555 pixels) followed by Pixel block (`u32 len, u16 vx, vy, w, h`).
- **Sony VAB Header (`pBAV`)**:
  - `32`-byte header (`magic="pBAV"`, `programs_count`, `tones_count`, `vags_count`), `128 × 16`-byte program table, `ps × 512`-byte tone table (sparse active program blocks indexed via active `programs` order and `VagAtr.prog` at `+20`; each `32`-byte `VagAtr` carries `center` `+4`, unsigned `u8 shift` `+5`, `min`/`max` `+6..+7`, `pbmin`/`pbmax` `+12..+13`, `adsr1`/`adsr2` `+16..+19`, `prog` `+20..+21`, `vag` `+22..+23`; multiple matching tones layer simultaneously), and `256 × u16` VAG size table (`size_bytes = val * 8`).
- **Sony SEQ / SEP (`pQES`)**:
  - `16`-byte header (`magic="pQES"`, `version`, `ppqn`, `24-bit BE tempo`, `rhythm`) followed by delta-time event stream (`0xFF 0x51` always stores 3 raw BE tempo bytes with no length prefix; `CC 99` values `20`/`30` mark sequence loop start/end).
  - `SOUND0.BIN` `SND[2]` is a Sony SEP multi-sequence archive (`pQES` v0) containing `5` non-looping jingles (`1`=Defeat, `2`=Victory, `3`=Battle Intro, `4`=Event/Boss Battle Intro, `5`=Inn Rest) opened with `SsSepOpen(..., vab_id=0, 5)` against resident VAB `0` (`SND[0]`/`SND[1]`, programs `11..14`, `RPG3.EXE 0x80019584..0x8001962C`) and triggered via `RPG3.EXE 0x800198E0`.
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
  - `0x0163..0x0174` (`18` B): Title screen text; `0x0175` (`4 × 12` B): credit role titles; `0x01A5` (`4 × 18` B): credit values.
  - Dynamic section byte-sizes + slot counts: `0x0224`/`0x0228` magics, `0x0318`/`0x031C` items, `0x0420`/`0x0424` heroes (`+0x7C` header), `0x043C`/`0x0440` classes, `0x0458`/`0x045C` monsters, `0x0560`/`0x0564` Field/World map section byte span & slot count, `0x0580`/`0x0584` SYS map byte span & block count. Note: the section header counts (`*_slots`) specify the **physical** record count (`phys_0..phys_{N-1}`), whereas the remap tables store fixed-capacity logical ID slots (`231` magics `0..230`, `251` items `0..250`, `16` heroes `0..15`, `16` classes `0..15`, `251` monsters `0..250`). Sparse logical IDs >= `*_slots` (e.g., Item `#250` -> physical record `35`) must be resolved across the full fixed-capacity remap table while skipping `phys_id <= 0` or `>= *_slots`.
  - Remap tables: `0x022A` magics (`231` B), `0x031E` items (`251` B), `0x0426` heroes (`16` B), `0x0442` classes (`16` B), `0x045E` monsters (`251` B).
  - `COMDATA[681]` Quote Glyphs & `0x1B` (`TAKE_ITEM`): `COMDATA[681]` maps cell `0x22` to a closing double quote (`”`) and cell `0xA6` to an opening double quote (`“`, decoded as `\u201c`); runtime `MenuStack.format_psx_quotes()` also converts ASCII `"` in opening contexts to `\u201c` mapped to `0xA6`. Event opcode `0x1B` (`TAKE_ITEM`) emits `GameRegistry.take_item(id, 1)` which removes from inventory first and, when `event_take_item_removes_equipped` is enabled, from equipped party slots.
  - `0x0588` (`100 × <H`): `map_to_sys`; `0x1514`: Title Edit flags (`[0]` `bg_id` `0`=None/`1..9`=built-in/`>=10`=custom, `[1]` `bgm_id`, `[2]` bit0 `text_enabled`, bits`1..2` `color` `0`=Green/`1`=Gold/`2`=Silver/`3`=Blue, bits`3..4` `place` `0`=Center/`1`=Top/`2`=Bottom, `[3]&0x0F` `effect` `0..7` per `RPG3.EXE 0x8006C1C0` / `OVERLAY.BIN 0xA6014`); `0x1524`: audio/SFX config (`[2]=collision_sfx`, `[3]=message_sfx`, `[4]=level_up_sfx`, `0`=None/silent); `0x152C`: gameplay flags; `0x1530` (`22 × 6` B): custom terminology.
  - `0x15B4..`: Variable-length DB tables (`40` B Magics, `24` B Items, `52` B Classes/Skills, `52` B Monsters with 24-bit gold/drops/resist/abilities, `260` B Heroes supporting up to `230` magics) -> Field/World Map section (`world_off .. sys_start = world_off + field_sz`, containing Field Map records with `21`-B Town entries and `7`-B Path entries) -> sequential `SYS` map blocks (`mode == 2` template `19` B, else custom `32 + L1 + L2`) -> sequential variable-length Encounter Zone blocks (`2 + num_zones * 13` bytes per SYS map, with `byte[1] = battle_bgm_id`).
    - **`24`-B Item Record (`0..23`)**: `+0..11` name (`12` B), `+12..14` `u24_le` price, `+15` `attached_magic_id`, `+16..17` `i16_le` power, `+18` `(break_rate_idx << 4) | item_type`, `+19..20` `u16_le` `equip_mask` (1-based `bit hero_id`, `1..15`, bit `0` unused per `RPG3.EXE 0x8005A068..0x8005A210`), `+21` `(cursed<<7)|(show_stats<<6)|(!can_drop<<5)|(!can_sell<<4)|sub_type` (verified via `RPG3.EXE 0x8003E100` & `OVL[17] 0x8010FC84`), `+22` `(magic_class<<3)|(attack_range<<1)|dual_hits`.
- **Event Color & Battle Defeat Rules (`RPG3.EXE`)**:
  - **`CHANGE_COLOR` (`0x0B`/`0x0C`) & `DEFAULT_COLOR` (`0x0D`/`0x0E`)** (`0x8003B2B4`, `0x8004453C`, `0x80044718`): `0x0C`/`0x0E` apply instantaneously (`0` frames = Quick), `0x0B`/`0x0D` fade over `80` frames (`80/60s` = Slow) unless in pre-fade intro mode; `target_mask` bits control `0x01` Map + Map Objects, `0x02` Character Events, and `0x04` Party, persisting across map changes.
  - **`BATTLE` / `TURN_LIMIT_BATTLE` (`0x30`/`0x31`)** (`0x80041834..0x80041878`): Defeat triggers Game Over (`0x80043E04`) unless the immediately following event bytecode instruction is `0x34` (`CHOICE_WIN_LOSS`).
  - **Game System Flags (`0x18`/`0x19` @ `RPG3.EXE 0x8003BFDC`, `OVERLAY.BIN 0x253F8..0x25430`, `0xC2260..0xC22A4`)**: Stored as an inverted bitfield at `state+0x65..0x66` (`bit == 0` is ON, `bit == 1` is OFF): `0`=Magic/MP, `1`=Level/EXP, `2`=Head, `3`=Body, `4`=R Hand, `5`=L Hand, `6`=Access1, `7`=Access2, `8`=Skill/Class (`state+0x66 & 0x01`, checked by Skill Shop at `0x8003E480` and skill/S-ATK routines at `0x80076150`, `0x800764A0`, `0x8007709C`), `9`=Gold/Money (`state+0x66 & 0x02`, checked by Item Shop at `0x8003C288` and gold conditions at `0x8001B80C`), `10`=Monster Appearance / Random Encounters (`state+0x66 & 0x04`, checked by step encounter evaluation at `0x8001FADC`).
  - **`SET_HERO_GFX` (`0x43` @ `RPG3.EXE 0x80042284 -> 0x8001D8D8 -> 0x8001C8FC -> 0x8002227C`)**: Writes `gfx_id` (`+12`) and `pal_var` (`+13`) persistently to `hero[hero_id]` and reloads the active actor slot when present. `gfx_id == 0` (or an empty/invalid custom slot) hides the character sprite completely; `1..68` (`0x01..0x44`) selects a built-in RTP character with palette variant `pal_var & 3`; `>= 69` (`0x45..`) selects a custom Anime Maker character slot.
- **Event Page Conditions (`RMSCE*`)**:
  - `12` Page Condition types decoded in `data_exporter.py` and evaluated in `EventDirector.gd`, including 20-bit Gold thresholds, 1-byte `party_size_eq`/`party_size_ne`, and 1-byte `system_flag_on`/`system_flag_off`.
- **Decompressed `RMSCE*` Layout**:
  - `0x0004..0x0013` (`16` B): Pairing signature; `0x0014..0x0025` (`18` B): Game title; `0x002C` (`u32_le`): SCE blocks byte span; `0x0032` (`u16_le`): SCE block count.
  - `0x0034` (`100 × <H`): `map_to_sce`; `0x07F8`: startup `map_id` (`u16`), `0x07FB`: `(x, y, facing)`, `0x0807..0x080A`: initial party IDs.
  - `0x082C..`: Sequential `SCE` blocks (`<H block_total_size`, `5 B meta`, `<I pt_size`, `u8`, `<H num_intro_pages`), containing intro pages (`pos + 14`) and placed/cloned event records (`pos + 7 + pt_size .. pos + block_total_size`).
  - **Treasure Switch Bitset Isolation (`RPG3.EXE 0x8001B714..0x8001B740`)**: Placed events with `(eflags & 7) == 2` (`is_treasure == true`, as opposed to `(eflags & 3) == 2` which misclassifies `eflags == 6`) read and write a separate `256`-bit `treasure_switches` bitset (`save_state + 69`) isolated from standard Event Switches (`save_state + 6`).
  - **Duplicate / Clone Event Linkage (`RPG3.EXE 0x8001C334..0x8001C4C4`, `0x80039648`, `0x80039018..0x8003A758`, `0x8001DCA4`, `0x8001D4CC..0x8001D78C`)**: Placed records with `elen == 7` and `(eflags & 7) == 3` (`is_clone == true`) resolve byte `+5` (`ref_id`, not `event_id` which may differ or collide across masters) against `(eflags & 7) == 1` normal master events to store `master_index`. When `MOVE_SELF` (`0x4F`), `MOVE_EVENT_TO` (`0x50`), `SET_EVENT_DIR` (`0x4E`), `TURN_RIGHT`/`TURN_LEFT` (`0x52`/`0x53`), `FLASH_EVENT` (`0x51`), `SET_EVENT_GFX` (`0x54`), or `UNABLE_TO_EXECUTE` (`0x55`) executes on a master or any of its clones, `RPG3.EXE` applies the command to the master and all linked clones simultaneously; `CALL_EVENT` (`0x0F`) searches only `(eflags & 7) == 1` events and propagates the page/graphic update to all linked clones (`(eflags & 7) == 2` treasures remain isolated).
- **PS1 GPU `0x0000` CLUT Transparency & Animated Map Objects (`COMDATA[687]` / `0x8001E914`)**:
  - In PS1 16-bit BGR555 CLUTs, `0x0000` (`RGB=0, STP=0`) renders transparent at **any** palette index (`cidx >= 0`), whereas opaque black uses `0x8000` (`STP=1`). For example, Object 39 (`spr_id=38`, frame `39`, `pal_id=24`) fills all `24×24` pixels with `cidx=1` and sets `COMDATA[687]` variant `2` (`pvar=2`, color variation `3`) `clut[1] = 0x0000` to create an invisible passable tile override.
  - `0x8001E914..0x8001E968` registers all `12` Global L2 CLUT-cycling animations (`0x8009564A`) across all `4` VRAM CLUT variants (`pvar = 0..3`) of `COMDATA[687]`, animating `14` built-in `map_objects` (`spr_id` `13, 14, 16, 17, 39, 40, 41, 59, 97, 100, 116, 120, 121, 123`) as event sprites (`variant_anims` strips in `assets/sprites/`).
- **Event Bytecode Sequence Timing & Persistent Hero Roster (`RPG3.EXE 0x80043D10` / `0x800CAA10`)**:
  - The 60Hz event interpreter (`0x80043CEC`) loops within the same frame only when an opcode handler returns `v0 == 1`; handlers returning `v0 == 0` yield at least 1 tick (`1/60s`) before the next instruction:
    - `0x12`/`0x16` (`PLAY_SFX_DEFAULT`/`PLAY_SFX` @ `0x8003BCA4`/`0x8003BD38`): `2` ticks (`2/60s`).
    - `0x4E` (`SET_EVENT_DIR` @ `0x80039018`): `2` ticks (`2/60s`).
    - `0x49`/`0x54`/`0x40`/`0x41`/`0x43`/`0x44` (`SET_HERO_FACING`, `SET_EVENT_GFX`, `PARTY_*`, `SET_HERO_GFX`): `1` tick (`1/60s`).
    - `0x52`/`0x53` (`TURN_RIGHT`/`TURN_LEFT` @ `0x8003A32C`): 4 quarter-turn steps (`360°` spin) × `4` ticks/step (`16` ticks).
    - `0x51` (`FLASH_EVENT` @ `0x80039FB4`): `frames * 6` ticks (`frames * 0.1s`).
    - `0x13` (`SET_BGM_VOLUME` @ `0x8003BDD0`): `40` ticks (`40/60s`) blocking volume ramp.
    - `0x4F`/`0x50` (`MOVE_SELF`/`MOVE_EVENT_TO` @ `0x800398A8`/`0x80039694`): `speed & 0x10` = fast, `speed & 0x08` = slow, `speed & 0x02` = fixed facing. `0x4F` (`0x80039718` -> `0x8002AE1C`) stops only at map boundaries (`return == 2`) and ignores impassable terrain/events/party; `0x50` (`0x80039CDC`/`0x80039E50`) performs no collision check and walks the shorter non-zero axis first, then the longer axis. Autonomous NPCs (`0x80036280`/`0x80036430`) enforce terrain, event, and party collision unless Ghost.
  - Hero stats, levels, skills, magics, and equipment live in a persistent hero roster (`*(0x800CAA10)`) across `ADD_PARTY`/`REMOVE_PARTY`/`SET_PARTY` and save files (`save_slot_*.json` v2).
