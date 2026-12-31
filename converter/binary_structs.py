"""Declarative binary struct definitions and layout parsers for PS1 RPG Maker (SLUS-00640)."""

from __future__ import annotations

import io
import struct
import unicodedata
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

try:
    import construct as cs  # type: ignore

    HAS_CONSTRUCT = True
except ImportError:
    cs = None
    HAS_CONSTRUCT = False


class StructLayout:
    """Declarative little-endian binary record definition."""

    def __init__(self, name: str, fmt: str, fields: Tuple[str, ...]) -> None:
        self.name = name
        self.fmt = fmt
        self.fields = fields
        self._compiled = struct.Struct(fmt)
        self.size = self._compiled.size

    def parse(self, data: bytes, offset: int = 0) -> Dict[str, Any]:
        if offset + self.size > len(data):
            raise ValueError(
                f"{self.name}: need {self.size} bytes at offset 0x{offset:X}, "
                f"buffer has {len(data) - offset}"
            )
        values = self._compiled.unpack_from(data, offset)
        return dict(zip(self.fields, values))


def clean_ascii(raw: bytes, preserve_spaces: bool = False) -> str:
    """Decode RPG Maker PS1 null/0xFF/0xDB-terminated ASCII string (`0xA6` -> opening quote `“`)."""
    out: List[str] = []
    for b in raw:
        if b in (0x00, 0xFF, 0xDB):
            break
        if b == 0xA6:
            out.append("\u201c")
        elif 32 <= b < 127:
            out.append(chr(b))
    joined = "".join(out)
    return joined if preserve_spaces else joined.strip()


_UNICODE_DASHES = "\u2010\u2011\u2012\u2013\u2014\u2015\u2212\uff0d"


def normalize_anime_name(raw: str) -> str:
    """Normalize full-width Shift-JIS / ASCII Anime Maker slot names for matching."""
    norm = unicodedata.normalize("NFKC", raw)
    for dash in _UNICODE_DASHES:
        norm = norm.replace(dash, "-")
    return " ".join(norm.split()).strip()


def _decode_sjis_slot(raw: bytes) -> str:
    head = raw.split(b"\x00")[0].split(b"\xff")[0]
    if not head or head[0] in (0xDB, 0xFF):
        return ""
    try:
        text = head.decode("shift_jis", "replace")
    except Exception:
        return ""
    return normalize_anime_name(text)


# --- Official RPG Maker (USA) Terminology Keys & Defaults (COMDATA.BIN 0x6ED742) ---
OFFICIAL_TERMINOLOGY_KEYS: Tuple[str, ...] = (
    "level",
    "equip",
    "magic",
    "s_atk",
    "item",
    "str",
    "def",
    "sta",
    "int",
    "agi",
    "luck",
    "hp",
    "mp",
    "attack",
    "guard",
    "elem_1",
    "elem_2",
    "elem_3",
    "none",
    "m_def",
    "currency",
    "exp",
)

OFFICIAL_TERMINOLOGY_DEFAULTS: Dict[str, str] = {
    "level": "Level",
    "equip": "Equip",
    "magic": "Magic",
    "s_atk": "S ATK",
    "item": "Item",
    "str": "STR",
    "def": "DEF",
    "sta": "STA",
    "int": "INT",
    "agi": "AGI",
    "luck": "Luck",
    "hp": "HP",
    "mp": "MP",
    "attack": "Attack",
    "guard": "Guard",
    "elem_1": "MagicA",
    "elem_2": "MagicB",
    "elem_3": "MagicC",
    "none": "None",
    "m_def": "M DEF",
    "currency": "Gold",
    "exp": "EXP",
}


# --- CD-ROM & ISO-9660 ---
CD_RAW_SECTOR_SIZE = 2352
CD_DATA_SECTOR_SIZE = 2048
CD_MODE2_FORM1_HEADER = StructLayout(
    "CDMode2Form1Header",
    "<12s3sB4s4s",
    ("sync", "msf", "mode", "subhdr_a", "subhdr_b"),
)
ISO_PVD_ROOT_OFFSET = 156
ISO_PVD_ROOT_LEN = 34

# --- PS-X EXE Header (0x800 bytes) ---
PSX_EXE_HEADER = StructLayout(
    "PSXExeHeader",
    "<8sIIIIIIIIIIIIIII",
    (
        "magic",
        "text_off",
        "data_off",
        "initial_pc",
        "initial_gp",
        "t_addr",
        "t_size",
        "d_addr",
        "d_size",
        "b_addr",
        "b_size",
        "s_addr",
        "s_size",
        "saved_sp",
        "saved_fp",
        "saved_gp",
    ),
)

