"""Extract engine opcode, overlay, audio, tileset, and formula tables from RPG3.EXE."""

from __future__ import annotations

import json
import struct
from pathlib import Path
from typing import Any, Dict, List

from converter.binary_structs import (
    BGM_TABLE_ENTRY,
    COMDATA_INDEX_ENTRY,
    OVERLAY_HEADER,
    PSX_EXE_HEADER,
    RPG3_BGM_COUNT,
    RPG3_BGM_TABLE_OFFSET,
    RPG3_BYTECODE_JUMP_TABLE_RAM,
    RPG3_BYTECODE_LEN_COUNT,
    RPG3_BYTECODE_LEN_TABLE_RAM,
    RPG3_COMDATA_ENTRY_COUNT,
    RPG3_COMDATA_TABLE_OFFSET,
    RPG3_GLOBAL_L2_PASS_COUNT,
    RPG3_GLOBAL_L2_PASS_RAM,
    RPG3_MONSTER_GFX_COUNT,
    RPG3_MONSTER_GFX_TABLE_OFFSET,
    RPG3_OVERLAY_ENTRY_COUNT,
    RPG3_OVERLAY_HEADER_OFFSET,
    RPG3_OVERLAY_TABLE_OFFSET,
    RPG3_PRIMARY_TILESET_COUNT,
    RPG3_PRIMARY_TILESET_TABLE_OFFSET,
    RPG3_SFX_COUNT,
    RPG3_SFX_PITCH_COUNT,
    RPG3_SFX_PITCH_TABLE_OFFSET,
    RPG3_SFX_TABLE_OFFSET,
    RPG3_SOUND0_ENTRY_COUNT,
    RPG3_SOUND0_TABLE_OFFSET,
    RPG3_SUB_TILESET_COUNT,
    RPG3_SUB_TILESET_TABLE_OFFSET,
    SFX_TABLE_ENTRY,
    TILESET_RECORD,
    write_text_if_changed,
)

