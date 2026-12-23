"""Extract engine opcode, overlay, audio, tileset, and formula tables from RPG3.EXE."""

from __future__ import annotations

import json
import struct
from pathlib import Path
from typing import Any, Dict, List

from converter.binary_structs import (
    BGM_TABLE_ENTRY,
    CLUT_ANIM_ENTRY,
    COMDATA_INDEX_ENTRY,
    ITEM_BREAK_RATE_TABLE,
    MONSTER_DROP_RATE_TABLE,
    OVERLAY_HEADER,
    PSX_EXE_HEADER,
    RPG3_BGM_COUNT,
    RPG3_BGM_TABLE_OFFSET,
    RPG3_BYTECODE_JUMP_TABLE_RAM,
    RPG3_BYTECODE_LEN_COUNT,
    RPG3_BYTECODE_LEN_TABLE_RAM,
    RPG3_CAM_SHIFT_TABLE_RAM,
    RPG3_COMDATA_ENTRY_COUNT,
    RPG3_COMDATA_TABLE_OFFSET,
    RPG3_ENCOUNTER_PROB_LEVELS,
    RPG3_ENCOUNTER_PROB_STEPS,
    RPG3_ENCOUNTER_PROB_TABLE_RAM,
    RPG3_EXP_STEP_AFTER_22,
    RPG3_EXP_TABLE_COUNT,
    RPG3_EXP_TABLE_RAM,
    RPG3_GLOBAL_L2_ANIM_RAM,
    RPG3_GLOBAL_L2_PASS_COUNT,
    RPG3_GLOBAL_L2_PASS_RAM,
    RPG3_MONSTER_GFX_COUNT,
    RPG3_MONSTER_GFX_TABLE_OFFSET,
    RPG3_OVERLAY_ENTRY_COUNT,
    RPG3_OVERLAY_HEADER_OFFSET,
    RPG3_OVERLAY_TABLE_OFFSET,
    RPG3_PRIMARY_ANIM_TABLE_OFFSET,
    RPG3_PRIMARY_TILESET_COUNT,
    RPG3_PRIMARY_TILESET_TABLE_OFFSET,
    RPG3_SFX_COUNT,
    RPG3_SFX_PITCH_COUNT,
    RPG3_SFX_PITCH_TABLE_OFFSET,
    RPG3_SFX_TABLE_OFFSET,
    RPG3_SOUND0_ENTRY_COUNT,
    RPG3_SOUND0_TABLE_OFFSET,
    RPG3_SUB_ANIM_COUNT,
    RPG3_SUB_ANIM_TABLE_OFFSET,
    RPG3_SUB_TILESET_COUNT,
    RPG3_SUB_TILESET_TABLE_OFFSET,
    RPG3_WALK_VEL_TABLE_RAM,
    SFX_TABLE_ENTRY,
    TILESET_RECORD,
    write_text_if_changed,
)

