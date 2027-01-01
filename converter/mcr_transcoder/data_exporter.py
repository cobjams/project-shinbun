"""Parse RMSYS* and RMSCE* saves into deterministic JSON data + opcode audit logs."""

from __future__ import annotations

import collections
import json
import struct
from pathlib import Path
from typing import Any, Dict, Iterable, List, Optional, Tuple

from converter.binary_structs import (
    ITEM_BREAK_RATE_TABLE,
    MAGIC_VERB_TEMPLATES,
    MONSTER_DROP_RATE_TABLE,
    MONSTER_GFX_ATTACK_SUBTYPE_TABLE,
    OFFICIAL_TERMINOLOGY_DEFAULTS,
    OFFICIAL_TERMINOLOGY_KEYS,
    PSX_EXE_HEADER,
    RMSCE_OFFSETS,
    RMSYS_OFFSETS,
    RPG3_BYTECODE_JUMP_TABLE_RAM,
    RPG3_BYTECODE_LEN_COUNT,
    RPG3_BYTECODE_LEN_TABLE_RAM,
    RPG3_ENCOUNTER_PROB_LEVELS,
    RPG3_ENCOUNTER_PROB_STEPS,
    RPG3_ENCOUNTER_PROB_TABLE_RAM,
    RPG3_EXP_STEP_AFTER_22,
    RPG3_EXP_TABLE_COUNT,
    RPG3_EXP_TABLE_RAM,
    RPG3_GLOBAL_L2_PASS_COUNT,
    RPG3_GLOBAL_L2_PASS_RAM,
    RmSysLayout,
    clean_ascii,
    parse_encounter_zones_section,
    parse_rmsce_header,
    parse_rmsys_layout,
    write_text_if_changed,
)
from converter.mcr_transcoder.mcr_reader import (
    catalog_mcr_cards,
    decompress_save_slot,
    select_game_pair,
)
from converter.rom_extractor.comdata_extractor import get_comdata_entry
from converter.rom_extractor.exe_tables import (
    KNOWN_EVENT_OPCODES,
    STUBBED_ROM_OPCODES,
    extract_ending_script,
)

CHANGE_STAT_FIELDS = {
    0x1D: "str",
    0x1E: "def",
    0x1F: "sta",
    0x20: "int",
    0x21: "agi",
    0x22: "luck",
    0x23: "mdef",
}

SCREEN_EFFECT_NAMES: Tuple[str, ...] = (
    "Explosion",
    "Multi Explosions",
    "Big Explosion",
    "Light",
    "Light Ball",
    "Spotlight",
    "Skeleton",
    "Bird",
    "Warp",
    "Lightning",
    "Gas",
    "Dragon",
)

TELEPORT_TRANSITION_NAMES: Tuple[str, ...] = (
    "Black",
    "White",
    "Black Melt",
    "White Melt",
    "Black Shimmer",
    "White Shimmer",
)

MAGIC_EFFECT_NAMES: Dict[int, str] = {
    0: "none",
    1: "damage",
    2: "hp_heal",
    3: "cure_poison",
    4: "cure_silence",
    5: "cure_confuse",
    6: "cure_sleep",
    7: "cure_paralyze",
    8: "cure_petrify",
    9: "cure_curse",
    10: "revive",
    11: "cure_all",
    12: "atk_down",
    13: "def_down",
    14: "agi_down",
    15: "inflict_poison",
    16: "inflict_silence",
    17: "inflict_confuse",
    18: "inflict_sleep",
    19: "inflict_paralyze",
    20: "inflict_petrify",
    21: "inflict_death",
    22: "atk_up",
    23: "def_up",
    24: "agi_up",
    25: "hp_drain",
    26: "magic_reflect",
    27: "magic_resist",
    28: "magic_half_res",
    29: "phys_half_res",
    30: "scan",
    31: "escape",
    32: "teleport",
    33: "escape_dungeon",
    34: "encounter_down",
    35: "check_item",
    36: "mp_restore",
}

MAGIC_SIZE_PCT_TABLE: Tuple[int, ...] = (800, 400, 200, 100, 50)
MAGIC_MOTION_DURATION_FRAMES: Dict[int, int] = {
    0: 20,
    1: 24,
    2: 24,
    3: 24,
    4: 24,
    5: 24,
    6: 1,
    7: 2,
    8: 3,
    9: 4,
    10: 5,
    11: 15,
}


def is_treasure_event_flags(eflags: int) -> bool:
    """RPG3.EXE 0x8001B71C: placed event is a Treasure Box iff (eflags & 7) == 2."""
    return (int(eflags) & 7) == 2


def decode_magic_stage(stage_bytes: bytes) -> Dict[str, Any]:
    """Decode one 7-byte PS1 RPG Maker magic animation stage (RPG3.EXE 0x80065D70..0x80068314)."""
    b = list(stage_bytes[:7]) + [0] * max(0, 7 - len(stage_bytes))
    sfx_id = int(b[0])
    arrange = int(b[1])
    pattern_raw = int(b[2])
    size_b = int(b[3])
    pos_b = int(b[4])
    motion_fade_b = int(b[5])
    rot_b = int(b[6])

    arrange_mode = arrange & 0x07
    pattern_id = pattern_raw & 0x3F
    start_size_idx = min(len(MAGIC_SIZE_PCT_TABLE) - 1, size_b & 0x07)
    end_size_idx = min(len(MAGIC_SIZE_PCT_TABLE) - 1, (size_b >> 3) & 0x07)
    start_pos = pos_b & 0x0F
    end_pos = (pos_b >> 4) & 0x0F
    motion_mode = motion_fade_b & 0x0F
    fade_mode = (motion_fade_b >> 4) & 0x07
    rotate_mode = rot_b & 0x07
    duration_frames = MAGIC_MOTION_DURATION_FRAMES.get(motion_mode, 20)

    return {
        "sfx_id": sfx_id,
        "arrange": arrange,
        "pattern_id": pattern_id,
        "move_mode": size_b,
        "size_byte": pos_b,
        "pos_byte": motion_fade_b,
        "rot_shake": rot_b,
        "arrange_mode": arrange_mode,
        "start_size_pct": MAGIC_SIZE_PCT_TABLE[start_size_idx],
        "end_size_pct": MAGIC_SIZE_PCT_TABLE[end_size_idx],
        "start_pos": start_pos,
        "end_pos": end_pos,
        "motion_mode": motion_mode,
        "fade_mode": fade_mode,
        "rotate_mode": rotate_mode,
        "duration_frames": duration_frames,
        "raw_bytes": b[:7],
    }


ENGINE_APPROXIMATIONS: Tuple[Tuple[str, str, str], ...] = ()


def find_primary_saves(
    mcr_paths: Iterable[Path],
    game_name: Optional[str] = None,
    slot: Optional[str] = None,
) -> Tuple[bytes, bytes]:
    """Locate and pair active `RMSYS*` and `RMSCE*` decompressed payloads across `.mcr` cards."""
    catalog = catalog_mcr_cards(mcr_paths)
    pair = select_game_pair(catalog["pairs"], game_name=game_name, slot=slot)
    return decompress_save_slot(pair.sys_info), decompress_save_slot(pair.sce_info)


def decode_page_conditions(cond_bytes: bytes, items_by_id: Dict[int, Any], heroes_by_id: Dict[int, Any]) -> List[Dict[str, Any]]:
    """Decode RMSCE page conditions (12 condition modes verified against RPG3.EXE 0x8001B7E0)."""
    conds: List[Dict[str, Any]] = []
    i = 0
    n = len(cond_bytes)
    while i < n:
        hi = cond_bytes[i]
        kind_nibble = hi & 0xF0
        if kind_nibble in (0x60, 0x70):
            if i + 2 >= n:
                break
            amount = ((hi & 0x0F) << 16) | (cond_bytes[i + 1] << 8) | cond_bytes[i + 2]
            if kind_nibble == 0x60:
                conds.append({"type": "gold_gte", "amount": amount, "desc": f"Gold >= {amount}"})
            else:
                conds.append({"type": "gold_lt", "amount": amount, "desc": f"Gold < {amount}"})
            i += 3
            continue

        if kind_nibble in (0x80, 0x90, 0xA0, 0xB0):
            low_val = hi & 0x0F
            if kind_nibble == 0x80:
                conds.append({"type": "party_size_eq", "count": low_val, "desc": f"Party Size == {low_val}"})
            elif kind_nibble == 0x90:
                conds.append({"type": "party_size_ne", "count": low_val, "desc": f"Party Size != {low_val}"})
            elif kind_nibble == 0xA0:
                conds.append({"type": "system_flag_on", "flag": low_val, "desc": f"System Flag[{low_val}] is ON"})
            else:
                conds.append({"type": "system_flag_off", "flag": low_val, "desc": f"System Flag[{low_val}] is OFF"})
            i += 1
            continue

        if i + 1 >= n:
            break
        lo = cond_bytes[i + 1]
        val = ((hi & 0x0F) << 8) | lo
        if kind_nibble == 0x00:
            conds.append({"type": "switch_on", "switch_id": val, "desc": f"Switch[{val:03d}] is ON"})
        elif kind_nibble == 0x10:
            conds.append({"type": "switch_off", "switch_id": val, "desc": f"Switch[{val:03d}] is OFF"})
        elif kind_nibble == 0x20:
            hname = heroes_by_id.get(lo, {}).get("name", f"Hero#{lo}")
            conds.append({"type": "hero_in_party", "hero_id": lo, "desc": f"{hname} in party"})
        elif kind_nibble == 0x30:
            hname = heroes_by_id.get(lo, {}).get("name", f"Hero#{lo}")
            conds.append({"type": "hero_not_in_party", "hero_id": lo, "desc": f"{hname} NOT in party"})
        elif kind_nibble == 0x40:
            iname = items_by_id.get(lo, {}).get("name", f"Item#{lo}")
            conds.append({"type": "has_item", "item_id": lo, "desc": f"Has Item '{iname}' (0x{lo:02X})"})
        elif kind_nibble == 0x50:
            iname = items_by_id.get(lo, {}).get("name", f"Item#{lo}")
            conds.append({"type": "not_has_item", "item_id": lo, "desc": f"No Item '{iname}' (0x{lo:02X})"})
        else:
            conds.append({"type": f"cond_0x{hi:02X}", "value": lo, "raw": [hi, lo], "desc": f"Cond(0x{hi:02X}, 0x{lo:02X})"})
        i += 2
    return conds