# --- Sony TIM / VAB / SEQ ---
TIM_HEADER = StructLayout("TIMHeader", "<II", ("magic", "flag"))
TIM_BLOCK_HEADER = StructLayout("TIMBlockHeader", "<IHHHH", ("byte_len", "vram_x", "vram_y", "w", "h"))
VAB_HEADER = StructLayout(
    "VABHeader",
    "<4sIIIHHHHBBBBI",
    (
        "magic",
        "version",
        "vab_id",
        "waveform_size",
        "reserved0",
        "programs_count",
        "tones_count",
        "vags_count",
        "master_vol",
        "master_pan",
        "attr1",
        "attr2",
        "reserved1",
    ),
)
SEQ_HEADER = StructLayout(
    "SEQHeader",
    ">4sIH3sBB",
    ("magic", "version", "resolution_ppqn", "tempo_24bit_be", "rhythm_num", "rhythm_den_pow"),
)

# --- RPG3.EXE Engine Table Offsets (SLUS-00640) ---
RPG3_COMDATA_TABLE_OFFSET = 0x089C
RPG3_COMDATA_ENTRY_COUNT = 899
RPG3_SAMPLE_SCE_COMDATA_IDX = 800
RPG3_SAMPLE_SYS_COMDATA_IDX = 801
RPG3_SAMPLE_PAYLOAD_OFFSET = 0x200
RPG3_SOUND0_TABLE_OFFSET = 0x2538
RPG3_SOUND0_ENTRY_COUNT = 110
RPG3_PRIMARY_TILESET_TABLE_OFFSET = 0x37F8
RPG3_PRIMARY_TILESET_COUNT = 249
RPG3_SUB_TILESET_TABLE_OFFSET = 0x4B6C
RPG3_SUB_TILESET_COUNT = 26
RPG3_PRIMARY_ANIM_TABLE_OFFSET = 0x4C48
RPG3_SUB_ANIM_TABLE_OFFSET = 0x5138
RPG3_SUB_ANIM_COUNT = 27
RPG3_GLOBAL_L2_ANIM_RAM = 0x8009564A
RPG3_SFX_PITCH_TABLE_OFFSET = 0x8468C
RPG3_SFX_PITCH_COUNT = 24
RPG3_BGM_TABLE_OFFSET = 0x846A4
RPG3_BGM_COUNT = 35
RPG3_SFX_TABLE_OFFSET = 0x84804
RPG3_SFX_COUNT = 78
RPG3_OVERLAY_HEADER_OFFSET = 0x28A8
RPG3_OVERLAY_TABLE_OFFSET = 0x292C
RPG3_OVERLAY_ENTRY_COUNT = 25
RPG3_BYTECODE_LEN_TABLE_RAM = 0x80094278
RPG3_BYTECODE_LEN_COUNT = 92
RPG3_BYTECODE_JUMP_TABLE_RAM = 0x80095268
RPG3_GLOBAL_L2_PASS_RAM = 0x800944BC
RPG3_GLOBAL_L2_PASS_COUNT = 194
RPG3_MONSTER_GFX_TABLE_OFFSET = 0x89788
RPG3_MONSTER_GFX_COUNT = 100
RPG3_EXP_TABLE_RAM = 0x8009935C
RPG3_EXP_TABLE_COUNT = 23
RPG3_EXP_STEP_AFTER_22 = 32768
RPG3_ENCOUNTER_PROB_TABLE_RAM = 0x80094418
RPG3_ENCOUNTER_PROB_LEVELS = 9
RPG3_ENCOUNTER_PROB_STEPS = 18
RPG3_WALK_VEL_TABLE_RAM = 0x800942D4
RPG3_CAM_SHIFT_TABLE_RAM = 0x800942F4

MONSTER_DROP_RATE_TABLE: Tuple[int, ...] = (0, 1, 5, 10, 30, 50, 80, 100)
ITEM_BREAK_RATE_TABLE: Tuple[int, ...] = (0, 1, 5, 10, 30, 50, 80, 100)

