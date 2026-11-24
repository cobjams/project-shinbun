# Unhandled Opcodes & Unmapped Data Audit Log

Per `AGENTS.md` Rule 3 ("Zero Silent Failures"), every unmapped event opcode, audio command,
or ROM data block encountered during ROM extraction or `.mcr` transcoding is audited below and
emitted as `# TODO [UNHANDLED OPCODE: 0xXX]` in generated GDScript.

## 1. Active `.mcr` Scenario Opcode Audit

- **Total Bytecode Instructions Parsed**: `7,489`
- **Distinct Mapped Opcodes Used**: `67`
- **Unhandled Opcodes Encountered in Active Scenario**: `0`
- **Stubbed ROM Opcodes Encountered in Active Scenario**: `0`

## 2. Full `RPG3.EXE` Event Opcode Table (`0x00..0x5B`, `92` entries)

- **Length Table RAM**: `0x80094278` (file `0x849F8`)
- **MIPS Jump Table RAM**: `0x80095268` (file `0x859E8`)
- **Stubbed ROM-Only Entries (MIPS Verified)**: `0` (``)
- **Unmapped Entries Remaining in ROM Table**: `0`

| Opcode | Byte Len | MIPS Handler | Mnemonic / Classification | Active Scenario Hits | Status |
| :---: | :---: | :---: | :--- | ---: | :--- |
| `0x00` | `1 B` | `0x80039000` | `END` | `0` | Mapped |
| `0x01` | `6 B` | `0x800388C0` | `TELEPORT` | `336` | Mapped |
| `0x02` | `2 B` | `0x8003A790` | `WAIT` | `461` | Mapped |
| `0x03` | `3 B` | `0x8003A874` | `SET_SWITCH` | `508` | Mapped |
| `0x04` | `3 B` | `0x8003A874` | `CLEAR_SWITCH` | `139` | Mapped |
| `0x05` | `5 B` | `0x8003A90C` | `SET_SWITCH_RANGE` | `0` | Mapped |
| `0x06` | `5 B` | `0x8003A90C` | `CLEAR_SWITCH_RANGE` | `3` | Mapped |
| `0x07` | `3 B` | `0x8003A9FC` | `SHIFT_SCREEN` | `103` | Mapped |
| `0x08` | `1 B` | `0x8003AD34` | `DEFAULT_SCREEN` | `1` | Mapped |
| `0x09` | `1 B` | `0x8003AFD0` | `FLASH_SCREEN` | `29` | Mapped |
| `0x0A` | `1 B` | `0x8003B0E0` | `SWING_SCREEN` | `7` | Mapped |
| `0x0B` | `5 B` | `0x8003B2B4` | `CHANGE_COLOR_FADE` | `46` | Mapped |
| `0x0C` | `5 B` | `0x8003B2B4` | `CHANGE_COLOR_INSTANT` | `108` | Mapped |
| `0x0D` | `1 B` | `0x8003B448` | `DEFAULT_COLOR_FADE` | `1` | Mapped |
| `0x0E` | `1 B` | `0x8003B448` | `DEFAULT_COLOR_INSTANT` | `0` | Mapped |
| `0x0F` | `3 B` | `0x8003B828` | `CALL_EVENT` | `820` | Mapped |
| `0x10` | `var` | `0x800365A4` | `MESSAGE` | `912` | Mapped |
| `0x11` | `2 B` | `0x8003BB8C` | `PLAY_BGM` | `204` | Mapped |
| `0x12` | `2 B` | `0x8003BCA4` | `PLAY_SFX_DEFAULT` | `625` | Mapped |
| `0x13` | `2 B` | `0x8003BDD0` | `SET_BGM_VOLUME` | `12` | Mapped |
| `0x14` | `2 B` | `0x8003BED8` | `SET_BGM_TEMPO` | `43` | Mapped |
| `0x15` | `3 B` | `0x8003BF34` | `SET_BGM_REVERB` | `8` | Mapped |
| `0x16` | `3 B` | `0x8003BD38` | `PLAY_SFX` | `728` | Mapped |
| `0x17` | `3 B` | `0x800365A4` | `INN` | `0` | Mapped |
| `0x18` | `2 B` | `0x8003BFDC` | `GAME_SYSTEM_ON` | `17` | Mapped |
| `0x19` | `2 B` | `0x8003BFDC` | `GAME_SYSTEM_OFF` | `9` | Mapped |
| `0x1A` | `2 B` | `0x8003C14C` | `GIVE_ITEM` | `270` | Mapped |
| `0x1B` | `2 B` | `0x8003C14C` | `TAKE_ITEM` | `149` | Mapped |
| `0x1C` | `4 B` | `0x8003C1A4` | `CHANGE_GOLD` | `16` | Mapped |
| `0x1D` | `4 B` | `0x8004109C` | `CHANGE_STAT (str)` | `0` | Mapped |
| `0x1E` | `4 B` | `0x8004109C` | `CHANGE_STAT (def)` | `0` | Mapped |
| `0x1F` | `4 B` | `0x8004109C` | `CHANGE_STAT (sta)` | `0` | Mapped |
| `0x20` | `4 B` | `0x8004109C` | `CHANGE_STAT (int)` | `0` | Mapped |
| `0x21` | `4 B` | `0x8004109C` | `CHANGE_STAT (agi)` | `0` | Mapped |
| `0x22` | `4 B` | `0x8004109C` | `CHANGE_STAT (luck)` | `0` | Mapped |
| `0x23` | `4 B` | `0x8004109C` | `CHANGE_STAT (mdef)` | `0` | Mapped |
| `0x24` | `3 B` | `0x800411D0` | `CHANGE_HP` | `28` | Mapped |
| `0x25` | `3 B` | `0x800411D0` | `CHANGE_MP` | `11` | Mapped |
| `0x26` | `4 B` | `0x800412EC` | `GIVE_EXP` | `13` | Mapped |
| `0x27` | `1 B` | `0x800413B4` | `INFLICT_POISON` | `18` | Mapped |
| `0x28` | `1 B` | `0x800413B4` | `INFLICT_PARALYSIS` | `0` | Mapped |
| `0x29` | `1 B` | `0x800413B4` | `INFLICT_PETRIFY` | `0` | Mapped |
| `0x2A` | `1 B` | `0x800414B0` | `RESTORE_STATUS` | `13` | Mapped |
| `0x2B` | `3 B` | `0x80041528` | `LEARN_MAGIC` | `14` | Mapped |
| `0x2C` | `3 B` | `0x800415BC` | `CHANGE_SKILL` | `5` | Mapped |
| `0x2D` | `9 B` | `0x8003C21C` | `ITEM_SHOP` | `19` | Mapped |
| `0x2E` | `9 B` | `0x8003E414` | `SKILL_SHOP` | `2` | Mapped |
| `0x2F` | `9 B` | `0x8003F780` | `TRADE_SHOP` | `0` | Mapped |
| `0x30` | `8 B` | `0x8004169C` | `BATTLE` | `44` | Mapped |
| `0x31` | `9 B` | `0x800416BC` | `TURN_LIMIT_BATTLE` | `6` | Mapped |
| `0x32` | `var` | `0x8004193C` | `SCREEN_EFFECT` | `93` | Mapped |
| `0x33` | `1 B` | `0x80037408` | `CHOICE_YES_NO` | `126` | Mapped |
| `0x34` | `1 B` | `0x8003B964` | `CHOICE_WIN_LOSS` | `0` | Mapped |
| `0x35` | `var` | `0x800365A4` | `CHOICE` | `22` | Mapped |
| `0x36` | `var` | `0x800365A4` | `CHOICE_CONT` | `16` | Mapped |
| `0x37` | `2 B` | `0x8003B9A0` | `RAND_BRANCH_2` | `59` | Mapped |
| `0x38` | `3 B` | `0x8003BA30` | `RAND_BRANCH_3` | `46` | Mapped |
| `0x39` | `1 B` | `0x80039000` | `END_BRANCH` | `273` | Mapped |
| `0x3A` | `1 B` | `0x80039000` | `ELSE_BRANCH` | `62` | Mapped |
| `0x3B` | `1 B` | `0x8003B56C` | `RESTORE_MAP_BGM` | `0` | Mapped |
| `0x3C` | `1 B` | `0x8003B698` | `FADE_SCREEN` | `0` | Mapped |
| `0x3D` | `1 B` | `0x8003B788` | `RECALL_BGM` | `0` | Mapped |
| `0x3E` | `1 B` | `0x8003B7E0` | `LOOP_EVENT` | `0` | Mapped |
| `0x3F` | `1 B` | `0x80041EAC` | `SAVE_POINT` | `10` | Mapped |
| `0x40` | `1 B` | `0x800420A8` | `PARTY_DISAPPEAR` | `36` | Mapped |
| `0x41` | `1 B` | `0x800420A8` | `PARTY_DEFAULT` | `49` | Mapped |
| `0x42` | `2 B` | `0x80042154` | `FLASH_PARTY` | `8` | Mapped |
| `0x43` | `4 B` | `0x80042284` | `SET_HERO_GFX` | `30` | Mapped |
| `0x44` | `1 B` | `0x800420A8` | `PARTY_GHOST` | `0` | Mapped |
| `0x45` | `2 B` | `0x800422C8` | `ADD_PARTY` | `37` | Mapped |
| `0x46` | `2 B` | `0x800423AC` | `REMOVE_PARTY` | `34` | Mapped |
| `0x47` | `5 B` | `0x800424A4` | `SET_PARTY` | `7` | Mapped |
| `0x48` | `2 B` | `0x80042514` | `SET_LEADER` | `25` | Mapped |
| `0x49` | `2 B` | `0x800425D4` | `SET_HERO_FACING` | `148` | Mapped |
| `0x4A` | `3 B` | `0x80042610` | `STEP_HERO` | `75` | Mapped |
| `0x4B` | `3 B` | `0x80042914` | `MOVE_PARTY_TO` | `76` | Mapped |
| `0x4C` | `1 B` | `0x80042D2C` | `GATHER_PARTY` | `28` | Mapped |
| `0x4D` | `2 B` | `0x800415F8` | `REMOVE_EQUIP` | `0` | Mapped |
| `0x4E` | `2 B` | `0x80039018` | `SET_EVENT_DIR` | `62` | Mapped |
| `0x4F` | `4 B` | `0x800392A4` | `MOVE_SELF` | `11` | Mapped |
| `0x50` | `4 B` | `0x8003990C` | `MOVE_EVENT_TO` | `187` | Mapped |
| `0x51` | `2 B` | `0x80039FB4` | `FLASH_EVENT` | `1` | Mapped |
| `0x52` | `1 B` | `0x8003A32C` | `TURN_RIGHT` | `22` | Mapped |
| `0x53` | `1 B` | `0x8003A32C` | `TURN_LEFT` | `6` | Mapped |
| `0x54` | `3 B` | `0x8003A5C4` | `SET_EVENT_GFX` | `181` | Mapped |
| `0x55` | `1 B` | `0x8003A620` | `UNABLE_TO_EXECUTE` | `0` | Mapped |
| `0x56` | `1 B` | `0x8003BAE8` | `GAME_OVER` | `0` | Mapped |
| `0x57` | `1 B` | `0x80042FD4` | `DISPLAY_TITLE` | `1` | Mapped |
| `0x58` | `1 B` | `0x8003A75C` | `PROHIBIT_ESCAPE` | `0` | Mapped |
| `0x59` | `19 B` | `0x80043304` | `NEXT_SCENARIO` | `0` | Mapped |
| `0x5A` | `2 B` | `0x80043198` | `ENDING` | `1` | Mapped |
| `0x5B` | `1 B` | `0x80043B8C` | `SNAPSHOT` | `29` | Mapped |

## 3. Known Engine Approximations

| Component | Approximated Behavior | Status / Next Step |
| :--- | :--- | :--- |
| `MenuStack.gd / BattleSystem.gd UI Font` | Native Godot Label typography (reflowed dialogue & 2/3-width scrolling text) instead of COM[802]/COM[803] bitmap glyphs | PSX Speech Balloon (COM[866] TIM[2]) and full 381-tile Field Map (COM[674..677]) are extracted and rendered directly from ROM; walk/fade timings, Title Edit, SCREEN_EFFECT, and COM[853] magic animations are MIPS-verified. |
| `RPG3.EXE 0x4C44 Tile Animations` | Static dungeon tiles in TileSet instead of animated water/lava tile frames | Tile animation pointer table identified at RPG3.EXE 0x4C44 (`0x800148AC..`); future enhancement can bind animated tile frames. |
| `BattleSystem.gd Battle BG Selection` | Uses `(tileset_rec_id % 10) + 1` mapping across the 10 extracted COM[867..896] battle backgrounds | All 10 built-in 288x208 8bpp backgrounds (`COM[867..896]`, table `RPG3.EXE 0x88E02`) are extracted; per-zone battle BG override can be refined if needed. |