def resolve_sprite_byte(b2: int, spr_manifest: Dict[str, Any], pal_var: int = 0) -> Tuple[str, int, Optional[str]]:
    if b2 == 0x80:
        return "none", 0, None
    if b2 > 0x80:
        cid = b2 - 0x80
        if cid >= 0x45 and str(cid) in spr_manifest.get("custom_characters", {}):
            return "custom_char", cid, spr_manifest["custom_characters"][str(cid)]["file"]
        binfo = spr_manifest.get("builtin_characters", {}).get(str(cid), {})
        vfiles = binfo.get("variant_files")
        if vfiles and 0 <= (pal_var & 3) < len(vfiles):
            return "builtin_char", cid, vfiles[pal_var & 3]
        return "builtin_char", cid, binfo.get("file")
    oinfo = spr_manifest.get("map_objects", {}).get(str(b2), {})
    vfiles = oinfo.get("variant_files")
    if vfiles and 0 <= (pal_var & 3) < len(vfiles):
        return "map_object", b2, vfiles[pal_var & 3]
    return "map_object", b2, oinfo.get("file")


def disassemble_bytecode(
    code: bytes,
    len_tbl: List[int],
    items_by_id: Dict[int, Any],
    magics_by_id: Dict[int, Any],
    heroes_by_id: Dict[int, Any],
    monsters_by_id: Dict[int, Any],
    map_names: Dict[int, str],
    spr_manifest: Dict[str, Any],
    unhandled_hits: Optional[List[Dict[str, Any]]] = None,
    classes_by_id: Optional[Dict[int, Any]] = None,
) -> Tuple[List[Dict[str, Any]], List[str]]:
    cmds: List[Dict[str, Any]] = []
    dialogues: List[str] = []
    n = len(code)
    i = 0

    def read_cstring(pos: int) -> Tuple[str, int]:
        chars: List[str] = []
        while pos < n and code[pos] != 0x00:
            b = code[pos]
            if b == 0xA6:
                chars.append("\u201c")
            elif 32 <= b < 127:
                chars.append(chr(b))
            pos += 1
        if pos < n and code[pos] == 0x00:
            pos += 1
        return "".join(chars), pos

    while i < n:
        op = code[i]
        start = i

        if op == 0x10 and i + 2 < n:
            style, nlines = code[i + 1], code[i + 2]
            pos = i + 3
            lines: List[str] = []
            for _ in range(nlines):
                if pos >= n:
                    break
                line, pos = read_cstring(pos)
                lines.append(line)
            text = "\n".join(lines)
            if any(len(ln.strip()) > 0 for ln in lines):
                dialogues.append(text)
            cmds.append({"offset": start, "op": "MESSAGE", "opcode": 0x10, "style": style, "lines": lines, "text": text})
            i = pos
            continue

        if op in (0x35, 0x36) and i + 1 < n:
            cnt = code[i + 1]
            pos = i + 2
            choices: List[str] = []
            for _ in range(cnt):
                if pos >= n:
                    break
                ch_str, pos = read_cstring(pos)
                choices.append(ch_str)
            cmds.append({"offset": start, "op": "CHOICE" if op == 0x35 else "CHOICE_CONT", "opcode": op, "choices": choices})
            i = pos
            continue

        if op == 0x32 and i + 1 < n:
            sub = code[i + 1]
            if sub == 4:
                nxt = min(n, i + 5)
            elif sub in (7, 10):
                nxt = min(n, i + 3)
            else:
                nxt = min(n, i + 4)
            fx_args = list(code[i + 2 : nxt])
            cmds.append({
                "offset": start,
                "op": "SCREEN_EFFECT",
                "opcode": 0x32,
                "sub": sub,
                "effect_name": SCREEN_EFFECT_NAMES[sub] if 0 <= sub < len(SCREEN_EFFECT_NAMES) else f"Effect#{sub}",
                "sfx_id": fx_args[0] if len(fx_args) >= 1 else 0,
                "target": fx_args[1] if len(fx_args) >= 2 else 0,
                "target2": fx_args[2] if len(fx_args) >= 3 else 0,
                "args": fx_args,
            })
            i = nxt
            continue

        step = len_tbl[op] if op < len(len_tbl) and len_tbl[op] > 0 else 1
        nxt = min(n, i + step)
        args = list(code[i + 1 : nxt])

        if op == 0x00:
            cmds.append({"offset": start, "op": "END", "opcode": 0x00})
        elif op == 0x01 and len(args) == 5:
            tdir = args[0]
            tname = TELEPORT_TRANSITION_NAMES[tdir] if 0 <= tdir < len(TELEPORT_TRANSITION_NAMES) else f"Transition#{tdir}"
            raw_map = args[1] | (args[2] << 8)
            is_field = bool(raw_map & 0x8000)
            if is_field:
                field_id = raw_map & 0x7FFF
                town_idx = args[3]
                cmds.append({
                    "offset": start,
                    "op": "TELEPORT",
                    "opcode": 0x01,
                    "is_field": True,
                    "field_id": field_id,
                    "town_idx": town_idx,
                    "dir": tdir,
                    "transition": tdir,
                    "transition_name": tname,
                    "map_id": 0,
                    "x": 0,
                    "y": 0,
                })
            else:
                cmds.append({
                    "offset": start,
                    "op": "TELEPORT",
                    "opcode": 0x01,
                    "is_field": False,
                    "dir": tdir,
                    "transition": tdir,
                    "transition_name": tname,
                    "map_id": raw_map,
                    "map_name": map_names.get(raw_map, f"Map#{raw_map}"),
                    "x": args[3],
                    "y": args[4],
                })
        elif op == 0x02 and len(args) >= 1:
            cmds.append({"offset": start, "op": "WAIT", "opcode": 0x02, "frames": args[0]})
        elif op in (0x03, 0x04) and len(args) >= 2:
            sw = args[0] | (args[1] << 8)
            cmds.append({
                "offset": start,
                "op": "SET_SWITCH" if op == 0x03 else "CLEAR_SWITCH",
                "opcode": op,
                "switch_id": sw,
                "value": 1 if op == 0x03 else 0,
            })
        elif op in (0x05, 0x06) and len(args) >= 4:
            sw_s = args[0] | (args[1] << 8)
            sw_e = args[2] | (args[3] << 8)
            cmds.append({
                "offset": start,
                "op": "SET_SWITCH_RANGE" if op == 0x05 else "CLEAR_SWITCH_RANGE",
                "opcode": op,
                "start_id": sw_s,
                "end_id": sw_e,
                "value": 1 if op == 0x05 else 0,
            })
        elif op == 0x07 and len(args) >= 2:
            cmds.append({"offset": start, "op": "SHIFT_SCREEN", "opcode": 0x07, "dir": args[0], "spaces": args[1]})
        elif op == 0x08:
            cmds.append({"offset": start, "op": "DEFAULT_SCREEN", "opcode": 0x08})
        elif op == 0x09:
            cmds.append({"offset": start, "op": "FLASH_SCREEN", "opcode": 0x09})
        elif op == 0x0A:
            cmds.append({"offset": start, "op": "SWING_SCREEN", "opcode": 0x0A})
        elif op in (0x0B, 0x0C) and len(args) >= 4:
            cmds.append({
                "offset": start,
                "op": "CHANGE_COLOR_FADE" if op == 0x0B else "CHANGE_COLOR_INSTANT",
                "opcode": op,
                "target_mask": args[0],
                "r": args[1],
                "g": args[2],
                "b": args[3],
            })
        elif op in (0x0D, 0x0E):
            cmds.append({
                "offset": start,
                "op": "DEFAULT_COLOR_FADE" if op == 0x0D else "DEFAULT_COLOR_INSTANT",
                "opcode": op,
            })
        elif op == 0x0F and len(args) >= 2:
            cmds.append({"offset": start, "op": "CALL_EVENT", "opcode": 0x0F, "event_id": args[0], "page_num": args[1]})
        elif op == 0x11 and len(args) >= 1:
            cmds.append({"offset": start, "op": "PLAY_BGM", "opcode": 0x11, "bgm_id": args[0]})
        elif op == 0x12 and len(args) >= 1:
            cmds.append({"offset": start, "op": "PLAY_SFX_DEFAULT", "opcode": 0x12, "sfx_id": args[0]})
        elif op == 0x13 and len(args) >= 1:
            cmds.append({"offset": start, "op": "SET_BGM_VOLUME", "opcode": 0x13, "level": args[0], "track_id": args[0]})
        elif op == 0x14 and len(args) >= 1:
            cmds.append({"offset": start, "op": "SET_BGM_TEMPO", "opcode": 0x14, "tempo_idx": args[0], "arg": args[0]})
        elif op == 0x15 and len(args) >= 2:
            cmds.append({
                "offset": start, "op": "SET_BGM_REVERB", "opcode": 0x15,
                "reverb_type": args[0], "reverb_depth": args[1], "tempo": args[0], "reverb": args[1],
            })
        elif op == 0x16 and len(args) >= 2:
            cmds.append({"offset": start, "op": "PLAY_SFX", "opcode": 0x16, "sfx_id": args[0], "pitch_idx": args[1], "param": args[1]})
        elif op == 0x17 and len(args) >= 2:
            cost = struct.unpack_from("<H", bytes(args[:2]), 0)[0]
            cmds.append({"offset": start, "op": "INN", "opcode": 0x17, "cost": cost})
        elif op in (0x18, 0x19) and len(args) >= 1:
            cmds.append({
                "offset": start,
                "op": "GAME_SYSTEM_ON" if op == 0x18 else "GAME_SYSTEM_OFF",
                "opcode": op,
                "flag": args[0],
            })
        elif op in (0x1A, 0x1B) and len(args) >= 1:
            iid = args[0]
            cmds.append({
                "offset": start, "op": "GIVE_ITEM" if op == 0x1A else "TAKE_ITEM",
                "opcode": op, "item_id": iid, "item_name": items_by_id.get(iid, {}).get("name", f"Item#{iid}"),
            })
        elif op == 0x1C and len(args) >= 3:
            amt = args[0] | (args[1] << 8) | (args[2] << 16)
            if amt & 0x800000:
                amt -= 0x1000000
            cmds.append({"offset": start, "op": "CHANGE_GOLD", "opcode": 0x1C, "amount": amt})
        elif op in CHANGE_STAT_FIELDS and len(args) >= 3:
            amt = struct.unpack_from("<h", bytes(args[1:3]), 0)[0]
            cmds.append({
                "offset": start, "op": "CHANGE_STAT", "opcode": op,
                "hero_id": args[0], "stat": CHANGE_STAT_FIELDS[op], "amount": amt,
            })
        elif op in (0x24, 0x25) and len(args) >= 2:
            amt = struct.unpack_from("<h", bytes(args[:2]), 0)[0]
            cmds.append({"offset": start, "op": "CHANGE_HP" if op == 0x24 else "CHANGE_MP", "opcode": op, "amount": amt})
        elif op == 0x26 and len(args) >= 3:
            amt = args[0] | (args[1] << 8) | (args[2] << 16)
            cmds.append({"offset": start, "op": "GIVE_EXP", "opcode": 0x26, "amount": amt})
        elif op == 0x27:
            cmds.append({"offset": start, "op": "INFLICT_POISON", "opcode": 0x27, "status": "poison", "status_mask": 0x01})
        elif op == 0x28:
            cmds.append({"offset": start, "op": "INFLICT_PARALYSIS", "opcode": 0x28, "status": "paralyze", "status_mask": 0x02})
        elif op == 0x29:
            cmds.append({"offset": start, "op": "INFLICT_PETRIFY", "opcode": 0x29, "status": "petrify", "status_mask": 0x04})
        elif op == 0x2A:
            cmds.append({"offset": start, "op": "RESTORE_STATUS", "opcode": 0x2A})
        elif op == 0x2B and len(args) >= 2:
            hid, mid = args[0], args[1]
            cmds.append({
                "offset": start,
                "op": "LEARN_MAGIC",
                "opcode": 0x2B,
                "hero_id": hid,
                "hero_name": heroes_by_id.get(hid, {}).get("name", f"Hero#{hid}"),
                "magic_id": mid,
                "magic_name": magics_by_id.get(mid, {}).get("name", f"Magic#{mid}"),
            })
        elif op == 0x2C and len(args) >= 2:
            hid, clid = args[0], args[1]
            cmds.append({
                "offset": start,
                "op": "CHANGE_SKILL",
                "opcode": 0x2C,
                "hero_id": hid,
                "hero_name": heroes_by_id.get(hid, {}).get("name", f"Hero#{hid}"),
                "skill_id": clid,
                "skill_name": (classes_by_id or {}).get(clid, {}).get("name", f"Skill#{clid}"),
            })
        elif op == 0x2D and len(args) >= 8:
            shop_ids = [x for x in args[:8] if x > 0]
            cmds.append({
                "offset": start, "op": "ITEM_SHOP", "opcode": 0x2D,
                "item_ids": shop_ids,
                "item_names": [items_by_id.get(x, {}).get("name", f"Item#{x}") for x in shop_ids],
            })
        elif op == 0x2E and len(args) >= 8:
            skill_ids = [x for x in args[:8] if x > 0]
            cmds.append({
                "offset": start, "op": "SKILL_SHOP", "opcode": 0x2E,
                "skill_ids": skill_ids,
                "skill_names": [(classes_by_id or {}).get(x, {}).get("name", f"Skill#{x}") for x in skill_ids],
            })
        elif op == 0x2F and len(args) >= 8:
            trade_ids = [x for x in args[:8] if x > 0]
            cmds.append({
                "offset": start, "op": "TRADE_SHOP", "opcode": 0x2F,
                "item_ids": trade_ids,
                "item_names": [items_by_id.get(x, {}).get("name", f"Item#{x}") for x in trade_ids],
            })
        elif op in (0x30, 0x31) and len(args) >= 7:
            battle_bgm_id = args[0]
            mids = [x for x in args[1:7] if x > 0]
            turn_limit = args[7] if (op == 0x31 and len(args) >= 8) else 0
            cmds.append({
                "offset": start,
                "op": "BATTLE" if op == 0x30 else "TURN_LIMIT_BATTLE",
                "opcode": op,
                "battle_bgm_id": battle_bgm_id,
                "monster_ids": mids,
                "monster_names": [monsters_by_id.get(m, {}).get("name", f"Monster#{m}") for m in mids],
                "turn_limit": turn_limit,
                "is_event_battle": True,
            })
        elif op == 0x33:
            cmds.append({"offset": start, "op": "CHOICE_YES_NO", "opcode": 0x33})
        elif op == 0x34:
            cmds.append({"offset": start, "op": "CHOICE_WIN_LOSS", "opcode": 0x34})
        elif op == 0x37 and len(args) >= 1:
            cmds.append({"offset": start, "op": "RAND_BRANCH_2", "opcode": 0x37, "chance": args[0]})
        elif op == 0x38 and len(args) >= 2:
            cmds.append({"offset": start, "op": "RAND_BRANCH_3", "opcode": 0x38, "chance1": args[0], "chance2": args[1]})
        elif op == 0x39:
            cmds.append({"offset": start, "op": "END_BRANCH", "opcode": 0x39})
        elif op == 0x3A:
            cmds.append({"offset": start, "op": "ELSE_BRANCH", "opcode": 0x3A})
        elif op == 0x3B:
            cmds.append({"offset": start, "op": "RESTORE_MAP_BGM", "opcode": 0x3B})
        elif op == 0x3C:
            cmds.append({"offset": start, "op": "FADE_SCREEN", "opcode": 0x3C})
        elif op == 0x3D:
            cmds.append({"offset": start, "op": "RECALL_BGM", "opcode": 0x3D})
        elif op == 0x3E:
            cmds.append({"offset": start, "op": "LOOP_EVENT", "opcode": 0x3E})
        elif op == 0x3F:
            cmds.append({"offset": start, "op": "SAVE_POINT", "opcode": 0x3F})
        elif op == 0x40:
            cmds.append({"offset": start, "op": "PARTY_DISAPPEAR", "opcode": 0x40})
        elif op == 0x41:
            cmds.append({"offset": start, "op": "PARTY_DEFAULT", "opcode": 0x41})
        elif op == 0x42 and len(args) >= 1:
            cmds.append({"offset": start, "op": "FLASH_PARTY", "opcode": 0x42, "duration_tenths": args[0]})
        elif op == 0x43 and len(args) >= 3:
            cmds.append({"offset": start, "op": "SET_HERO_GFX", "opcode": 0x43, "hero_id": args[0], "gfx_id": args[1], "pal_var": args[2]})
        elif op == 0x44:
            cmds.append({"offset": start, "op": "PARTY_GHOST", "opcode": 0x44})
        elif op in (0x45, 0x46) and len(args) >= 1:
            hid = args[0]
            cmds.append({
                "offset": start, "op": "ADD_PARTY" if op == 0x45 else "REMOVE_PARTY", "opcode": op,
                "hero_id": hid, "hero_name": heroes_by_id.get(hid, {}).get("name", f"Hero#{hid}"),
            })
        elif op == 0x47 and len(args) >= 4:
            cmds.append({"offset": start, "op": "SET_PARTY", "opcode": 0x47, "hero_ids": [x for x in args[:4] if x > 0]})
        elif op == 0x48 and len(args) >= 1:
            cmds.append({"offset": start, "op": "SET_LEADER", "opcode": 0x48, "hero_id": args[0]})
        elif op == 0x49 and len(args) >= 1:
            cmds.append({"offset": start, "op": "SET_HERO_FACING", "opcode": 0x49, "facing": args[0]})
        elif op == 0x4A and len(args) >= 2:
            cmds.append({"offset": start, "op": "STEP_HERO", "opcode": 0x4A, "dir": args[0], "steps": args[1]})
        elif op == 0x4B and len(args) >= 2:
            cmds.append({"offset": start, "op": "MOVE_PARTY_TO", "opcode": 0x4B, "x": args[0], "y": args[1]})
        elif op == 0x4C:
            cmds.append({"offset": start, "op": "GATHER_PARTY", "opcode": 0x4C})
        elif op == 0x4D and len(args) >= 1:
            hid = args[0]
            cmds.append({
                "offset": start, "op": "REMOVE_EQUIP", "opcode": 0x4D,
                "hero_id": hid, "hero_name": heroes_by_id.get(hid, {}).get("name", f"Hero#{hid}"),
            })
        elif op == 0x4E and len(args) >= 1:
            cmds.append({"offset": start, "op": "SET_EVENT_DIR", "opcode": 0x4E, "dir": args[0]})
        elif op == 0x4F and len(args) >= 3:
            cmds.append({"offset": start, "op": "MOVE_SELF", "opcode": 0x4F, "dir": args[0], "steps": args[1], "speed": args[2]})
        elif op == 0x50 and len(args) >= 3:
            cmds.append({"offset": start, "op": "MOVE_EVENT_TO", "opcode": 0x50, "x": args[0], "y": args[1], "speed": args[2]})
        elif op == 0x51 and len(args) >= 1:
            cmds.append({"offset": start, "op": "FLASH_EVENT", "opcode": 0x51, "frames": args[0]})
        elif op == 0x52:
            cmds.append({"offset": start, "op": "TURN_RIGHT", "opcode": 0x52})
        elif op == 0x53:
            cmds.append({"offset": start, "op": "TURN_LEFT", "opcode": 0x53})
        elif op == 0x54 and len(args) >= 2:
            pal_var = args[1] & 3
            stype, sid, sfile = resolve_sprite_byte(args[0], spr_manifest, pal_var)
            cmds.append({
                "offset": start, "op": "SET_EVENT_GFX", "opcode": 0x54,
                "gfx_byte": args[0], "facing": args[1], "pal": pal_var,
                "sprite_type": stype, "sprite_id": sid, "sprite_file": sfile,
            })
        elif op == 0x55:
            cmds.append({"offset": start, "op": "UNABLE_TO_EXECUTE", "opcode": 0x55})
        elif op == 0x56:
            cmds.append({"offset": start, "op": "GAME_OVER", "opcode": 0x56})
        elif op == 0x57:
            cmds.append({"offset": start, "op": "DISPLAY_TITLE", "opcode": 0x57})
        elif op == 0x58:
            cmds.append({"offset": start, "op": "PROHIBIT_ESCAPE", "opcode": 0x58})
        elif op == 0x59 and len(args) >= 1:
            scenario_name = clean_ascii(bytes(args[:18]))
            cmds.append({"offset": start, "op": "NEXT_SCENARIO", "opcode": 0x59, "scenario_name": scenario_name})
        elif op == 0x5A and len(args) >= 1:
            cmds.append({"offset": start, "op": "ENDING", "opcode": 0x5A, "bgm_id": args[0]})
        elif op == 0x5B:
            cmds.append({"offset": start, "op": "SNAPSHOT", "opcode": 0x5B})
        else:
            cmds.append({"offset": start, "op": f"OP_0x{op:02X}", "opcode": op, "args": args, "unhandled": True})
            if unhandled_hits is not None:
                unhandled_hits.append({"opcode": op, "offset": start, "args": args})

        i = nxt

    stack: List[Dict[str, Any]] = []
    for idx, cmd in enumerate(cmds):
        op = cmd["opcode"]
        if op in (0x33, 0x34, 0x35, 0x37):
            stack.append({"cmd_idx": idx, "need_3a": False, "seps": []})
        elif op in (0x36, 0x38):
            stack.append({"cmd_idx": idx, "need_3a": True, "seps": []})
        elif op == 0x39 and stack:
            top = stack[-1]
            top["seps"].append(idx)
            if not top["need_3a"]:
                cmds[top["cmd_idx"]]["branch_indices"] = [top["cmd_idx"] + 1, idx + 1]
                stack.pop()
            elif len(top["seps"]) >= 2:
                cmds[top["cmd_idx"]]["branch_indices"] = [top["cmd_idx"] + 1, top["seps"][0] + 1, idx + 1]
                stack.pop()
        elif op == 0x3A:
            while stack and not stack[-1]["need_3a"]:
                unclosed = stack.pop()
                cmds[unclosed["cmd_idx"]]["branch_indices"] = [unclosed["cmd_idx"] + 1, idx]
            if stack and stack[-1]["need_3a"]:
                top = stack.pop()
                sep0 = top["seps"][0] + 1 if top["seps"] else idx + 1
                cmds[top["cmd_idx"]]["branch_indices"] = [top["cmd_idx"] + 1, sep0, idx + 1]

    while stack:
        unclosed = stack.pop()
        bi = [unclosed["cmd_idx"] + 1] + [s + 1 for s in unclosed["seps"]]
        need = 3 if unclosed["need_3a"] else 2
        while len(bi) < need:
            bi.append(len(cmds))
        cmds[unclosed["cmd_idx"]]["branch_indices"] = bi[:need]

    return cmds, dialogues


