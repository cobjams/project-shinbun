#!/usr/bin/env python3
"""Reusable PS1 RPG Maker (SLUS-00640) ROM & .mcr inspection helper (Python 3.8+).

Subcommands:
  disasm <addr>             Disassemble RPG3.EXE starting at a RAM address.
  opcode <hex_op>           Look up an event opcode in unhandled_opcodes_audit.md and disassemble it.
  find-offset <imm>         Scan RPG3.EXE for memory ops using immediate offset <imm>.
  strings <iso_file> <str>  Search an ISO file (e.g. RPG3.EXE, OVERLAY.BIN) for a string.
  mcr-event <map> <event>   Inspect raw .mcr RMSCE page bytes for a map event.
"""

from __future__ import annotations

import argparse
import re
import struct
import sys
from pathlib import Path
from typing import Dict, List, Optional, Tuple

ROOT = Path(__file__).resolve().parents[4]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from converter.inspect_rom import find_rom_image
from converter.mcr_transcoder.data_exporter import parse_rmsce_header
from converter.mcr_transcoder.mcr_reader import (
    catalog_mcr_cards,
    decompress_save_slot,
    select_game_pair,
)
from converter.rom_extractor.iso_reader import DiscImageReader

DEFAULT_ROM_DIR = ROOT / "input" / "rom"
DEFAULT_MCR_DIR = ROOT / "input" / "memory_cards"
DEFAULT_AUDIT_MD = ROOT / "converter" / "unhandled_opcodes_audit.md"

REGS = [
    "zero", "at", "v0", "v1", "a0", "a1", "a2", "a3",
    "t0", "t1", "t2", "t3", "t4", "t5", "t6", "t7",
    "s0", "s1", "s2", "s3", "s4", "s5", "s6", "s7",
    "t8", "t9", "k0", "k1", "gp", "sp", "fp", "ra",
]

SPECIAL_OPS: Dict[int, str] = {
    0x00: "sll", 0x02: "srl", 0x03: "sra",
    0x04: "sllv", 0x06: "srlv", 0x07: "srav",
    0x08: "jr", 0x09: "jalr",
    0x10: "mfhi", 0x12: "mflo",
    0x18: "mult", 0x19: "multu", 0x1A: "div", 0x1B: "divu",
    0x20: "add", 0x21: "addu", 0x22: "sub", 0x23: "subu",
    0x24: "and", 0x25: "or", 0x26: "xor", 0x27: "nor",
    0x2A: "slt", 0x2B: "sltu",
}

REGIMM_OPS: Dict[int, str] = {
    0x00: "bltz", 0x01: "bgez", 0x10: "bltzal", 0x11: "bgezal",
}

I_OPS: Dict[int, str] = {
    0x08: "addi", 0x09: "addiu", 0x0A: "slti", 0x0B: "sltiu",
    0x0C: "andi", 0x0D: "ori", 0x0E: "xori", 0x0F: "lui",
    0x20: "lb", 0x21: "lh", 0x22: "lwl", 0x23: "lw",
    0x24: "lbu", 0x25: "lhu", 0x26: "lwr",
    0x28: "sb", 0x29: "sh", 0x2A: "swl", 0x2B: "sw", 0x2E: "swr",
}

MEM_OPCODES: Dict[str, int] = {
    "lb": 0x20, "lh": 0x21, "lwl": 0x22, "lw": 0x23,
    "lbu": 0x24, "lhu": 0x25, "lwr": 0x26,
    "sb": 0x28, "sh": 0x29, "swl": 0x2A, "sw": 0x2B, "swr": 0x2E,
}