# Verified event opcode mnemonics (`0x00..0x5B`) mapped from RPG3.EXE 0x80094278 + 0x80095268.
KNOWN_EVENT_OPCODES: Dict[int, Dict[str, Any]] = {
    0x00: {"op": "END", "category": "flow"},
    0x01: {"op": "TELEPORT", "category": "map"},
    0x02: {"op": "WAIT", "category": "timing"},
    0x03: {"op": "SET_SWITCH", "category": "state"},
    0x04: {"op": "CLEAR_SWITCH", "category": "state"},
    0x05: {"op": "SET_SWITCH_RANGE", "category": "state"},
    0x06: {"op": "CLEAR_SWITCH_RANGE", "category": "state"},
    0x07: {"op": "SCREEN_FLASH", "category": "fx"},
    0x08: {"op": "SCREEN_SHAKE", "category": "fx"},
    0x09: {"op": "FLASH_BRIEF", "category": "fx"},
    0x0A: {"op": "FADE_OUT", "category": "fx"},
    0x0B: {"op": "FADE_SCREEN_TINT", "category": "fx"},
    0x0C: {"op": "SET_SCREEN_TINT", "category": "fx"},
    0x0D: {"op": "RESTORE_SCREEN", "category": "fx"},
    0x0E: {"op": "RESTORE_SCREEN", "category": "fx"},
    0x0F: {"op": "CALL_EVENT", "category": "flow"},
    0x10: {"op": "MESSAGE", "category": "dialogue", "variable_len": True},
    0x11: {"op": "PLAY_BGM", "category": "audio"},
    0x12: {"op": "SFX_TRIGGER", "category": "audio"},
    0x13: {"op": "SET_BGM_VOLUME", "category": "audio"},
    0x14: {"op": "SET_BGM_TEMPO", "category": "audio"},
    0x15: {"op": "SET_BGM_REVERB", "category": "audio"},
    0x16: {"op": "PLAY_SFX", "category": "audio"},
    0x18: {"op": "SPEED_UP", "category": "movement"},
    0x19: {"op": "SLOW_DOWN", "category": "movement"},
    0x1A: {"op": "GIVE_ITEM", "category": "inventory"},
    0x1B: {"op": "TAKE_ITEM", "category": "inventory"},
    0x1C: {"op": "CHANGE_GOLD", "category": "inventory"},
    0x1D: {"op": "CHANGE_STAT", "stat": "str", "category": "party"},
    0x1E: {"op": "CHANGE_STAT", "stat": "def", "category": "party"},
    0x1F: {"op": "CHANGE_STAT", "stat": "sta", "category": "party"},
    0x20: {"op": "CHANGE_STAT", "stat": "int", "category": "party"},
    0x21: {"op": "CHANGE_STAT", "stat": "agi", "category": "party"},
    0x22: {"op": "CHANGE_STAT", "stat": "luck", "category": "party"},
    0x23: {"op": "CHANGE_STAT", "stat": "mdef", "category": "party"},
    0x24: {"op": "CHANGE_HP", "category": "party"},
    0x25: {"op": "CHANGE_MP", "category": "party"},
    0x26: {"op": "GIVE_EXP", "category": "party"},
    0x27: {"op": "REVIVE_ALL", "category": "party"},
    0x2A: {"op": "CURE_STATUS", "category": "party"},
    0x2B: {"op": "LEARN_MAGIC", "category": "party"},
    0x2C: {"op": "FORGET_MAGIC", "category": "party"},
    0x2D: {"op": "SHOP", "category": "menu"},
    0x2E: {"op": "EQUIP_SHOP", "category": "menu"},
    0x30: {"op": "BATTLE", "category": "battle"},
    0x31: {"op": "BOSS_BATTLE", "category": "battle"},
    0x32: {"op": "SCREEN_EFFECT", "category": "fx", "variable_len": True},
    0x33: {"op": "CHOICE_YES_NO", "category": "branch"},
    0x34: {"op": "CHOICE_KEY", "category": "branch"},
    0x35: {"op": "CHOICE", "category": "branch", "variable_len": True},
    0x36: {"op": "CHOICE_CONT", "category": "branch", "variable_len": True},
    0x37: {"op": "RAND_BRANCH_2", "category": "branch"},
    0x38: {"op": "RAND_BRANCH_3", "category": "branch"},
    0x39: {"op": "END_BRANCH", "category": "branch"},
    0x3A: {"op": "ELSE_BRANCH", "category": "branch"},
    0x3C: {"op": "OPEN_SAVE_MENU", "category": "menu"},
    0x3F: {"op": "OPEN_SAVE_MENU", "category": "menu"},
    0x40: {"op": "HIDE_HERO", "category": "party"},
    0x41: {"op": "SHOW_HERO", "category": "party"},
    0x42: {"op": "SHOW_PORTRAIT", "category": "dialogue"},
    0x43: {"op": "SET_HERO_GFX", "category": "party"},
    0x44: {"op": "TOGGLE_HERO", "category": "party"},
    0x45: {"op": "ADD_PARTY", "category": "party"},
    0x46: {"op": "REMOVE_PARTY", "category": "party"},
    0x47: {"op": "SET_PARTY", "category": "party"},
    0x48: {"op": "SET_LEADER", "category": "party"},
    0x49: {"op": "SET_HERO_FACING", "category": "movement"},
    0x4A: {"op": "STEP_HERO", "category": "movement"},
    0x4B: {"op": "MOVE_PARTY_TO", "category": "movement"},
    0x4C: {"op": "RESET_CAMERA", "category": "camera"},
    0x4E: {"op": "SET_EVENT_DIR", "category": "movement"},
    0x4F: {"op": "MOVE_SELF", "category": "movement"},
    0x50: {"op": "MOVE_EVENT_TO", "category": "movement"},
    0x51: {"op": "FLASH_EVENT", "category": "fx"},
    0x52: {"op": "TURN_RIGHT", "category": "movement"},
    0x53: {"op": "TURN_LEFT", "category": "movement"},
    0x54: {"op": "SET_EVENT_GFX", "category": "event"},
    0x55: {"op": "HIDE_EVENT", "category": "event"},
    0x56: {"op": "SHOW_EVENT", "category": "event"},
    0x57: {"op": "DISPLAY_TITLE", "category": "dialogue"},
    0x58: {"op": "EXIT_EVENT", "category": "flow"},
    0x5A: {"op": "PLAY_CREDITS", "category": "menu"},
    0x5B: {"op": "INN_RESTORE", "category": "menu"},
}