def write_unhandled_opcodes_audit(
    audit_path: Path,
    exe_data: bytes,
    scenario_op_counts: collections.Counter,
    unhandled_hits: List[Dict[str, Any]],
) -> None:
    t_addr = PSX_EXE_HEADER.parse(exe_data, 0)["t_addr"]
    len_off = (RPG3_BYTECODE_LEN_TABLE_RAM - t_addr) + 0x800
    jmp_off = (RPG3_BYTECODE_JUMP_TABLE_RAM - t_addr) + 0x800
    lengths = list(exe_data[len_off : len_off + RPG3_BYTECODE_LEN_COUNT])
    jumps = list(struct.unpack_from(f"<{RPG3_BYTECODE_LEN_COUNT}I", exe_data, jmp_off))

    unmapped_in_rom = [
        op
        for op in range(RPG3_BYTECODE_LEN_COUNT)
        if op not in KNOWN_EVENT_OPCODES and op not in STUBBED_ROM_OPCODES
    ]
    stubbed_in_rom = [op for op in range(RPG3_BYTECODE_LEN_COUNT) if op in STUBBED_ROM_OPCODES]
    truly_unhandled_hits = [h for h in unhandled_hits if not h.get("stubbed")]
    stubbed_scenario_hits = [h for h in unhandled_hits if h.get("stubbed")]
    lines: List[str] = [
        "# Unhandled Opcodes & Unmapped Data Audit Log",
        "",
        "Per `AGENTS.md` Rule 3 (\"Zero Silent Failures\"), every unmapped event opcode, audio command,",
        "or ROM data block encountered during ROM extraction or `.mcr` transcoding is audited below and",
        "emitted as `# TODO [UNHANDLED OPCODE: 0xXX]` in generated GDScript.",
        "",
        "## 1. Active `.mcr` Scenario Opcode Audit",
        "",
        f"- **Total Bytecode Instructions Parsed**: `{sum(scenario_op_counts.values()):,}`",
        f"- **Distinct Mapped Opcodes Used**: `{len(scenario_op_counts)}`",
        f"- **Unhandled Opcodes Encountered in Active Scenario**: `{len(truly_unhandled_hits)}`",
        f"- **Stubbed ROM Opcodes Encountered in Active Scenario**: `{len(stubbed_scenario_hits)}`",
        "",
        "## 2. Full `RPG3.EXE` Event Opcode Table (`0x00..0x5B`, `92` entries)",
        "",
        f"- **Length Table RAM**: `0x{RPG3_BYTECODE_LEN_TABLE_RAM:08X}` (file `0x{len_off:05X}`)",
        f"- **MIPS Jump Table RAM**: `0x{RPG3_BYTECODE_JUMP_TABLE_RAM:08X}` (file `0x{jmp_off:05X}`)",
        f"- **Stubbed ROM-Only Entries (MIPS Verified)**: `{len(stubbed_in_rom)}` (`" + ", ".join(f"0x{op:02X}" for op in stubbed_in_rom) + "`)",
        f"- **Unmapped Entries Remaining in ROM Table**: `{len(unmapped_in_rom)}`"
        + (" (`" + ", ".join(f"0x{op:02X}" for op in unmapped_in_rom) + "`)" if unmapped_in_rom else ""),
        "",
        "| Opcode | Byte Len | MIPS Handler | Mnemonic / Classification | Active Scenario Hits | Status |",
        "| :---: | :---: | :---: | :--- | ---: | :--- |",
    ]
    for op in range(RPG3_BYTECODE_LEN_COUNT):
        meta = KNOWN_EVENT_OPCODES.get(op)
        stub = STUBBED_ROM_OPCODES.get(op)
        hits = scenario_op_counts.get(op, 0)
        len_str = "var" if lengths[op] == 0 else f"{lengths[op]} B"
        jmp_str = f"`0x{jumps[op]:08X}`"
        if meta is not None:
            label = meta["op"] + (f" ({meta['stat']})" if "stat" in meta else "")
            status = "Mapped"
        elif stub is not None:
            label = stub["op"]
            status = "Stubbed (MIPS verified)"
        else:
            label = f"UNMAPPED_0x{op:02X}"
            status = "**TODO: Disassemble MIPS Handler**"
        lines.append(f"| `0x{op:02X}` | `{len_str}` | {jmp_str} | `{label}` | `{hits}` | {status} |")

    sec_num = 3
    if stubbed_in_rom:
        lines.extend([
            "",
            f"## {sec_num}. Stubbed ROM-Only Opcodes (MIPS Disassembly & Safe Fallback Reference)",
            "",
            "| Opcode | Mnemonic | Byte Len | MIPS Handler | Args Schema | MIPS Disassembly & Safe Fallback Notes |",
            "| :---: | :--- | :---: | :---: | :--- | :--- |",
        ])
        for op in stubbed_in_rom:
            stub = STUBBED_ROM_OPCODES[op]
            args_str = ", ".join(stub["args"]) if stub["args"] else "none"
            lines.append(
                f"| `0x{op:02X}` | `{stub['op']}` | `{stub['byte_length']} B` | `{stub['mips_handler']}` "
                f"| `{args_str}` | {stub['notes']} |"
            )
        sec_num += 1

    if unhandled_hits:
        lines.extend(["", f"## {sec_num}. Unhandled / Stubbed Scenario Instances", ""])
        for hit in unhandled_hits[:100]:
            kind = f"STUBBED `{hit['op']}`" if hit.get("stubbed") else "UNHANDLED"
            lines.append(
                f"- `Map {hit['map_id']:02d} Event #{hit['event_id']} Page {hit['page_index']}` ({kind}): "
                f"`0x{hit['opcode']:02X}` @ `+{hit['offset']}` args=`{hit['args']}`"
            )
        sec_num += 1

    lines.extend([
        "",
        f"## {sec_num}. Known Engine Approximations",
        "",
        "| Component | Approximated Behavior | Status / Next Step |",
        "| :--- | :--- | :--- |",
    ])
    if ENGINE_APPROXIMATIONS:
        for comp, behavior, note in ENGINE_APPROXIMATIONS:
            lines.append(f"| `{comp}` | {behavior} | {note} |")
    else:
        lines.append(
            "| `(None)` | None — all known PS1 RPG Maker (SLUS-00640) engine behaviors | "
            "MIPS-verified and wired to ROM assets (with Inspector toggles for PSX vs modern UI styling and battle backdrop mode). |"
        )

    lines.append("")
    audit_path.parent.mkdir(parents=True, exist_ok=True)
    write_text_if_changed(audit_path, "\n".join(lines))


