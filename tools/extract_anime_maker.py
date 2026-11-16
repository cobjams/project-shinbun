#!/usr/bin/env python3
"""Decode custom Anime Maker character/monster sprites from Card 2 saves.

Card 2 (`mednafen_psx_libretro_shared.2.mcr`) contains custom assets created in
PS1 RPG Maker's built-in "Anime Maker":
  - `BASLUS-00640C_*`: Custom character sprite sheets (Tim, Jim, 740, Vend,
    James, Colby, Craig, Cart, 840)
    Layout:
      - `0x000..0x0FF`: PS1 Memory Card title frame (Shift-JIS title + 16x16 icon)
      - `0x100..0x11F`: 16-color BGR555 palette (CLUT)
      - `0x120..0x131F`: 96x96 4bpp sprite sheet (4 columns x 3 rows of 24x32
        walking/directional frames = 4608 bytes)
      - `0x1320..0x1FFF`: Additional animation frames / metadata

Usage:
    python3 tools/extract_anime_maker.py
"""
import glob
import os
import struct
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SAVES_DIR = os.path.join(ROOT, "input", "unpacked", "saves")
OUT_DIR = os.path.join(ROOT, "input", "unpacked", "anime_maker")


def bgr555_to_rgba(v: int, idx: int) -> tuple[int, int, int, int]:
    if idx == 0 and v == 0:
        return (0, 0, 0, 0)
    r = (v & 0x1F) << 3
    g = ((v >> 5) & 0x1F) << 3
    b = ((v >> 10) & 0x1F) << 3
    return (r, g, b, 255)


def decode_4bpp_sheet(data: bytes, pal_off: int, px_off: int, width: int, height: int) -> Image.Image:
    clut_raw = struct.unpack_from("<16H", data, pal_off)
    pal = [bgr555_to_rgba(c, i) for i, c in enumerate(clut_raw)]
    nbytes = (width * height) // 2
    raw = data[px_off : px_off + nbytes]
    pixels = []
    for byte in raw:
        pixels.append(pal[byte & 0x0F])
        pixels.append(pal[(byte >> 4) & 0x0F])
    img = Image.new("RGBA", (width, height))
    img.putdata(pixels[: width * height])
    return img


def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    char_files = sorted(glob.glob(os.path.join(SAVES_DIR, "card2_BASLUS-00640C_*.bin")))
    if not char_files:
        print("No extracted saves found in input/unpacked/saves/. Run tools/dump_saves.py first.")
        return

    for fn in char_files:
        with open(fn, "rb") as f:
            d = f.read()
        base = os.path.splitext(os.path.basename(fn))[0]
        # Primary 96x96 character sheet (4x3 grid of 24x32 sprites)
        img = decode_4bpp_sheet(d, pal_off=0x100, px_off=0x120, width=96, height=96)
        out_path = os.path.join(OUT_DIR, f"{base}_96x96.png")
        img.save(out_path)
        print(f"Saved {out_path}")


if __name__ == "__main__":
    main()
