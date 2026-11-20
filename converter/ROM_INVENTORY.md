# PS1 RPG Maker ROM Inventory (`ROM_INVENTORY.md`)

- **Image File**: `RPG Maker (USA).bin`
- **Disc Serial**: `SLUS_006.40` (RPG Maker (USA), `RPG3.EXE` SHA-256 match=`True`)
- **Image Size**: `69,689,760` bytes (`29,630` sectors)
- **Sector Format**: `Raw 2352-byte CD-ROM (Mode 2 / Form 1)` (`2352` B/sector, payload offset `+24`)
- **ISO-9660 Volume ID**: ``
- **Catalog Count**: `2` directories, `19` files

## 1. ISO-9660 Directory Tree

| Path | LBA | Size (Bytes) | Classification |
| :--- | ---: | ---: | :--- |
| `/ANIM` | `232` | `2,048` | `Directory` |
| `/ANIM/ANIM.EXE` | `233` | `514,048` | `PS-X Executable` |
| `/ANIM/ANIM.VB` | `484` | `467,632` | `Data File` |
| `/ANIM/ANM.APK` | `713` | `100,716` | `Data File` |
| `/ANIM/SAMPLE.DAT` | `1037` | `5,754,880` | `Data File` |
| `/ANIM/SAMPLE.IDX` | `1030` | `12,974` | `Data File` |
| `/ANIM/TIM.LPK` | `763` | `546,336` | `Data File` |
| `/ANM_OPN.APK` | `206` | `2,028` | `Data File` |
| `/DUMMY.DAT` | `12905` | `33,944,960` | `Disc Padding` |
| `/DUMMY.STR` | `12306` | `1,226,752` | `XA/STR Video Stream (Mode 2 Form 1, submode=0x42)` |
| `/KUUSOU.STR` | `10946` | `2,785,280` | `XA/STR Video Stream (Mode 2 Form 1, submode=0x48)` |
| `/MAIN.EXE` | `129` | `157,696` | `PS-X Executable` |
| `/RPG3` | `3847` | `2,048` | `Directory` |
| `/RPG3/COMDATA.BIN` | `6427` | `8,220,672` | `Master Graphics/Map Data Archive` |
| `/RPG3/OVERLAY.BIN` | `10441` | `1,034,240` | `Data File` |
| `/RPG3/RPG3.EXE` | `3848` | `1,079,296` | `PS-X Executable` |
| `/RPG3/SOUND0.BIN` | `4375` | `4,202,496` | `Master VAB/SEQ Audio Bank` |
| `/SLUS_006.40` | `24` | `178,176` | `PS-X Executable` |
| `/SYSTEM.CNF` | `23` | `68` | `PSX Boot Config` |
| `/TIM_BOOT.LPK` | `111` | `36,862` | `Data File` |
| `/TIM_TT.LPK` | `207` | `49,900` | `Data File` |

## 2. Boot Configuration (`/SYSTEM.CNF`)

```ini
BOOT = cdrom:\SLUS_006.40;1
TCB = 4
EVENT = 16
STACK = 801FFF00
```

## 3. PS-X Executables (`SLUS`/`SLPS` & `/RPG3/*.EXE`)

| Path | Size | Initial PC | Initial GP | RAM Base (`t_addr`) | Text Size | Stack Base |
| :--- | ---: | :---: | :---: | :---: | ---: | :---: |
| `/ANIM/ANIM.EXE` | `514,048` | `0x800182AC` | `0x00000000` | `0x80010004` | `512,000` | `0x801FFFF0` |
| `/MAIN.EXE` | `157,696` | `0x80011230` | `0x00000000` | `0x80010000` | `155,648` | `0x801FFFF0` |
| `/RPG3/RPG3.EXE` | `1,079,296` | `0x800795D8` | `0x00000000` | `0x80010080` | `1,077,248` | `0x801FFFF0` |
| `/SLUS_006.40` | `178,176` | `0x8001126C` | `0x00000000` | `0x80010000` | `176,128` | `0x801FFFF0` |

## 4. `RPG3.EXE` Engine Lookup Tables