# RPG3.EXE +0x875D0 (RAM 0x80096E50), read by OVL[15] 0x80128AE8 & 0x801291E4:
# 20 magic summon/cast verb templates indexed by `rec[17] & 0x1F` (with 0xC4 placeholder -> spell name).
MAGIC_VERB_TEMPLATES: Tuple[str, ...] = (
    "Summon %s!",       # 0x00
    "Enchant %s!",      # 0x01
    "Invoke %s!",       # 0x02
    "Charm %s!",        # 0x03
    "Call Upon %s!",    # 0x04
    "Hurl %s!",         # 0x05
    "Project %s!",      # 0x06
    "Radiate %s!",      # 0x07
    "Emit %s!",         # 0x08
    "Discharge %s!",    # 0x09
    "Gather %s!",       # 0x0A
    "Command %s!",      # 0x0B
    "Exhale %s!",       # 0x0C
    "Release %s!",      # 0x0D
    "Raise %s!",        # 0x0E
    "Call Forth %s!",   # 0x0F
    "Beckon %s!",       # 0x10
    "Awake %s!",        # 0x11
    "Ignite %s!",       # 0x12
    "%s!",              # 0x13
)

# OVL[15] 0x80130048: Built-in Monster gfx_id (0..99) -> Attack Animation/SFX SubType (0..10).
# Custom Monster graphics (gfx_id >= 100) default to sub_type 10 per OVL[15] 0x80119910.
MONSTER_GFX_ATTACK_SUBTYPE_TABLE: Tuple[int, ...] = (
    3, 3, 3, 3, 3, 3, 3, 9, 3, 3,
    3, 9, 7, 3, 1, 3, 3, 9, 3, 3,
    9, 3, 3, 1, 3, 3, 3, 3, 3, 3,
    9, 1, 3, 6, 3, 3, 3, 3, 3, 3,
    3, 9, 3, 3, 9, 3, 9, 1, 3, 3,
    9, 3, 2, 7, 3, 1, 3, 3, 4, 8,
    3, 3, 3, 3, 3, 3, 3, 3, 4, 3,
    6, 9, 3, 3, 2, 9, 9, 4, 9, 3,
    3, 3, 3, 9, 4, 9, 9, 3, 3, 3,
    3, 1, 5, 3, 9, 9, 10, 10, 3, 10,
)