# 100% MIPS-verified event opcode mnemonics (`0x00..0x5B`) mapped from RPG3.EXE 0x80094278 + 0x80095268 & OVL[04].
KNOWN_EVENT_OPCODES: Dict[int, Dict[str, Any]] = {
    0x00: {"op": "END", "category": "flow"},
    0x01: {"op": "TELEPORT", "category": "map"},
    0x02: {"op": "WAIT", "category": "timing"},
    0x03: {"op": "SET_SWITCH", "category": "state"},
    0x04: {"op": "CLEAR_SWITCH", "category": "state"},
    0x05: {"op": "SET_SWITCH_RANGE", "category": "state"},
    0x06: {"op": "CLEAR_SWITCH_RANGE", "category": "state"},
    0x07: {"op": "SHIFT_SCREEN", "category": "camera"},
    0x08: {"op": "DEFAULT_SCREEN", "category": "camera"},
    0x09: {"op": "FLASH_SCREEN", "category": "fx"},
    0x0A: {"op": "SWING_SCREEN", "category": "fx"},
    0x0B: {"op": "CHANGE_COLOR_FADE", "category": "fx"},
    0x0C: {"op": "CHANGE_COLOR_INSTANT", "category": "fx"},
    0x0D: {"op": "DEFAULT_COLOR_FADE", "category": "fx"},
    0x0E: {"op": "DEFAULT_COLOR_INSTANT", "category": "fx"},
    0x0F: {"op": "CALL_EVENT", "category": "flow"},
    0x10: {"op": "MESSAGE", "category": "dialogue", "variable_len": True},
    0x11: {"op": "PLAY_BGM", "category": "audio"},
    0x12: {"op": "PLAY_SFX_DEFAULT", "category": "audio"},
    0x13: {"op": "SET_BGM_VOLUME", "category": "audio"},
    0x14: {"op": "SET_BGM_TEMPO", "category": "audio"},
    0x15: {"op": "SET_BGM_REVERB", "category": "audio"},
    0x16: {"op": "PLAY_SFX", "category": "audio"},
    0x17: {"op": "INN", "category": "menu"},
    0x18: {"op": "GAME_SYSTEM_ON", "category": "state"},
    0x19: {"op": "GAME_SYSTEM_OFF", "category": "state"},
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
    0x27: {"op": "INFLICT_POISON", "category": "status"},
    0x28: {"op": "INFLICT_PARALYSIS", "category": "status"},
    0x29: {"op": "INFLICT_PETRIFY", "category": "status"},
    0x2A: {"op": "RESTORE_STATUS", "category": "status"},
    0x2B: {"op": "LEARN_MAGIC", "category": "party"},
    0x2C: {"op": "CHANGE_SKILL", "category": "party"},
    0x2D: {"op": "ITEM_SHOP", "category": "menu"},
    0x2E: {"op": "SKILL_SHOP", "category": "menu"},
    0x2F: {"op": "TRADE_SHOP", "category": "menu"},
    0x30: {"op": "BATTLE", "category": "battle"},
    0x31: {"op": "TURN_LIMIT_BATTLE", "category": "battle"},
    0x32: {"op": "SCREEN_EFFECT", "category": "fx", "variable_len": True},
    0x33: {"op": "CHOICE_YES_NO", "category": "branch"},
    0x34: {"op": "CHOICE_WIN_LOSS", "category": "branch"},
    0x35: {"op": "CHOICE", "category": "branch", "variable_len": True},
    0x36: {"op": "CHOICE_CONT", "category": "branch", "variable_len": True},
    0x37: {"op": "RAND_BRANCH_2", "category": "branch"},
    0x38: {"op": "RAND_BRANCH_3", "category": "branch"},
    0x39: {"op": "END_BRANCH", "category": "branch"},
    0x3A: {"op": "ELSE_BRANCH", "category": "branch"},
    0x3B: {"op": "RESTORE_MAP_BGM", "category": "audio"},
    0x3C: {"op": "FADE_SCREEN", "category": "fx"},
    0x3D: {"op": "RECALL_BGM", "category": "audio"},
    0x3E: {"op": "LOOP_EVENT", "category": "flow"},
    0x3F: {"op": "SAVE_POINT", "category": "menu"},
    0x40: {"op": "PARTY_DISAPPEAR", "category": "party"},
    0x41: {"op": "PARTY_DEFAULT", "category": "party"},
    0x42: {"op": "FLASH_PARTY", "category": "fx"},
    0x43: {"op": "SET_HERO_GFX", "category": "party"},
    0x44: {"op": "PARTY_GHOST", "category": "party"},
    0x45: {"op": "ADD_PARTY", "category": "party"},
    0x46: {"op": "REMOVE_PARTY", "category": "party"},
    0x47: {"op": "SET_PARTY", "category": "party"},
    0x48: {"op": "SET_LEADER", "category": "party"},
    0x49: {"op": "SET_HERO_FACING", "category": "movement"},
    0x4A: {"op": "STEP_HERO", "category": "movement"},
    0x4B: {"op": "MOVE_PARTY_TO", "category": "movement"},
    0x4C: {"op": "GATHER_PARTY", "category": "movement"},
    0x4D: {"op": "REMOVE_EQUIP", "category": "party"},
    0x4E: {"op": "SET_EVENT_DIR", "category": "movement"},
    0x4F: {"op": "MOVE_SELF", "category": "movement"},
    0x50: {"op": "MOVE_EVENT_TO", "category": "movement"},
    0x51: {"op": "FLASH_EVENT", "category": "fx"},
    0x52: {"op": "TURN_RIGHT", "category": "movement"},
    0x53: {"op": "TURN_LEFT", "category": "movement"},
    0x54: {"op": "SET_EVENT_GFX", "category": "event"},
    0x55: {"op": "UNABLE_TO_EXECUTE", "category": "event"},
    0x56: {"op": "GAME_OVER", "category": "flow"},
    0x57: {"op": "DISPLAY_TITLE", "category": "dialogue"},
    0x58: {"op": "PROHIBIT_ESCAPE", "category": "state"},
    0x59: {"op": "NEXT_SCENARIO", "category": "flow"},
    0x5A: {"op": "ENDING", "category": "menu"},
    0x5B: {"op": "SNAPSHOT", "category": "state"},
}

