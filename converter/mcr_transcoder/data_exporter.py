"""Parse RMSYS* and RMSCE* saves into deterministic JSON data + opcode audit logs."""

from __future__ import annotations

import collections
import json
import struct
import unicodedata
from pathlib import Path
from typing import Any, Dict, Iterable, List, Optional, Tuple

from converter.binary_structs import (
    PSX_EXE_HEADER,
    RMSCE_OFFSETS,
    RMSYS_OFFSETS,
    RM_SAVE_COMP_HEADER,
    RPG3_BYTECODE_JUMP_TABLE_RAM,
    RPG3_BYTECODE_LEN_COUNT,
    RPG3_BYTECODE_LEN_TABLE_RAM,
    RPG3_GLOBAL_L2_PASS_COUNT,
    RPG3_GLOBAL_L2_PASS_RAM,
    write_text_if_changed,
)
from converter.mcr_transcoder.mcr_reader import (
    clean_ascii,
    decompress_rmlz,
    load_mcr_file,
    reconstruct_save_chain,
)
from converter.rom_extractor.comdata_extractor import get_comdata_entry
from converter.rom_extractor.exe_tables import KNOWN_EVENT_OPCODES, STUBBED_ROM_OPCODES

CHANGE_STAT_FIELDS = {
    0x1D: "str",
    0x1E: "def",
    0x1F: "sta",
    0x20: "int",
    0x21: "agi",
    0x22: "mojo",
    0x23: "mdef",
}


def find_primary_saves(mcr_paths: Iterable[Path]) -> Tuple[bytes, bytes]:
    """Locate active RMSYS* and RMSCE* decompressed payloads across .mcr cards."""
    sys_dec: Optional[bytes] = None
    sce_dec: Optional[bytes] = None

    for mcr_path in sorted(mcr_paths):
        card = load_mcr_file(mcr_path)
        raw: bytes = card["raw"]  # type: ignore[assignment]
        slots = card["slots"]
        for s in slots:  # type: ignore[attr-defined]
            if s.state != 0x51:
                continue
            if "RMSYS" in s.filename and sys_dec is None:
                _, payload = reconstruct_save_chain(raw, slots, s.block)  # type: ignore[arg-type]
                comp = RM_SAVE_COMP_HEADER.parse(payload, 0x180)
                sys_dec, _ = decompress_rmlz(payload, 0x200, comp["usize"])
            elif "RMSCE" in s.filename and sce_dec is None:
                _, payload = reconstruct_save_chain(raw, slots, s.block)  # type: ignore[arg-type]
                comp = RM_SAVE_COMP_HEADER.parse(payload, 0x180)
                sce_dec, _ = decompress_rmlz(payload, 0x200, comp["usize"])

    if sys_dec is None or sce_dec is None:
        raise FileNotFoundError("Could not find both active RMSYS* and RMSCE* saves in input .mcr files.")
    return sys_dec, sce_dec