# RPG3.EXE 0x80099200 (read via 0x80077610): Weapon/Monster sub_type (0..10) -> 7-byte anim stages.
WEAPON_SUBTYPE_ANIM_STAGES: Dict[int, Tuple[Dict[str, int], ...]] = {
    0: ({"sfx_id": 0, "arrange": 0, "pattern_id": 0, "move_mode": 18, "size_byte": 17, "pos_byte": 0, "rot_shake": 0},),
    1: (
        {"sfx_id": 47, "arrange": 1, "pattern_id": 32, "move_mode": 18, "size_byte": 17, "pos_byte": 9, "rot_shake": 0},
        {"sfx_id": 0, "arrange": 1, "pattern_id": 33, "move_mode": 18, "size_byte": 170, "pos_byte": 8, "rot_shake": 0},
        {"sfx_id": 0, "arrange": 1, "pattern_id": 34, "move_mode": 18, "size_byte": 187, "pos_byte": 7, "rot_shake": 0},
    ),
    2: (
        {"sfx_id": 48, "arrange": 1, "pattern_id": 35, "move_mode": 18, "size_byte": 17, "pos_byte": 9, "rot_shake": 0},
        {"sfx_id": 0, "arrange": 1, "pattern_id": 36, "move_mode": 18, "size_byte": 119, "pos_byte": 8, "rot_shake": 0},
        {"sfx_id": 0, "arrange": 1, "pattern_id": 37, "move_mode": 18, "size_byte": 136, "pos_byte": 7, "rot_shake": 0},
    ),
    3: (
        {"sfx_id": 49, "arrange": 1, "pattern_id": 38, "move_mode": 18, "size_byte": 17, "pos_byte": 9, "rot_shake": 0},
        {"sfx_id": 0, "arrange": 1, "pattern_id": 39, "move_mode": 18, "size_byte": 17, "pos_byte": 9, "rot_shake": 0},
    ),
    4: (
        {"sfx_id": 50, "arrange": 1, "pattern_id": 40, "move_mode": 18, "size_byte": 17, "pos_byte": 9, "rot_shake": 0},
        {"sfx_id": 0, "arrange": 1, "pattern_id": 41, "move_mode": 18, "size_byte": 119, "pos_byte": 8, "rot_shake": 0},
        {"sfx_id": 0, "arrange": 1, "pattern_id": 42, "move_mode": 18, "size_byte": 119, "pos_byte": 7, "rot_shake": 0},
    ),
    5: (
        {"sfx_id": 57, "arrange": 1, "pattern_id": 43, "move_mode": 18, "size_byte": 17, "pos_byte": 10, "rot_shake": 0},
        {"sfx_id": 0, "arrange": 1, "pattern_id": 44, "move_mode": 18, "size_byte": 17, "pos_byte": 9, "rot_shake": 0},
        {"sfx_id": 0, "arrange": 1, "pattern_id": 45, "move_mode": 18, "size_byte": 153, "pos_byte": 7, "rot_shake": 0},
    ),
    6: (
        {"sfx_id": 51, "arrange": 1, "pattern_id": 46, "move_mode": 17, "size_byte": 17, "pos_byte": 59, "rot_shake": 0},
        {"sfx_id": 52, "arrange": 1, "pattern_id": 46, "move_mode": 18, "size_byte": 17, "pos_byte": 11, "rot_shake": 0},
    ),
    7: (
        {"sfx_id": 42, "arrange": 1, "pattern_id": 47, "move_mode": 17, "size_byte": 17, "pos_byte": 27, "rot_shake": 0},
        {"sfx_id": 53, "arrange": 1, "pattern_id": 47, "move_mode": 18, "size_byte": 17, "pos_byte": 11, "rot_shake": 0},
    ),
    8: (
        {"sfx_id": 54, "arrange": 1, "pattern_id": 48, "move_mode": 17, "size_byte": 17, "pos_byte": 21, "rot_shake": 0},
        {"sfx_id": 68, "arrange": 1, "pattern_id": 48, "move_mode": 18, "size_byte": 17, "pos_byte": 11, "rot_shake": 0},
    ),
    9: (
        {"sfx_id": 55, "arrange": 1, "pattern_id": 49, "move_mode": 18, "size_byte": 17, "pos_byte": 9, "rot_shake": 0},
        {"sfx_id": 0, "arrange": 1, "pattern_id": 50, "move_mode": 18, "size_byte": 17, "pos_byte": 8, "rot_shake": 0},
        {"sfx_id": 0, "arrange": 1, "pattern_id": 51, "move_mode": 18, "size_byte": 119, "pos_byte": 7, "rot_shake": 0},
    ),
    10: (
        {"sfx_id": 56, "arrange": 1, "pattern_id": 52, "move_mode": 18, "size_byte": 17, "pos_byte": 9, "rot_shake": 0},
        {"sfx_id": 0, "arrange": 1, "pattern_id": 53, "move_mode": 18, "size_byte": 170, "pos_byte": 8, "rot_shake": 0},
        {"sfx_id": 0, "arrange": 1, "pattern_id": 54, "move_mode": 18, "size_byte": 187, "pos_byte": 7, "rot_shake": 0},
    ),
}

COMDATA_INDEX_ENTRY = StructLayout("ComdataIndexEntry", "<II", ("offset", "size"))
OVERLAY_HEADER = StructLayout(
    "OverlayTableHeader",
    "<I64s64s",
    ("entry_count", "cd_path", "source_path"),
)
TILESET_RECORD = StructLayout(
    "TilesetRecord",
    "<10H",
    ("dims", "c1", "c2", "tim_p0", "tim_p1", "tim_p2", "pal_meta_idx", "l1_comdata", "l2_comdata", "pass_meta_idx"),
)
CLUT_ANIM_ENTRY = StructLayout(
    "ClutAnimEntry",
    "<BBbBB",
    ("pal_idx", "frame_delay", "direction", "start_color", "num_colors"),
)
BGM_TABLE_ENTRY = StructLayout("BGMTableEntry", "<5H", ("vh_snd_idx", "vb_snd_idx", "seq_snd_idx", "unk1", "unk2"))
SFX_TABLE_ENTRY = StructLayout("SFXTableEntry", "<BBBBBB", ("prog", "tone", "base_note", "unk", "vol", "max_pitch"))

# --- PS1 Memory Card (.mcr) ---
MCR_TOTAL_SIZE = 131072
MCR_BLOCK_SIZE = 8192
MCR_FRAME_SIZE = 128
MCR_BLOCK_COUNT = 16

