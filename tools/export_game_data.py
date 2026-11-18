#!/usr/bin/env python3
"""
Export 100% of Project Shinbun ("- W A R R I O R -") system database, map grids,
and scenario event scripts from RMSYSA.dec (90,463 B) and RMSCEA.dec (122,211 B)
into clean JSON files under `output/data/`, and render full-resolution composite
map PNGs (Layer 1 + Layer 2 + Event Sprites) into `output/maps/` and `docs/assets/`.
"""

import json
import shutil
import struct
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
EXE_PATH = ROOT / "input" / "unpacked" / "iso" / "RPG3" / "RPG3.EXE"
COM_PATH = ROOT / "input" / "unpacked" / "iso" / "RPG3" / "COMDATA.BIN"
SYS_PATH = ROOT / "input" / "unpacked" / "saves" / "card3_BASLUS-00640RMSYSA.dec"
SCE_PATH = ROOT / "input" / "unpacked" / "saves" / "card4_BASLUS-00640RMSCEA.dec"

ASSETS_DIR = ROOT / "output" / "assets"
DATA_DIR = ROOT / "output" / "data"
MAPS_DATA_DIR = DATA_DIR / "maps"
MAPS_IMG_DIR = ROOT / "output" / "maps"
DOCS_ASSETS = ROOT / "docs" / "assets"


def clean_ascii(raw: bytes) -> str:
    out = []
    for b in raw:
        if b in (0x00, 0xFF, 0xDB):
            break
        if b == 0xA6:
            out.append("'")
        elif 32 <= b < 127:
            out.append(chr(b))
    return "".join(out).strip()


def get_comdata_entry(exe: bytes, com: bytes, idx: int) -> bytes:
    if idx is None or idx < 0 or idx >= 899:
        return b""
    off, sz = struct.unpack_from("<II", exe, 0x089C + idx * 8)
    return com[off : off + sz]


def decode_page_conditions(cond_bytes: bytes, items_by_id: dict, heroes_by_id: dict) -> list[dict]:
    """
    Decode variable-length event page conditions following `cbyte` (`cond_len = cbyte & 0x1F`):
      - 0x00..0x5F: 2 bytes [hi, lo] (switch_on/off 12-bit id, hero_in/not_in_party, has/not_has_item)
      - 0x60..0x7F: 3 bytes [b0, hi, lo] (gold_gte / gold_lt with 16-bit big-endian amount)
    """
    conds = []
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
        sub_hi = hi & 0x0F
        val = (sub_hi << 8) | lo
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


def resolve_sprite_byte(b2: int, spr_manifest: dict, pal_var: int = 0) -> tuple[str, int, str | None]:
    if b2 == 0x80:
        return "none", 0, None
    if b2 > 0x80:
        cid = b2 - 0x80
        if cid >= 0x45 and str(cid) in spr_manifest["custom_characters"]:
            return "custom_char", cid, spr_manifest["custom_characters"][str(cid)]["file"]
        binfo = spr_manifest["builtin_characters"].get(str(cid), {})
        vfiles = binfo.get("variant_files")
        if vfiles and 0 <= (pal_var & 3) < len(vfiles):
            return "builtin_char", cid, vfiles[pal_var & 3]
        return "builtin_char", cid, binfo.get("file")
    oinfo = spr_manifest["map_objects"].get(str(b2), {})
    vfiles = oinfo.get("variant_files")
    if vfiles and 0 <= (pal_var & 3) < len(vfiles):
        return "map_object", b2, vfiles[pal_var & 3]
    return "map_object", b2, oinfo.get("file")