def disasm_word(word: int, pc: int) -> str:
    if word == 0:
        return "nop"
    op = (word >> 26) & 0x3F
    rs = (word >> 21) & 0x1F
    rt = (word >> 16) & 0x1F
    rd = (word >> 11) & 0x1F
    sh = (word >> 6) & 0x1F
    fn = word & 0x3F
    imm = word & 0xFFFF
    simm = imm - 0x10000 if imm & 0x8000 else imm

    if op == 0:
        mnem = SPECIAL_OPS.get(fn, "spec_%02x" % fn)
        if fn in (0x00, 0x02, 0x03):
            return "%s %s, %s, %d" % (mnem, REGS[rd], REGS[rt], sh)
        if fn == 0x08:
            return "jr %s" % REGS[rs]
        if fn == 0x09:
            return "jalr %s, %s" % (REGS[rd], REGS[rs])
        if fn in (0x10, 0x12):
            return "%s %s" % (mnem, REGS[rd])
        if fn in (0x18, 0x19, 0x1A, 0x1B):
            return "%s %s, %s" % (mnem, REGS[rs], REGS[rt])
        if fn in (0x04, 0x06, 0x07):
            return "%s %s, %s, %s" % (mnem, REGS[rd], REGS[rt], REGS[rs])
        return "%s %s, %s, %s" % (mnem, REGS[rd], REGS[rs], REGS[rt])
    if op == 1:
        mnem = REGIMM_OPS.get(rt, "regimm_%02x" % rt)
        return "%s %s, 0x%08x" % (mnem, REGS[rs], pc + 4 + (simm << 2))
    if op in (2, 3):
        tgt = (pc & 0xF0000000) | ((word & 0x03FFFFFF) << 2)
        return "%s 0x%08x" % ("j" if op == 2 else "jal", tgt)
    if op in (4, 5):
        return "%s %s, %s, 0x%08x" % ("beq" if op == 4 else "bne", REGS[rs], REGS[rt], pc + 4 + (simm << 2))
    if op in (6, 7):
        return "%s %s, 0x%08x" % ("blez" if op == 6 else "bgtz", REGS[rs], pc + 4 + (simm << 2))
    mnem = I_OPS.get(op, "op_%02x" % op)
    if op == 0x0F:
        return "lui %s, 0x%04x" % (REGS[rt], imm)
    if op >= 0x20:
        return "%s %s, %d(%s)" % (mnem, REGS[rt], simm, REGS[rs])
    if op in (0x0C, 0x0D, 0x0E):
        return "%s %s, %s, 0x%04x" % (mnem, REGS[rt], REGS[rs], imm)
    return "%s %s, %s, %d" % (mnem, REGS[rt], REGS[rs], simm)


def parse_int(raw: str) -> int:
    return int(raw, 0)


def _read_iso_entry(rom_arg: Optional[Path], iso_name: str) -> Tuple[str, bytes]:
    rom_path = find_rom_image(rom_arg, DEFAULT_ROM_DIR)
    norm = iso_name.strip().upper().lstrip("/")
    with DiscImageReader(rom_path) as reader:
        _, entries = reader.walk_iso9660()
        matches = [
            e for e in entries
            if e.path.upper().lstrip("/") == norm
            or e.path.upper().endswith("/" + norm)
        ]
        if not matches:
            avail = ", ".join(e.path for e in entries if "." in e.path)
            raise FileNotFoundError("ISO file %r not found. Available: %s" % (iso_name, avail))
        entry = matches[0]
        return entry.path, reader.read_file(entry)


def _load_exe(rom_arg: Optional[Path]) -> Tuple[bytes, int]:
    _, exe = _read_iso_entry(rom_arg, "/RPG3/RPG3.EXE")
    t_addr = struct.unpack_from("<I", exe, 0x18)[0]
    return exe, t_addr


def _dump_range(exe: bytes, t_addr: int, start_ram: int, count: int) -> None:
    print("=== 0x%08x (%d insns, t_addr=0x%08x) ===" % (start_ram, count, t_addr))
    for i in range(count):
        pc = start_ram + i * 4
        off = (pc - t_addr) + 0x800
        if off < 0x800 or off + 4 > len(exe):
            print("  0x%08x: <out of range off=0x%x>" % (pc, off))
            break
        w = struct.unpack_from("<I", exe, off)[0]
        print("  0x%08x: %08x  %s" % (pc, w, disasm_word(w, pc)))


def _lookup_opcode_handler(opcode: int, audit_path: Path = DEFAULT_AUDIT_MD) -> Tuple[int, str]:
    target = "0x%02X" % (opcode & 0xFF)
    row_re = re.compile(
        r"^\|\s*`(?P<op>0x[0-9A-Fa-f]+)`\s*\|\s*`[^`]+`\s*\|\s*`(?P<addr>0x[0-9A-Fa-f]+)`\s*\|\s*`(?P<name>[^`]+)`"
    )
    for line in audit_path.read_text(encoding="utf-8").splitlines():
        m = row_re.match(line.strip())
        if m and m.group("op").lower() == target.lower():
            return int(m.group("addr"), 16), m.group("name")
    raise KeyError("Opcode %s not found in %s" % (target, audit_path))