MCR_DIR_FRAME = StructLayout(
    "MCRDirectoryFrame",
    "<IIH21s96sB",
    ("state", "save_size", "next_block", "filename", "reserved", "xor_checksum"),
)
MCR_SC_HEADER = StructLayout(
    "MCRSaveTitleFrame",
    "<2sBB64s28s32s",
    ("magic", "icon_flag", "block_count_byte", "title_sjis", "reserved", "icon_clut"),
)
RM_SAVE_COMP_HEADER = StructLayout(
    "RMSaveCompressionHeader",
    "<III20s16s20s",
    ("magic", "csize", "usize", "padding_or_meta", "producer", "game_title"),
)

# --- Decompressed System (RMSYS*) & Scenario (RMSCE*) Fixed Header Offsets ---
RMSYS_CUSTOM_CHAR_OFFSET = 0x0028
RMSYS_CUSTOM_CHAR_COUNT = 9
RMSYS_CUSTOM_CHAR_FIRST_ID = 0x45
RMSYS_CUSTOM_MONSTER_OFFSET = 0x0094
RMSYS_CUSTOM_MONSTER_COUNT = 15
RMSYS_CUSTOM_MONSTER_FIRST_ID = 0x64
RMSYS_CUSTOM_TITLE_BG_OFFSET = 0x0157
RMSYS_SLOT_STRIDE = 12
RMSYS_SIGNATURE_OFFSET = 0x0018
RMSYS_SIGNATURE_LEN = 16
RMSYS_MAGIC_REMAP_LEN = 231
RMSYS_ITEM_REMAP_LEN = 251
RMSYS_HERO_REMAP_LEN = 16
RMSYS_CLASS_REMAP_LEN = 16
RMSYS_MONSTER_REMAP_LEN = 251

RMSYS_OFFSETS: Dict[str, Tuple[int, Optional[int]]] = {
    "game_title": (0x0006, 18),
    "signature": (RMSYS_SIGNATURE_OFFSET, RMSYS_SIGNATURE_LEN),
    "custom_chars_table": (RMSYS_CUSTOM_CHAR_OFFSET, RMSYS_CUSTOM_CHAR_COUNT * RMSYS_SLOT_STRIDE),
    "custom_monsters_table": (RMSYS_CUSTOM_MONSTER_OFFSET, RMSYS_CUSTOM_MONSTER_COUNT * RMSYS_SLOT_STRIDE),
    "custom_title_bg": (RMSYS_CUSTOM_TITLE_BG_OFFSET, RMSYS_SLOT_STRIDE),
    "title_text": (0x0163, 18),
    "credit_titles": (0x0175, 4 * 12),
    "title_credits": (0x01A5, 4 * 18),
    "magic_remap": (0x022A, RMSYS_MAGIC_REMAP_LEN),
    "item_remap": (0x031E, RMSYS_ITEM_REMAP_LEN),
    "hero_remap": (0x0426, RMSYS_HERO_REMAP_LEN),
    "class_remap": (0x0442, RMSYS_CLASS_REMAP_LEN),
    "monster_remap": (0x045E, RMSYS_MONSTER_REMAP_LEN),
    "field_header": (0x0560, 6),
    "map_to_sys": (0x0588, 100 * 2),
    "terminology": (0x1530, 22 * 6),
    "db_records_start": (0x15B4, None),
}

RMSCE_SIGNATURE_OFFSET = 0x0004
RMSCE_TITLE_OFFSET = 0x0014
RMSCE_BLOCKS_SPAN_OFFSET = 0x002C
RMSCE_BLOCK_COUNT_OFFSET = 0x0032

RMSCE_OFFSETS: Dict[str, Tuple[int, Optional[int]]] = {
    "signature": (RMSCE_SIGNATURE_OFFSET, 16),
    "game_title": (RMSCE_TITLE_OFFSET, 18),
    "map_to_sce": (0x0034, 100 * 2),
    "sce_blocks_start": (0x082C, None),
}

SCE_BLOCK_HEADER = StructLayout(
    "SCEBlockHeader",
    "<H5sIBH",
    ("block_total_size", "meta", "placement_table_size", "unk_u8", "num_intro_pages"),
)
SCE_EVENT_HEADER = StructLayout(
    "SCEEventHeader",
    "<HBBBBB",
    ("event_len", "event_id", "x", "y", "num_pages_or_ref_id", "flags"),
)
SCE_PAGE_HEADER = StructLayout(
    "SCEPageHeader",
    "<HBBBBB",
    ("page_len", "gfx_byte", "move_byte", "trigger_byte", "extra_byte", "cond_header"),
)


