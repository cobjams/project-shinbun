"""PS1 Memory Card (.mcr) parser, save catalog/pairing, and RPG Maker save decompressor."""

from __future__ import annotations

import re
import struct
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Dict, Iterable, List, Optional, Tuple

from converter.binary_structs import (
    MCR_BLOCK_COUNT,
    MCR_BLOCK_SIZE,
    MCR_DIR_FRAME,
    MCR_FRAME_SIZE,
    MCR_SC_HEADER,
    MCR_TOTAL_SIZE,
    RM_SAVE_COMP_HEADER,
    clean_ascii,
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

_RMSYS_RE = re.compile(r"RMSYS([A-Z0-9]*)$", re.IGNORECASE)
_RMSCE_RE = re.compile(r"RMSCE([A-Z0-9]*)$", re.IGNORECASE)
_ANIME_RE = re.compile(r"BASLUS-00640([CMBP])_(.*)$")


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


@dataclass(frozen=True)
class SaveSlotInfo:
    card_path: Path
    block: int
    state: int
    is_deleted: bool
    filename: str
    slot_letter: str
    kind: str  # "RMSYS" | "RMSCE" | "ANIME" | "PLAY"
    game_title: str
    producer: str
    signature_hex: str
    usize: int
    title_sjis: str


@dataclass(frozen=True)
class GameSavePair:
    slot_letter: str
    game_title: str
    producer: str
    signature_hex: str
    sys_info: SaveSlotInfo
    sce_info: SaveSlotInfo


def xor_checksum(frame: bytes) -> int:
    val = 0
    for b in frame[:127]:
        val ^= b
    return val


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


def _zero_sig(sig_hex: str) -> bool:
    return not sig_hex or set(sig_hex) == {"0"}


def catalog_mcr_cards(mcr_paths: Iterable[Path], include_deleted: bool = False) -> Dict[str, Any]:
    """Scan `.mcr` files, classify RPG Maker / Anime Maker saves, and pair `RMSYS*` + `RMSCE*`."""
    sys_list: List[SaveSlotInfo] = []
    sce_list: List[SaveSlotInfo] = []
    anime_saves: List[SaveSlotInfo] = []
    other_saves: List[SaveSlotInfo] = []

    target_states = (0x51, 0xA1) if include_deleted else (0x51,)
    for mcr_path in sorted(mcr_paths):
        card = load_mcr_file(mcr_path)
        raw: bytes = card["raw"]  # type: ignore[assignment]
        slots: List[McrDirectorySlot] = card["slots"]  # type: ignore[assignment]
        for s in slots:
            if s.state not in target_states:
                continue
            is_del = s.state == 0xA1
            m_sys = _RMSYS_RE.search(s.filename)
            m_sce = _RMSCE_RE.search(s.filename)
            m_ani = _ANIME_RE.match(s.filename)
            if m_sys or m_sce:
                kind = "RMSYS" if m_sys else "RMSCE"
                letter = (m_sys or m_sce).group(1).upper()  # type: ignore[union-attr]
                _, payload = reconstruct_save_chain(raw, slots, s.block)
                comp = RM_SAVE_COMP_HEADER.parse(payload, 0x180)
                info = SaveSlotInfo(
                    card_path=mcr_path,
                    block=s.block,
                    state=s.state,
                    is_deleted=is_del,
                    filename=s.filename,
                    slot_letter=letter,
                    kind=kind,
                    game_title=clean_ascii(comp["game_title"]),
                    producer=clean_ascii(comp["producer"]),
                    signature_hex=comp["padding_or_meta"][4:20].hex(),
                    usize=int(comp["usize"]),
                    title_sjis=s.title_sjis,
                )
                if kind == "RMSYS":
                    sys_list.append(info)
                else:
                    sce_list.append(info)
            elif m_ani:
                anime_saves.append(
                    SaveSlotInfo(
                        card_path=mcr_path,
                        block=s.block,
                        state=s.state,
                        is_deleted=is_del,
                        filename=s.filename,
                        slot_letter=m_ani.group(1),
                        kind="ANIME",
                        game_title=m_ani.group(2),
                        producer="",
                        signature_hex="",
                        usize=s.save_size,
                        title_sjis=s.title_sjis,
                    )
                )
            elif "BASLUS-00640" in s.filename or "RM" in s.filename:
                other_saves.append(
                    SaveSlotInfo(
                        card_path=mcr_path,
                        block=s.block,
                        state=s.state,
                        is_deleted=is_del,
                        filename=s.filename,
                        slot_letter="",
                        kind="PLAY",
                        game_title="",
                        producer="",
                        signature_hex="",
                        usize=s.save_size,
                        title_sjis=s.title_sjis,
                    )
                )

    pairs: List[GameSavePair] = []
    used_sys = set()
    used_sce = set()

    # Pass 1: exact non-zero signature match (never mixing active with deleted)
    for si, sy in enumerate(sys_list):
        if sy.is_deleted or _zero_sig(sy.signature_hex):
            continue
        for ci, sc in enumerate(sce_list):
            if ci in used_sce or sc.is_deleted or _zero_sig(sc.signature_hex):
                continue
            if sy.signature_hex == sc.signature_hex and (
                not sy.slot_letter or not sc.slot_letter or sy.slot_letter == sc.slot_letter
            ):
                pairs.append(
                    GameSavePair(
                        slot_letter=sy.slot_letter or sc.slot_letter,
                        game_title=sy.game_title or sc.game_title,
                        producer=sy.producer or sc.producer,
                        signature_hex=sy.signature_hex,
                        sys_info=sy,
                        sce_info=sc,
                    )
                )
                used_sys.add(si)
                used_sce.add(ci)
                break

    # Pass 2: both signatures all-zero -> match on slot_letter + game_title + producer
    for si, sy in enumerate(sys_list):
        if si in used_sys or sy.is_deleted:
            continue
        for ci, sc in enumerate(sce_list):
            if ci in used_sce or sc.is_deleted:
                continue
            if _zero_sig(sy.signature_hex) and _zero_sig(sc.signature_hex):
                if (
                    sy.slot_letter == sc.slot_letter
                    and sy.game_title == sc.game_title
                    and sy.producer == sc.producer
                ):
                    pairs.append(
                        GameSavePair(
                            slot_letter=sy.slot_letter,
                            game_title=sy.game_title or sc.game_title,
                            producer=sy.producer or sc.producer,
                            signature_hex=sy.signature_hex,
                            sys_info=sy,
                            sce_info=sc,
                        )
                    )
                    used_sys.add(si)
                    used_sce.add(ci)
                    break

    unpaired_sys = [s for idx, s in enumerate(sys_list) if idx not in used_sys]
    unpaired_sce = [s for idx, s in enumerate(sce_list) if idx not in used_sce]
    return {
        "pairs": pairs,
        "unpaired_sys": unpaired_sys,
        "unpaired_sce": unpaired_sce,
        "anime_saves": anime_saves,
        "other_saves": other_saves,
    }


def select_game_pair(
    pairs: List[GameSavePair],
    game_name: Optional[str] = None,
    slot: Optional[str] = None,
) -> GameSavePair:
    """Select one paired `(RMSYS*, RMSCE*)` game, raising clear errors if missing or ambiguous."""
    if not pairs:
        raise FileNotFoundError(
            "Could not find a paired active RMSYS* and RMSCE* game save in the .mcr cards."
        )

    candidates = list(pairs)
    if slot is not None and slot.strip():
        s_clean = slot.strip().upper()
        if s_clean.isdigit():
            idx = int(s_clean) - 1
            if 0 <= idx < len(pairs):
                candidates = [pairs[idx]]
            else:
                candidates = [p for p in candidates if p.slot_letter.upper() == s_clean]
        else:
            candidates = [p for p in candidates if p.slot_letter.upper() == s_clean]

    if game_name is not None and game_name.strip():
        needle = game_name.strip().lower()
        candidates = [p for p in candidates if needle in p.game_title.lower()]

    if not candidates:
        available = ", ".join(
            f"[{i + 1}: slot={p.slot_letter or '?'} title={p.game_title!r}]" for i, p in enumerate(pairs)
        )
        raise FileNotFoundError(
            f"No paired game matched filter (game={game_name!r}, slot={slot!r}). Available: {available}"
        )

    if len(candidates) > 1:
        listing = "\n".join(
            f"  {i + 1}. slot={p.slot_letter or '?'} title={p.game_title!r} "
            f"({p.sys_info.card_path.name} + {p.sce_info.card_path.name})"
            for i, p in enumerate(candidates)
        )
        raise ValueError(
            "Multiple RPG Maker games found on memory cards; pass --slot or --game to select one:\n"
            + listing
        )

    return candidates[0]


def decompress_save_slot(info: SaveSlotInfo) -> bytes:
    """Reconstruct block chain and decompress an `RMSYS*` or `RMSCE*` save slot."""
    card = load_mcr_file(info.card_path)
    raw: bytes = card["raw"]  # type: ignore[assignment]
    slots: List[McrDirectorySlot] = card["slots"]  # type: ignore[assignment]
    _, payload = reconstruct_save_chain(raw, slots, info.block)
    comp = RM_SAVE_COMP_HEADER.parse(payload, 0x180)
    dec, _ = decompress_rmlz(payload, 0x200, comp["usize"])
    return dec