def cmd_disasm(args: argparse.Namespace) -> int:
    exe, t_addr = _load_exe(args.rom)
    _dump_range(exe, t_addr, parse_int(args.addr), args.count)
    return 0


def cmd_opcode(args: argparse.Namespace) -> int:
    op_val = parse_int(args.hex_op)
    addr, name = _lookup_opcode_handler(op_val)
    print("Opcode 0x%02X (%s) -> handler 0x%08x" % (op_val & 0xFF, name, addr))
    exe, t_addr = _load_exe(args.rom)
    _dump_range(exe, t_addr, addr, args.count)
    return 0


def cmd_find_offset(args: argparse.Namespace) -> int:
    exe, t_addr = _load_exe(args.rom)
    target_imm = parse_int(args.imm) & 0xFFFF
    near_imm: Optional[int] = (parse_int(args.near_imm) & 0xFFFF) if args.near_imm is not None else None
    if args.ops:
        op_names = [s.strip().lower() for s in args.ops.split(",") if s.strip()]
        allowed_ops = set(MEM_OPCODES[n] for n in op_names)
    else:
        allowed_ops = set(MEM_OPCODES.values())

    hits = 0
    for off in range(0x800, len(exe) - 4, 4):
        w = struct.unpack_from("<I", exe, off)[0]
        op = (w >> 26) & 0x3F
        imm = w & 0xFFFF
        if op not in allowed_ops or imm != target_imm:
            continue
        if near_imm is not None:
            lo = max(0x800, off - args.window * 4)
            hi = min(len(exe) - 4, off + args.window * 4)
            found_near = any(
                (struct.unpack_from("<I", exe, p)[0] & 0xFFFF) == near_imm
                for p in range(lo, hi, 4)
            )
            if not found_near:
                continue
        pc = t_addr + off - 0x800
        print("--- 0x%08x ---" % pc)
        for d in range(-args.context, args.context + 1):
            o2 = off + d * 4
            if 0x800 <= o2 <= len(exe) - 4:
                p2 = pc + d * 4
                w2 = struct.unpack_from("<I", exe, o2)[0]
                mark = ">>" if d == 0 else "  "
                print("%s 0x%08x: %s" % (mark, p2, disasm_word(w2, p2)))
        hits += 1
        if hits >= args.limit:
            print("(Stopped at limit %d; pass --limit for more)" % args.limit)
            break
    print("Total hits shown: %d" % hits)
    return 0


def cmd_strings(args: argparse.Namespace) -> int:
    iso_path, data = _read_iso_entry(args.rom, args.iso_file)
    needle = args.needle.encode("utf-8")
    pos = 0
    hits = 0
    while hits < args.limit:
        idx = data.find(needle, pos)
        if idx == -1:
            break
        start = max(0, idx - args.before)
        end = min(len(data), idx + len(needle) + args.after)
        print("[%s @ 0x%x] %r" % (iso_path, idx, data[start:end]))
        pos = idx + 1
        hits += 1
    print("Total hits shown: %d" % hits)
    return 0