@dataclass(frozen=True)
class RmSysLayout:
    """Self-describing section offsets and slot tables decoded from a decompressed `RMSYS*` save."""

    game_title: str
    signature_bytes: bytes
    custom_char_slots: Tuple[Tuple[int, str], ...]
    custom_monster_slots: Tuple[Tuple[int, str], ...]
    custom_title_bg_name: str
    mag_off: int
    mag_sz: int
    mag_slots: int
    magic_remap: Tuple[int, ...]
    itm_off: int
    itm_sz: int
    itm_slots: int
    item_remap: Tuple[int, ...]
    her_off: int
    her_rec_off: int
    her_sz: int
    her_slots: int
    hero_remap: Tuple[int, ...]
    cls_off: int
    cls_sz: int
    cls_slots: int
    class_remap: Tuple[int, ...]
    mon_off: int
    mon_sz: int
    mon_slots: int
    monster_remap: Tuple[int, ...]
    world_off: int
    field_sz: int
    field_slots: int
    field_remap: Tuple[int, ...]
    field_map_spans: Tuple[Dict[str, Any], ...]
    sys_maps_start: int
    sys_maps_sz: int
    num_sys_blocks: int
    sys_map_spans: Tuple[Dict[str, Any], ...]
    encounter_zones_start: int
    used_tileset_rec_ids: Tuple[int, ...]
    used_sub_tileset_ids: Tuple[int, ...]


def parse_encounter_zones_section(
    sys_data: bytes,
    start_off: int,
    num_sys_blocks: int,
) -> List[Dict[str, Any]]:
    """Parse variable-length per-map encounter zone blocks from `RMSYS*` (RPG3.EXE 0x8001F500 / 0x80054594)."""
    blocks: List[Dict[str, Any]] = []
    pos = start_off
    for sys_index in range(max(0, num_sys_blocks)):
        if pos + 2 > len(sys_data):
            break
        num_zones = sys_data[pos]
        battle_bgm_id = sys_data[pos + 1]
        pos += 2
        zones: List[Dict[str, Any]] = []
        for _ in range(num_zones):
            if pos + 13 > len(sys_data):
                pos = len(sys_data)
                break
            z = sys_data[pos : pos + 13]
            pos += 13
            zx, zy, zw, zh = z[0], z[1], z[2], z[3]
            raw_monsters = list(z[4:12])
            flags = z[12]
            enabled = bool(flags & 0x01)
            prob_level = (flags >> 1) & 0x0F
            zones.append({
                "x": zx,
                "y": zy,
                "w": zw,
                "h": zh,
                "is_auto": (zx == 0 and zy == 0 and zw >= 65 and zh >= 65),
                "raw_monsters": raw_monsters,
                "monster_ids": [m for m in raw_monsters if m > 0],
                "enabled": enabled,
                "prob_level": prob_level,
                "flags_byte": flags,
            })
        blocks.append({
            "sys_index": sys_index,
            "num_zones": len(zones),
            "battle_bgm_id": battle_bgm_id,
            "zones": zones,
        })
    return blocks