def export_game_data(
    exe_data: bytes,
    com_data: bytes,
    sys_data: bytes,
    sce_data: bytes,
    out_dir: Path,
    audit_path: Optional[Path] = None,
    layout: Optional[RmSysLayout] = None,
) -> Dict[str, Any]:
    assets_dir = out_dir / "assets"
    data_dir = out_dir / "data"
    maps_data_dir = data_dir / "maps"
    data_dir.mkdir(parents=True, exist_ok=True)
    maps_data_dir.mkdir(parents=True, exist_ok=True)

    resolved_layout = layout or parse_rmsys_layout(sys_data)
    sce_hdr = parse_rmsce_header(sce_data)

    ts_manifest = json.loads((assets_dir / "tilesets" / "manifest.json").read_text(encoding="utf-8"))
    spr_manifest = json.loads((assets_dir / "sprites" / "manifest.json").read_text(encoding="utf-8"))
    mon_manifest = json.loads((assets_dir / "monsters" / "manifest.json").read_text(encoding="utf-8"))

    global_l2_info = ts_manifest.get("global_l2", {})
    global_l2_atlas_fname = global_l2_info.get("atlas_file", "tileset_global_l2.png")
    global_l2_pass = global_l2_info.get("pass_meta", [])
    global_l2_coords = global_l2_info.get("tile_coords", [])
    t_addr = PSX_EXE_HEADER.parse(exe_data, 0)["t_addr"]
    if not global_l2_pass:
        off_g = (RPG3_GLOBAL_L2_PASS_RAM - t_addr) + 0x800
        global_l2_pass = list(exe_data[off_g : off_g + RPG3_GLOBAL_L2_PASS_COUNT])

    def compute_passability(
        g_l1: List[List[int]],
        g_l2: List[List[int]],
        g_l2_meta: List[List[int]],
        p_meta: List[int],
        sub_mode: int = 0,
        sub_id: int = 0,
    ) -> List[List[int]]:
        out: List[List[int]] = []
        for yy in range(len(g_l1)):
            prow: List[int] = []
            for xx in range(len(g_l1[yy])):
                t1 = g_l1[yy][xx]
                # RPG3.EXE 0x8002AC8C..0x8002AD24: Layer 1 tile 0 falls back to the
                # sub_mode == 2 background tile passability (or impassable under sub_mode == 1).
                if t1 == 0 and sub_mode == 2 and 0 < sub_id < len(p_meta):
                    p1 = p_meta[sub_id]
                elif t1 == 0 and sub_mode == 1:
                    p1 = 0x80
                else:
                    p1 = p_meta[t1] if 0 <= t1 < len(p_meta) else 0
                v2 = g_l2[yy][xx]
                if v2 < 0:
                    prow.append(1 if (p1 & 0x80) == 0 else 0)
                else:
                    if v2 < 200:
                        p2 = global_l2_pass[v2] if v2 < len(global_l2_pass) else 0
                    else:
                        m2 = g_l2_meta[yy][xx]
                        p2 = p_meta[m2] if 0 <= m2 < len(p_meta) else 0
                    prow.append(1 if (((p2 & 0x40) != 0 and (p2 & 0x80) == 0) or ((p1 & 0x80) == 0 and (p2 & 0x80) == 0)) else 0)
            out.append(prow)
        return out

    def compute_overhead(g_l2: List[List[int]], g_l2_meta: List[List[int]], p_meta: List[int]) -> List[List[int]]:
        """Classify L2 tile layering per RPG3.EXE 0x80029488: 0=ObjectLayer2, 1=OverheadLayer2 (0x20), 2=YSortLayer2 (0x10)."""
        out: List[List[int]] = []
        for yy in range(len(g_l2)):
            orow: List[int] = []
            for xx in range(len(g_l2[yy])):
                v2 = g_l2[yy][xx]
                if v2 < 0:
                    orow.append(0)
                else:
                    if v2 < 200:
                        p2 = global_l2_pass[v2] if v2 < len(global_l2_pass) else 0
                    else:
                        m2 = g_l2_meta[yy][xx]
                        p2 = p_meta[m2] if 0 <= m2 < len(p_meta) else 0
                    if (p2 & 0x20) != 0:
                        orow.append(1)
                    elif (p2 & 0x10) != 0:
                        orow.append(2)
                    else:
                        orow.append(0)
            out.append(orow)
        return out

    term_base = RMSYS_OFFSETS["terminology"][0]
    terminology: Dict[str, str] = {}
    for idx, key in enumerate(OFFICIAL_TERMINOLOGY_KEYS):
        raw_val = clean_ascii(sys_data[term_base + idx * 6 : term_base + (idx + 1) * 6])
        terminology[key] = raw_val or OFFICIAL_TERMINOLOGY_DEFAULTS[key]

    classes: List[Dict[str, Any]] = []
    classes_by_id: Dict[int, Dict[str, Any]] = {}
    satk_magic_ids = set()
    for log_id in range(1, len(resolved_layout.class_remap)):
        phys_id = resolved_layout.class_remap[log_id]
        if phys_id <= 0 or phys_id >= resolved_layout.cls_slots:
            continue
        off = resolved_layout.cls_off + phys_id * 52
        if off + 52 > len(sys_data):
            continue
        rec = sys_data[off : off + 52]
        if rec[0] == 0xDB:
            continue
        stat_mods = [struct.unpack_from("<b", rec, 12 + i)[0] for i in range(7)]
        s_atk_learns_by_lv = list(rec[20:28])
        s_atk_learns = [b for b in s_atk_learns_by_lv if b > 0]
        satk_magic_ids.update(s_atk_learns)
        req_level = rec[28]
        req_stats = list(struct.unpack_from("<7H", rec, 30))
        req_item_id = rec[44]
        req_prev_skill_id = rec[45]
        req_switch_id = struct.unpack_from("<H", rec, 46)[0]
        eligible_hero_mask = struct.unpack_from("<H", rec, 48)[0]
        c_obj = {
            "id": log_id,
            "physical_index": phys_id,
            "name": clean_ascii(rec[:12]),
            "stat_mods": stat_mods,
            "ability_id": rec[19],
            "s_atk_learns": s_atk_learns,
            "s_atk_learns_by_lv": s_atk_learns_by_lv,
            "req_level": req_level,
            "req_stats": req_stats,
            "req_item_id": req_item_id,
            "req_prev_skill_id": req_prev_skill_id,
            "req_switch_id": req_switch_id,
            "eligible_hero_mask": eligible_hero_mask,
            "raw_params": list(rec[12:52]),
        }
        classes.append(c_obj)
        classes_by_id[log_id] = c_obj

    magics: List[Dict[str, Any]] = []
    magics_by_id: Dict[int, Dict[str, Any]] = {}
    heal_effect_ids = (2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 36)
    for log_id in range(1, len(resolved_layout.magic_remap)):
        phys_id = resolved_layout.magic_remap[log_id]
        if phys_id <= 0 or phys_id >= resolved_layout.mag_slots:
            continue
        off = resolved_layout.mag_off + phys_id * 40
        if off + 40 > len(sys_data):
            continue
        rec = sys_data[off : off + 40]
        if rec[0] == 0xDB:
            continue
        power = struct.unpack_from("<H", rec, 12)[0]
        mp_cost = rec[14]
        effect_byte = rec[15]
        effect_id = effect_byte >> 2
        is_special_attack = bool(effect_byte & 0x01)
        range_val = rec[16] & 0x03
        magic_class = (rec[16] >> 2) & 0x03
        verb_id = rec[17] & 0x1F
        verb_template = MAGIC_VERB_TEMPLATES[verb_id] if 0 <= verb_id < len(MAGIC_VERB_TEMPLATES) else "Cast %s!"
        effect_name = MAGIC_EFFECT_NAMES.get(effect_id, f"effect_{effect_id}")
        is_heal = effect_id in heal_effect_ids
        magic_mode = "heal" if is_heal else ("attack" if effect_id in (1, 25) else "status")
        anim_stages = [
            decode_magic_stage(rec[18 + s_idx * 7 : 18 + s_idx * 7 + 7])
            for s_idx in range(3)
        ]
        m_obj = {
            "id": log_id,
            "physical_index": phys_id,
            "name": clean_ascii(rec[:12]),
            "mp_cost": mp_cost,
            "power": power,
            "target_flags": rec[16],
            "effect_type": effect_byte,
            "effect_id": effect_id,
            "effect_name": effect_name,
            "is_special_attack": is_special_attack,
            "is_heal": is_heal,
            "range": range_val,
            "magic_class": magic_class,
            "verb_id": verb_id,
            "verb_template": verb_template,
            "magic_mode": magic_mode,
            "element": magic_class,
            "is_satk": is_special_attack or (log_id in satk_magic_ids),
            "anim_stages": anim_stages,
            "anim_stages_hex": rec[18:40].hex(),
            "raw_params": list(rec[12:40]),
        }
        magics.append(m_obj)
        magics_by_id[log_id] = m_obj

    items: List[Dict[str, Any]] = []
    items_by_id: Dict[int, Dict[str, Any]] = {}
    slot_lo_map = {1: "rhand", 2: "body", 3: "lhand", 4: "head", 5: "acc", 6: "tool", 7: "consumable", 8: "tool", 9: "key_item", 10: "consumable", 11: "key_item"}
    for log_id in range(1, len(resolved_layout.item_remap)):
        phys_id = resolved_layout.item_remap[log_id]
        if phys_id <= 0 or phys_id >= resolved_layout.itm_slots:
            continue
        off = resolved_layout.itm_off + phys_id * 24
        if off + 24 > len(sys_data):
            continue
        rec = sys_data[off : off + 24]
        if rec[0] == 0xDB:
            continue
        item_byte = rec[18]
        item_type = item_byte & 0x0F
        break_rate_idx = (item_byte >> 4) & 0x0F
        break_rate_pct = ITEM_BREAK_RATE_TABLE[min(break_rate_idx, len(ITEM_BREAK_RATE_TABLE) - 1)]
        equip_mask = struct.unpack_from("<H", rec, 19)[0]
        flags_b21 = rec[21]
        sub_type = flags_b21 & 0x0F
        extra_b22 = rec[22]
        # RMSYS item record +12..+14 is a 24-bit unsigned little-endian price; +15 is attached_magic_id.
        price = rec[12] | (rec[13] << 8) | (rec[14] << 16)
        attached_magic_id = rec[15]
        it_obj = {
            "id": log_id,
            "physical_index": phys_id,
            "name": clean_ascii(rec[:12]),
            "price": price,
            "power": struct.unpack_from("<h", rec, 16)[0],
            "type": item_byte,
            "item_type": item_type,
            "slot_kind": slot_lo_map.get(item_type, "misc"),
            "break_rate_idx": break_rate_idx,
            "break_rate_pct": break_rate_pct,
            "equip_mask": equip_mask,
            "sub_type": sub_type,
            "can_sell": not bool(flags_b21 & 0x10),
            "can_drop": not bool(flags_b21 & 0x20),
            "show_stats": bool(flags_b21 & 0x40),
            "cursed": bool(flags_b21 & 0x80),
            "attack_hits": 2 if (extra_b22 & 0x01) else 1,
            "attack_range": (extra_b22 >> 1) & 0x03,
            "magic_class": (extra_b22 >> 3) & 0x03,
            "attached_magic_id": attached_magic_id,
            "raw_params": list(rec[12:24]),
        }
        items.append(it_obj)
        items_by_id[log_id] = it_obj

    heroes: List[Dict[str, Any]] = []
    heroes_by_id: Dict[int, Dict[str, Any]] = {}
    for log_id in range(1, len(resolved_layout.hero_remap)):
        phys_id = resolved_layout.hero_remap[log_id]
        if phys_id <= 0 or phys_id >= resolved_layout.her_slots:
            continue
        off = resolved_layout.her_rec_off + phys_id * 260
        if off + 260 > len(sys_data):
            continue
        rec = sys_data[off : off + 260]
        if rec[0] == 0xDB:
            continue
        spr_id = rec[12]
        growth = list(rec[13:20])
        init_level = max(1, rec[251])
        init_equip = list(rec[252:258])
        pal_var = rec[258] & 3
        class_id = (rec[258] >> 2) & 0x0F
        if spr_id == 0:
            # RPG3.EXE 0x8002227C: sprite_id == 0 hides the hero sprite (invisible actor).
            spr_file = ""
        elif str(spr_id) in spr_manifest.get("custom_characters", {}):
            spr_file = spr_manifest["custom_characters"][str(spr_id)]["file"]
        else:
            binfo = spr_manifest.get("builtin_characters", {}).get(str(spr_id), {})
            vfiles = binfo.get("variant_files")
            if vfiles and 0 <= pal_var < len(vfiles):
                spr_file = vfiles[pal_var]
            else:
                spr_file = binfo.get("file", "")
        max_learn_mid = min(230, len(resolved_layout.magic_remap) - 1)
        learn_table = [
            {"magic_id": mid, "magic_name": magics_by_id[mid]["name"], "level": rec[20 + mid]}
            for mid in range(1, max_learn_mid + 1)
            if (20 + mid) < 251 and rec[20 + mid] > 0 and mid in magics_by_id
        ]
        smods = classes_by_id.get(class_id, {}).get("stat_mods", [0] * 7)
        calc_stats = []
        for k in range(7):
            g_val = max(0, min(99, growth[k] + smods[k]))
            flat = 10 if k in (0, 1) else (30 if k == 2 else 0)
            calc_stats.append(min(9999, max(1, g_val * init_level + flat)))
        h_obj = {
            "id": log_id,
            "physical_index": phys_id,
            "name": clean_ascii(rec[:12]),
            "sprite_id": spr_id,
            "sprite_file": spr_file,
            "palette_var": pal_var,
            "initial_level": init_level,
            "class_id": class_id,
            "class_name": classes_by_id.get(class_id, {}).get("name", "Default"),
            "initial_equip_ids": init_equip,
            "initial_equip_slots": {
                "head": init_equip[0], "body": init_equip[1], "rhand": init_equip[2],
                "lhand": init_equip[3], "acc1": init_equip[4], "acc2": init_equip[5],
            },
            "initial_equip_names": [items_by_id.get(eid, {}).get("name", "None") for eid in init_equip if eid > 0],
            "growth": growth,
            "learn_table": learn_table,
            "initial_magic_ids": [e["magic_id"] for e in learn_table if e["level"] <= init_level],
            "base_stats": {
                "str": calc_stats[0], "def": calc_stats[1], "sta": calc_stats[2], "hp": calc_stats[2],
                "int": calc_stats[3], "mp": calc_stats[3], "agi": calc_stats[4],
                "luck": calc_stats[5], "mdef": calc_stats[6],
            },
        }
        heroes.append(h_obj)
        heroes_by_id[log_id] = h_obj

    monsters: List[Dict[str, Any]] = []
    monsters_by_id: Dict[int, Dict[str, Any]] = {}
    mon_manifest_by_phys = {m.get("physical_index", m["id"] - 1): m for m in mon_manifest}
    for log_id in range(1, len(resolved_layout.monster_remap)):
        phys_id = resolved_layout.monster_remap[log_id]
        if phys_id <= 0 or phys_id >= resolved_layout.mon_slots:
            continue
        off = resolved_layout.mon_off + phys_id * 52
        if off + 52 > len(sys_data):
            continue
        rec = sys_data[off : off + 52]
        if rec[0] == 0xDB:
            continue
        gfx_id = rec[12]
        hp, mp, atk, df, agi, mdef, exp, gold_lo = struct.unpack_from("<8H", rec, 14)
        gold_hi = struct.unpack_from("<b", rec, 30)[0]
        gold = max(0, gold_lo + (gold_hi << 16))
        drop_item_id = rec[31]
        flags16 = struct.unpack_from("<H", rec, 32)[0]
        pal_idx = (flags16 >> 1) & 3
        reverse_180 = bool(flags16 & 0x08)
        magic_class = (flags16 >> 4) & 3
        magic_resist = [
            100 if (flags16 & 0x40) else 0,
            100 if (flags16 & 0x80) else 0,
            100 if (flags16 & 0x100) else 0,
            100 if (flags16 & 0x200) else 0,
        ]
        drop_rate_idx = (flags16 >> 10) & 7
        drop_rate_pct = MONSTER_DROP_RATE_TABLE[min(drop_rate_idx, len(MONSTER_DROP_RATE_TABLE) - 1)]
        abilities_mask = rec[34]
        attack_sub_type = (
            MONSTER_GFX_ATTACK_SUBTYPE_TABLE[gfx_id]
            if 0 <= gfx_id < len(MONSTER_GFX_ATTACK_SUBTYPE_TABLE)
            else 10
        )
        raw_actions = list(rec[35:43])
        raw_probs = list(rec[43:51])
        m_art = mon_manifest_by_phys.get(phys_id, {})
        m_obj = {
            "id": log_id,
            "physical_index": phys_id,
            "name": clean_ascii(rec[:12]),
            "gfx_id": gfx_id,
            "attack_sub_type": attack_sub_type,
            "palette_idx": pal_idx,
            "reverse_180": reverse_180,
            "magic_class": magic_class,
            "magic_resist": magic_resist,
            "drop_rate_idx": drop_rate_idx,
            "drop_rate_pct": drop_rate_pct,
            "abilities_mask": abilities_mask,
            "actions_per_turn": 3 if (abilities_mask & 0x20) else (2 if (abilities_mask & 0x10) else 1),
            "no_crit": bool(abilities_mask & 0x01),
            "crit_up": bool(abilities_mask & 0x02),
            "miss_half": bool(abilities_mask & 0x04),
            "magic_2x": bool(abilities_mask & 0x08),
            "auto_ai": bool(abilities_mask & 0x40),
            "is_custom": gfx_id >= 0x64,
            "is_empty": m_art.get("is_empty", False),
            "sprite_file": m_art.get("sprite_file", ""),
            "width": m_art.get("width", 72),
            "height": m_art.get("height", 120),
            "is_extra_large": int(m_art.get("width", 72)) >= 240,
            "hp": hp, "mp": mp, "atk": atk, "def": df, "agi": agi, "mdef": mdef,
            "exp": exp, "gold": gold,
            "drop_item_id": drop_item_id,
            "drop_item_name": items_by_id.get(drop_item_id, {}).get("name", "None") if drop_item_id else "None",
            "actions": raw_actions,
            "action_probs": raw_probs,
            "action_entries": [
                {"action_id": raw_actions[k], "prob": raw_probs[k]}
                for k in range(8)
                if raw_probs[k] > 0
            ],
        }
        monsters.append(m_obj)
        monsters_by_id[log_id] = m_obj

    sys_blocks: Dict[int, Dict[str, Any]] = {}
    for span in resolved_layout.sys_map_spans:
        idx = span["sys_index"]
        pos = span["offset"]
        name = span["name"]
        mode = span["mode"]
        rec_id = span["tileset_rec_id"]
        sub_mode = span["sub_mode"]
        sub_id = span["sub_id"]
        tinfo = ts_manifest["primary_tilesets"][str(rec_id)]
        c1, c2, pass_meta = tinfo["c1"], tinfo["c2"], tinfo["pass_meta"]
        if mode == 2:
            bgm_id = sys_data[pos + 15]
            w, h = tinfo["default_width"], tinfo["default_height"]
            l1_raw = get_comdata_entry(exe_data, com_data, tinfo["l1_comdata"])
            l2_raw = get_comdata_entry(exe_data, com_data, tinfo["l2_comdata"]) if tinfo["l2_comdata"] is not None else b""
            grid_l1 = [[0] * w for _ in range(h)]
            grid_l2 = [[-1] * w for _ in range(h)]
            grid_l2_meta = [[-1] * w for _ in range(h)]
            for y in range(h):
                for x in range(w):
                    k = y * w + x
                    if k < len(l1_raw):
                        grid_l1[y][x] = l1_raw[k]
                    if k < len(l2_raw) and l2_raw[k] != 0:
                        raw2 = l2_raw[k]
                        grid_l2[y][x] = (c2 + (raw2 - 200)) if raw2 >= 200 else raw2
                        grid_l2_meta[y][x] = (c1 + (raw2 - 200)) if raw2 >= 200 else raw2
            sys_blocks[idx] = {
                "sys_index": idx, "name": name, "mode": "template", "bgm_id": bgm_id,
                "tileset_rec_id": rec_id, "c1": c1, "c2": c2, "sub_mode": sub_mode, "sub_id": sub_id,
                "width": w, "height": h, "border_tile": 0,
                "layer1": grid_l1, "layer2": grid_l2,
                "layer2_above": compute_overhead(grid_l2, grid_l2_meta, pass_meta),
                "passable": compute_passability(grid_l1, grid_l2, grid_l2_meta, pass_meta, sub_mode, sub_id),
            }
        else:
            rec = sys_data[pos : pos + 32]
            bgm_id = rec[15]
            x0, y0, w1, h1, s1 = struct.unpack_from("<BBBBH", sys_data, pos + 17)
            u0, v0, w2, h2, s2 = struct.unpack_from("<BBBBH", sys_data, pos + 23)
            flags = rec[31]
            l1_len = s1 * 3 if (flags & 1) else w1 * h1
            l2_len = s2 * 3 if (flags & 2) else w2 * h2
            l1_raw = sys_data[pos + 32 : pos + 32 + l1_len]
            l2_raw = sys_data[pos + 32 + l1_len : pos + 32 + l1_len + l2_len]

            w = max(x0 + w1, u0 + w2, 24)
            h = max(y0 + h1, v0 + h2, 20)
            grid_l1 = [[0] * w for _ in range(h)]
            grid_l2 = [[-1] * w for _ in range(h)]
            grid_l2_meta = [[-1] * w for _ in range(h)]

            if flags & 1:
                for i in range(0, l1_len, 3):
                    tx, ty, tid = l1_raw[i], l1_raw[i + 1], l1_raw[i + 2]
                    if ty < h and tx < w:
                        grid_l1[ty][tx] = tid
            else:
                for ry in range(h1):
                    for rx in range(w1):
                        if (y0 + ry) < h and (x0 + rx) < w:
                            grid_l1[y0 + ry][x0 + rx] = l1_raw[ry * w1 + rx]

            if flags & 2:
                for i in range(0, l2_len, 3):
                    tx, ty, raw2 = l2_raw[i], l2_raw[i + 1], l2_raw[i + 2]
                    if raw2 != 0 and ty < h and tx < w:
                        grid_l2[ty][tx] = (c2 + (raw2 - 200)) if raw2 >= 200 else raw2
                        grid_l2_meta[ty][tx] = (c1 + (raw2 - 200)) if raw2 >= 200 else raw2
            else:
                for ry in range(h2):
                    for rx in range(w2):
                        raw2 = l2_raw[ry * w2 + rx]
                        if raw2 != 0 and (v0 + ry) < h and (u0 + rx) < w:
                            grid_l2[v0 + ry][u0 + rx] = (c2 + (raw2 - 200)) if raw2 >= 200 else raw2
                            grid_l2_meta[v0 + ry][u0 + rx] = (c1 + (raw2 - 200)) if raw2 >= 200 else raw2

            sys_blocks[idx] = {
                "sys_index": idx, "name": name, "mode": "custom", "bgm_id": bgm_id,
                "tileset_rec_id": rec_id, "c1": c1, "c2": c2, "sub_mode": sub_mode, "sub_id": sub_id,
                "width": w, "height": h, "border_tile": 0,
                "layer1": grid_l1, "layer2": grid_l2,
                "layer2_above": compute_overhead(grid_l2, grid_l2_meta, pass_meta),
                "passable": compute_passability(grid_l1, grid_l2, grid_l2_meta, pass_meta, sub_mode, sub_id),
            }

    raw_ez_blocks = parse_encounter_zones_section(
        sys_data,
        resolved_layout.encounter_zones_start,
        resolved_layout.num_sys_blocks,
    )
    encounter_zones: List[Dict[str, Any]] = []
    encounter_by_sys: Dict[int, Dict[str, Any]] = {}
    for blk in raw_ez_blocks:
        sy = int(blk["sys_index"])
        zones_out: List[Dict[str, Any]] = []
        for z in blk["zones"]:
            valid_mids = [m for m in z["monster_ids"] if m in monsters_by_id]
            zones_out.append({
                "x": z["x"],
                "y": z["y"],
                "w": z["w"],
                "h": z["h"],
                "is_auto": z["is_auto"],
                "monster_ids": valid_mids,
                "monster_names": [monsters_by_id[m]["name"] for m in valid_mids if m in monsters_by_id],
                "enabled": z["enabled"],
                "prob_level": z["prob_level"],
            })
        ez_entry = {
            "sys_index": sy,
            "map_name": sys_blocks.get(sy, {}).get("name", f"Zone#{sy}"),
            "battle_bgm_id": blk["battle_bgm_id"],
            "zones": zones_out,
        }
        encounter_zones.append(ez_entry)
        encounter_by_sys[sy] = ez_entry

    field_maps: List[Dict[str, Any]] = []
    for fspan in resolved_layout.field_map_spans:
        fpos = int(fspan["offset"])
        fname = str(fspan["name"])
        nt = int(fspan["num_towns"])
        np = int(fspan["num_paths"])
        if not fname and nt == 0 and np == 0:
            continue
        fidx = int(fspan["field_index"])
        terrain_tiles = list(sys_data[fpos + 13 : fpos + 273])
        tp = fpos + 275
        towns: List[Dict[str, Any]] = []
        for t_i in range(nt):
            tb = sys_data[tp + t_i * 21 : tp + (t_i + 1) * 21]
            towns.append({
                "town_idx": t_i,
                "name": clean_ascii(tb[:12]) or f"Location_{t_i}",
                "x": tb[12],
                "y": tb[13],
                "appear_switch": struct.unpack_from("<H", tb, 14)[0],
                "flags": tb[16],
                "dest_map_id": struct.unpack_from("<H", tb, 17)[0],
                "dest_x": tb[19],
                "dest_y": tb[20],
            })
        pp = tp + nt * 21
        paths: List[Dict[str, Any]] = []
        for _p_i in range(np):
            pb = sys_data[pp + _p_i * 7 : pp + (_p_i + 1) * 7]
            sw_app, sw_mov = struct.unpack_from("<HH", pb, 0)
            paths.append({
                "appear_switch": sw_app,
                "move_switch": sw_mov,
                "town_a": pb[4],
                "town_b": pb[5],
                "flags": pb[6],
            })
        field_maps.append({
            "field_id": fidx,
            "name": fname or f"Field_{fidx}",
            "tile_style": sys_data[fpos + 272],
            "terrain_tiles": terrain_tiles,
            "towns": towns,
            "paths": paths,
        })

    map_to_sys = struct.unpack_from("<100H", sys_data, RMSYS_OFFSETS["map_to_sys"][0])
    map_to_sce = sce_hdr["map_to_sce"]
    map_names = {
        mid: sys_blocks[map_to_sys[mid]]["name"]
        for mid in range(100)
        if map_to_sys[mid] > 0 and map_to_sys[mid] in sys_blocks
    }

    sys_span_by_idx = {int(sp["sys_index"]): sp for sp in resolved_layout.sys_map_spans}

    len_tbl_off = (RPG3_BYTECODE_LEN_TABLE_RAM - t_addr) + 0x800
    len_tbl = list(exe_data[len_tbl_off : len_tbl_off + RPG3_BYTECODE_LEN_COUNT])
    move_type_names = ["still", "random", "left_right", "up_down", "close_up", "away", "step_only", "flashing"]
    trigger_kind_names = {0: "none", 1: "touch", 2: "check", 3: "use_item", 4: "use_item"}

    scenario_op_counts: collections.Counter = collections.Counter()
    unhandled_hits: List[Dict[str, Any]] = []

    def parse_page_record(rec_bytes: bytes, pg_idx: int, map_ref: int, ev_ref: int) -> Dict[str, Any]:
        b2, b3, b4, b5, cb = rec_bytes[2:7]
        cond_len = cb & 0x1F
        cond_raw = rec_bytes[7 : 7 + cond_len]
        code_raw = rec_bytes[7 + cond_len :]
        char_pal = b3 & 3
        spr_type, spr_id, spr_file = resolve_sprite_byte(b2, spr_manifest, char_pal)
        local_unhandled: List[Dict[str, Any]] = []
        cmds, dlg = disassemble_bytecode(
            code_raw,
            len_tbl,
            items_by_id,
            magics_by_id,
            heroes_by_id,
            monsters_by_id,
            map_names,
            spr_manifest,
            local_unhandled,
            classes_by_id,
        )
        for c in cmds:
            scenario_op_counts[c["opcode"]] += 1
        for u in local_unhandled:
            unhandled_hits.append({"map_id": map_ref, "event_id": ev_ref, "page_index": pg_idx, **u})
        return {
            "page_index": pg_idx,
            "gfx_byte": b2,
            "sprite_type": spr_type,
            "sprite_id": spr_id,
            "sprite_file": spr_file,
            "char_pal": char_pal,
            "initial_facing": (b3 >> 2) & 3,
            "move_type": (b3 >> 4) & 7,
            "move_name": move_type_names[(b3 >> 4) & 7],
            "fixed_facing": False,
            "move_speed_flag": bool(b3 & 0x80),
            "trigger_kind": trigger_kind_names.get(b4 & 7, "none"),
            "trigger_dir_mask": b4 & 0x78,
            "is_ghost": bool(b4 & 0x80),
            "required_item_id": b5 if (b4 & 7) in (3, 4) else 0,
            "move_byte": b3,
            "trigger_byte": b4,
            "extra_byte": b5,
            "cond_header": cb,
            "conditions": decode_page_conditions(cond_raw, items_by_id, heroes_by_id),
            "commands": cmds,
            "dialogues": dlg,
            "bytecode_hex": code_raw.hex(),
        }

    sce_blocks: Dict[int, Dict[str, Any]] = {}
    pos = sce_hdr["sce_blocks_start"]
    max_sce_blocks = int(sce_hdr["num_sce_blocks"])
    b_idx = 0
    while pos + 14 <= len(sce_data) and (max_sce_blocks == 0 or b_idx < max_sce_blocks):
        blen = struct.unpack_from("<H", sce_data, pos)[0]
        if blen < 14 or pos + blen > len(sce_data):
            break
        hdr_meta = list(sce_data[pos + 2 : pos + 7])
        pt_size = struct.unpack_from("<I", sce_data, pos + 7)[0]
        num_hdrs = struct.unpack_from("<H", sce_data, pos + 12)[0]

        intro_pages: List[Dict[str, Any]] = []
        p = pos + 14
        for pg_idx in range(num_hdrs):
            rlen = struct.unpack_from("<H", sce_data, p)[0]
            if b_idx > 0 or rlen > 7:
                intro_pages.append(parse_page_record(sce_data[p : p + rlen], pg_idx, b_idx, 0))
            p += rlen

        ep = pos + 7 + pt_size
        raw_events: List[Dict[str, Any]] = []
        full_events_by_id: Dict[int, Tuple[int, Dict[str, Any]]] = {}
        full_events_list: List[Tuple[int, Dict[str, Any]]] = []
        while ep + 7 <= pos + blen:
            elen = struct.unpack_from("<H", sce_data, ep)[0]
            if elen < 7:
                break
            eid, ex, ey, npages, eflags = sce_data[ep + 2 : ep + 7]
            if elen == 7:
                raw_events.append({
                    "is_clone": True, "event_id": eid, "x": ex, "y": ey, "ref_id": npages,
                    "flags": eflags, "is_treasure": is_treasure_event_flags(eflags), "is_overlay": bool(eflags & 0x20),
                })
            else:
                pages = []
                pp = ep + 7
                for pg_idx in range(npages):
                    plen = struct.unpack_from("<H", sce_data, pp)[0]
                    pages.append(parse_page_record(sce_data[pp : pp + plen], pg_idx, b_idx, eid))
                    pp += plen
                ev_idx = len(raw_events)
                ev_obj = {
                    "is_clone": False, "master_index": -1, "event_id": eid, "x": ex, "y": ey, "flags": eflags,
                    "is_treasure": is_treasure_event_flags(eflags), "is_overlay": bool(eflags & 0x20), "pages": pages,
                }
                raw_events.append(ev_obj)
                if eid not in full_events_by_id or ((full_events_by_id[eid][1]["flags"] & 7) != 1 and (eflags & 7) == 1):
                    full_events_by_id[eid] = (ev_idx, ev_obj)
                full_events_list.append((ev_idx, ev_obj))
            ep += elen

        resolved_events: List[Dict[str, Any]] = []
        for ev in raw_events:
            if not ev["is_clone"]:
                resolved_events.append(ev)
            else:
                ref_id = ev["ref_id"]
                target_pair = full_events_by_id.get(ref_id)
                if target_pair is None and ev["event_id"] in full_events_by_id:
                    target_pair = full_events_by_id[ev["event_id"]]
                if target_pair is None and ref_id < len(full_events_list):
                    target_pair = full_events_list[ref_id]
                resolved_events.append({
                    **ev,
                    "master_index": target_pair[0] if target_pair is not None else -1,
                    "pages": target_pair[1]["pages"] if target_pair is not None else [],
                })

        sce_blocks[b_idx] = {
            "sce_index": b_idx, "byte_offset": pos, "byte_length": blen, "header_meta": hdr_meta,
            "intro_event": intro_pages, "events": resolved_events,
        }
        pos += blen
        b_idx += 1

    map_directory: List[Dict[str, Any]] = []
    maps_payloads: Dict[int, Dict[str, Any]] = {}
    for map_id in range(1, 100):
        sy, sc = map_to_sys[map_id], map_to_sce[map_id]
        if sy == 0 or sy not in sys_blocks:
            continue
        sblk = sys_blocks[sy]
        eblk = sce_blocks.get(sc, {"intro_event": [], "events": []})
        rec_id = sblk["tileset_rec_id"]
        tinfo = ts_manifest["primary_tilesets"][str(rec_id)]
        atlas_fname = tinfo["atlas_file"]
        sub_mode, sub_id = sblk["sub_mode"], sblk["sub_id"]
        sub_tileset_file = None
        sub_tile_map = None
        if sub_mode == 1 and str(sub_id) in ts_manifest.get("sub_tilesets", {}):
            sub_info = ts_manifest["sub_tilesets"][str(sub_id)]
            if sub_info.get("atlas_file") and sub_info.get("tile_map"):
                sub_tileset_file = sub_info["atlas_file"]
                sub_tile_map = sub_info["tile_map"]

        safe_name = "".join(c if c.isalnum() else "_" for c in sblk["name"]).strip("_")
        json_fname = f"map_{map_id:02d}_{safe_name}.json"
        sp_meta = sys_span_by_idx.get(sy, {})
        map_json = {
            "map_id": map_id, "name": sblk["name"], "sys_index": sy, "sce_index": sc,
            "mode": sblk["mode"], "width": sblk["width"], "height": sblk["height"],
            "escape_x": int(sp_meta.get("escape_x", 0)),
            "escape_y": int(sp_meta.get("escape_y", 0)),
            "bgm_id": sblk["bgm_id"],
            "bgm_file": f"bgm_{sblk['bgm_id']:02d}.mid" if sblk["bgm_id"] > 0 else None,
            "bgm_ogg": f"bgm_{sblk['bgm_id']:02d}.ogg" if sblk["bgm_id"] > 0 else None,
            "tileset_rec_id": rec_id, "c1": sblk["c1"], "c2": sblk["c2"],
            "tileset_atlas": atlas_fname, "sub_mode": sub_mode, "sub_id": sub_id,
            "sub_tileset_file": sub_tileset_file, "sub_tile_map": sub_tile_map,
            "border_tile": sblk["border_tile"], "pass_meta": tinfo["pass_meta"],
            "passable": sblk["passable"], "layer2_above": sblk["layer2_above"],
            "encounter_zone": encounter_by_sys.get(sy),
            "layer1": sblk["layer1"], "layer2": sblk["layer2"],
            "intro_event": eblk.get("intro_event", []), "events": eblk["events"],
        }
        write_text_if_changed(maps_data_dir / json_fname, json.dumps(map_json, indent=2))
        maps_payloads[map_id] = map_json
        map_directory.append({
            "map_id": map_id, "name": sblk["name"], "sys_index": sy, "sce_index": sc,
            "mode": sblk["mode"], "width": sblk["width"], "height": sblk["height"],
            "escape_x": int(sp_meta.get("escape_x", 0)),
            "escape_y": int(sp_meta.get("escape_y", 0)),
            "bgm_id": sblk["bgm_id"], "tileset_rec_id": rec_id, "tileset_atlas": atlas_fname,
            "sub_mode": sub_mode, "sub_id": sub_id,
            "intro_pages": len(eblk.get("intro_event", [])),
            "event_count": len(eblk["events"]), "json_file": json_fname,
        })

    game_title = resolved_layout.game_title
    raw_title_text = clean_ascii(sys_data[0x0163:0x0175], preserve_spaces=True).rstrip(" ")
    title_text = raw_title_text if raw_title_text.strip() else game_title
    credit_roles = [clean_ascii(sys_data[0x0175 + i * 12 : 0x0175 + (i + 1) * 12]) for i in range(4)]
    credit_vals = [clean_ascii(sys_data[0x01A5 + i * 18 : 0x01A5 + (i + 1) * 18]) for i in range(4)]
    credit_entries = [{"role": credit_roles[i], "author": credit_vals[i]} for i in range(4)]
    title_raw = sys_data[0x1514:0x1524]
    title_color = (title_raw[2] >> 1) & 3
    title_edit = {
        "bg_id": title_raw[0],
        "bgm_id": title_raw[1],
        "text_enabled": bool(title_raw[2] & 1),
        "font": title_color,
        "color": title_color,
        "place": (title_raw[2] >> 3) & 3,
        "effect": title_raw[3] & 0x0F,
        "title_text": title_text,
        "combined_title": title_text,
    }
    cfg_raw = sys_data[0x1524:0x152C]
    config_data = {
        "edit_bgm": cfg_raw[0],
        "sound_mode": "stereo" if (cfg_raw[1] & 3) == 2 else "mono",
        "cursor_speed": (cfg_raw[1] >> 4) & 7,
        "collision_sfx": cfg_raw[2], "message_sfx": cfg_raw[3], "level_up_sfx": cfg_raw[4],
    }
    gp_raw = sys_data[0x152C]
    gameplay_edit = {
        "special_attacks": bool(gp_raw & 1), "use_of_class": bool(gp_raw & 2),
        "m_def": bool(gp_raw & 4), "abilities": bool(gp_raw & 8),
        "monster_appearance_mode": bool(gp_raw & 16), "raw_flags": gp_raw,
    }

    start_map_id = int(sce_hdr["start_map_id"])
    her_hdr_cnt = sys_data[resolved_layout.her_off + 7] if resolved_layout.her_off + 12 <= len(sys_data) else 0
    her_hdr_party = [
        b for b in sys_data[resolved_layout.her_off + 8 : resolved_layout.her_off + 8 + min(4, her_hdr_cnt)]
        if b in heroes_by_id
    ]
    init_party = [b for b in sce_hdr["init_party_raw"] if b in heroes_by_id] or her_hdr_party or [1]
    credits_payload: Dict[str, Any] = {
        "game_design": credit_vals[0],
        "game_concept": credit_vals[1],
        "programmer": credit_vals[2],
        "thanks": credit_vals[3],
        "entries": credit_entries,
    }
    ending_script = extract_ending_script(exe_data)
    if ending_script:
        credits_payload["ending_script"] = ending_script
    system_json: Dict[str, Any] = {
        "game_title": game_title,
        "combined_title": title_text,
        "edition": "Transcoded Edition",
        "engine": "PS1 RPG Maker (USA) [SLUS-00640]",
        "credits": credits_payload,
        "startup": {
            "map_id": start_map_id,
            "map_name": map_names.get(start_map_id, f"Map#{start_map_id}"),
            "x": int(sce_hdr["start_x"]),
            "y": int(sce_hdr["start_y"]),
            "facing": int(sce_hdr["start_facing"]),
            "initial_party_hero_ids": init_party,
            "initial_gold": 0,
        },
        "title_edit": title_edit,
        "config": config_data,
        "gameplay_edit": gameplay_edit,
        "global_l2_atlas": global_l2_atlas_fname,
        "global_l2_pass_meta": global_l2_pass,
        "global_l2_coords": global_l2_coords,
        "map_objects": spr_manifest.get("map_objects", {}),
        "custom_characters": spr_manifest.get("custom_characters", {}),
        "terminology": terminology,
        "heroes": heroes, "classes": classes, "items": items, "magics": magics, "monsters": monsters,
        "field_maps": field_maps,
        "encounter_zones": encounter_zones,
        "map_directory": map_directory,
    }
    write_text_if_changed(data_dir / "system.json", json.dumps(system_json, indent=2))

    scenario_summary = {
        "total_sce_blocks": len(sce_blocks),
        "total_maps": len(map_directory),
        "total_events": sum(m["event_count"] for m in map_directory),
        "maps": map_directory,
    }
    write_text_if_changed(data_dir / "scenario.json", json.dumps(scenario_summary, indent=2))

    if audit_path is not None:
        write_unhandled_opcodes_audit(audit_path, exe_data, scenario_op_counts, unhandled_hits)

    return {
        "system": system_json,
        "scenario": scenario_summary,
        "maps": maps_payloads,
        "unhandled_hits": unhandled_hits,
    }