| Table | File Offset | RAM Address | Entries | Record Size | Notes |
| :--- | :---: | :---: | ---: | ---: | :--- |
| `COMDATA.BIN` Directory | `0x0089C` | `0x8001011C` | `899` | `8 B` | `<II (offset, size)` |
| `SOUND0.BIN` Directory | `0x02538` | `0x80011DB8` | `110` | `8 B` | `<II (offset, size)` |
| Primary/Template Tilesets | `0x037F8` | `0x80013078` | `249` | `20 B` | `Rec[0]: c1=245, c2=245, l1=65535` |
| Secondary Sub-Tilesets | `0x04B6C` | `0x800143EC` | `26` | `10 B` | Object sub-tilesets |
| Event Bytecode Length Table | `0x849F8` | `0x80094278` | `92` | `1 B` | Op `0x00..0x5B` fixed lengths |
| Global L2 Passability Table | `0x84C3C` | `0x800944BC` | `194` | `1 B` | Shared L2 flags (`tid < 200`) |
| SFX Pitch Semitone Table | `0x8468C` | `0x80093F0C` | `24` | `1 B` | Signed int8 semitones |
| BGM Track Table | `0x846A4` | `0x80093F24` | `35` | `10 B` | `<5H (vh, vb, seq, ...)` |
| SFX Definition Table | `0x84804` | `0x80094084` | `78` | `6 B` | `prog, tone, base_note, unk, vol, max_pitch` |

## 5. `/RPG3/COMDATA.BIN` Inventory

- **Total Size**: `8,220,672` bytes
- **Indexed Entries**: `899` (`raw_table: 662, tim: 233, tim_stream: 4`)
- **Embedded Sony TIM Images Detected**: `371`

| BPP | Dimensions | Count | Sample Offset |
| ---: | :---: | ---: | :---: |
| `4-bit` | `240x240` | `102` | `0x003E000` |
| `8-bit` | `72x96` | `55` | `0x05F2880` |
| `4-bit` | `4x4` | `48` | `0x0705800` |
| `8-bit` | `144x120` | `20` | `0x0552080` |
| `4-bit` | `24x24` | `18` | `0x07D5000` |
| `4-bit` | `240x168` | `12` | `0x0001000` |
| `4-bit` | `240x216` | `12` | `0x0032800` |
| `4-bit` | `240x48` | `9` | `0x00DF000` |
| `4-bit` | `240x96` | `9` | `0x003A000` |
| `4-bit` | `240x144` | `9` | `0x00A5800` |
| `4-bit` | `240x192` | `7` | `0x000C800` |
| `4-bit` | `256x256` | `7` | `0x069E800` |
| `8-bit` | `24x24` | `7` | `0x071E780` |
| `8-bit` | `240x120` | `7` | `0x05BA880` |
| `4-bit` | `240x72` | `6` | `0x0176800` |
| `4-bit` | `240x120` | `6` | `0x0102800` |
| `8-bit` | `48x72` | `6` | `0x0691080` |
| `4-bit` | `240x24` | `5` | `0x001A000` |
| `8-bit` | `72x120` | `5` | `0x05F7880` |
| `4-bit` | `32x32` | `3` | `0x0735100` |
| `8-bit` | `48x48` | `3` | `0x0694080` |
| `8-bit` | `72x72` | `3` | `0x0638080` |
| `4-bit` | `64x64` | `2` | `0x07357C0` |
| `4-bit` | `8x80` | `1` | `0x0734F80` |
| `4-bit` | `72x24` | `1` | `0x0734BE0` |
| `4-bit` | `112x16` | `1` | `0x0734800` |
| `4-bit` | `240x112` | `1` | `0x0736840` |
| `4-bit` | `256x96` | `1` | `0x0729BE0` |
| `4-bit` | `256x128` | `1` | `0x0725800` |
| `4-bit` | `256x240` | `1` | `0x0535000` |
| `8-bit` | `48x32` | `1` | `0x071F448` |
| `8-bit` | `120x120` | `1` | `0x057F080` |
| `8-bit` | `144x48` | `1` | `0x0722660` |

## 6. `/RPG3/SOUND0.BIN` Audio Bank Inventory

- **Total Size**: `4,202,496` bytes
- **Indexed Entries**: `110` (`SEQ_midi: 36, VAB_header: 37, VAB_waveform_master: 1, raw_adpcm_or_data: 36`)
- **BGM Tracks**: `35` (`0x01..0x23`)
- **SFX Definitions**: `78` (`1..78`)
- **Pitch Semitone Table (`24` steps)**: `[-17, -16, -14, -12, -10, -9, -7, -5, -4, -2, 0, 2, 3, 5, 7, 8, 10, 12, 14, 0, 19, 0, 0, 0]`