STUBBED_ROM_OPCODES: Dict[int, Dict[str, Any]] = {}


def ram_to_exe_offset(exe_data: bytes, ram_addr: int) -> int:
    hdr = PSX_EXE_HEADER.parse(exe_data, 0)
    return (ram_addr - hdr["t_addr"]) + 0x800


def parse_clut_anim_record(exe_data: bytes, ram_addr: int, t_addr: int | None = None) -> List[Dict[str, int]]:
    """Parse an `RPG3.EXE` 4bpp CLUT palette-cycling animation record at `ram_addr`."""
    if len(exe_data) < PSX_EXE_HEADER.size:
        return []
    resolved_t_addr = PSX_EXE_HEADER.parse(exe_data, 0)["t_addr"] if t_addr is None else t_addr
    off = (ram_addr - resolved_t_addr) + 0x800
    if off < 0 or off + 2 > len(exe_data):
        return []
    count = exe_data[off]
    flag = exe_data[off + 1]
    if count == 0 or flag != 0:
        return []
    entries: List[Dict[str, int]] = []
    for i in range(count):
        eoff = off + 2 + i * CLUT_ANIM_ENTRY.size
        if eoff + CLUT_ANIM_ENTRY.size > len(exe_data):
            break
        entry = CLUT_ANIM_ENTRY.parse(exe_data, eoff)
        if (
            entry["num_colors"] < 2
            or entry["frame_delay"] <= 0
            or entry["start_color"] >= 16
            or entry["start_color"] + entry["num_colors"] > 16
        ):
            continue
        entries.append(entry)
    return entries


RPG3_ENDING_SCRIPT_START_RAM = 0x800986E8
RPG3_ENDING_SCRIPT_END_RAM = 0x80098E70