def parse_rmsys_layout(sys_data: bytes) -> RmSysLayout:
    """Parse section offsets, custom Anime Maker slot references, and SYS map spans from `RMSYS*`."""
    if len(sys_data) < 0x15B4:
        raise ValueError(f"RMSYS payload too short ({len(sys_data)} < 0x15B4 bytes)")

    game_title = clean_ascii(sys_data[0x0006:0x0018]) or "RPG Maker Game"
    signature_bytes = sys_data[RMSYS_SIGNATURE_OFFSET : RMSYS_SIGNATURE_OFFSET + RMSYS_SIGNATURE_LEN]

    custom_chars: List[Tuple[int, str]] = []
    for i in range(RMSYS_CUSTOM_CHAR_COUNT):
        off = RMSYS_CUSTOM_CHAR_OFFSET + i * RMSYS_SLOT_STRIDE
        slot_name = _decode_sjis_slot(sys_data[off : off + RMSYS_SLOT_STRIDE])
        if slot_name:
            custom_chars.append((RMSYS_CUSTOM_CHAR_FIRST_ID + i, slot_name))

    custom_monsters: List[Tuple[int, str]] = []
    for i in range(RMSYS_CUSTOM_MONSTER_COUNT):
        off = RMSYS_CUSTOM_MONSTER_OFFSET + i * RMSYS_SLOT_STRIDE
        slot_name = _decode_sjis_slot(sys_data[off : off + RMSYS_SLOT_STRIDE])
        if slot_name:
            custom_monsters.append((RMSYS_CUSTOM_MONSTER_FIRST_ID + i, slot_name))

    custom_title_bg_name = _decode_sjis_slot(
        sys_data[RMSYS_CUSTOM_TITLE_BG_OFFSET : RMSYS_CUSTOM_TITLE_BG_OFFSET + RMSYS_SLOT_STRIDE]
    )

    mag_sz = struct.unpack_from("<I", sys_data, 0x0224)[0]
    mag_slots = sys_data[0x0228]
    itm_sz = struct.unpack_from("<I", sys_data, 0x0318)[0]
    itm_slots = sys_data[0x031C]
    her_sz = struct.unpack_from("<I", sys_data, 0x0420)[0]
    her_slots = sys_data[0x0424]
    cls_sz = struct.unpack_from("<I", sys_data, 0x043C)[0]
    cls_slots = sys_data[0x0440]
    mon_sz = struct.unpack_from("<I", sys_data, 0x0458)[0]
    mon_slots = sys_data[0x045C]
    sys_maps_sz = struct.unpack_from("<I", sys_data, 0x0580)[0]
    num_sys_blocks = struct.unpack_from("<H", sys_data, 0x0584)[0]

    mag_off = 0x15B4
    itm_off = mag_off + mag_sz
    her_off = itm_off + itm_sz
    her_rec_off = her_off + 0x7C
    cls_off = her_off + her_sz
    mon_off = cls_off + cls_sz
    world_off = mon_off + mon_sz

    raw_field_sz = struct.unpack_from("<I", sys_data, 0x0560)[0]
    raw_field_slots = struct.unpack_from("<H", sys_data, 0x0564)[0]
    if raw_field_sz >= 0x113 and world_off + raw_field_sz <= len(sys_data):
        field_sz = raw_field_sz
    else:
        field_sz = 0x113
    field_slots = raw_field_slots if raw_field_slots > 0 else 1
    field_remap = tuple(sys_data[0x0566 : min(0x0580, 0x0566 + field_slots)])
    sys_maps_start = world_off + field_sz

    field_map_spans: List[Dict[str, Any]] = []
    fpos = world_off
    fend = min(len(sys_data), world_off + field_sz)
    fidx = 0
    while fpos + 275 <= fend:
        fname = clean_ascii(sys_data[fpos : fpos + 12])
        fmode = sys_data[fpos + 12]
        nt = sys_data[fpos + 273]
        np = sys_data[fpos + 274]
        rec_sz = 275 + nt * 21 + np * 7
        if fpos + rec_sz > fend:
            break
        field_map_spans.append({
            "field_index": fidx,
            "offset": fpos,
            "size": rec_sz,
            "name": fname,
            "mode": fmode,
            "num_towns": nt,
            "num_paths": np,
        })
        fpos += rec_sz
        fidx += 1

    magic_remap = tuple(sys_data[0x022A : 0x022A + RMSYS_MAGIC_REMAP_LEN])
    item_remap = tuple(sys_data[0x031E : 0x031E + RMSYS_ITEM_REMAP_LEN])
    hero_remap = tuple(sys_data[0x0426 : 0x0426 + RMSYS_HERO_REMAP_LEN])
    class_remap = tuple(sys_data[0x0442 : 0x0442 + RMSYS_CLASS_REMAP_LEN])
    monster_remap = tuple(sys_data[0x045E : 0x045E + RMSYS_MONSTER_REMAP_LEN])

    pos = sys_maps_start
    spans: List[Dict[str, Any]] = []
    rec_ids = set()
    sub_ids = set()
    for idx in range(num_sys_blocks):
        if pos + 19 > len(sys_data):
            break
        mname = clean_ascii(sys_data[pos : pos + 12]) or f"SYS_{idx:02d}"
        mode = sys_data[pos + 12]
        escape_x = sys_data[pos + 13]
        escape_y = sys_data[pos + 14]
        bgm_id = sys_data[pos + 15]
        rec_id = sys_data[pos + 16]
        rec_ids.add(rec_id)
        if mode == 2:
            sub_mode = sys_data[pos + 17]
            sub_id = sys_data[pos + 18]
            rec_sz = 19
        else:
            if pos + 32 > len(sys_data):
                break
            _, _, w1, h1, s1 = struct.unpack_from("<BBBBH", sys_data, pos + 17)
            _, _, w2, h2, s2 = struct.unpack_from("<BBBBH", sys_data, pos + 23)
            sub_mode = sys_data[pos + 29]
            sub_id = sys_data[pos + 30]
            flags = sys_data[pos + 31]
            l1_len = s1 * 3 if (flags & 1) else w1 * h1
            l2_len = s2 * 3 if (flags & 2) else w2 * h2
            rec_sz = 32 + l1_len + l2_len
        if sub_mode == 1 and sub_id > 0:
            sub_ids.add(sub_id)
        spans.append({
            "sys_index": idx,
            "offset": pos,
            "size": rec_sz,
            "mode": mode,
            "escape_x": escape_x,
            "escape_y": escape_y,
            "bgm_id": bgm_id,
            "tileset_rec_id": rec_id,
            "sub_mode": sub_mode,
            "sub_id": sub_id,
            "name": mname,
        })
        pos += rec_sz

    return RmSysLayout(
        game_title=game_title,
        signature_bytes=signature_bytes,
        custom_char_slots=tuple(custom_chars),
        custom_monster_slots=tuple(custom_monsters),
        custom_title_bg_name=custom_title_bg_name,
        mag_off=mag_off,
        mag_sz=mag_sz,
        mag_slots=mag_slots,
        magic_remap=magic_remap,
        itm_off=itm_off,
        itm_sz=itm_sz,
        itm_slots=itm_slots,
        item_remap=item_remap,
        her_off=her_off,
        her_rec_off=her_rec_off,
        her_sz=her_sz,
        her_slots=her_slots,
        hero_remap=hero_remap,
        cls_off=cls_off,
        cls_sz=cls_sz,
        cls_slots=cls_slots,
        class_remap=class_remap,
        mon_off=mon_off,
        mon_sz=mon_sz,
        mon_slots=mon_slots,
        monster_remap=monster_remap,
        world_off=world_off,
        field_sz=field_sz,
        field_slots=field_slots,
        field_remap=field_remap,
        field_map_spans=tuple(field_map_spans),
        sys_maps_start=sys_maps_start,
        sys_maps_sz=sys_maps_sz,
        num_sys_blocks=num_sys_blocks,
        sys_map_spans=tuple(spans),
        encounter_zones_start=pos,
        used_tileset_rec_ids=tuple(sorted(rec_ids)),
        used_sub_tileset_ids=tuple(sorted(sub_ids)),
    )