def disassemble_bytecode(
    code: bytes,
    len_tbl: list[int],
    items_by_id: dict,
    magics_by_id: dict,
    heroes_by_id: dict,
    monsters_by_id: dict,
    map_names: dict,
    spr_manifest: dict,
) -> tuple[list[dict], list[str]]:
    """
    Disassemble PS1 RPG Maker event bytecode using the exact RPG3.EXE 0x80094278 length
    table plus variable-length rules (0x10, 0x32, 0x35, 0x36), and compute `branch_indices`
    matching 0x80044274.
    """
    cmds = []
    dialogues = []
    n = len(code)
    i = 0

    def read_cstring(pos: int) -> tuple[str, int]:
        chars = []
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
            style = code[i + 1]
            nlines = code[i + 2]
            pos = i + 3
            lines = []
            for _ in range(nlines):
                if pos >= n:
                    break
                line, pos = read_cstring(pos)
                lines.append(line)
            text = "\n".join(lines)
            if any(len(ln.strip()) > 0 for ln in lines):
                dialogues.append(text)
            cmds.append({
                "offset": start,
                "op": "MESSAGE",
                "opcode": 0x10,
                "style": style,
                "lines": lines,
                "text": text,
            })
            i = pos
            continue

        if op in (0x35, 0x36) and i + 1 < n:
            cnt = code[i + 1]
            pos = i + 2
            choices = []
            for _ in range(cnt):
                if pos >= n:
                    break
                ch_str, pos = read_cstring(pos)
                choices.append(ch_str)
            cmds.append({
                "offset": start,
                "op": "CHOICE" if op == 0x35 else "CHOICE_CONT",
                "opcode": op,
                "choices": choices,
            })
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
            tx, ty = args[3], args[4]
            cmds.append({
                "offset": start,
                "op": "TELEPORT",
                "opcode": 0x01,
                "dir": tdir,
                "transition": tdir,
                "map_id": mid,
                "map_name": map_names.get(mid, f"Map#{mid}"),
                "x": tx,
                "y": ty,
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
                "offset": start,
                "op": "FADE_SCREEN_TINT",
                "opcode": 0x0B,
                "speed": args[0],
                "r": args[1],
                "g": args[2],
                "b": args[3],
            })
        elif op == 0x0C and len(args) >= 4:
            cmds.append({
                "offset": start,
                "op": "SET_SCREEN_TINT",
                "opcode": 0x0C,
                "mode": args[0],
                "r": args[1],
                "g": args[2],
                "b": args[3],
            })
        elif op in (0x0D, 0x0E):
            cmds.append({"offset": start, "op": "RESTORE_SCREEN", "opcode": op})
        elif op == 0x0F and len(args) >= 2:
            cmds.append({
                "offset": start,
                "op": "CALL_EVENT",
                "opcode": 0x0F,
                "event_id": args[0],
                "page_num": args[1],
            })
        elif op == 0x11 and len(args) >= 1:
            cmds.append({"offset": start, "op": "PLAY_BGM", "opcode": 0x11, "bgm_id": args[0]})
        elif op == 0x12 and len(args) >= 1:
            cmds.append({"offset": start, "op": "SFX_TRIGGER", "opcode": 0x12, "sfx_id": args[0]})
        elif op == 0x13 and len(args) >= 1:
            cmds.append({"offset": start, "op": "SET_BGM_VOLUME", "opcode": 0x13, "level": args[0], "track_id": args[0]})
        elif op == 0x14 and len(args) >= 1:
            cmds.append({"offset": start, "op": "SET_BGM_TEMPO", "opcode": 0x14, "tempo_idx": args[0], "arg": args[0]})
        elif op == 0x15 and len(args) >= 2:
            cmds.append({"offset": start, "op": "SET_BGM_REVERB", "opcode": 0x15, "reverb_type": args[0], "reverb_depth": args[1], "tempo": args[0], "reverb": args[1]})
        elif op == 0x16 and len(args) >= 2:
            cmds.append({"offset": start, "op": "PLAY_SFX", "opcode": 0x16, "sfx_id": args[0], "param": args[1]})
        elif op in (0x18, 0x19) and len(args) >= 1:
            cmds.append({
                "offset": start,
                "op": "SPEED_UP" if op == 0x18 else "SLOW_DOWN",
                "opcode": op,
                "value": args[0],
                "delta": -args[0] if op == 0x18 else args[0],
            })
        elif op in (0x1A, 0x1B) and len(args) >= 1:
            iid = args[0]
            cmds.append({
                "offset": start,
                "op": "GIVE_ITEM" if op == 0x1A else "TAKE_ITEM",
                "opcode": op,
                "item_id": iid,
                "item_name": items_by_id.get(iid, {}).get("name", f"Item#{iid}"),
            })
        elif op == 0x1C and len(args) >= 3:
            amt = args[0] | (args[1] << 8) | (args[2] << 16)
            if amt & 0x800000:
                amt -= 0x1000000
            cmds.append({"offset": start, "op": "CHANGE_GOLD", "opcode": 0x1C, "amount": amt})
        elif op in (0x24, 0x25) and len(args) >= 2:
            amt = struct.unpack_from("<h", bytes(args[:2]), 0)[0]
            cmds.append({
                "offset": start,
                "op": "CHANGE_HP" if op == 0x24 else "CHANGE_MP",
                "opcode": op,
                "amount": amt,
            })
        elif op == 0x26 and len(args) >= 3:
            amt = args[0] | (args[1] << 8) | (args[2] << 16)
            cmds.append({"offset": start, "op": "GIVE_EXP", "opcode": 0x26, "amount": amt})
        elif op == 0x27:
            cmds.append({"offset": start, "op": "REVIVE_ALL", "opcode": 0x27})
        elif op == 0x2A:
            cmds.append({"offset": start, "op": "CURE_STATUS", "opcode": 0x2A})
        elif op in (0x2B, 0x2C) and len(args) >= 2:
            hid, mid = args[0], args[1]
            cmds.append({
                "offset": start,
                "op": "LEARN_MAGIC" if op == 0x2B else "FORGET_MAGIC",
                "opcode": op,
                "hero_id": hid,
                "hero_name": heroes_by_id.get(hid, {}).get("name", f"Hero#{hid}"),
                "magic_id": mid,
                "magic_name": magics_by_id.get(mid, {}).get("name", f"Juke#{mid}"),
            })
        elif op in (0x2D, 0x2E) and len(args) >= 8:
            shop_ids = [x for x in args[:8] if x > 0]
            cmds.append({
                "offset": start,
                "op": "SHOP" if op == 0x2D else "EQUIP_SHOP",
                "opcode": op,
                "item_ids": shop_ids,
                "item_names": [items_by_id.get(x, {}).get("name", f"Item#{x}") for x in shop_ids],
            })
        elif op in (0x30, 0x31) and len(args) >= 7:
            bg_id = args[0]
            mids = [x for x in args[1:7] if x > 0]
            no_flee = bool(args[7]) if (op == 0x31 and len(args) >= 8) else False
            cmds.append({
                "offset": start,
                "op": "BATTLE" if op == 0x30 else "BOSS_BATTLE",
                "opcode": op,
                "bg_id": bg_id,
                "monster_ids": mids,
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
        elif op in (0x3C, 0x3F):
            cmds.append({"offset": start, "op": "OPEN_SAVE_MENU", "opcode": op})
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
                "offset": start,
                "op": "ADD_PARTY" if op == 0x45 else "REMOVE_PARTY",
                "opcode": op,
                "hero_id": hid,
                "hero_name": heroes_by_id.get(hid, {}).get("name", f"Hero#{hid}"),
            })
        elif op == 0x47 and len(args) >= 4:
            hids = [x for x in args[:4] if x > 0]
            cmds.append({"offset": start, "op": "SET_PARTY", "opcode": 0x47, "hero_ids": hids})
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
                "offset": start,
                "op": "SET_EVENT_GFX",
                "opcode": 0x54,
                "gfx_byte": args[0],
                "facing": args[1],
                "pal": args[1] & 3,
                "sprite_type": stype,
                "sprite_id": sid,
                "sprite_file": sfile,
            })
        elif op == 0x55:
            cmds.append({"offset": start, "op": "HIDE_EVENT", "opcode": 0x55})
        elif op == 0x56:
            cmds.append({"offset": start, "op": "SHOW_EVENT", "opcode": 0x56})
        elif op == 0x57:
            cmds.append({"offset": start, "op": "DISPLAY_TITLE", "opcode": 0x57})
        elif op == 0x58:
            cmds.append({"offset": start, "op": "EXIT_EVENT", "opcode": 0x58})
        elif op == 0x5A and len(args) >= 1:
            cmds.append({"offset": start, "op": "PLAY_CREDITS", "opcode": 0x5A, "credits_id": args[0]})
        elif op == 0x5B:
            cmds.append({"offset": start, "op": "INN_RESTORE", "opcode": 0x5B})
        else:
            cmds.append({"offset": start, "op": f"OP_0x{op:02X}", "opcode": op, "args": args})

        i = nxt

    # Compute exact branch_indices for all 2-way (0x33/34/35/37) and 3-way (0x36/38) starters
    stack = []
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