STUBBED_ROM_OPCODES: Dict[int, Dict[str, Any]] = {
    0x17: {
        "op": "CHANGE_CLASS",
        "category": "party",
        "byte_length": 3,
        "mips_handler": "0x800365A4",
        "args": ["hero_id:u8", "class_id:u8"],
        "notes": "Branches at 0x80036720 on gameplay_edit.use_of_class (+0x66 bit 0x02), assigns hero class, and opens class change UI.",
    },
    0x28: {
        "op": "INFLICT_PARALYSIS",
        "category": "status",
        "byte_length": 1,
        "mips_handler": "0x800413B4",
        "args": [],
        "notes": "Loops active party slots 0..3 setting status flag bit 0x02 on hero[+42].",
    },
    0x29: {
        "op": "INFLICT_KO",
        "category": "status",
        "byte_length": 1,
        "mips_handler": "0x800413B4",
        "args": [],
        "notes": "Loops active party slots 0..3 setting KO bit 0x04 and clearing bit 0x02 on hero[+42].",
    },
    0x2F: {
        "op": "SELL_SHOP",
        "category": "menu",
        "byte_length": 9,
        "mips_handler": "0x8003F780",
        "args": ["item_1..item_8:u8[8]"],
        "notes": "Opens pawn/sell shop via 0x8003C2F0 using sell tables 0x8003C35C and 0x8003F838.",
    },
    0x3B: {
        "op": "RESTORE_MAP_BGM",
        "category": "audio",
        "byte_length": 1,
        "mips_handler": "0x8003B56C",
        "args": [],
        "notes": "Reads active map header bgm_id (map_hdr[+15]) and initiates music transition via 0x80018B38.",
    },
    0x3D: {
        "op": "RECALL_BGM",
        "category": "audio",
        "byte_length": 1,
        "mips_handler": "0x8003B788",
        "args": [],
        "notes": "Resumes memorized BGM/volume at state[+111..+113] via 0x8001D5D0 when state[+111] != 0xFF.",
    },
    0x3E: {
        "op": "SNAP_CAMERA_TO_HERO",
        "category": "camera",
        "byte_length": 1,
        "mips_handler": "0x8003B7E0",
        "args": [],
        "notes": "Reads party leader coordinates (+52, +60) and snaps camera target via 0x800440AC.",
    },
    0x4D: {
        "op": "REMOVE_EQUIP",
        "category": "party",
        "byte_length": 2,
        "mips_handler": "0x800415F8",
        "args": ["hero_id:u8"],
        "notes": "Iterates hero's 6 equipment slots (+14..+19), returns non-zero items via 0x800776C8, and clears slots to 0.",
    },
    0x59: {
        "op": "DISPLAY_TEXT_CARD",
        "category": "dialogue",
        "byte_length": 19,
        "mips_handler": "0x80043304",
        "args": ["text:ascii_z[18]"],
        "notes": "Fades out over 90 frames, loads asset 0x8077C000, and renders an 18-byte text card via 0x80071DBC.",
    },
}


def ram_to_exe_offset(exe_data: bytes, ram_addr: int) -> int:
    hdr = PSX_EXE_HEADER.parse(exe_data, 0)
    return (ram_addr - hdr["t_addr"]) + 0x800