def extract_ending_script(exe_data: bytes) -> List[Dict[str, Any]]:
    """Decode the PS1 Task 52 ending credits script table (RPG3.EXE 0x800986E8..0x80098E70)."""
    if len(exe_data) < 0x800:
        return []
    t_addr = struct.unpack_from("<I", exe_data, 0x18)[0]
    start_off = (RPG3_ENDING_SCRIPT_START_RAM - t_addr) + 0x800
    end_off = (RPG3_ENDING_SCRIPT_END_RAM - t_addr) + 0x800
    if start_off < 0 or end_off > len(exe_data) or start_off >= end_off:
        return []
    word_count = (end_off - start_off) // 4
    words = struct.unpack_from(f"<{word_count}I", exe_data, start_off)
    out: List[Dict[str, Any]] = []
    pc = 0
    while pc < word_count:
        w = words[pc]
        if w == 0:
            out.append({"op": "end"})
            break
        if w == 1:
            out.append({"op": "clear_all"})
            pc += 1
        elif w == 2:
            out.append({"op": "clear_sub"})
            pc += 1
        elif w == 3:
            out.append({"op": "wait_hold", "frames": 240})
            pc += 1
        elif w == 4:
            out.append({"op": "wait_enter"})
            pc += 1
        elif w == 5:
            out.append({"op": "next_snapshot"})
            pc += 1
        elif w == 6:
            out.append({"op": "fade_out_snapshot"})
            pc += 1
        elif w == 7:
            if pc + 1 >= word_count:
                break
            p = words[pc + 1]
            out.append({
                "op": "set_anim",
                "in_fx": (p >> 24) & 0x0F,
                "in_frames": (p >> 16) & 0xFF,
                "out_fx": (p >> 8) & 0xFF,
                "out_frames": p & 0xFF,
            })
            pc += 2
        else:
            if pc + 1 >= word_count:
                break
            w1 = words[pc + 1]
            entry: Dict[str, Any] = {
                "op": "text",
                "y": (w >> 8) & 0xFF,
                "color": (w >> 24) & 0x0F,
            }
            if w1 == 0x09:
                entry["slot_kind"] = "game_title"
            elif 0x0A <= w1 <= 0x0D:
                entry["slot_kind"] = "credit_author"
                entry["slot_index"] = w1 - 0x0A
            elif 0x0E <= w1 <= 0x11:
                entry["slot_kind"] = "credit_role"
                entry["slot_index"] = w1 - 0x0E
            else:
                str_off = (w1 - t_addr) + 0x800
                if 0 <= str_off < len(exe_data):
                    nul = exe_data.find(b"\x00", str_off)
                    raw_s = exe_data[str_off:] if nul == -1 else exe_data[str_off:nul]
                    entry["text"] = raw_s.decode("ascii", "replace")
                else:
                    entry["text"] = ""
            out.append(entry)
            pc += 2
    return out