| `SND[idx]` | Offset | Size | Type | Details |
| ---: | :---: | ---: | :--- | :--- |
| `  0` | `0x000000` | `7,200` | `VAB_header` | progs=9, tones=82, vags=82, wave_sz=196656 |
| `  1` | `0x002000` | `189,456` | `VAB_waveform_master` | SPU ADPCM (11841 blocks) |
| `  2` | `0x030800` | `924` | `SEQ_midi` | ppqn=480, bpm=180.0 |
| `  3` | `0x031000` | `56,352` | `VAB_header` | progs=105, tones=221, vags=121, wave_sz=314160 |
| `  4` | `0x03F000` | `257,808` | `raw_adpcm_or_data` | — |
| `  5` | `0x07E000` | `5,152` | `VAB_header` | progs=5, tones=6, vags=8, wave_sz=72544 |
| `  6` | `0x07F800` | `67,392` | `raw_adpcm_or_data` | — |
| `  7` | `0x090000` | `6,698` | `SEQ_midi` | ppqn=480, bpm=78.0 |
| `  8` | `0x092000` | `7,200` | `VAB_header` | progs=9, tones=9, vags=9, wave_sz=97088 |
| `  9` | `0x094000` | `89,888` | `raw_adpcm_or_data` | — |
| ` 10` | `0x0AA000` | `7,634` | `SEQ_midi` | ppqn=480, bpm=136.0 |
| ` 11` | `0x0AC000` | `5,664` | `VAB_header` | progs=6, tones=7, vags=9, wave_sz=82640 |
| ` 13` | `0x0C0800` | `11,374` | `SEQ_midi` | ppqn=480, bpm=114.0 |
| ` 14` | `0x0C3800` | `6,688` | `VAB_header` | progs=8, tones=8, vags=8, wave_sz=68208 |
| ` 16` | `0x0D5000` | `19,441` | `SEQ_midi` | ppqn=480, bpm=140.0 |
| ` 17` | `0x0DA000` | `6,688` | `VAB_header` | progs=8, tones=10, vags=10, wave_sz=96032 |
| ` 19` | `0x0F2000` | `17,581` | `SEQ_midi` | ppqn=480, bpm=150.0 |
| ` 20` | `0x0F6800` | `6,176` | `VAB_header` | progs=7, tones=8, vags=9, wave_sz=82464 |
| ` 22` | `0x10B800` | `7,994` | `SEQ_midi` | ppqn=480, bpm=112.0 |
| ` 23` | `0x10D800` | `5,152` | `VAB_header` | progs=5, tones=8, vags=8, wave_sz=29552 |
| ` 25` | `0x115000` | `7,403` | `SEQ_midi` | ppqn=480, bpm=100.0 |
| ` 26` | `0x117000` | `5,152` | `VAB_header` | progs=5, tones=9, vags=9, wave_sz=63072 |
| ` 28` | `0x127000` | `9,638` | `SEQ_midi` | ppqn=480, bpm=117.0 |
| ` 29` | `0x129800` | `4,128` | `VAB_header` | progs=3, tones=3, vags=6, wave_sz=63616 |
| ` 31` | `0x13A000` | `3,882` | `SEQ_midi` | ppqn=480, bpm=78.0 |
| ` 32` | `0x13B000` | `6,688` | `VAB_header` | progs=8, tones=10, vags=12, wave_sz=146736 |
| ` 34` | `0x15F800` | `10,608` | `SEQ_midi` | ppqn=480, bpm=130.0 |
| ` 35` | `0x162800` | `5,664` | `VAB_header` | progs=6, tones=6, vags=8, wave_sz=98688 |
| ` 37` | `0x17B000` | `4,875` | `SEQ_midi` | ppqn=480, bpm=78.0 |
| ` 38` | `0x17C800` | `8,224` | `VAB_header` | progs=11, tones=20, vags=20, wave_sz=181696 |
| ` 40` | `0x1A9800` | `15,797` | `SEQ_midi` | ppqn=480, bpm=134.0 |
| ` 41` | `0x1AD800` | `5,664` | `VAB_header` | progs=6, tones=10, vags=10, wave_sz=59984 |
| ` 43` | `0x1BC800` | `7,643` | `SEQ_midi` | ppqn=480, bpm=110.0 |
| ` 44` | `0x1BE800` | `4,640` | `VAB_header` | progs=4, tones=4, vags=4, wave_sz=47376 |
| ` 46` | `0x1CA800` | `3,439` | `SEQ_midi` | ppqn=480, bpm=120.0 |
| ` 47` | `0x1CB800` | `6,176` | `VAB_header` | progs=7, tones=7, vags=7, wave_sz=70576 |
| ` 49` | `0x1DD800` | `4,067` | `SEQ_midi` | ppqn=480, bpm=144.0 |
| ` 50` | `0x1DE800` | `5,664` | `VAB_header` | progs=6, tones=6, vags=6, wave_sz=67296 |
| ` 52` | `0x1EF800` | `7,834` | `SEQ_midi` | ppqn=480, bpm=96.0 |
| ` 53` | `0x1F1800` | `4,640` | `VAB_header` | progs=4, tones=6, vags=6, wave_sz=30608 |
| ` 55` | `0x1F9800` | `3,660` | `SEQ_midi` | ppqn=480, bpm=106.0 |
| ` 56` | `0x1FA800` | `6,176` | `VAB_header` | progs=7, tones=9, vags=9, wave_sz=45552 |
| ` 58` | `0x206800` | `7,529` | `SEQ_midi` | ppqn=480, bpm=126.0 |
| ` 59` | `0x208800` | `5,664` | `VAB_header` | progs=6, tones=6, vags=6, wave_sz=80656 |
| ` 61` | `0x21C800` | `5,996` | `SEQ_midi` | ppqn=480, bpm=78.0 |
| ` 62` | `0x21E000` | `6,176` | `VAB_header` | progs=7, tones=7, vags=7, wave_sz=82928 |
| ` 64` | `0x233000` | `5,513` | `SEQ_midi` | ppqn=480, bpm=90.0 |
| ` 65` | `0x234800` | `7,200` | `VAB_header` | progs=9, tones=9, vags=10, wave_sz=96720 |
| ` 67` | `0x24C800` | `13,491` | `SEQ_midi` | ppqn=480, bpm=120.0 |
| ` 68` | `0x250000` | `4,640` | `VAB_header` | progs=4, tones=5, vags=7, wave_sz=69664 |
| ` 70` | `0x261800` | `4,892` | `SEQ_midi` | ppqn=480, bpm=66.0 |
| ` 71` | `0x263000` | `7,712` | `VAB_header` | progs=10, tones=19, vags=19, wave_sz=168912 |
| ` 73` | `0x28C800` | `16,433` | `SEQ_midi` | ppqn=480, bpm=90.0 |
| ` 74` | `0x291000` | `9,248` | `VAB_header` | progs=13, tones=15, vags=15, wave_sz=167968 |
| ` 76` | `0x2BA800` | `9,429` | `SEQ_midi` | ppqn=480, bpm=90.0 |
| ` 77` | `0x2BD000` | `6,688` | `VAB_header` | progs=8, tones=11, vags=11, wave_sz=105456 |
| ` 79` | `0x2D7800` | `19,739` | `SEQ_midi` | ppqn=480, bpm=110.0 |
| ` 80` | `0x2DC800` | `7,200` | `VAB_header` | progs=9, tones=11, vags=12, wave_sz=138192 |
| ` 82` | `0x2FE800` | `13,491` | `SEQ_midi` | ppqn=480, bpm=100.0 |
| ` 83` | `0x302000` | `6,176` | `VAB_header` | progs=7, tones=9, vags=10, wave_sz=105296 |
| ` 85` | `0x31C800` | `7,053` | `SEQ_midi` | ppqn=480, bpm=100.0 |
| ` 86` | `0x31E800` | `6,688` | `VAB_header` | progs=8, tones=9, vags=10, wave_sz=93264 |
| ` 88` | `0x336000` | `8,809` | `SEQ_midi` | ppqn=480, bpm=90.0 |
| ` 89` | `0x338800` | `6,176` | `VAB_header` | progs=7, tones=7, vags=7, wave_sz=55888 |
| ` 91` | `0x347000` | `5,357` | `SEQ_midi` | ppqn=480, bpm=120.0 |
| ` 92` | `0x348800` | `7,200` | `VAB_header` | progs=9, tones=10, vags=10, wave_sz=123520 |
| ` 94` | `0x367000` | `10,188` | `SEQ_midi` | ppqn=480, bpm=110.0 |
| ` 95` | `0x369800` | `5,664` | `VAB_header` | progs=6, tones=7, vags=9, wave_sz=109088 |
| ` 97` | `0x384800` | `9,294` | `SEQ_midi` | ppqn=480, bpm=110.0 |
| ` 98` | `0x387000` | `6,688` | `VAB_header` | progs=8, tones=10, vags=10, wave_sz=136080 |
| `100` | `0x3A9000` | `21,338` | `SEQ_midi` | ppqn=480, bpm=150.0 |
| `101` | `0x3AE800` | `6,688` | `VAB_header` | progs=8, tones=10, vags=10, wave_sz=129712 |
| `103` | `0x3CF000` | `18,063` | `SEQ_midi` | ppqn=480, bpm=160.0 |
| `104` | `0x3D3800` | `7,200` | `VAB_header` | progs=9, tones=9, vags=9, wave_sz=118944 |
| `106` | `0x3F1000` | `10,611` | `SEQ_midi` | ppqn=480, bpm=126.0 |
| `107` | `0x3F4000` | `4,640` | `VAB_header` | progs=4, tones=4, vags=5, wave_sz=50240 |
| `109` | `0x401000` | `2,953` | `SEQ_midi` | ppqn=480, bpm=60.0 |
