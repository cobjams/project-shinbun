"""Declarative binary struct definitions for PS1 RPG Maker (SLUS-00640).

Uses `construct` if installed; otherwise provides a lightweight, strictly typed
declarative wrapper around little-endian `struct` formats so all binary layouts
are defined declaratively in one place without magic inline offsets.
"""

from __future__ import annotations

import io
import struct
from pathlib import Path
from typing import Any, Dict, Tuple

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
RPG3_SOUND0_TABLE_OFFSET = 0x2538
RPG3_SOUND0_ENTRY_COUNT = 110
RPG3_PRIMARY_TILESET_TABLE_OFFSET = 0x37F8
RPG3_PRIMARY_TILESET_COUNT = 249
RPG3_SUB_TILESET_TABLE_OFFSET = 0x4B6C
RPG3_SUB_TILESET_COUNT = 26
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

# --- Decompressed System (RMSYSA.dec) & Scenario (RMSCEA.dec) ---
RMSYS_OFFSETS = {
    "game_title": (0x0006, 18),
    "custom_chars_table": (0x0028, 9 * 12),
    "custom_monsters_table": (0x0094, 4 * 12),
    "title_credits": (0x0157, 0x90),
    "magic_remap": (0x022A, 63),
    "item_remap": (0x031E, 144),
    "hero_remap": (0x0426, 8),
    "class_remap": (0x0442, 14),
    "monster_remap": (0x045E, 46),
    "map_to_sys": (0x0588, 100 * 2),
    "terminology": (0x1530, 22 * 6),
    "magic_records": (0x15B4, 63 * 40),
    "item_records": (0x1F8C, 144 * 24),
    "hero_records": (0x2D88, 8 * 260),
    "class_records": (0x35A8, 14 * 52),
    "monster_records": (0x3880, 46 * 52),
    "sys_maps_start": (0x42EB, None),
    "encounter_zones": (0x159E5, 33 * 58),
}

RMSCE_OFFSETS = {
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
