#!/usr/bin/env python3
"""Extract ISO9660 files from RPG Maker (USA) raw BIN image and scan/render TIM assets.

Usage:
    python3 tools/iso_extract.py [--render-preview]
"""
import collections
import os
import subprocess
import struct
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
INPUT_DIR = os.path.join(ROOT, "input")
UNPACKED_DIR = os.path.join(INPUT_DIR, "unpacked")
ARCHIVE_PATH = os.path.join(INPUT_DIR, "RPG Maker (USA).7z")
BIN_PATH = os.path.join(UNPACKED_DIR, "RPG Maker (USA).bin")
ISO_OUT_DIR = os.path.join(UNPACKED_DIR, "iso")
TIM_PREVIEW_DIR = os.path.join(UNPACKED_DIR, "tim_preview")


def ensure_unpacked_bin() -> None:
    if os.path.exists(BIN_PATH):
        return
    os.makedirs(UNPACKED_DIR, exist_ok=True)
    print(f"Extracting {ARCHIVE_PATH} -> {UNPACKED_DIR} ...")
    subprocess.run(["7z", "x", "-y", f"-o{UNPACKED_DIR}", ARCHIVE_PATH], check=True)


def read_sector(f, lba: int, n: int = 1) -> bytes:
    out = bytearray()
    for i in range(n):
        f.seek((lba + i) * 2352)
        raw = f.read(2352)
        out += raw[24 : 24 + 2048]
    return bytes(out)


def read_dir(f, lba: int, size: int, path: str, entries: list) -> list:
    data = read_sector(f, lba, (size + 2047) // 2048)
    off = 0
    while off < size:
        ln = data[off]
        if ln == 0:
            off = (off // 2048 + 1) * 2048
            continue
        rec = data[off : off + ln]
        elba, esz = struct.unpack_from("<I", rec, 2)[0], struct.unpack_from("<I", rec, 10)[0]
        flags, nl = rec[25], rec[32]
        name = rec[33 : 33 + nl]
        off += ln
        if name in (b"\0", b"\1"):
            continue
        full = path + "/" + name.decode("ascii", "replace").split(";")[0]
        if flags & 2:
            read_dir(f, elba, esz, full, entries)
        else:
            entries.append((full, elba, esz))
    return entries


def valid_tim(d: bytes, o: int):
    if d[o : o + 4] != b"\x10\0\0\0" or o + 28 > len(d):
        return None
    fl = struct.unpack_from("<I", d, o + 4)[0]
    if fl not in (0, 1, 2, 3, 8, 9):
        return None
    p = o + 8
    info = {"bpp": {0: 4, 1: 8, 2: 16, 3: 24, 8: 4, 9: 8}[fl], "clut": bool(fl & 8)}
    if fl & 8:
        ln, x, y, w, h = struct.unpack_from("<IHHHH", d, p)
        if ln != 12 + w * h * 2 or w == 0 or h == 0 or w > 1024 or h > 512:
            return None
        info["clut_w"], info["clut_h"] = w, h
        info["clut_vram"] = (x, y)
        p += ln
    if p + 12 > len(d):
        return None
    ln, x, y, w, h = struct.unpack_from("<IHHHH", d, p)
    if ln != 12 + w * h * 2 or w == 0 or h == 0 or w > 1024 or h > 512:
        return None
    pw = {4: w * 4, 8: w * 2, 16: w, 24: w * 2 // 3}[info["bpp"]]
    info.update(px_w=pw, px_h=h, vram=(x, y), end=p + ln)
    return info


def c15(v: int):
    r, g, b = (v & 31) << 3, ((v >> 5) & 31) << 3, ((v >> 10) & 31) << 3
    a = 0 if v == 0 else 255
    return (r, g, b, a)


def decode_tim(d: bytes, o: int):
    from PIL import Image

    fl = struct.unpack_from("<I", d, o + 4)[0]
    p = o + 8
    clut = None
    if fl & 8:
        ln, cx, cy, cw, ch = struct.unpack_from("<IHHHH", d, p)
        clut = [struct.unpack_from("<%dH" % cw, d, p + 12 + r * cw * 2) for r in range(ch)]
        p += ln
    ln, x, y, w, h = struct.unpack_from("<IHHHH", d, p)
    px = d[p + 12 : p + ln]
    bpp = {0: 4, 1: 8, 2: 16, 8: 4, 9: 8}[fl & 0xB]
    if bpp == 4:
        W = w * 4
        idx = [((b >> s) & 15) for b in px for s in (0, 4)]
    elif bpp == 8:
        W = w * 2
        idx = list(px)
    else:
        W = w
        idx = None
    img = Image.new("RGBA", (W, h))
    if idx is not None:
        pal = [c15(c) for c in (clut[0] if clut else range(256))]
        img.putdata([pal[i] if i < len(pal) else (255, 0, 255, 255) for i in idx[: W * h]])
    else:
        img.putdata([c15(v) for v in struct.unpack_from("<%dH" % (w * h), px)])
    return img, (len(clut) if clut else 0), p + ln


def main() -> None:
    render_preview = "--render-preview" in sys.argv
    ensure_unpacked_bin()
    with open(BIN_PATH, "rb") as f:
        pvd = read_sector(f, 16)
        root = pvd[156:190]
        ents = read_dir(
            f,
            struct.unpack_from("<I", root, 2)[0],
            struct.unpack_from("<I", root, 10)[0],
            "",
            [],
        )
        for name, lba, size in ents:
            p = ISO_OUT_DIR + name
            os.makedirs(os.path.dirname(p), exist_ok=True)
            if name.endswith(".STR") or name == "/DUMMY.DAT":
                continue  # XA/STR video streams (Mode 2 Form 2), skip
            if not os.path.exists(p):
                with open(p, "wb") as out_f:
                    out_f.write(read_sector(f, lba, (size + 2047) // 2048)[:size])

    for name, lba, size in ents:
        p = ISO_OUT_DIR + name
        if not os.path.exists(p):
            continue
        with open(p, "rb") as in_f:
            d = in_f.read()
        tims = []
        o = 0
        while True:
            o = d.find(b"\x10\0\0\0", o)
            if o < 0:
                break
            t = valid_tim(d, o)
            if t:
                tims.append((o, t))
                o = t["end"]
            else:
                o += 4
        c = collections.Counter((t["bpp"], t["px_w"], t["px_h"]) for _, t in tims)
        print(f"{name:24} size={size:9} TIMs={len(tims):4} head={d[:16].hex(' ')}")
        for k, v in c.most_common(8):
            print(f"      {v:4} x bpp={k[0]} {k[1]}x{k[2]}")

        if render_preview and name == "/RPG3/COMDATA.BIN":
            os.makedirs(TIM_PREVIEW_DIR, exist_ok=True)
            seen = collections.Counter()
            for i, (off, t) in enumerate(tims):
                key = (t["bpp"], t["px_w"], t["px_h"])
                if seen[key] < 2:
                    img, _, _ = decode_tim(d, off)
                    img.save(
                        os.path.join(
                            TIM_PREVIEW_DIR,
                            f"{i:03}_{off:07x}_{t['bpp']}bpp_{t['px_w']}x{t['px_h']}.png",
                        )
                    )
                seen[key] += 1


if __name__ == "__main__":
    main()