def extract_tile_animations(exe_data: bytes) -> Dict[str, Any]:
    """Extract MIPS-verified Primary, Sub-Tileset, and Global L2 CLUT cycling tables."""
    if len(exe_data) < PSX_EXE_HEADER.size:
        return {"primary": {}, "sub": {}, "global_l2": []}
    t_addr = PSX_EXE_HEADER.parse(exe_data, 0)["t_addr"]

    primary: Dict[str, List[Dict[str, int]]] = {}
    if len(exe_data) >= RPG3_PRIMARY_ANIM_TABLE_OFFSET + RPG3_PRIMARY_TILESET_COUNT * 4:
        for rec_id in range(RPG3_PRIMARY_TILESET_COUNT):
            ptr = struct.unpack_from("<I", exe_data, RPG3_PRIMARY_ANIM_TABLE_OFFSET + rec_id * 4)[0]
            ents = parse_clut_anim_record(exe_data, ptr, t_addr)
            if ents:
                primary[str(rec_id)] = ents

    sub: Dict[str, List[Dict[str, int]]] = {}
    if len(exe_data) >= RPG3_SUB_ANIM_TABLE_OFFSET + RPG3_SUB_ANIM_COUNT * 4:
        for sub_id in range(1, RPG3_SUB_ANIM_COUNT):
            ptr = struct.unpack_from("<I", exe_data, RPG3_SUB_ANIM_TABLE_OFFSET + sub_id * 4)[0]
            ents = parse_clut_anim_record(exe_data, ptr, t_addr)
            if ents:
                sub[str(sub_id)] = ents

    global_l2 = parse_clut_anim_record(exe_data, RPG3_GLOBAL_L2_ANIM_RAM, t_addr)
    return {"primary": primary, "sub": sub, "global_l2": global_l2}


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

    exp_off = ram_to_exe_offset(exe_data, RPG3_EXP_TABLE_RAM)
    exp_table_0_22 = list(struct.unpack_from(f"<{RPG3_EXP_TABLE_COUNT}I", exe_data, exp_off))
    enc_off = ram_to_exe_offset(exe_data, RPG3_ENCOUNTER_PROB_TABLE_RAM)
    encounter_prob_table = [
        list(exe_data[enc_off + row * RPG3_ENCOUNTER_PROB_STEPS : enc_off + (row + 1) * RPG3_ENCOUNTER_PROB_STEPS])
        for row in range(RPG3_ENCOUNTER_PROB_LEVELS)
    ]
    vel_off = ram_to_exe_offset(exe_data, RPG3_WALK_VEL_TABLE_RAM)
    walk_vel_table = [list(struct.unpack_from("<hh", exe_data, vel_off + i * 4)) for i in range(4)]
    cam_off = ram_to_exe_offset(exe_data, RPG3_CAM_SHIFT_TABLE_RAM)
    cam_shift_table = [list(struct.unpack_from("<hh", exe_data, cam_off + i * 4)) for i in range(4)]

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
        "tile_animations": extract_tile_animations(exe_data),
        "ending_script": extract_ending_script(exe_data),
        "monster_gfx_table": monster_gfx_table,
        "comdata_directory_count": len(comdata_dir),
        "sound0_directory_count": len(sound0_dir),
        "formulas_and_timings": {
            "screen_width": 312,
            "screen_height": 224,
            "display_width": 320,
            "display_height": 240,
            "draw_rect_px": [4, 8, 312, 224],
            "tile_size_px": 24,
            "ps1_playfield_tiles": [13, 9],
            "teleport_transitions": ["Black", "White", "Black Melt", "White Melt", "Black Shimmer", "White Shimmer"],
            "walk_frame_cycle": [1, 0, 1, 2],
            "wait_frame_sec": 0.1,
            "color_fade_frames": 80,
            "color_fade_sec": 80.0 / 60.0,
            "title_fade_frames": 60,
            "title_fade_sec": 1.0,
            "teleport_fade_frames": 80,
            "teleport_fade_sec": 40.0 / 60.0,
            "swing_screen_frames": 16,
            "swing_screen_sec": 16.0 / 60.0,
            "swing_screen_range_px": [-3, 4],
            "event_step_frames": 12,
            "event_step_sec": 0.2,
            "hero_step_sec": 0.2,
            "npc_step_sec": 0.2,
            "npc_fast_step_sec": 0.125,
            "default_fade_sec": 1.0,
            "walk_vel_table": walk_vel_table,
            "cam_shift_table": cam_shift_table,
            "camera_shift_px_per_frame": 2,
            "camera_shift_sec_per_tile": 0.2,
            "gas_effect_frames": 180,
            "exp_table_0_22": exp_table_0_22,
            "exp_step_after_22": RPG3_EXP_STEP_AFTER_22,
            "encounter_prob_table": encounter_prob_table,
            "drop_rate_table": list(MONSTER_DROP_RATE_TABLE),
            "break_rate_table": list(ITEM_BREAK_RATE_TABLE),
            "magic_class_multiplier_pct": {"same": 25, "strong": 150, "weak": 50, "none": 100},
            "stat_formula": "min(9999, max(1, clamp(growth[k] + class_mod[k], 0, 99) * level + flat[k]))",
            "stat_flat_offsets": [10, 10, 30, 0, 0, 0, 0],
            "sfx_sample_rate_formula": "44100 * 2 ** (((base_note - center) + shift / 128.0) / 12.0)",
            "approximate_fields": [],
            "notes": "Wait, EXP curve, encounter probability table, walk/event step velocity (2 px/f @ 60fps) and [1,0,1,2] frame cycle (0x80094314), title/teleport fades & transitions (0x80094EB8), color fade, screen swing, 312x224 DrawEnv (0x80017C6C) inside 320x240 DispEnv, CLUT tile animations, drops, and battle formulas are MIPS-verified from RPG3.EXE / OVL[15].",
        },
    }

    if out_json is not None:
        write_text_if_changed(out_json, json.dumps(tables, indent=2))
    return tables
