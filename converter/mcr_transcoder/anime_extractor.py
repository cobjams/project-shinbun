"""Extract custom Anime Maker characters, monsters, backgrounds, and palettes from .mcr saves."""

from __future__ import annotations

import json
import struct
from pathlib import Path
from typing import Any, Dict, Iterable, List, Set, Tuple

from PIL import Image

from converter.binary_structs import normalize_anime_name, save_png_if_changed, write_text_if_changed
from converter.mcr_transcoder.mcr_reader import (
    MONSTER_DIMS,
    McrDirectorySlot,
    load_mcr_file,
    lzss_decode,
    reconstruct_save_chain,
)


def bgr555_to_rgba(val: int, idx: int = 0, zero_transparent: bool = True) -> Tuple[int, int, int, int]:
    if zero_transparent and idx == 0:
        return (0, 0, 0, 0)
    r = (val & 0x1F) << 3
    g = ((val >> 5) & 0x1F) << 3
    b = ((val >> 10) & 0x1F) << 3
    return (r, g, b, 255)


def decode_4bpp(
    data: bytes,
    pal_off: int,
    px_off: int,
    width: int,
    height: int,
    zero_transparent: bool = True,
) -> Image.Image:
    clut_raw = struct.unpack_from("<16H", data, pal_off)
    pal = [bgr555_to_rgba(c, i, zero_transparent) for i, c in enumerate(clut_raw)]
    nbytes = (width * height) // 2
    raw = data[px_off : px_off + nbytes]
    pixels: List[Tuple[int, int, int, int]] = []
    for byte in raw:
        pixels.append(pal[byte & 0x0F])
        pixels.append(pal[(byte >> 4) & 0x0F])
    img = Image.new("RGBA", (width, height))
    img.putdata(pixels[: width * height])
    return img


def unpack_anime_if_packed(payload: bytes, title_sjis: str) -> bytes:
    if title_sjis.endswith("／Ｐ"):
        csize = struct.unpack_from("<I", payload, 0x100)[0]
        return payload[:0x100] + lzss_decode(payload, 0x104, in_size=csize)
    return payload


def _safe_slug(name: str, fallback: str = "unnamed") -> str:
    cleaned = "".join(c if c.isalnum() else "_" for c in name).strip("_")
    while "__" in cleaned:
        cleaned = cleaned.replace("__", "_")
    return cleaned or fallback