def decode_page_conditions(cond_bytes: bytes, items_by_id: Dict[int, Any], heroes_by_id: Dict[int, Any]) -> List[Dict[str, Any]]:
    conds: List[Dict[str, Any]] = []
    i = 0
    n = len(cond_bytes)
    while i < n:
        hi = cond_bytes[i]
        kind_nibble = hi & 0xF0
        if kind_nibble in (0x60, 0x70):
            if i + 2 >= n:
                break
            amount = (cond_bytes[i + 1] << 8) | cond_bytes[i + 2]
            if kind_nibble == 0x60:
                conds.append({"type": "gold_gte", "amount": amount, "desc": f"Change >= {amount}"})
            else:
                conds.append({"type": "gold_lt", "amount": amount, "desc": f"Change < {amount}"})
            i += 3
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
                chars.append("'")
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
            mid = args[1] | (args[2] << 8)
            cmds.append({
                "offset": start,
                "op": "TELEPORT",
                "opcode": 0x01,
                "dir": tdir,
                "transition": tdir,
                "map_id": mid,
                "map_name": map_names.get(mid, f"Map#{mid}"),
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
            cmds.append({"offset": start, "op": "SCREEN_FLASH", "opcode": 0x07, "color": args[0], "speed": args[1]})
        elif op == 0x08:
            cmds.append({"offset": start, "op": "SCREEN_SHAKE", "opcode": 0x08})
        elif op == 0x09:
            cmds.append({"offset": start, "op": "FLASH_BRIEF", "opcode": 0x09})
        elif op == 0x0A:
            cmds.append({"offset": start, "op": "FADE_OUT", "opcode": 0x0A})
        elif op == 0x0B and len(args) >= 4:
            cmds.append({
                "offset": start, "op": "FADE_SCREEN_TINT", "opcode": 0x0B,
                "speed": args[0], "r": args[1], "g": args[2], "b": args[3],
            })
        elif op == 0x0C and len(args) >= 4:
            cmds.append({
                "offset": start, "op": "SET_SCREEN_TINT", "opcode": 0x0C,
                "mode": args[0], "r": args[1], "g": args[2], "b": args[3],
            })
        elif op in (0x0D, 0x0E):
            cmds.append({"offset": start, "op": "RESTORE_SCREEN", "opcode": op})
        elif op == 0x0F and len(args) >= 2:
            cmds.append({"offset": start, "op": "CALL_EVENT", "opcode": 0x0F, "event_id": args[0], "page_num": args[1]})
        elif op == 0x11 and len(args) >= 1:
            cmds.append({"offset": start, "op": "PLAY_BGM", "opcode": 0x11, "bgm_id": args[0]})
        elif op == 0x12 and len(args) >= 1:
            cmds.append({"offset": start, "op": "SFX_TRIGGER", "opcode": 0x12, "sfx_id": args[0]})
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
            cmds.append({"offset": start, "op": "PLAY_SFX", "opcode": 0x16, "sfx_id": args[0], "param": args[1]})
        elif op == 0x17 and len(args) >= 2:
            hid, clid = args[0], args[1]
            cmds.append({
                "offset": start, "op": "CHANGE_CLASS", "opcode": 0x17, "stubbed": True,
                "hero_id": hid, "hero_name": heroes_by_id.get(hid, {}).get("name", f"Hero#{hid}"),
                "class_id": clid, "class_name": (classes_by_id or {}).get(clid, {}).get("name", f"Class#{clid}"),
            })
            if unhandled_hits is not None:
                unhandled_hits.append({"opcode": 0x17, "op": "CHANGE_CLASS", "stubbed": True, "offset": start, "args": args})
        elif op in (0x18, 0x19) and len(args) >= 1:
            cmds.append({
                "offset": start, "op": "SPEED_UP" if op == 0x18 else "SLOW_DOWN",
                "opcode": op, "value": args[0], "delta": -args[0] if op == 0x18 else args[0],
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
            cmds.append({"offset": start, "op": "REVIVE_ALL", "opcode": 0x27})
        elif op == 0x28:
            cmds.append({"offset": start, "op": "INFLICT_PARALYSIS", "opcode": 0x28, "stubbed": True, "status": "paralysis", "status_mask": 0x02})
            if unhandled_hits is not None:
                unhandled_hits.append({"opcode": 0x28, "op": "INFLICT_PARALYSIS", "stubbed": True, "offset": start, "args": args})
        elif op == 0x29:
            cmds.append({"offset": start, "op": "INFLICT_KO", "opcode": 0x29, "stubbed": True, "status": "ko", "status_mask": 0x04})
            if unhandled_hits is not None:
                unhandled_hits.append({"opcode": 0x29, "op": "INFLICT_KO", "stubbed": True, "offset": start, "args": args})
        elif op == 0x2A:
            cmds.append({"offset": start, "op": "CURE_STATUS", "opcode": 0x2A})
        elif op in (0x2B, 0x2C) and len(args) >= 2:
            hid, mid = args[0], args[1]
            cmds.append({
                "offset": start, "op": "LEARN_MAGIC" if op == 0x2B else "FORGET_MAGIC",
                "opcode": op, "hero_id": hid,
                "hero_name": heroes_by_id.get(hid, {}).get("name", f"Hero#{hid}"),
                "magic_id": mid,
                "magic_name": magics_by_id.get(mid, {}).get("name", f"Juke#{mid}"),
            })
        elif op in (0x2D, 0x2E) and len(args) >= 8:
            shop_ids = [x for x in args[:8] if x > 0]
            cmds.append({
                "offset": start, "op": "SHOP" if op == 0x2D else "EQUIP_SHOP", "opcode": op,
                "item_ids": shop_ids,
                "item_names": [items_by_id.get(x, {}).get("name", f"Item#{x}") for x in shop_ids],
            })
        elif op == 0x2F and len(args) >= 8:
            sell_ids = [x for x in args[:8] if x > 0]
            cmds.append({
                "offset": start, "op": "SELL_SHOP", "opcode": 0x2F, "stubbed": True,
                "item_ids": sell_ids,
                "item_names": [items_by_id.get(x, {}).get("name", f"Item#{x}") for x in sell_ids],
            })
            if unhandled_hits is not None:
                unhandled_hits.append({"opcode": 0x2F, "op": "SELL_SHOP", "stubbed": True, "offset": start, "args": args})
        elif op in (0x30, 0x31) and len(args) >= 7:
            bg_id = args[0]
            mids = [x for x in args[1:7] if x > 0]
            no_flee = bool(args[7]) if (op == 0x31 and len(args) >= 8) else False
            cmds.append({
                "offset": start, "op": "BATTLE" if op == 0x30 else "BOSS_BATTLE", "opcode": op,
                "bg_id": bg_id, "monster_ids": mids,
                "monster_names": [monsters_by_id.get(m, {}).get("name", f"Monster#{m}") for m in mids],
                "no_flee": no_flee,
            })
        elif op == 0x33:
            cmds.append({"offset": start, "op": "CHOICE_YES_NO", "opcode": 0x33})
        elif op == 0x34:
            cmds.append({"offset": start, "op": "CHOICE_KEY", "opcode": 0x34})
        elif op == 0x37 and len(args) >= 1:
            cmds.append({"offset": start, "op": "RAND_BRANCH_2", "opcode": 0x37, "chance": args[0]})
        elif op == 0x38 and len(args) >= 2:
            cmds.append({"offset": start, "op": "RAND_BRANCH_3", "opcode": 0x38, "chance1": args[0], "chance2": args[1]})
        elif op == 0x39:
            cmds.append({"offset": start, "op": "END_BRANCH", "opcode": 0x39})
        elif op == 0x3A:
            cmds.append({"offset": start, "op": "ELSE_BRANCH", "opcode": 0x3A})
        elif op == 0x3B:
            cmds.append({"offset": start, "op": "RESTORE_MAP_BGM", "opcode": 0x3B, "stubbed": True})
            if unhandled_hits is not None:
                unhandled_hits.append({"opcode": 0x3B, "op": "RESTORE_MAP_BGM", "stubbed": True, "offset": start, "args": args})
        elif op in (0x3C, 0x3F):
            cmds.append({"offset": start, "op": "OPEN_SAVE_MENU", "opcode": op})
        elif op == 0x3D:
            cmds.append({"offset": start, "op": "RECALL_BGM", "opcode": 0x3D, "stubbed": True})
            if unhandled_hits is not None:
                unhandled_hits.append({"opcode": 0x3D, "op": "RECALL_BGM", "stubbed": True, "offset": start, "args": args})
        elif op == 0x3E:
            cmds.append({"offset": start, "op": "SNAP_CAMERA_TO_HERO", "opcode": 0x3E, "stubbed": True})
            if unhandled_hits is not None:
                unhandled_hits.append({"opcode": 0x3E, "op": "SNAP_CAMERA_TO_HERO", "stubbed": True, "offset": start, "args": args})
        elif op == 0x40:
            cmds.append({"offset": start, "op": "HIDE_HERO", "opcode": 0x40})
        elif op == 0x41:
            cmds.append({"offset": start, "op": "SHOW_HERO", "opcode": 0x41})
        elif op == 0x42 and len(args) >= 1:
            cmds.append({"offset": start, "op": "SHOW_PORTRAIT", "opcode": 0x42, "arg": args[0]})
        elif op == 0x43 and len(args) >= 3:
            cmds.append({"offset": start, "op": "SET_HERO_GFX", "opcode": 0x43, "hero_id": args[0], "sprite_id": args[1], "facing": args[2]})
        elif op == 0x44:
            cmds.append({"offset": start, "op": "TOGGLE_HERO", "opcode": 0x44})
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
            cmds.append({"offset": start, "op": "RESET_CAMERA", "opcode": 0x4C})
        elif op == 0x4D and len(args) >= 1:
            hid = args[0]
            cmds.append({
                "offset": start, "op": "REMOVE_EQUIP", "opcode": 0x4D, "stubbed": True,
                "hero_id": hid, "hero_name": heroes_by_id.get(hid, {}).get("name", f"Hero#{hid}"),
            })
            if unhandled_hits is not None:
                unhandled_hits.append({"opcode": 0x4D, "op": "REMOVE_EQUIP", "stubbed": True, "offset": start, "args": args})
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
            pal_var = (args[1] & 3) if args[0] < 0x80 else 0
            stype, sid, sfile = resolve_sprite_byte(args[0], spr_manifest, pal_var)
            cmds.append({
                "offset": start, "op": "SET_EVENT_GFX", "opcode": 0x54,
                "gfx_byte": args[0], "facing": args[1], "pal": args[1] & 3,
                "sprite_type": stype, "sprite_id": sid, "sprite_file": sfile,
            })
        elif op == 0x55:
            cmds.append({"offset": start, "op": "HIDE_EVENT", "opcode": 0x55})
        elif op == 0x56:
            cmds.append({"offset": start, "op": "SHOW_EVENT", "opcode": 0x56})
        elif op == 0x57:
            cmds.append({"offset": start, "op": "DISPLAY_TITLE", "opcode": 0x57})
        elif op == 0x58:
            cmds.append({"offset": start, "op": "EXIT_EVENT", "opcode": 0x58})
        elif op == 0x59 and len(args) >= 1:
            card_text = clean_ascii(bytes(args[:18]))
            cmds.append({"offset": start, "op": "DISPLAY_TEXT_CARD", "opcode": 0x59, "stubbed": True, "text": card_text})
            if unhandled_hits is not None:
                unhandled_hits.append({"opcode": 0x59, "op": "DISPLAY_TEXT_CARD", "stubbed": True, "offset": start, "args": args})
        elif op == 0x5A and len(args) >= 1:
            cmds.append({"offset": start, "op": "PLAY_CREDITS", "opcode": 0x5A, "credits_id": args[0]})
        elif op == 0x5B:
            cmds.append({"offset": start, "op": "INN_RESTORE", "opcode": 0x5B})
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

    if stubbed_in_rom:
        lines.extend([
            "",
            "## 3. Stubbed ROM-Only Opcodes (MIPS Disassembly & Safe Fallback Reference)",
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

    if unhandled_hits:
        lines.extend(["", "## 4. Unhandled / Stubbed Scenario Instances", ""])
        for hit in unhandled_hits[:100]:
            kind = f"STUBBED `{hit['op']}`" if hit.get("stubbed") else "UNHANDLED"
            lines.append(
                f"- `Map {hit['map_id']:02d} Event #{hit['event_id']} Page {hit['page_index']}` ({kind}): "
                f"`0x{hit['opcode']:02X}` @ `+{hit['offset']}` args=`{hit['args']}`"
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
) -> Dict[str, Any]:
    assets_dir = out_dir / "assets"
    data_dir = out_dir / "data"
    maps_data_dir = data_dir / "maps"
    data_dir.mkdir(parents=True, exist_ok=True)
    maps_data_dir.mkdir(parents=True, exist_ok=True)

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

    def compute_passability(g_l1, g_l2, g_l2_meta, p_meta):
        out = []
        for yy in range(len(g_l1)):
            prow = []
            for xx in range(len(g_l1[yy])):
                t1 = g_l1[yy][xx]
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

    def compute_overhead(g_l2, g_l2_meta, p_meta):
        out = []
        for yy in range(len(g_l2)):
            orow = []
            for xx in range(len(g_l2[yy])):
                v2 = g_l2[yy][xx]
                if v2 < 0:
                    orow.append(0)
                elif v2 < 200:
                    p2 = global_l2_pass[v2] if v2 < len(global_l2_pass) else 0
                    orow.append(1 if ((p2 & 0x80) == 0 and (p2 & 0x10) != 0) else 0)
                else:
                    m2 = g_l2_meta[yy][xx]
                    p2 = p_meta[m2] if 0 <= m2 < len(p_meta) else 0
                    orow.append(1 if ((p2 & 0x80) == 0 and (p2 & 0x20) != 0) else 0)
            out.append(orow)
        return out

    term_keys = [
        "level", "equip", "moves", "s_atk", "stuff", "str", "def", "sta",
        "int", "agi", "mojo", "hp", "mp", "attack", "juke", "elem_1",
        "elem_2", "elem_3", "none", "m_def", "currency", "whimsy",
    ]
    terminology = {
        key: clean_ascii(sys_data[0x1530 + idx * 6 : 0x1530 + (idx + 1) * 6])
        for idx, key in enumerate(term_keys)
    }

    mag_sz = struct.unpack_from("<I", sys_data, 0x0224)[0]
    mag_slots = sys_data[0x0228]
    itm_sz = struct.unpack_from("<I", sys_data, 0x0318)[0]
    itm_slots = sys_data[0x031C]
    her_sz = struct.unpack_from("<I", sys_data, 0x0420)[0]
    her_slots = sys_data[0x0424]
    cls_sz = struct.unpack_from("<I", sys_data, 0x043C)[0]
    cls_slots = sys_data[0x0440]
    mon_sz = struct.unpack_from("<I", sys_data, 0x0458)[0]
    mon_slots_cnt = sys_data[0x045C]
    num_sys_blocks = struct.unpack_from("<H", sys_data, 0x0584)[0]

    mag_off = 0x15B4
    itm_off = mag_off + mag_sz
    her_off = itm_off + itm_sz
    her_rec_off = her_off + 0x7C
    cls_off = her_off + her_sz
    mon_off = cls_off + cls_sz
    world_off = mon_off + mon_sz
    sys_start = world_off + 0x113

    magic_remap = list(sys_data[RMSYS_OFFSETS["magic_remap"][0] : RMSYS_OFFSETS["magic_remap"][0] + mag_slots])
    item_remap = list(sys_data[RMSYS_OFFSETS["item_remap"][0] : RMSYS_OFFSETS["item_remap"][0] + itm_slots])
    hero_remap = list(sys_data[RMSYS_OFFSETS["hero_remap"][0] : RMSYS_OFFSETS["hero_remap"][0] + her_slots])
    class_remap = list(sys_data[RMSYS_OFFSETS["class_remap"][0] : RMSYS_OFFSETS["class_remap"][0] + cls_slots])
    monster_remap = list(sys_data[RMSYS_OFFSETS["monster_remap"][0] : RMSYS_OFFSETS["monster_remap"][0] + mon_slots_cnt])

    classes: List[Dict[str, Any]] = []
    classes_by_id: Dict[int, Dict[str, Any]] = {}
    satk_magic_ids = set()
    for log_id in range(1, cls_slots):
        phys_id = class_remap[log_id]
        off = cls_off + phys_id * 52
        rec = sys_data[off : off + 52]
        if rec[0] == 0xDB:
            continue
        stat_mods = [struct.unpack_from("<b", rec, 12 + i)[0] for i in range(7)]
        s_atk_learns = [b for b in rec[20:28] if b > 0]
        satk_magic_ids.update(s_atk_learns)
        c_obj = {
            "id": log_id,
            "physical_index": phys_id,
            "name": clean_ascii(rec[:12]),
            "stat_mods": stat_mods,
            "ability_id": rec[19],
            "s_atk_learns": s_atk_learns,
            "raw_params": list(rec[12:52]),
        }
        classes.append(c_obj)
        classes_by_id[log_id] = c_obj

    magics: List[Dict[str, Any]] = []
    magics_by_id: Dict[int, Dict[str, Any]] = {}
    for log_id in range(1, mag_slots):
        phys_id = magic_remap[log_id]
        off = mag_off + phys_id * 40
        rec = sys_data[off : off + 40]
        if rec[0] == 0xDB:
            continue
        power = struct.unpack_from("<H", rec, 12)[0]
        effect_byte = rec[15]
        magic_mode = "heal" if effect_byte == 8 else ("attack" if (effect_byte & 3) in (0, 1) and power > 0 else "status")
        m_obj = {
            "id": log_id,
            "physical_index": phys_id,
            "name": clean_ascii(rec[:12]),
            "mp_cost": rec[14],
            "power": power,
            "target_flags": rec[14],
            "effect_type": effect_byte,
            "magic_mode": magic_mode,
            "element": rec[18],
            "is_satk": log_id in satk_magic_ids,
            "raw_params": list(rec[12:40]),
        }
        magics.append(m_obj)
        magics_by_id[log_id] = m_obj

    items: List[Dict[str, Any]] = []
    items_by_id: Dict[int, Dict[str, Any]] = {}
    slot_lo_map = {1: "rhand", 2: "body", 3: "lhand", 4: "head", 5: "acc", 6: "tool", 10: "consumable", 11: "key_item"}
    for log_id in range(1, itm_slots):
        phys_id = item_remap[log_id]
        off = itm_off + phys_id * 24
        rec = sys_data[off : off + 24]
        if rec[0] == 0xDB:
            continue
        item_type = rec[18]
        it_obj = {
            "id": log_id,
            "physical_index": phys_id,
            "name": clean_ascii(rec[:12]),
            "price": struct.unpack_from("<I", rec, 12)[0],
            "power": struct.unpack_from("<h", rec, 16)[0],
            "type": item_type,
            "slot_kind": slot_lo_map.get(item_type & 0x0F, "misc"),
            "equip_mask": rec[19],
            "raw_params": list(rec[12:24]),
        }
        items.append(it_obj)
        items_by_id[log_id] = it_obj

    heroes: List[Dict[str, Any]] = []
    heroes_by_id: Dict[int, Dict[str, Any]] = {}
    for log_id in range(1, her_slots):
        phys_id = hero_remap[log_id]
        off = her_rec_off + phys_id * 260
        rec = sys_data[off : off + 260]
        if rec[0] == 0xDB:
            continue
        spr_id = rec[12]
        growth = list(rec[13:20])
        init_level = max(1, rec[251])
        init_equip = list(rec[252:258])
        pal_var = rec[258] & 3
        class_id = (rec[258] >> 2) & 0x0F
        if str(spr_id) in spr_manifest.get("custom_characters", {}):
            spr_file = spr_manifest["custom_characters"][str(spr_id)]["file"]
        else:
            spr_file = spr_manifest.get("builtin_characters", {}).get(str(spr_id), {}).get("file", "char_builtin_01.png")
        learn_table = [
            {"magic_id": mid, "magic_name": magics_by_id[mid]["name"], "level": rec[20 + mid]}
            for mid in range(1, min(63, mag_slots))
            if rec[20 + mid] > 0 and mid in magics_by_id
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
                "mojo": calc_stats[5], "mdef": calc_stats[6],
            },
        }
        heroes.append(h_obj)
        heroes_by_id[log_id] = h_obj

    monsters: List[Dict[str, Any]] = []
    monsters_by_id: Dict[int, Dict[str, Any]] = {}
    mon_manifest_by_phys = {m.get("physical_index", m["id"] - 1): m for m in mon_manifest}
    for log_id in range(1, mon_slots_cnt):
        phys_id = monster_remap[log_id]
        off = mon_off + phys_id * 52
        rec = sys_data[off : off + 52]
        if rec[0] == 0xDB:
            continue
        gfx_id = rec[12]
        pal_idx = (rec[32] >> 1) & 3
        hp, mp, atk, df, agi, mdef, exp, gold = struct.unpack_from("<8H", rec, 14)
        drop_item_id = rec[31]
        m_art = mon_manifest_by_phys.get(phys_id, {})
        m_obj = {
            "id": log_id,
            "physical_index": phys_id,
            "name": clean_ascii(rec[:12]),
            "gfx_id": gfx_id,
            "palette_idx": pal_idx,
            "is_custom": gfx_id >= 0x64,
            "is_empty": m_art.get("is_empty", False),
            "sprite_file": m_art.get("sprite_file", ""),
            "width": m_art.get("width", 72),
            "height": m_art.get("height", 120),
            "hp": hp, "mp": mp, "atk": atk, "def": df, "agi": agi, "mdef": mdef,
            "exp": exp, "gold": gold,
            "drop_item_id": drop_item_id,
            "drop_item_name": items_by_id.get(drop_item_id, {}).get("name", "None") if drop_item_id else "None",
            "actions": list(rec[35:43]),
            "action_probs": list(rec[43:51]),
        }
        monsters.append(m_obj)
        monsters_by_id[log_id] = m_obj

    sys_blocks: Dict[int, Dict[str, Any]] = {}
    pos = sys_start
    for idx in range(num_sys_blocks):
        name = clean_ascii(sys_data[pos : pos + 12])
        mode = sys_data[pos + 12]
        if mode == 2:
            rec = sys_data[pos : pos + 19]
            bgm_id, rec_id, sub_mode, sub_id = rec[15], rec[16], rec[17], rec[18]
            tinfo = ts_manifest["primary_tilesets"][str(rec_id)]
            w, h = tinfo["default_width"], tinfo["default_height"]
            l1_raw = get_comdata_entry(exe_data, com_data, tinfo["l1_comdata"])
            l2_raw = get_comdata_entry(exe_data, com_data, tinfo["l2_comdata"]) if tinfo["l2_comdata"] is not None else b""
            c1, c2, pass_meta = tinfo["c1"], tinfo["c2"], tinfo["pass_meta"]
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
                "passable": compute_passability(grid_l1, grid_l2, grid_l2_meta, pass_meta),
            }
            pos += 19
        else:
            rec = sys_data[pos : pos + 32]
            bgm_id, rec_id = rec[15], rec[16]
            tinfo = ts_manifest["primary_tilesets"][str(rec_id)]
            c1, c2, pass_meta = tinfo["c1"], tinfo["c2"], tinfo["pass_meta"]
            x0, y0, w1, h1, s1 = struct.unpack_from("<BBBBH", sys_data, pos + 17)
            u0, v0, w2, h2, s2 = struct.unpack_from("<BBBBH", sys_data, pos + 23)
            sub_mode, sub_id, flags = rec[29], rec[30], rec[31]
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
                "passable": compute_passability(grid_l1, grid_l2, grid_l2_meta, pass_meta),
            }
            pos += 32 + l1_len + l2_len

    encounter_zones: List[Dict[str, Any]] = []
    for z_idx in range(max(0, num_sys_blocks - 1)):
        off = pos + z_idx * 58
        if off + 58 > len(sys_data):
            break
        rec = sys_data[off : off + 58]
        mon_slots = [b for b in rec[4:20] if 1 <= b <= 45]
        seen: List[int] = []
        for m_id in mon_slots:
            if m_id not in seen:
                seen.append(m_id)
        encounter_zones.append({
            "sys_index": z_idx + 1,
            "map_name": sys_blocks.get(z_idx + 1, {}).get("name", f"Zone#{z_idx + 1}"),
            "rate": rec[0] if rec[0] > 0 else 12,
            "battle_bg_id": rec[1] if rec[1] <= 10 else 0,
            "monster_ids": seen if seen else [1, 2, 3],
            "monster_names": [monsters_by_id[m]["name"] for m in (seen if seen else [1, 2, 3]) if m in monsters_by_id],
            "raw": list(rec),
        })

    map_to_sys = struct.unpack_from("<100H", sys_data, RMSYS_OFFSETS["map_to_sys"][0])
    map_to_sce = struct.unpack_from("<100H", sce_data, RMSCE_OFFSETS["map_to_sce"][0])
    map_names = {
        mid: sys_blocks[map_to_sys[mid]]["name"]
        for mid in range(100)
        if map_to_sys[mid] > 0 and map_to_sys[mid] in sys_blocks
    }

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
    pos = RMSCE_OFFSETS["sce_blocks_start"][0]
    b_idx = 0
    while pos + 14 <= len(sce_data) and b_idx < 32:
        blen = struct.unpack_from("<H", sce_data, pos)[0]
        if blen < 14:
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
        full_events_by_id: Dict[int, Dict[str, Any]] = {}
        full_events_list: List[Dict[str, Any]] = []
        while ep + 7 <= pos + blen:
            elen = struct.unpack_from("<H", sce_data, ep)[0]
            eid, ex, ey, npages, eflags = sce_data[ep + 2 : ep + 7]
            if elen == 7:
                raw_events.append({
                    "is_clone": True, "event_id": eid, "x": ex, "y": ey, "ref_id": npages,
                    "flags": eflags, "is_treasure": (eflags & 3) == 2, "is_overlay": bool(eflags & 0x20),
                })
            else:
                pages = []
                pp = ep + 7
                for pg_idx in range(npages):
                    plen = struct.unpack_from("<H", sce_data, pp)[0]
                    pages.append(parse_page_record(sce_data[pp : pp + plen], pg_idx, b_idx, eid))
                    pp += plen
                ev_obj = {
                    "is_clone": False, "event_id": eid, "x": ex, "y": ey, "flags": eflags,
                    "is_treasure": (eflags & 3) == 2, "is_overlay": bool(eflags & 0x20), "pages": pages,
                }
                raw_events.append(ev_obj)
                if eid not in full_events_by_id or ((full_events_by_id[eid]["flags"] & 3) != 1 and (eflags & 3) == 1):
                    full_events_by_id[eid] = ev_obj
                full_events_list.append(ev_obj)
            ep += elen

        resolved_events: List[Dict[str, Any]] = []
        for ev in raw_events:
            if not ev["is_clone"]:
                resolved_events.append(ev)
            else:
                ref_id = ev["ref_id"]
                target = full_events_by_id.get(ref_id)
                if target is None and ev["event_id"] in full_events_by_id:
                    target = full_events_by_id[ev["event_id"]]
                if target is None and ref_id < len(full_events_list):
                    target = full_events_list[ref_id]
                resolved_events.append({**ev, "pages": target["pages"] if target else []})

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
        map_json = {
            "map_id": map_id, "name": sblk["name"], "sys_index": sy, "sce_index": sc,
            "mode": sblk["mode"], "width": sblk["width"], "height": sblk["height"],
            "bgm_id": sblk["bgm_id"],
            "bgm_file": f"bgm_{sblk['bgm_id']:02d}.mid" if sblk["bgm_id"] > 0 else None,
            "bgm_ogg": f"bgm_{sblk['bgm_id']:02d}.ogg" if sblk["bgm_id"] > 0 else None,
            "tileset_rec_id": rec_id, "c1": sblk["c1"], "c2": sblk["c2"],
            "tileset_atlas": atlas_fname, "sub_mode": sub_mode, "sub_id": sub_id,
            "sub_tileset_file": sub_tileset_file, "sub_tile_map": sub_tile_map,
            "border_tile": sblk["border_tile"], "pass_meta": tinfo["pass_meta"],
            "passable": sblk["passable"], "layer2_above": sblk["layer2_above"],
            "encounter_zone": encounter_zones[sy - 1] if 1 <= sy <= len(encounter_zones) else None,
            "layer1": sblk["layer1"], "layer2": sblk["layer2"],
            "intro_event": eblk.get("intro_event", []), "events": eblk["events"],
        }
        write_text_if_changed(maps_data_dir / json_fname, json.dumps(map_json, indent=2))
        maps_payloads[map_id] = map_json
        map_directory.append({
            "map_id": map_id, "name": sblk["name"], "sys_index": sy, "sce_index": sc,
            "mode": sblk["mode"], "width": sblk["width"], "height": sblk["height"],
            "bgm_id": sblk["bgm_id"], "tileset_rec_id": rec_id, "tileset_atlas": atlas_fname,
            "sub_mode": sub_mode, "sub_id": sub_id,
            "intro_pages": len(eblk.get("intro_event", [])),
            "event_count": len(eblk["events"]), "json_file": json_fname,
        })

    game_title = clean_ascii(sys_data[0x06:0x18]) or "RPG Maker Game"
    title_text = clean_ascii(sys_data[0x0163:0x0175]) or game_title
    credit_vals = [clean_ascii(sys_data[0x01A5 + i * 18 : 0x01A5 + (i + 1) * 18]) for i in range(4)]
    title_raw = sys_data[0x1514:0x1524]
    title_edit = {
        "bg_id": title_raw[0], "bgm_id": title_raw[1],
        "text_enabled": bool(title_raw[2] & 1), "font": (title_raw[2] >> 1) & 3,
        "place": (title_raw[2] >> 3) & 3, "effect": title_raw[3] & 0x0F,
        "color": (title_raw[3] >> 4) & 0x0F, "title_text": title_text,
        "combined_title": f"NSK {title_text.replace('-', '').replace(' ', '')}" if "W A R R I O R" in title_text else title_text,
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

    start_map_id = struct.unpack_from("<H", sce_data, 0x07F8)[0] or 1
    init_party = [b for b in sce_data[0x0807:0x080B] if 1 <= b <= 7] or [1]
    system_json: Dict[str, Any] = {
        "game_title": game_title,
        "combined_title": title_edit["combined_title"],
        "edition": "Transcoded Edition",
        "engine": "PS1 RPG Maker (USA) [SLUS-00640]",
        "credits": {
            "game_design": credit_vals[0],
            "game_concept": credit_vals[1],
            "programmer": credit_vals[2],
            "thanks": credit_vals[3],
        },
        "startup": {
            "map_id": start_map_id,
            "map_name": map_names.get(start_map_id, "Map#1"),
            "x": sce_data[0x07FB], "y": sce_data[0x07FC], "facing": sce_data[0x07FD] & 3,
            "initial_party_hero_ids": init_party, "initial_gold": 0,
        },
        "title_edit": title_edit,
        "config": config_data,
        "gameplay_edit": gameplay_edit,
        "global_l2_atlas": global_l2_atlas_fname,
        "global_l2_pass_meta": global_l2_pass,
        "global_l2_coords": global_l2_coords,
        "map_objects": spr_manifest.get("map_objects", {}),
        "terminology": terminology,
        "heroes": heroes, "classes": classes, "items": items, "magics": magics, "monsters": monsters,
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