def main():
    print("Loading RMSYSA.dec, RMSCEA.dec, RPG3.EXE, and COMDATA.BIN...")
    sys_data = SYS_PATH.read_bytes()
    sce_data = SCE_PATH.read_bytes()
    exe_data = EXE_PATH.read_bytes()
    com_data = COM_PATH.read_bytes()

    with open(ASSETS_DIR / "tilesets" / "manifest.json") as f:
        ts_manifest = json.load(f)
    with open(ASSETS_DIR / "sprites" / "manifest.json") as f:
        spr_manifest = json.load(f)
    with open(ASSETS_DIR / "monsters" / "manifest.json") as f:
        mon_manifest = json.load(f)

    global_l2_info = ts_manifest.get("global_l2", {})
    global_l2_atlas_fname = global_l2_info.get("atlas_file", "tileset_global_l2.png")
    global_l2_pass = global_l2_info.get("pass_meta", [])
    global_l2_coords = global_l2_info.get("tile_coords", [])
    if not global_l2_pass:
        t_addr_g = struct.unpack_from("<I", exe_data, 0x18)[0]
        off_g = (0x800944BC - t_addr_g) + 0x800
        global_l2_pass = list(exe_data[off_g : off_g + 194])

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
                    if ((p2 & 0x40) != 0 and (p2 & 0x80) == 0) or ((p1 & 0x80) == 0 and (p2 & 0x80) == 0):
                        prow.append(1)
                    else:
                        prow.append(0)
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

    DATA_DIR.mkdir(parents=True, exist_ok=True)
    MAPS_DATA_DIR.mkdir(parents=True, exist_ok=True)
    MAPS_IMG_DIR.mkdir(parents=True, exist_ok=True)
    DOCS_ASSETS.mkdir(parents=True, exist_ok=True)

    # 1. Terminology strings (22 x 6B at 0x1530)
    term_keys = [
        "level", "equip", "moves", "s_atk", "stuff", "str", "def", "sta",
        "int", "agi", "mojo", "hp", "mp", "attack", "juke", "elem_1",
        "elem_2", "elem_3", "none", "m_def", "currency", "whimsy"
    ]
    terminology = {}
    for idx, key in enumerate(term_keys):
        off = 0x1530 + idx * 6
        terminology[key] = clean_ascii(sys_data[off : off + 6])

    # 2. Logical-to-Physical Remap Tables in RMSYSA.dec
    magic_remap = list(sys_data[0x022A : 0x022A + 63])
    item_remap = list(sys_data[0x031E : 0x031E + 144])
    hero_remap = list(sys_data[0x0426 : 0x0426 + 8])
    class_remap = list(sys_data[0x0442 : 0x0442 + 14])
    monster_remap = list(sys_data[0x045E : 0x045E + 46])

    # 3. Classes / Skills (14 records of 52B at 0x35A8) - parse first so heroes/magics can cross-reference S ATKs & stat mods
    classes = []
    classes_by_id = {}
    satk_magic_ids = set()
    for log_id in range(1, 14):
        phys_id = class_remap[log_id]
        off = 0x35A8 + phys_id * 52
        rec = sys_data[off : off + 52]
        if rec[0] == 0xDB:
            continue
        name = clean_ascii(rec[:12])
        stat_mods = [struct.unpack_from("<b", rec, 12 + i)[0] for i in range(7)]
        ability_id = rec[19]
        s_atk_learns = [b for b in rec[20:28] if b > 0]
        satk_magic_ids.update(s_atk_learns)
        c_obj = {
            "id": log_id,
            "physical_index": phys_id,
            "name": name,
            "stat_mods": stat_mods,
            "ability_id": ability_id,
            "s_atk_learns": s_atk_learns,
            "raw_params": list(rec[12:52]),
        }
        classes.append(c_obj)
        classes_by_id[log_id] = c_obj

    # 4. Magics / Jukes / Moves (63 records of 40B at 0x15B4)
    magics = []
    magics_by_id = {}
    for log_id in range(1, 63):
        phys_id = magic_remap[log_id]
        off = 0x15B4 + phys_id * 40
        rec = sys_data[off : off + 40]
        if rec[0] == 0xDB:
            continue
        name = clean_ascii(rec[:12])
        power = struct.unpack_from("<H", rec, 12)[0]
        mp_cost = rec[14]
        effect_byte = rec[15]
        magic_mode = "heal" if effect_byte == 8 else ("attack" if (effect_byte & 3) in (0, 1) and power > 0 else "status")
        m_obj = {
            "id": log_id,
            "physical_index": phys_id,
            "name": name,
            "mp_cost": mp_cost,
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

    # 5. Items / Stuff (144 records of 24B at 0x1F8C)
    items = []
    items_by_id = {}
    slot_lo_map = {1: "rhand", 2: "body", 3: "lhand", 4: "head", 5: "acc", 6: "tool", 10: "consumable", 11: "key_item"}
    for log_id in range(1, 144):
        phys_id = item_remap[log_id]
        off = 0x1F8C + phys_id * 24
        rec = sys_data[off : off + 24]
        if rec[0] == 0xDB:
            continue
        name = clean_ascii(rec[:12])
        price = struct.unpack_from("<I", rec, 12)[0]
        power = struct.unpack_from("<h", rec, 16)[0]
        item_type = rec[18]
        equip_mask = rec[19]
        slot_kind = slot_lo_map.get(item_type & 0x0F, "misc")
        it_obj = {
            "id": log_id,
            "physical_index": phys_id,
            "name": name,
            "price": price,
            "power": power,
            "type": item_type,
            "slot_kind": slot_kind,
            "equip_mask": equip_mask,
            "raw_params": list(rec[12:24]),
        }
        items.append(it_obj)
        items_by_id[log_id] = it_obj

    # 6. Heroes / Party Characters (8 records of 260B at 0x2D88)
    heroes = []
    heroes_by_id = {}
    for log_id in range(1, 8):
        phys_id = hero_remap[log_id]
        off = 0x2D88 + phys_id * 260
        rec = sys_data[off : off + 260]
        if rec[0] == 0xDB:
            continue
        name = clean_ascii(rec[:12])
        spr_id = rec[12]
        growth = list(rec[13:20])  # [str, def, sta, int, agi, mojo, mdef]
        init_level = max(1, rec[251])
        init_equip = list(rec[252:258])  # [head, body, rhand, lhand, acc1, acc2]
        pal_var = rec[258] & 3
        class_id = (rec[258] >> 2) & 0x0F
        if str(spr_id) in spr_manifest["custom_characters"]:
            spr_file = spr_manifest["custom_characters"][str(spr_id)]["file"]
        else:
            spr_file = spr_manifest["builtin_characters"].get(str(spr_id), {}).get("file", "char_builtin_01.png")

        learn_table = []
        for mid in range(1, 63):
            lv_req = rec[20 + mid]
            if lv_req > 0 and mid in magics_by_id:
                learn_table.append({
                    "magic_id": mid,
                    "magic_name": magics_by_id[mid]["name"],
                    "level": lv_req,
                })

        smods = classes_by_id.get(class_id, {}).get("stat_mods", [0] * 7)
        calc_stats = []
        for k in range(7):
            g_val = max(0, min(99, growth[k] + smods[k]))
            flat = 10 if k in (0, 1) else (30 if k == 2 else 0)
            calc_stats.append(min(9999, max(1, g_val * init_level + flat)))

        h_obj = {
            "id": log_id,
            "physical_index": phys_id,
            "name": name,
            "sprite_id": spr_id,
            "sprite_file": spr_file,
            "palette_var": pal_var,
            "initial_level": init_level,
            "class_id": class_id,
            "class_name": classes_by_id.get(class_id, {}).get("name", "NSK Warrior"),
            "initial_equip_ids": init_equip,
            "initial_equip_slots": {
                "head": init_equip[0],
                "body": init_equip[1],
                "rhand": init_equip[2],
                "lhand": init_equip[3],
                "acc1": init_equip[4],
                "acc2": init_equip[5],
            },
            "initial_equip_names": [items_by_id.get(eid, {}).get("name", "None") for eid in init_equip if eid > 0],
            "growth": growth,
            "learn_table": learn_table,
            "initial_magic_ids": [entry["magic_id"] for entry in learn_table if entry["level"] <= init_level],
            "base_stats": {
                "str": calc_stats[0],
                "def": calc_stats[1],
                "sta": calc_stats[2],
                "hp": calc_stats[2],
                "int": calc_stats[3],
                "mp": calc_stats[3],
                "agi": calc_stats[4],
                "mojo": calc_stats[5],
                "mdef": calc_stats[6],
            },
        }
        heroes.append(h_obj)
        heroes_by_id[log_id] = h_obj

    # 7. Monsters (46 records of 52B at 0x3880)
    monsters = []
    monsters_by_id = {}
    mon_manifest_by_phys = {m.get("physical_index", m["id"] - 1): m for m in mon_manifest}
    for log_id in range(1, 46):
        phys_id = monster_remap[log_id]
        off = 0x3880 + phys_id * 52
        rec = sys_data[off : off + 52]
        if rec[0] == 0xDB:
            continue
        name = clean_ascii(rec[:12])
        gfx_id = rec[12]
        pal_idx = (rec[32] >> 1) & 3
        hp, mp, atk, df, agi, mdef, exp, gold = struct.unpack_from("<8H", rec, 14)
        drop_item_id = rec[31]
        m_art = mon_manifest_by_phys.get(phys_id, {})
        m_obj = {
            "id": log_id,
            "physical_index": phys_id,
            "name": name,
            "gfx_id": gfx_id,
            "palette_idx": pal_idx,
            "is_custom": gfx_id >= 0x64,
            "is_empty": m_art.get("is_empty", False),
            "sprite_file": m_art.get("sprite_file", ""),
            "width": m_art.get("width", 72),
            "height": m_art.get("height", 120),
            "hp": hp,
            "mp": mp,
            "atk": atk,
            "def": df,
            "agi": agi,
            "mdef": mdef,
            "exp": exp,
            "gold": gold,
            "drop_item_id": drop_item_id,
            "drop_item_name": items_by_id.get(drop_item_id, {}).get("name", "None") if drop_item_id else "None",
            "actions": list(rec[35:43]),
            "action_probs": list(rec[43:51]),
        }
        monsters.append(m_obj)
        monsters_by_id[log_id] = m_obj

    # 8. Walk all 34 SYS Map Blocks (0x42EB..0x159E4)
    sys_blocks = {}
    pos = 0x42EB
    for idx in range(34):
        name = clean_ascii(sys_data[pos : pos + 12])
        mode = sys_data[pos + 12]
        if mode == 2:
            rec = sys_data[pos : pos + 19]
            bgm_id = rec[15]
            rec_id = rec[16]
            sub_mode = rec[17]
            sub_id = rec[18]
            tinfo = ts_manifest["primary_tilesets"][str(rec_id)]
            w, h = tinfo["default_width"], tinfo["default_height"]
            l1_raw = get_comdata_entry(exe_data, com_data, tinfo["l1_comdata"])
            l2_raw = get_comdata_entry(exe_data, com_data, tinfo["l2_comdata"]) if tinfo["l2_comdata"] is not None else b""
            c1 = tinfo["c1"]
            c2 = tinfo["c2"]
            pass_meta = tinfo["pass_meta"]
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
            passable = compute_passability(grid_l1, grid_l2, grid_l2_meta, pass_meta)
            layer2_above = compute_overhead(grid_l2, grid_l2_meta, pass_meta)
            sys_blocks[idx] = {
                "sys_index": idx,
                "name": name,
                "mode": "template",
                "bgm_id": bgm_id,
                "tileset_rec_id": rec_id,
                "c1": c1,
                "c2": c2,
                "sub_mode": sub_mode,
                "sub_id": sub_id,
                "width": w,
                "height": h,
                "border_tile": 0,
                "layer1": grid_l1,
                "layer2": grid_l2,
                "layer2_above": layer2_above,
                "passable": passable,
            }
            pos += 19
        else:
            rec = sys_data[pos : pos + 32]
            bgm_id = rec[15]
            rec_id = rec[16]
            tinfo = ts_manifest["primary_tilesets"][str(rec_id)]
            c1 = tinfo["c1"]
            c2 = tinfo["c2"]
            pass_meta = tinfo["pass_meta"]
            x0, y0, w1, h1, s1 = struct.unpack_from("<BBBBH", sys_data, pos + 17)
            u0, v0, w2, h2, s2 = struct.unpack_from("<BBBBH", sys_data, pos + 23)
            sub_mode = rec[29]
            sub_id = rec[30]
            flags = rec[31]
            border_tile = 0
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
                        tid = l1_raw[ry * w1 + rx]
                        if (y0 + ry) < h and (x0 + rx) < w:
                            grid_l1[y0 + ry][x0 + rx] = tid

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

            passable = compute_passability(grid_l1, grid_l2, grid_l2_meta, pass_meta)
            layer2_above = compute_overhead(grid_l2, grid_l2_meta, pass_meta)

            sys_blocks[idx] = {
                "sys_index": idx,
                "name": name,
                "mode": "custom",
                "bgm_id": bgm_id,
                "tileset_rec_id": rec_id,
                "c1": c1,
                "c2": c2,
                "sub_mode": sub_mode,
                "sub_id": sub_id,
                "width": w,
                "height": h,
                "border_tile": border_tile,
                "layer1": grid_l1,
                "layer2": grid_l2,
                "layer2_above": layer2_above,
                "passable": passable,
            }
            pos += 32 + l1_len + l2_len

    # 9. Encounter Zones (33 records of 58B at 0x159E5..0x1615F, corresponding to SYS[1..33])
    encounter_zones = []
    for z_idx in range(33):
        off = 0x159E5 + z_idx * 58
        rec = sys_data[off : off + 58]
        # Extract non-zero monster IDs referenced in the zone record
        mon_slots = [b for b in rec[4:20] if 1 <= b <= 45]
        # Deduplicate preserving order
        seen = []
        for m_id in mon_slots:
            if m_id not in seen:
                seen.append(m_id)
        encounter_zones.append({
            "sys_index": z_idx + 1,
            "map_name": sys_blocks[z_idx + 1]["name"],
            "rate": rec[0] if rec[0] > 0 else 12,
            "battle_bg_id": rec[1] if rec[1] <= 10 else 0,
            "monster_ids": seen if seen else [1, 2, 3],
            "monster_names": [monsters_by_id[m]["name"] for m in (seen if seen else [1, 2, 3]) if m in monsters_by_id],
            "raw": list(rec),
        })

    # 10. Map Directory (Logical MapID 0..99 -> SYS block & SCE block)
    map_to_sys = struct.unpack_from("<100H", sys_data, 0x0588)
    map_to_sce = struct.unpack_from("<100H", sce_data, 0x0034)
    map_names = {}
    for mid in range(100):
        sy = map_to_sys[mid]
        if sy > 0 and sy in sys_blocks:
            map_names[mid] = sys_blocks[sy]["name"]

    # Load exact RPG3.EXE event bytecode length table (0x80094278, 92 entries)
    t_addr = struct.unpack_from("<I", exe_data, 0x18)[0]
    len_tbl_off = (0x80094278 - t_addr) + 0x800
    len_tbl = list(exe_data[len_tbl_off : len_tbl_off + 0x5C])

    move_type_names = [
        "still", "random", "left_right", "up_down", "close_up", "away", "step_only", "flashing"
    ]
    trigger_kind_names = {0: "none", 1: "touch", 2: "check", 3: "use_item", 4: "use_item"}

    def parse_page_record(rec_bytes: bytes, pg_idx: int) -> dict:
        b2, b3, b4, b5, cb = rec_bytes[2:7]
        cond_len = cb & 0x1F
        cond_raw = rec_bytes[7 : 7 + cond_len]
        code_raw = rec_bytes[7 + cond_len :]
        char_pal = b3 & 3
        initial_facing = (b3 >> 2) & 3
        move_type = (b3 >> 4) & 7
        fixed_facing = False
        move_speed_flag = bool(b3 & 0x80)
        trigger_kind = trigger_kind_names.get(b4 & 7, "none")
        trigger_dir_mask = b4 & 0x78
        is_ghost = bool(b4 & 0x80)
        spr_type, spr_id, spr_file = resolve_sprite_byte(b2, spr_manifest, char_pal)
        conds = decode_page_conditions(cond_raw, items_by_id, heroes_by_id)
        cmds, dlg = disassemble_bytecode(
            code_raw, len_tbl, items_by_id, magics_by_id, heroes_by_id, monsters_by_id, map_names, spr_manifest
        )
        return {
            "page_index": pg_idx,
            "gfx_byte": b2,
            "sprite_type": spr_type,
            "sprite_id": spr_id,
            "sprite_file": spr_file,
            "char_pal": char_pal,
            "initial_facing": initial_facing,
            "move_type": move_type,
            "move_name": move_type_names[move_type],
            "fixed_facing": fixed_facing,
            "move_speed_flag": move_speed_flag,
            "trigger_kind": trigger_kind,
            "trigger_dir_mask": trigger_dir_mask,
            "is_ghost": is_ghost,
            "required_item_id": b5 if (b4 & 7) in (3, 4) else 0,
            "move_byte": b3,
            "trigger_byte": b4,
            "extra_byte": b5,
            "cond_header": cb,
            "conditions": conds,
            "commands": cmds,
            "dialogues": dlg,
            "bytecode_hex": code_raw.hex(),
        }

    # 11. Walk all 32 SCE Scenario Blocks (0x082C..0x1DD63)
    sce_blocks = {}
    pos = 0x082C
    for b_idx in range(32):
        blen = struct.unpack_from("<H", sce_data, pos)[0]
        hdr_meta = list(sce_data[pos + 2 : pos + 7])
        pt_size = struct.unpack_from("<I", sce_data, pos + 7)[0]
        num_hdrs = struct.unpack_from("<H", sce_data, pos + 12)[0]

        # Parse map-load intro event pages (pt_records starting at pos + 14)
        intro_pages = []
        p = pos + 14
        for pg_idx in range(num_hdrs):
            rlen = struct.unpack_from("<H", sce_data, p)[0]
            rec_bytes = sce_data[p : p + rlen]
            if b_idx > 0 or rlen > 7:
                intro_pages.append(parse_page_record(rec_bytes, pg_idx))
            p += rlen

        # Parse events (full events with pages + 7-byte cloned event placements)
        ep = pos + 7 + pt_size
        raw_events = []
        full_events_by_id = {}
        full_events_list = []

        while ep < pos + blen:
            elen = struct.unpack_from("<H", sce_data, ep)[0]
            eid, ex, ey, npages, eflags = sce_data[ep + 2 : ep + 7]
            if elen == 7:
                raw_events.append({
                    "is_clone": True,
                    "event_id": eid,
                    "x": ex,
                    "y": ey,
                    "ref_id": npages,
                    "flags": eflags,
                    "is_treasure": (eflags & 3) == 2,
                    "is_overlay": bool(eflags & 0x20),
                })
            else:
                pages = []
                pp = ep + 7
                for pg_idx in range(npages):
                    plen = struct.unpack_from("<H", sce_data, pp)[0]
                    rec_bytes = sce_data[pp : pp + plen]
                    pages.append(parse_page_record(rec_bytes, pg_idx))
                    pp += plen

                ev_obj = {
                    "is_clone": False,
                    "event_id": eid,
                    "x": ex,
                    "y": ey,
                    "flags": eflags,
                    "is_treasure": (eflags & 3) == 2,
                    "is_overlay": bool(eflags & 0x20),
                    "pages": pages,
                }
                raw_events.append(ev_obj)
                if eid not in full_events_by_id or ((full_events_by_id[eid]["flags"] & 3) != 1 and (eflags & 3) == 1):
                    full_events_by_id[eid] = ev_obj
                full_events_list.append(ev_obj)
            ep += elen

        # Resolve cloned 7-byte events to their referenced event's pages
        resolved_events = []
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
                resolved_events.append({
                    "is_clone": True,
                    "event_id": ev["event_id"],
                    "x": ev["x"],
                    "y": ev["y"],
                    "ref_id": ref_id,
                    "flags": ev["flags"],
                    "is_treasure": ev["is_treasure"],
                    "is_overlay": ev["is_overlay"],
                    "pages": target["pages"] if target else [],
                })

        sce_blocks[b_idx] = {
            "sce_index": b_idx,
            "byte_offset": pos,
            "byte_length": blen,
            "header_meta": hdr_meta,
            "intro_event": intro_pages,
            "events": resolved_events,
        }
        pos += blen

    # 12. Build per-map JSON files and render full-resolution map PNGs
    map_directory = []
    atlas_cache = {}
    sprite_img_cache = {}

    def get_atlas_img(atlas_fname: str) -> Image.Image:
        if atlas_fname not in atlas_cache:
            atlas_cache[atlas_fname] = Image.open(ASSETS_DIR / "tilesets" / atlas_fname).convert("RGBA")
        return atlas_cache[atlas_fname]

    def get_sprite_img(spr_fname: str) -> Image.Image:
        if spr_fname not in sprite_img_cache:
            p = ASSETS_DIR / "sprites" / spr_fname
            if p.exists():
                sprite_img_cache[spr_fname] = Image.open(p).convert("RGBA")
            else:
                sprite_img_cache[spr_fname] = None
        return sprite_img_cache[spr_fname]

    def eval_initial_conditions(pg: dict) -> bool:
        for c in pg.get("conditions", []):
            ctype = c.get("type")
            if ctype == "switch_on":
                return False
            elif ctype == "switch_off":
                continue
            elif ctype == "hero_in_party":
                if c.get("hero_id") != 1:
                    return False
            elif ctype == "hero_not_in_party":
                if c.get("hero_id") == 1:
                    return False
            elif ctype == "has_item":
                return False
            elif ctype == "not_has_item":
                continue
            elif ctype == "gold_gte":
                if 0 < c.get("amount", 0):
                    return False
            elif ctype == "gold_lt":
                if not (0 < c.get("amount", 0)):
                    return False
        return True

    showcase_maps = {
        1: "map_01_NSK_Entrance.png",
        2: "map_02_Cafeteria.png",
        3: "map_03_Office.png",
        7: "map_07_Screw_Mach_1.png",
        9: "map_09_Heat_Treat.png",
        14: "map_14_Assembly.png",
        18: "map_18_AntiFriction.png",
        21: "map_21_Nether_NSK_5.png",
    }
    rendered_thumbnails = []

    for map_id in range(1, 37):
        sy = map_to_sys[map_id]
        sc = map_to_sce[map_id]
        if sy == 0 or sy not in sys_blocks:
            continue

        sblk = sys_blocks[sy]
        eblk = sce_blocks.get(sc, {"intro_event": [], "events": []})
        w, h = sblk["width"], sblk["height"]
        rec_id = sblk["tileset_rec_id"]
        tinfo = ts_manifest["primary_tilesets"][str(rec_id)]
        atlas_fname = tinfo["atlas_file"]
        pass_meta = tinfo["pass_meta"]
        enc_zone = encounter_zones[sy - 1] if 1 <= sy <= len(encounter_zones) else None

        sub_mode = sblk["sub_mode"]
        sub_id = sblk["sub_id"]
        sub_tileset_file = None
        sub_tile_map = None
        if sub_mode == 1 and str(sub_id) in ts_manifest.get("sub_tilesets", {}):
            sub_info = ts_manifest["sub_tilesets"][str(sub_id)]
            if sub_info.get("atlas_file") and sub_info.get("tile_map"):
                sub_tileset_file = sub_info["atlas_file"]
                sub_tile_map = sub_info["tile_map"]

        safe_name = "".join(c if c.isalnum() else "_" for c in sblk["name"]).strip("_")
        json_fname = f"map_{map_id:02d}_{safe_name}.json"
        png_fname = f"map_{map_id:02d}_{safe_name}.png"

        map_json = {
            "map_id": map_id,
            "name": sblk["name"],
            "sys_index": sy,
            "sce_index": sc,
            "mode": sblk["mode"],
            "width": w,
            "height": h,
            "bgm_id": sblk["bgm_id"],
            "bgm_file": f"bgm_{sblk['bgm_id']:02d}.mid" if sblk["bgm_id"] > 0 else None,
            "bgm_ogg": f"bgm_{sblk['bgm_id']:02d}.ogg" if sblk["bgm_id"] > 0 else None,
            "tileset_rec_id": rec_id,
            "c1": sblk["c1"],
            "c2": sblk["c2"],
            "tileset_atlas": atlas_fname,
            "sub_mode": sub_mode,
            "sub_id": sub_id,
            "sub_tileset_file": sub_tileset_file,
            "sub_tile_map": sub_tile_map,
            "border_tile": sblk["border_tile"],
            "pass_meta": pass_meta,
            "passable": sblk["passable"],
            "layer2_above": sblk["layer2_above"],
            "encounter_zone": enc_zone,
            "layer1": sblk["layer1"],
            "layer2": sblk["layer2"],
            "intro_event": eblk.get("intro_event", []),
            "events": eblk["events"],
        }

        with open(MAPS_DATA_DIR / json_fname, "w") as f:
            json.dump(map_json, f, indent=2)

        # Render full-resolution composite PNG (Sub + Layer 1 + Lower Layer 2 -> Events -> Overhead Layer 2)
        atlas_img = get_atlas_img(atlas_fname)
        global_l2_img = get_atlas_img(global_l2_atlas_fname)
        sub_atlas_img = get_atlas_img(sub_tileset_file) if sub_tileset_file else None
        map_img = Image.new("RGBA", (w * 24, h * 24), (0, 0, 0, 255))

        tile_slice_cache = {}
        gl2_slice_cache = {}
        sub_slice_cache = {}

        def get_tile_slice(tid: int) -> Image.Image:
            if tid not in tile_slice_cache:
                tx = (tid % 10) * 24
                ty = (tid // 10) * 24
                if ty + 24 <= atlas_img.height:
                    tile_slice_cache[tid] = atlas_img.crop((tx, ty, tx + 24, ty + 24))
                else:
                    tile_slice_cache[tid] = None
            return tile_slice_cache[tid]

        def get_gl2_slice(tid: int) -> Image.Image:
            if tid not in gl2_slice_cache:
                if 0 <= tid < len(global_l2_coords):
                    tx = global_l2_coords[tid][0] * 24
                    ty = global_l2_coords[tid][1] * 24
                else:
                    tx = (tid % 10) * 24
                    ty = (tid // 10) * 24
                if ty + 24 <= global_l2_img.height:
                    gl2_slice_cache[tid] = global_l2_img.crop((tx, ty, tx + 24, ty + 24))
                else:
                    gl2_slice_cache[tid] = None
            return gl2_slice_cache[tid]

        def get_sub_slice(tid: int) -> Image.Image:
            if tid not in sub_slice_cache:
                tx = (tid % 10) * 24
                ty = (tid // 10) * 24
                if sub_atlas_img is not None and ty + 24 <= sub_atlas_img.height:
                    sub_slice_cache[tid] = sub_atlas_img.crop((tx, ty, tx + 24, ty + 24))
                else:
                    sub_slice_cache[tid] = None
            return sub_slice_cache[tid]

        for ry in range(h):
            row1 = sblk["layer1"][ry]
            row2 = sblk["layer2"][ry]
            row2_above = sblk["layer2_above"][ry]
            for rx in range(w):
                if sub_atlas_img is not None and sub_tile_map:
                    sub_tid = sub_tile_map[(rx % 13) + (ry % 10) * 13]
                    st = get_sub_slice(sub_tid)
                    if st is not None:
                        map_img.paste(st, (rx * 24, ry * 24), st)
                tid1 = row1[rx]
                if sub_mode != 1 or tid1 != 0:
                    t1 = get_tile_slice(tid1)
                    if t1 is not None:
                        map_img.paste(t1, (rx * 24, ry * 24), t1)
                tid2 = row2[rx]
                if tid2 >= 0 and row2_above[rx] == 0:
                    t2 = get_gl2_slice(tid2) if tid2 < 200 else get_tile_slice(tid2)
                    if t2 is not None:
                        map_img.paste(t2, (rx * 24, ry * 24), t2)

        # Draw Event Sprites (strict P0..P(N-1) first page whose initial conditions pass, Y-sorted)
        dir_to_row = {0: 2, 1: 1, 2: 0, 3: 1}
        sorted_events = sorted(eblk["events"], key=lambda e: (e["y"], e["x"]))
        for ev in sorted_events:
            pages = ev.get("pages", [])
            if not pages:
                continue
            default_pg = None
            for pg in pages:
                if eval_initial_conditions(pg):
                    default_pg = pg
                    break
            if default_pg is None:
                continue
            sfile = default_pg.get("sprite_file")
            stype = default_pg.get("sprite_type")
            if not sfile or stype == "none":
                continue
            simg = get_sprite_img(sfile)
            if simg is None:
                continue
            ex, ey = ev["x"], ev["y"]
            if stype in ("builtin_char", "custom_char"):
                fdir = default_pg.get("initial_facing", 2)
                frow = dir_to_row.get(fdir, 0)
                frame = simg.crop((24, frow * 32, 48, (frow + 1) * 32))
                if fdir == 1:
                    frame = frame.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
                px = ex * 24
                py = ey * 24 - 8
                if 0 <= px < map_img.width and 0 <= py < map_img.height:
                    map_img.paste(frame, (px, py), frame)
            elif stype == "map_object":
                px = ex * 24
                py = ey * 24 - (simg.height - 24)
                if 0 <= px < map_img.width and 0 <= py < map_img.height:
                    map_img.paste(simg, (px, py), simg)

        # Draw Overhead L2 tiles (GL2 0x10 / Local 0x20/0x60) above sprites
        for ry in range(h):
            row2 = sblk["layer2"][ry]
            row2_above = sblk["layer2_above"][ry]
            for rx in range(w):
                if row2_above[rx] == 1 and row2[rx] >= 0:
                    tid2 = row2[rx]
                    t2 = get_gl2_slice(tid2) if tid2 < 200 else get_tile_slice(tid2)
                    if t2 is not None:
                        map_img.paste(t2, (rx * 24, ry * 24), t2)

        map_img.save(MAPS_IMG_DIR / png_fname)
        if map_id in showcase_maps:
            shutil.copy2(MAPS_IMG_DIR / png_fname, DOCS_ASSETS / showcase_maps[map_id])
            thumb = map_img.copy()
            thumb.thumbnail((320, 320), Image.Resampling.LANCZOS)
            rendered_thumbnails.append((f"Map {map_id:02d}: {sblk['name']} ({w}x{h})", thumb))

        map_directory.append({
            "map_id": map_id,
            "name": sblk["name"],
            "sys_index": sy,
            "sce_index": sc,
            "mode": sblk["mode"],
            "width": w,
            "height": h,
            "bgm_id": sblk["bgm_id"],
            "tileset_rec_id": rec_id,
            "tileset_atlas": atlas_fname,
            "sub_mode": sub_mode,
            "sub_id": sub_id,
            "intro_pages": len(eblk.get("intro_event", [])),
            "event_count": len(eblk["events"]),
            "json_file": json_fname,
            "png_file": png_fname,
        })

    # Build 4x2 showcase overview image in docs/assets/maps_overview.png
    if rendered_thumbnails:
        overview = Image.new("RGBA", (4 * 340, 2 * 350), (18, 20, 26, 255))
        odraw = ImageDraw.Draw(overview)
        for idx, (label, thumb) in enumerate(rendered_thumbnails[:8]):
            gx = (idx % 4) * 340 + 10
            gy = (idx // 4) * 350 + 10
            odraw.rectangle([gx - 2, gy - 2, gx + 324, gy + 336], outline=(70, 80, 100, 255), width=1)
            ox = gx + (320 - thumb.width) // 2
            oy = gy + 18 + (314 - thumb.height) // 2
            overview.paste(thumb, (ox, oy), thumb)
            odraw.text((gx + 4, gy + 2), label, fill=(240, 220, 140, 255))
        overview.save(DOCS_ASSETS / "maps_overview.png")

    # 13. Parse Title Edit, Config, Gameplay Edit & Startup Point, then save system.json / scenario.json
    title_raw = sys_data[0x1514:0x1524]
    title_edit = {
        "bg_id": title_raw[0],
        "bgm_id": title_raw[1],
        "text_enabled": bool(title_raw[2] & 1),
        "font": (title_raw[2] >> 1) & 3,
        "place": (title_raw[2] >> 3) & 3,
        "effect": title_raw[3] & 0x0F,
        "color": (title_raw[3] >> 4) & 0x0F,
        "title_text": "- W A R R I O R -",
        "combined_title": "NSK WARRIOR",
    }
    cfg_raw = sys_data[0x1524:0x152C]
    config_data = {
        "edit_bgm": cfg_raw[0],
        "sound_mode": "stereo" if (cfg_raw[1] & 3) == 2 else "mono",
        "cursor_speed": (cfg_raw[1] >> 4) & 7,
        "collision_sfx": cfg_raw[2],
        "message_sfx": cfg_raw[3],
        "level_up_sfx": cfg_raw[4],
    }
    gp_raw = sys_data[0x152C]
    gameplay_edit = {
        "special_attacks": bool(gp_raw & 1),
        "use_of_class": bool(gp_raw & 2),
        "m_def": bool(gp_raw & 4),
        "abilities": bool(gp_raw & 8),
        "monster_appearance_mode": bool(gp_raw & 16),
        "raw_flags": gp_raw,
    }

    start_map_id = struct.unpack_from("<H", sce_data, 0x07F8)[0] or 1
    start_x = sce_data[0x07FB]
    start_y = sce_data[0x07FC]
    start_facing = sce_data[0x07FD] & 3
    init_party = [b for b in sce_data[0x0807:0x080B] if 1 <= b <= 7]
    if not init_party:
        init_party = [1]

    system_json = {
        "game_title": "- W A R R I O R -",
        "combined_title": "NSK WARRIOR",
        "edition": "KEEN FINE Edition",
        "engine": "PS1 RPG Maker (USA) [SLUS-00640]",
        "credits": {
            "game_design": "molasses prod.",
            "game_concept": "Colby Shenkle",
            "programmer": "James Coburn",
            "thanks": "Matt Olsen",
        },
        "startup": {
            "map_id": start_map_id,
            "map_name": map_names.get(start_map_id, "NSK Entrance"),
            "x": start_x,
            "y": start_y,
            "facing": start_facing,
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
        "terminology": terminology,
        "heroes": heroes,
        "classes": classes,
        "items": items,
        "magics": magics,
        "monsters": monsters,
        "encounter_zones": encounter_zones,
        "map_directory": map_directory,
    }
    with open(DATA_DIR / "system.json", "w") as f:
        json.dump(system_json, f, indent=2)

    scenario_summary = {
        "total_sce_blocks": len(sce_blocks),
        "total_maps": len(map_directory),
        "total_events": sum(m["event_count"] for m in map_directory),
        "maps": map_directory,
    }
    with open(DATA_DIR / "scenario.json", "w") as f:
        json.dump(scenario_summary, f, indent=2)

    print(
        f"Exported system.json ({len(heroes)} heroes, {len(classes)} classes, {len(items)} items, "
        f"{len(magics)} magics, {len(monsters)} monsters) and {len(map_directory)} full map JSONs + PNGs!"
    )


if __name__ == "__main__":
    main()