def extract_anime_maker_from_mcrs(mcr_paths: Iterable[Path], out_anime_dir: Path) -> Dict[str, Any]:
    """Extract all Anime Maker saves found in `.mcr` memory cards with deterministic, card-agnostic filenames."""
    out_anime_dir.mkdir(parents=True, exist_ok=True)
    manifest: Dict[str, Any] = {
        "characters": [],
        "monsters": [],
        "backgrounds": [],
        "palettes": [],
    }

    records: List[Tuple[bool, str, str, str, int, bytes, List[McrDirectorySlot], McrDirectorySlot]] = []
    for mcr_path in sorted(mcr_paths):
        card = load_mcr_file(mcr_path)
        raw: bytes = card["raw"]  # type: ignore[assignment]
        slots: List[McrDirectorySlot] = card["slots"]  # type: ignore[assignment]
        for s in slots:
            if s.state not in (0x51, 0xA1):
                continue
            if not s.filename.startswith("BASLUS-00640"):
                continue
            suffix = s.filename[len("BASLUS-00640") :]
            if not any(suffix.startswith(p) for p in ("C_", "M_", "B_", "P_")):
                continue
            kind_prefix = suffix[:2]
            raw_slot_name = suffix[2:]
            slot_key = normalize_anime_name(raw_slot_name)
            records.append(
                (s.state == 0xA1, kind_prefix, slot_key.lower(), mcr_path.name, s.block, raw, slots, s)
            )

    records.sort(key=lambda item: (item[0], item[1], item[2], item[3], item[4]))
    used_bases: Set[str] = set()
    kind_dir_prefix = {"C_": "char", "M_": "monster", "B_": "bg", "P_": "palette"}

    for is_deleted, kind_prefix, _lower_key, _card_name, _block, raw, slots, s in records:
        _, raw_payload = reconstruct_save_chain(raw, slots, s.block)
        data = unpack_anime_if_packed(raw_payload, s.title_sjis)
        slot_key = normalize_anime_name(s.filename[len("BASLUS-00640") + 2 :])
        safe_key = _safe_slug(slot_key, f"slot_{s.block:02d}")
        del_tag = "del_" if is_deleted else ""
        base_candidate = f"{kind_dir_prefix[kind_prefix]}_{del_tag}{safe_key}"
        base = base_candidate
        dup_n = 2
        while base in used_bases:
            base = f"{base_candidate}_{dup_n}"
            dup_n += 1
        used_bases.add(base)

        icon_img = decode_4bpp(raw_payload, pal_off=0x060, px_off=0x080, width=16, height=16, zero_transparent=False)
        save_png_if_changed(icon_img, out_anime_dir / f"{base}_icon_16x16.png")

        if kind_prefix == "C_":
            img = decode_4bpp(data, pal_off=0x100, px_off=0x120, width=72, height=96, zero_transparent=True)
            out_name = f"{base}_72x96.png"
            save_png_if_changed(img, out_anime_dir / out_name)
            manifest["characters"].append({
                "name": safe_key,
                "slot_key": slot_key,
                "deleted": is_deleted,
                "title": s.title_sjis,
                "file": out_name,
                "width": 72,
                "height": 96,
                "frame_w": 24,
                "frame_h": 32,
            })
        elif kind_prefix == "M_":
            mtype = data[0x60]
            w, h = MONSTER_DIMS.get(mtype, (72, 120))
            clut = [bgr555_to_rgba(c, i, True) for i, c in enumerate(struct.unpack_from("<64H", data, 0x100))]
            px = data[0x180 : 0x180 + w * h]
            img = Image.new("RGBA", (w, h))
            img.putdata([clut[b & 0x3F] for b in px])
            out_name = f"{base}_{w}x{h}.png"
            save_png_if_changed(img, out_anime_dir / out_name)
            manifest["monsters"].append({
                "name": safe_key,
                "slot_key": slot_key,
                "deleted": is_deleted,
                "title": s.title_sjis,
                "size_class": mtype,
                "file": out_name,
                "width": w,
                "height": h,
            })
        elif kind_prefix == "B_":
            w, h = 288, 208
            clut = [bgr555_to_rgba(c, i, False) for i, c in enumerate(struct.unpack_from("<256H", data, 0x100))]
            px = data[0x300 : 0x300 + w * h]
            img = Image.new("RGBA", (w, h))
            img.putdata([clut[b] for b in px])
            out_name = f"{base}_{w}x{h}.png"
            save_png_if_changed(img, out_anime_dir / out_name)
            manifest["backgrounds"].append({
                "name": safe_key,
                "slot_key": slot_key,
                "deleted": is_deleted,
                "title": s.title_sjis,
                "file": out_name,
                "width": w,
                "height": h,
            })
        elif kind_prefix == "P_":
            clut_raw = struct.unpack_from("<16H", data, 0x100)
            colors = [bgr555_to_rgba(c, i, False) for i, c in enumerate(clut_raw)]
            swatch = Image.new("RGBA", (256, 16))
            for idx_c, col in enumerate(colors):
                for yy in range(16):
                    for xx in range(16):
                        swatch.putpixel((idx_c * 16 + xx, yy), col)
            out_name = f"{base}_palette.png"
            save_png_if_changed(swatch, out_anime_dir / out_name)
            manifest["palettes"].append({
                "name": safe_key,
                "slot_key": slot_key,
                "deleted": is_deleted,
                "title": s.title_sjis,
                "file": out_name,
                "colors": [list(c) for c in colors],
            })

    write_text_if_changed(out_anime_dir / "manifest.json", json.dumps(manifest, indent=2, ensure_ascii=False))
    return manifest