def cmd_mcr_event(args: argparse.Namespace) -> int:
    mcr_paths = sorted(args.mcr_dir.glob("*.mcr"))
    if not mcr_paths:
        print("No .mcr files found in %s" % args.mcr_dir, file=sys.stderr)
        return 1
    catalog = catalog_mcr_cards(mcr_paths)
    pair = select_game_pair(catalog["pairs"], game_name=args.game, slot=args.slot)
    sce_data = decompress_save_slot(pair.sce_info)
    sce_hdr = parse_rmsce_header(sce_data)
    sc_idx = sce_hdr["map_to_sce"][args.map_id]
    print("Game=%r slot=%s map_id=%d sce_index=%d event_id=%d" % (
        pair.game_title, pair.slot_letter or "?", args.map_id, sc_idx, args.event_id
    ))
    pos = sce_hdr["sce_blocks_start"]
    b_idx = 0
    found = 0
    while pos + 14 <= len(sce_data):
        blen = struct.unpack_from("<H", sce_data, pos)[0]
        if blen < 14 or pos + blen > len(sce_data):
            break
        if b_idx == sc_idx:
            pt_size = struct.unpack_from("<I", sce_data, pos + 7)[0]
            ep = pos + 7 + pt_size
            while ep + 7 <= pos + blen:
                elen = struct.unpack_from("<H", sce_data, ep)[0]
                if elen < 7:
                    break
                eid, ex, ey, npages, eflags = sce_data[ep + 2 : ep + 7]
                if eid == args.event_id:
                    found += 1
                    is_clone = elen == 7
                    print("  Event @ ep=%d pos=(%d,%d) elen=%d clone=%s flags=0x%02x %s=%d" % (
                        ep, ex, ey, elen, is_clone, eflags,
                        "ref_id" if is_clone else "npages", npages
                    ))
                    if not is_clone:
                        pp = ep + 7
                        for pg_idx in range(npages):
                            plen = struct.unpack_from("<H", sce_data, pp)[0]
                            rec = sce_data[pp : pp + plen]
                            cb = rec[6]
                            cond_len = cb & 0x1F
                            cond_raw = rec[7 : 7 + cond_len]
                            code = rec[7 + cond_len :]
                            print("    pg %d: plen=%d gfx=0x%02x move=0x%02x trig=0x%02x cond_len=%d cond=%s code_len=%d" % (
                                pg_idx, plen, rec[2], rec[3], rec[4], cond_len, cond_raw.hex(), len(code)
                            ))
                            print("      code: %s" % code.hex())
                            pp += plen
                ep += elen
            break
        pos += blen
        b_idx += 1
    if found == 0:
        print("  (No matching events found)")
    return 0


def build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(description="PS1 RPG Maker ROM & .mcr inspection helper.")
    sub = p.add_subparsers(dest="cmd", required=True)

    p_d = sub.add_parser("disasm", help="Disassemble RPG3.EXE at a RAM address")
    p_d.add_argument("addr", help="RAM address (e.g. 0x8003BFDC)")
    p_d.add_argument("--count", type=int, default=45)
    p_d.add_argument("--rom", type=Path, default=None)
    p_d.set_defaults(func=cmd_disasm)

    p_o = sub.add_parser("opcode", help="Look up and disassemble an event opcode handler")
    p_o.add_argument("hex_op", help="Event opcode byte (e.g. 0x43)")
    p_o.add_argument("--count", type=int, default=45)
    p_o.add_argument("--rom", type=Path, default=None)
    p_o.set_defaults(func=cmd_opcode)

    p_f = sub.add_parser("find-offset", help="Scan RPG3.EXE for memory ops using immediate offset")
    p_f.add_argument("imm", help="Immediate offset (decimal or hex, e.g. 101 or 0x65)")
    p_f.add_argument("--ops", type=str, default=None, help="Comma-separated ops (e.g. lbu,sb)")
    p_f.add_argument("--near-imm", type=str, default=None, help="Filter to hits near another imm (e.g. 0xAA10)")
    p_f.add_argument("--window", type=int, default=15, help="Instruction radius for --near-imm")
    p_f.add_argument("--context", type=int, default=3)
    p_f.add_argument("--limit", type=int, default=30)
    p_f.add_argument("--rom", type=Path, default=None)
    p_f.set_defaults(func=cmd_find_offset)

    p_s = sub.add_parser("strings", help="Search a file inside the ROM ISO for a string")
    p_s.add_argument("iso_file", help="ISO path or filename (e.g. RPG3.EXE, OVERLAY.BIN)")
    p_s.add_argument("needle", help="UTF-8/ASCII string to search for")
    p_s.add_argument("--before", type=int, default=24)
    p_s.add_argument("--after", type=int, default=64)
    p_s.add_argument("--limit", type=int, default=15)
    p_s.add_argument("--rom", type=Path, default=None)
    p_s.set_defaults(func=cmd_strings)

    p_m = sub.add_parser("mcr-event", help="Inspect raw .mcr RMSCE page bytes for an event")
    p_m.add_argument("map_id", type=int)
    p_m.add_argument("event_id", type=int)
    p_m.add_argument("--mcr-dir", type=Path, default=DEFAULT_MCR_DIR)
    p_m.add_argument("--game", type=str, default=None)
    p_m.add_argument("--slot", type=str, default=None)
    p_m.set_defaults(func=cmd_mcr_event)

    return p


def main(argv: Optional[List[str]] = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    return args.func(args)


if __name__ == "__main__":
    raise SystemExit(main())
