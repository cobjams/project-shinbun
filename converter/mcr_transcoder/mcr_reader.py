"""PS1 Memory Card (.mcr) parser and RPG Maker save decompressor."""

from __future__ import annotations

import struct
from dataclasses import dataclass
from pathlib import Path
from typing import Dict, List, Optional, Tuple

from converter.binary_structs import (
    MCR_BLOCK_COUNT,
    MCR_BLOCK_SIZE,
    MCR_DIR_FRAME,
    MCR_FRAME_SIZE,
    MCR_SC_HEADER,
    MCR_TOTAL_SIZE,
    RM_SAVE_COMP_HEADER,
)

STATE_NAMES: Dict[int, str] = {
    0x51: "ACTIVE_FIRST",
    0x52: "ACTIVE_MID",
    0x53: "ACTIVE_END",
    0xA0: "FREE",
    0xA1: "DELETED_FIRST",
    0xA2: "DELETED_MID",
    0xA3: "DELETED_END",
    0xFFFFFFFF: "UNFORMATTED",
}

MONSTER_DIMS: Dict[int, Tuple[int, int]] = {
    0: (48, 120),
    1: (72, 120),
    2: (144, 120),
    3: (240, 120),
}


@dataclass(frozen=True)
class McrDirectorySlot:
    block: int
    state: int
    state_name: str
    save_size: int
    next_block: int
    filename: str
    xor_expected: int
    xor_actual: int
    checksum_ok: bool
    sc_magic: str
    icon_frames: int
    title_sjis: str


def xor_checksum(frame: bytes) -> int:
    val = 0
    for b in frame[:127]:
        val ^= b
    return val


def clean_ascii(raw: bytes) -> str:
    out: List[str] = []
    for b in raw:
        if b in (0x00, 0xFF, 0xDB):
            break
        if b == 0xA6:
            out.append("'")
        elif 32 <= b < 127:
            out.append(chr(b))
    return "".join(out).strip()


def decompress_rmlz(data: bytes, start: int = 0x200, usize: int = 0) -> Tuple[bytes, int]:
    """Decompress PS1 RPG Maker word-aligned LZ/RLE stream (`RMSYS*`/`RMSCE*`)."""
    p = start
    out = bytearray()
    end = len(data)
    while p + 4 <= end and (usize == 0 or len(out) < usize):
        a, b = struct.unpack_from("<HH", data, p)
        p += 4
        if a == 0 and b == 0:
            break
        if b == 0:
            n = a * 2
            out += data[p : p + n]
            p += n
        else:
            ln = (a - 1) * 2
            dist = b * 4
            for _ in range(ln):
                out.append(out[-dist])
    result = bytes(out[:usize]) if usize > 0 else bytes(out)
    return result, p - start


def lzss_decode(src: bytes, pos: int = 0, in_size: Optional[int] = None) -> bytes:
    """Okumura LZSS decoder (N=4096, F=18, r=0xFEE, init=0x00) for Anime Maker `／Ｐ` saves."""
    win = bytearray(4096)
    r = 0xFEE
    out = bytearray()
    end = len(src) if in_size is None else min(len(src), pos + in_size)
    flags = 0
    while pos < end:
        flags >>= 1
        if not (flags & 0x100):
            flags = src[pos] | 0xFF00
            pos += 1
            if pos >= end:
                break
        if flags & 1:
            c = src[pos]
            pos += 1
            out.append(c)
            win[r] = c
            r = (r + 1) & 0xFFF
        else:
            if pos + 1 >= end:
                break
            b1, b2 = src[pos], src[pos + 1]
            pos += 2
            off = b1 | ((b2 & 0xF0) << 4)
            ln = (b2 & 0x0F) + 3
            for k in range(ln):
                c = win[(off + k) & 0xFFF]
                out.append(c)
                win[r] = c
                r = (r + 1) & 0xFFF
    return bytes(out)


def parse_mcr_header(card_bytes: bytes) -> Dict[str, object]:
    if len(card_bytes) != MCR_TOTAL_SIZE:
        raise ValueError(f"Expected {MCR_TOTAL_SIZE} bytes, got {len(card_bytes)}")
    frame0 = card_bytes[:MCR_FRAME_SIZE]
    magic = frame0[:2].decode("ascii", "replace")
    expected_xor = frame0[127]
    actual_xor = xor_checksum(frame0)
    return {
        "magic": magic,
        "valid_mc": magic == "MC",
        "checksum_ok": expected_xor == actual_xor,
        "xor_expected": expected_xor,
        "xor_actual": actual_xor,
    }


def parse_mcr_directory(card_bytes: bytes) -> List[McrDirectorySlot]:
    slots: List[McrDirectorySlot] = []
    for block in range(1, MCR_BLOCK_COUNT):
        frame = card_bytes[block * MCR_FRAME_SIZE : (block + 1) * MCR_FRAME_SIZE]
        parsed = MCR_DIR_FRAME.parse(frame, 0)
        state = parsed["state"]
        actual_xor = xor_checksum(frame)
        expected_xor = parsed["xor_checksum"]
        filename = parsed["filename"].split(b"\x00")[0].decode("ascii", "replace").strip()

        payload_off = block * MCR_BLOCK_SIZE
        sc_hdr = MCR_SC_HEADER.parse(card_bytes, payload_off)
        sc_magic = sc_hdr["magic"].decode("ascii", "replace")
        icon_flag = sc_hdr["icon_flag"]
        icon_frames = (icon_flag & 0x0F) if sc_magic == "SC" else 0
        title_sjis = (
            sc_hdr["title_sjis"].split(b"\x00")[0].decode("shift_jis", "replace").strip()
            if sc_magic == "SC"
            else ""
        )

        slots.append(
            McrDirectorySlot(
                block=block,
                state=state,
                state_name=STATE_NAMES.get(state, f"0x{state:02X}"),
                save_size=parsed["save_size"],
                next_block=parsed["next_block"],
                filename=filename,
                xor_expected=expected_xor,
                xor_actual=actual_xor,
                checksum_ok=(expected_xor == actual_xor),
                sc_magic=sc_magic if sc_magic == "SC" else "--",
                icon_frames=icon_frames,
                title_sjis=title_sjis,
            )
        )
    return slots


def reconstruct_save_chain(card_bytes: bytes, slots: List[McrDirectorySlot], start_block: int) -> Tuple[List[int], bytes]:
    slot_by_block = {s.block: s for s in slots}
    first = slot_by_block[start_block]
    expected_blocks = max(1, (first.save_size + MCR_BLOCK_SIZE - 1) // MCR_BLOCK_SIZE)
    chain: List[int] = []
    cur = start_block
    seen = set()
    for _ in range(expected_blocks):
        if cur in seen or cur < 1 or cur >= MCR_BLOCK_COUNT:
            break
        seen.add(cur)
        chain.append(cur)
        nxt = slot_by_block[cur].next_block
        if nxt == 0xFFFF:
            break
        cur = nxt + 1
    payload = b"".join(card_bytes[b * MCR_BLOCK_SIZE : (b + 1) * MCR_BLOCK_SIZE] for b in chain)
    return chain, payload


def load_mcr_file(path: Path) -> Dict[str, object]:
    raw = path.read_bytes()
    header = parse_mcr_header(raw)
    slots = parse_mcr_directory(raw)
    return {"path": path, "raw": raw, "header": header, "slots": slots}
