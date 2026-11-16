#!/usr/bin/env python3
"""Inspect decompressed PS1 RPG Maker System (RMSYSA) and Scenario (RMSCEA) data.

Usage:
    python3 tools/inspect_game_data.py
"""
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SAVES_DIR = os.path.join(ROOT, "input", "unpacked", "saves")


def decode_sjis_slots(data: bytes, start: int, count: int, stride: int = 12) -> list[str]:
    slots = []
    for i in range(count):
        raw = data[start + i * stride : start + (i + 1) * stride]
        slots.append(raw.split(b"\0")[0].decode("shift_jis", "replace").strip())
    return slots


def main() -> None:
    sys_path = os.path.join(SAVES_DIR, "card3_BASLUS-00640RMSYSA.dec")
    sce_path = os.path.join(SAVES_DIR, "card4_BASLUS-00640RMSCEA.dec")
    if not os.path.exists(sys_path) or not os.path.exists(sce_path):
        print("Decompressed .dec files not found. Run `python3 tools/dump_saves.py` first.")
        return

    sys_data = open(sys_path, "rb").read()
    sce_data = open(sce_path, "rb").read()

    print("=== SYSTEM DATA (card3_BASLUS-00640RMSYSA.dec) ===")
    print(f"Size: {len(sys_data)} bytes ({len(sys_data):#x})")
    title = sys_data[0x06:0x18].decode("ascii", "replace").strip("\0 ")
    print(f"Game Title: {title!r}")
    print("Referenced Anime Maker Character Slots (@0x28):")
    for idx, name in enumerate(decode_sjis_slots(sys_data, 0x28, 10, 12)):
        if name:
            print(f"  Slot {idx:2d}: {name}")

    sys_strings = [s.decode("ascii", "ignore") for s in re.findall(b"[ -~]{4,}", sys_data)]
    print(f"Total ASCII strings (>=4 chars): {len(sys_strings)}")
    print("Sample System Strings (Credits / Stats / Items / Skills):")
    for s in sys_strings[:40]:
        print(f"  {s!r}")

    print("\n=== SCENARIO DATA (card4_BASLUS-00640RMSCEA.dec) ===")
    print(f"Size: {len(sce_data)} bytes ({len(sce_data):#x})")
    sce_strings = [s.decode("ascii", "ignore") for s in re.findall(b"[ -~]{4,}", sce_data)]
    print(f"Total ASCII strings (>=4 chars): {len(sce_strings)}")
    print("Sample Scenario Dialogue / Events:")
    for s in sce_strings[:50]:
        print(f"  {s!r}")


if __name__ == "__main__":
    main()
