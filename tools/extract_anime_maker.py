#!/usr/bin/env python3
"""Decode all custom Anime Maker assets from Card 2 saves.

Card 2 (`mednafen_psx_libretro_shared.2.mcr`) contains custom assets created in
PS1 RPG Maker's built-in "Anime Maker":
  1. `BASLUS-00640C_*` (Characters: Tim, Jim, 740, Vend, James, Colby, Craig, Cart, 840):
     - `0x000..0x0FF`: PS1 Memory Card title frame (Shift-JIS title + 16x16 icon)
     - `0x100..0x11F`: 16-color BGR555 palette (CLUT)
     - `0x120..0xE9F`: 72x96 4bpp sprite sheet (3 columns x 3 rows of 24x32
       directional walking frames, stride 36 bytes/row = 3,456 bytes)
  2. `BASLUS-00640M_*` (Monsters: M_Cut, S_P-3, L_Dean, LLHord):
     - If Shift-JIS title ends with `／Ｐ`, payload at `0x104` is Okumura LZSS
       compressed (`csize = *(uint32*)(0x100)`).
     - `byte@0x60` selects monster size class (`0`: S 48x120, `1`: M 72x120,
       `2`: L 144x120, `3`: LL 240x120).
     - `0x100..0x17F`: 64-color BGR555 palette (128 bytes).
     - `0x180..`: Uncompressed 8bpp monster graphic (`width * 120` bytes).
  3. `BASLUS-00640B_Title` (Title Screen Background):
     - LZSS compressed at `0x104` (`csize = *(uint32*)(0x100)`), decompresses to
       `0xECEA` (`60,650`) bytes (`0xEDEA` with header).
     - `0x100..0x2FF`: 256-color BGR555 palette (512 bytes).
     - `0x300..0xECFF`: Uncompressed 8bpp 288x208 background (`59,904` bytes).
  4. `card2_del_BASLUS-00640P_Map1` (Custom Palette):
     - `0x100..0x11F`: 16-color BGR555 palette.

Usage:
    python3 tools/extract_anime_maker.py
"""
import glob
import json
import os
import struct
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SAVES_DIR = os.path.join(ROOT, "input", "unpacked", "saves")
OUT_DIR = os.path.join(ROOT, "input", "unpacked", "anime_maker")

MONSTER_WIDTHS = {0: 48, 1: 72, 2: 144, 3: 240}


def lzss_decode(src: bytes, pos: int = 0, in_size: int | None = None) -> bytes:
    """Okumura LZSS decoder (N=4096, F=18, THRESHOLD=2, r=0xFEE) from ANIM.EXE 0x8005f54c."""
    win = bytearray(4096)
    r = 0xFEE
    out = bytearray()
    end = len(src) if in_size is None else pos + in_size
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


def bgr555_to_rgba(v: int, idx: int = 0, zero_transparent: bool = True) -> tuple[int, int, int, int]:
    if zero_transparent and (v == 0 or (idx == 0 and v == 0)):
        return (0, 0, 0, 0)
    r = (v & 0x1F) << 3
    g = ((v >> 5) & 0x1F) << 3
    b = ((v >> 10) & 0x1F) << 3
    return (r, g, b, 255)


def decode_4bpp(data: bytes, pal_off: int, px_off: int, width: int, height: int, zero_transparent: bool = True) -> Image.Image:
    clut_raw = struct.unpack_from("<16H", data, pal_off)
    pal = [bgr555_to_rgba(c, i, zero_transparent) for i, c in enumerate(clut_raw)]
    nbytes = (width * height) // 2
    raw = data[px_off : px_off + nbytes]
    pixels = []
    for byte in raw:
        pixels.append(pal[byte & 0x0F])
        pixels.append(pal[(byte >> 4) & 0x0F])
    img = Image.new("RGBA", (width, height))
    img.putdata(pixels[: width * height])
    return img


def unpack_if_packed(data: bytes) -> tuple[bytes, str]:
    title = data[4:0x44].split(b"\0")[0].decode("shift_jis", "replace").strip()
    if title.endswith("／Ｐ"):
        csize = struct.unpack_from("<I", data, 0x100)[0]
        dec = lzss_decode(data, 0x104, in_size=csize)
        return data[:0x100] + dec, title
    return data, title


