#!/usr/bin/env python3
"""Deterministically generate Project Shinbun app icons (PNG, ICO, ICNS).

Uses only Python standard library + Pillow (compatible with Python 3.8+ / Pillow 7.0+).
"""

from __future__ import annotations

import io
import struct
from pathlib import Path
from typing import List, Tuple

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
OUT_DIR = ROOT / "packaging" / "icons"

ICO_SIZES: List[Tuple[int, int]] = [
    (16, 16),
    (32, 32),
    (48, 48),
    (64, 64),
    (128, 128),
    (256, 256),
]

ICNS_CHUNKS: List[Tuple[bytes, int]] = [
    (b"ic07", 128),
    (b"ic08", 256),
    (b"ic09", 512),
]


def _draw_rounded_rect(
    img: Image.Image,
    draw: ImageDraw.ImageDraw,
    bbox: Tuple[int, int, int, int],
    radius: int,
    fill: Tuple[int, int, int, int] = None,
    outline: Tuple[int, int, int, int] = None,
    width: int = 1,
) -> None:
    # Pillow 7.0 does not have ImageDraw.rounded_rectangle; draw with ellipses + rects.
    x0, y0, x1, y1 = bbox
    r = max(0, min(radius, (x1 - x0) // 2, (y1 - y0) // 2))
    if fill is not None:
        draw.rectangle([x0 + r, y0, x1 - r, y1], fill=fill)
        draw.rectangle([x0, y0 + r, x1, y1 - r], fill=fill)
        draw.pieslice([x0, y0, x0 + 2 * r, y0 + 2 * r], 180, 270, fill=fill)
        draw.pieslice([x1 - 2 * r, y0, x1, y0 + 2 * r], 270, 360, fill=fill)
        draw.pieslice([x0, y1 - 2 * r, x0 + 2 * r, y1], 90, 180, fill=fill)
        draw.pieslice([x1 - 2 * r, y1 - 2 * r, x1, y1], 0, 90, fill=fill)
    if outline is not None and width > 0:
        inner_r = max(0, r - width)
        mask = Image.new("L", img.size, 0)
        md = ImageDraw.Draw(mask)
        _draw_rounded_rect(mask, md, bbox, r, fill=255)
        inner_box = (x0 + width, y0 + width, x1 - width, y1 - width)
        _draw_rounded_rect(mask, md, inner_box, inner_r, fill=0)
        overlay = Image.new("RGBA", img.size, outline)
        img.paste(overlay, (0, 0), mask)


def _load_font(size: int) -> ImageFont.ImageFont:
    candidates = [
        "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
        "/System/Library/Fonts/Menlo.ttc",
        "C:\\Windows\\Fonts\\consolab.ttf",
    ]
    for path in candidates:
        if Path(path).is_file():
            try:
                return ImageFont.truetype(path, size=size)
            except OSError:
                continue
    return ImageFont.load_default()


def _text_size(draw: ImageDraw.ImageDraw, text: str, font: ImageFont.ImageFont) -> Tuple[int, int]:
    return draw.textsize(text, font=font)


def _draw_pixel_glyph(
    draw: ImageDraw.ImageDraw,
    glyph_rows: List[str],
    origin_x: int,
    origin_y: int,
    pixel_size: int,
    color: Tuple[int, int, int, int],
) -> None:
    for row_i, row in enumerate(glyph_rows):
        for col_i, ch in enumerate(row):
            if ch == "#":
                px = origin_x + col_i * pixel_size
                py = origin_y + row_i * pixel_size
                draw.rectangle([px, py, px + pixel_size - 1, py + pixel_size - 1], fill=color)


def render_master_icon(size: int = 512) -> Image.Image:
    """Render the 512x512 Project Shinbun badge icon matching the runtime icon.svg palette."""
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    navy = (16, 24, 40, 255)       # #101828
    gold = (240, 200, 80, 255)     # #f0c850
    panel = (28, 42, 74, 255)      # #1c2a4a
    cyan = (88, 184, 240, 255)     # #58b8f0
    light = (216, 230, 255, 255)   # #d8e6ff

    _draw_rounded_rect(img, draw, (8, 8, size - 9, size - 9), radius=76, fill=navy)
    _draw_rounded_rect(img, draw, (38, 38, size - 39, size - 39), radius=52, outline=gold, width=20)
    _draw_rounded_rect(img, draw, (96, 112, size - 97, size - 113), radius=26, fill=panel)
    _draw_rounded_rect(img, draw, (96, 112, size - 97, size - 113), radius=26, outline=cyan, width=12)

    # Pixel-art D-pad + action dots emblem at top for crisp legibility at 16px
    dpad_c = (240, 200, 80, 255)
    # Minimal "RPG4" / "SHINBUN" centered text with fallback pixel art if default font is used
    font_main = _load_font(96)
    font_sub = _load_font(42)

    if isinstance(font_main, ImageFont.FreeTypeFont):
        tw, th = _text_size(draw, "RPG4", font_main)
        draw.text(((size - tw) // 2, 178), "RPG4", font=font_main, fill=gold)
        sw, sh = _text_size(draw, "SHINBUN", font_sub)
        draw.text(((size - sw) // 2, 294), "SHINBUN", font=font_sub, fill=light)
    else:
        # Clean deterministic 5x5 pixel-art emblem fallback when no TTF font is installed
        glyph = [
            ".###.",
            "#...#",
            "#####",
            "#...#",
            "#...#",
        ]
        _draw_pixel_glyph(draw, glyph, 176, 168, 32, dpad_c)

    # Subtle golden corner rivets echoing the classic RPG Maker window frame
    for rx, ry in ((128, 144), (size - 144, 144), (128, size - 160), (size - 144, size - 160)):
        draw.rectangle([rx, ry, rx + 16, ry + 16], fill=cyan)

    return img


def write_png_bytes(img: Image.Image) -> bytes:
    buf = io.BytesIO()
    img.save(buf, format="PNG", optimize=False)
    return buf.getvalue()


def save_icns(master: Image.Image, out_path: Path) -> None:
    """Write a valid Apple ICNS container embedding PNG chunks (ic07, ic08, ic09)."""
    chunks: List[bytes] = []
    for chunk_type, px in ICNS_CHUNKS:
        resized = master.resize((px, px), Image.LANCZOS) if master.size != (px, px) else master
        png_data = write_png_bytes(resized)
        chunk_len = 8 + len(png_data)
        chunks.append(struct.pack(">4sI", chunk_type, chunk_len) + png_data)
    body = b"".join(chunks)
    total_len = 8 + len(body)
    out_path.write_bytes(struct.pack(">4sI", b"icns", total_len) + body)


def save_ico(master: Image.Image, out_path: Path) -> None:
    """Write a multi-size Windows ICO file embedding 16..256 PNG entries."""
    # Pack ICO manually so output is 100% deterministic across Pillow versions.
    entries: List[Tuple[int, int, bytes]] = []
    for w, h in ICO_SIZES:
        resized = master.resize((w, h), Image.LANCZOS) if master.size != (w, h) else master
        entries.append((w, h, write_png_bytes(resized)))

    header = struct.pack("<HHH", 0, 1, len(entries))
    offset = 6 + 16 * len(entries)
    dir_parts: List[bytes] = []
    img_parts: List[bytes] = []
    for w, h, data in entries:
        bw = 0 if w >= 256 else w
        bh = 0 if h >= 256 else h
        dir_parts.append(struct.pack("<BBBBHHII", bw, bh, 0, 0, 1, 32, len(data), offset))
        img_parts.append(data)
        offset += len(data)
    out_path.write_bytes(header + b"".join(dir_parts) + b"".join(img_parts))


def main() -> int:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    master = render_master_icon(512)
    png_path = OUT_DIR / "shinbun_icon.png"
    ico_path = OUT_DIR / "shinbun_icon.ico"
    icns_path = OUT_DIR / "shinbun_icon.icns"

    png_path.write_bytes(write_png_bytes(master))
    save_ico(master, ico_path)
    save_icns(master, icns_path)

    print(f"Generated {png_path} ({png_path.stat().st_size} bytes)")
    print(f"Generated {ico_path} ({ico_path.stat().st_size} bytes)")
    print(f"Generated {icns_path} ({icns_path.stat().st_size} bytes)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