def extract_exe_tables(exe_data: bytes, out_json: Path | None = None) -> Dict[str, Any]:
    """Extract all verified ROM tables, opcode tables, and PSX formulas from RPG3.EXE."""
    hdr = PSX_EXE_HEADER.parse(exe_data, 0)
    len_off = ram_to_exe_offset(exe_data, RPG3_BYTECODE_LEN_TABLE_RAM)
    jmp_off = ram_to_exe_offset(exe_data, RPG3_BYTECODE_JUMP_TABLE_RAM)
    gl2_off = ram_to_exe_offset(exe_data, RPG3_GLOBAL_L2_PASS_RAM)

    lengths = list(exe_data[len_off : len_off + RPG3_BYTECODE_LEN_COUNT])
    jumps = list(struct.unpack_from(f"<{RPG3_BYTECODE_LEN_COUNT}I", exe_data, jmp_off))

    bytecode_table: List[Dict[str, Any]] = []
    for op in range(RPG3_BYTECODE_LEN_COUNT):
        meta = KNOWN_EVENT_OPCODES.get(op)
        stub = STUBBED_ROM_OPCODES.get(op)
        effective = meta if meta is not None else stub
        entry: Dict[str, Any] = {
            "opcode": op,
            "hex": f"0x{op:02X}",
            "byte_length": lengths[op],
            "variable_length": lengths[op] == 0,
            "mips_handler": f"0x{jumps[op]:08X}",
            "mapped": meta is not None,
            "stubbed": stub is not None,
            "op": effective["op"] if effective is not None else f"UNMAPPED_0x{op:02X}",
            "category": effective.get("category", "unmapped") if effective is not None else "unmapped",
        }
        if meta is not None and "stat" in meta:
            entry["stat"] = meta["stat"]
        if stub is not None:
            entry["args_schema"] = stub["args"]
            entry["notes"] = stub["notes"]
        bytecode_table.append(entry)

    comdata_dir = [
        COMDATA_INDEX_ENTRY.parse(exe_data, RPG3_COMDATA_TABLE_OFFSET + i * 8)
        for i in range(RPG3_COMDATA_ENTRY_COUNT)
    ]
    sound0_dir = [
        COMDATA_INDEX_ENTRY.parse(exe_data, RPG3_SOUND0_TABLE_OFFSET + i * 8)
        for i in range(RPG3_SOUND0_ENTRY_COUNT)
    ]

    ovl_hdr = OVERLAY_HEADER.parse(exe_data, RPG3_OVERLAY_HEADER_OFFSET)
    ovl_entries = [
        {"index": i, **COMDATA_INDEX_ENTRY.parse(exe_data, RPG3_OVERLAY_TABLE_OFFSET + i * 8)}
        for i in range(RPG3_OVERLAY_ENTRY_COUNT)
    ]

    primary_tilesets = [
        {"rec_id": i, **TILESET_RECORD.parse(exe_data, RPG3_PRIMARY_TILESET_TABLE_OFFSET + i * 20)}
        for i in range(RPG3_PRIMARY_TILESET_COUNT)
    ]
    sub_tilesets: List[Dict[str, int]] = []
    for sub_id in range(1, RPG3_SUB_TILESET_COUNT + 1):
        dims, tim_idx, pal_idx, map_idx = struct.unpack_from(
            "<4H", exe_data, RPG3_SUB_TILESET_TABLE_OFFSET + sub_id * 8
        )
        sub_tilesets.append({
            "sub_id": sub_id,
            "dims": dims,
            "tim_comdata": tim_idx,
            "pal_meta_comdata": pal_idx,
            "tile_map_comdata": map_idx,
        })

    monster_gfx_table: List[Dict[str, int]] = []
    for gfx_id in range(RPG3_MONSTER_GFX_COUNT):
        flags_size, com_idx = struct.unpack_from("<HH", exe_data, RPG3_MONSTER_GFX_TABLE_OFFSET + gfx_id * 4)
        monster_gfx_table.append({"gfx_id": gfx_id, "flags_size": flags_size, "comdata_idx": com_idx})

    pitch_semitones = list(
        struct.unpack_from(f"<{RPG3_SFX_PITCH_COUNT}b", exe_data, RPG3_SFX_PITCH_TABLE_OFFSET)
    )
    bgm_tracks = [
        {"bgm_id": i + 1, **BGM_TABLE_ENTRY.parse(exe_data, RPG3_BGM_TABLE_OFFSET + i * 10)}
        for i in range(RPG3_BGM_COUNT)
    ]
    sfx_definitions = [
        {"sfx_id": i + 1, **SFX_TABLE_ENTRY.parse(exe_data, RPG3_SFX_TABLE_OFFSET + i * 6)}
        for i in range(RPG3_SFX_COUNT)
    ]

    tables: Dict[str, Any] = {
        "psx_exe": {
            "initial_pc": f"0x{hdr['initial_pc']:08X}",
            "t_addr": f"0x{hdr['t_addr']:08X}",
            "t_size": hdr["t_size"],
        },
        "bytecode_length_table_ram": f"0x{RPG3_BYTECODE_LEN_TABLE_RAM:08X}",
        "bytecode_jump_table_ram": f"0x{RPG3_BYTECODE_JUMP_TABLE_RAM:08X}",
        "bytecode_table": bytecode_table,
        "global_l2_passability": list(exe_data[gl2_off : gl2_off + RPG3_GLOBAL_L2_PASS_COUNT]),
        "overlay": {
            "cd_path": ovl_hdr["cd_path"].split(b"\x00")[0].decode("ascii", "replace"),
            "source_path": ovl_hdr["source_path"].split(b"\x00")[0].decode("ascii", "replace"),
            "entry_count": ovl_hdr["entry_count"],
            "entries": ovl_entries,
        },
        "audio_tables": {
            "pitch_table_semitones": pitch_semitones,
            "bgm_volume_table": [9, 19, 28, 38, 47, 57, 66, 76, 85, 95],
            "bgm_tempo_pct_table": [
                5, 25, 40, 50, 60, 70, 75, 80, 85, 90, 100, 110, 120, 130, 140, 150, 160, 170, 180, 190, 200
            ],
            "bgm_tracks": bgm_tracks,
            "sfx_definitions": sfx_definitions,
        },
        "tileset_tables": {
            "primary_count": len(primary_tilesets),
            "primary_tilesets": primary_tilesets,
            "sub_count": len(sub_tilesets),
            "sub_tilesets": sub_tilesets,
        },
        "monster_gfx_table": monster_gfx_table,
        "comdata_directory_count": len(comdata_dir),
        "sound0_directory_count": len(sound0_dir),
        "formulas_and_timings": {
            "tile_size_px": 24,
            "ps1_playfield_tiles": [13, 9],
            "wait_frame_sec": 0.1,
            "hero_step_sec": 0.145,
            "npc_step_sec": 0.160,
            "default_fade_sec": 0.25,
            "stat_formula": "min(9999, max(1, clamp(growth[k] + class_mod[k], 0, 99) * level + flat[k]))",
            "stat_flat_offsets": [10, 10, 30, 0, 0, 0, 0],
            "sfx_sample_rate_formula": "44100 * 2 ** ((base_note - (center + shift / 128.0)) / 12.0)",
            "approximate_fields": ["wait_frame_sec", "hero_step_sec", "npc_step_sec", "default_fade_sec"],
            "notes": "Timing fields listed in approximate_fields are empirical approximations pending MIPS disassembly.",
        },
    }

    if out_json is not None:
        write_text_if_changed(out_json, json.dumps(tables, indent=2))
    return tables