def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    card2_files = sorted(glob.glob(os.path.join(SAVES_DIR, "card2_*.bin")))
    if not card2_files:
        print("No extracted saves found in input/unpacked/saves/. Run tools/dump_saves.py first.")
        return

    manifest = {"characters": [], "monsters": [], "backgrounds": [], "palettes": []}
    char_sheets = []

    for fn in card2_files:
        raw_data = open(fn, "rb").read()
        data, title = unpack_if_packed(raw_data)
        base = os.path.splitext(os.path.basename(fn))[0]

        # Save 16x16 memory card icon
        icon_img = decode_4bpp(raw_data, pal_off=0x060, px_off=0x080, width=16, height=16, zero_transparent=False)
        icon_path = os.path.join(OUT_DIR, f"{base}_icon_16x16.png")
        icon_img.save(icon_path)

        if "BASLUS-00640C_" in base:
            # 72x96 character sprite sheet (3x3 grid of 24x32 frames, 36 bytes/row)
            img = decode_4bpp(data, pal_off=0x100, px_off=0x120, width=72, height=96, zero_transparent=True)
            out_path = os.path.join(OUT_DIR, f"{base}_72x96.png")
            img.save(out_path)
            char_sheets.append((base, img))
            manifest["characters"].append({"name": base.split("C_")[-1], "title": title, "file": os.path.basename(out_path), "width": 72, "height": 96, "frame_w": 24, "frame_h": 32})
            print(f"Saved character: {out_path}")

        elif "BASLUS-00640M_" in base:
            mtype = data[0x60]
            w, h = MONSTER_WIDTHS[mtype], 120
            clut = [bgr555_to_rgba(c, i, True) for i, c in enumerate(struct.unpack_from("<64H", data, 0x100))]
            px = data[0x180 : 0x180 + w * h]
            img = Image.new("RGBA", (w, h))
            img.putdata([clut[b & 0x3F] for b in px])
            out_path = os.path.join(OUT_DIR, f"{base}_{w}x{h}.png")
            img.save(out_path)
            manifest["monsters"].append({"name": base.split("M_")[-1], "title": title, "size_class": mtype, "file": os.path.basename(out_path), "width": w, "height": h})
            print(f"Saved monster:   {out_path}")

        elif "BASLUS-00640B_" in base:
            w, h = 288, 208
            clut = [bgr555_to_rgba(c, i, False) for i, c in enumerate(struct.unpack_from("<256H", data, 0x100))]
            px = data[0x300 : 0x300 + w * h]
            img = Image.new("RGBA", (w, h))
            img.putdata([clut[b] for b in px])
            out_path = os.path.join(OUT_DIR, f"{base}_{w}x{h}.png")
            img.save(out_path)
            manifest["backgrounds"].append({"name": base.split("B_")[-1], "title": title, "file": os.path.basename(out_path), "width": w, "height": h})
            print(f"Saved background:{out_path}")

        elif "BASLUS-00640P_" in base:
            clut_raw = struct.unpack_from("<16H", data, 0x100)
            colors = [bgr555_to_rgba(c, i, False) for i, c in enumerate(clut_raw)]
            swatch = Image.new("RGBA", (16 * 16, 16))
            for idx, col in enumerate(colors):
                for y in range(16):
                    for x in range(16):
                        swatch.putpixel((idx * 16 + x, y), col)
            out_path = os.path.join(OUT_DIR, f"{base}_palette.png")
            swatch.save(out_path)
            manifest["palettes"].append({"name": base.split("P_")[-1], "title": title, "file": os.path.basename(out_path), "colors": [list(c) for c in colors]})
            print(f"Saved palette:   {out_path}")

    # Combined contact sheet of all 9 custom characters
    if char_sheets:
        grid = Image.new("RGBA", (72 * 5 + 16, 96 * 2 + 8), (32, 32, 48, 255))
        for idx, (_, im) in enumerate(char_sheets):
            gx, gy = (idx % 5) * 76, (idx // 5) * 100
            grid.paste(im, (gx, gy), im)
        grid.save(os.path.join(OUT_DIR, "all_characters_72x96.png"))

    with open(os.path.join(OUT_DIR, "manifest.json"), "w", encoding="utf-8") as f:
        json.dump(manifest, f, indent=2, ensure_ascii=False)


if __name__ == "__main__":
    main()