def parse_rmsce_header(sce_data: bytes) -> Dict[str, Any]:
    """Parse header fields, map directory, and startup coordinates from decompressed `RMSCE*`."""
    if len(sce_data) < 0x082C:
        raise ValueError(f"RMSCE payload too short ({len(sce_data)} < 0x082C bytes)")
    return {
        "signature_bytes": sce_data[RMSCE_SIGNATURE_OFFSET : RMSCE_SIGNATURE_OFFSET + 16],
        "game_title": clean_ascii(sce_data[RMSCE_TITLE_OFFSET : RMSCE_TITLE_OFFSET + 18]),
        "sce_blocks_span": struct.unpack_from("<I", sce_data, RMSCE_BLOCKS_SPAN_OFFSET)[0],
        "num_sce_blocks": struct.unpack_from("<H", sce_data, RMSCE_BLOCK_COUNT_OFFSET)[0],
        "map_to_sce": struct.unpack_from("<100H", sce_data, 0x0034),
        "start_map_id": struct.unpack_from("<H", sce_data, 0x07F8)[0] or 1,
        "start_x": sce_data[0x07FB],
        "start_y": sce_data[0x07FC],
        "start_facing": sce_data[0x07FD] & 3,
        "init_party_raw": list(sce_data[0x0807:0x080B]),
        "sce_blocks_start": 0x082C,
    }


def write_bytes_if_changed(path: Path, data: bytes) -> bool:
    """Write bytes only when file is missing or differs, preserving mtime on identical output."""
    if path.exists() and path.read_bytes() == data:
        return False
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)
    return True


def write_text_if_changed(path: Path, text: str) -> bool:
    """Write UTF-8 text only when content changes."""
    return write_bytes_if_changed(path, text.encode("utf-8"))


def copy_if_changed(src: Path, dst: Path) -> bool:
    """Copy a file only when its byte content differs."""
    return write_bytes_if_changed(dst, src.read_bytes())


def save_png_if_changed(img: Any, path: Path) -> bool:
    """Encode a PIL Image as deterministic PNG bytes and write only on byte change."""
    buf = io.BytesIO()
    img.save(buf, format="PNG")
    return write_bytes_if_changed(path, buf.getvalue())
