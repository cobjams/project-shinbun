#!/usr/bin/env python3
"""Extract PS1 Memory Card (.mcr) saves and decompress RPG Maker system/scenario files.

Usage:
    python3 tools/dump_saves.py
"""
import collections
import glob
import math
import os
import struct

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
INPUT_DIR = os.path.join(ROOT, "input")
OUT_DIR = os.path.join(INPUT_DIR, "unpacked", "saves")


def decompress_rmlz(data: bytes, start: int = 0x200, usize: int = 0) -> bytes:
    """Decompress PS1 RPG Maker (BASLUS-00640) word-aligned LZ/RLE stream.

    Token format at offset `p` (little-endian uint16 pair `a, b`):
      - `b == 0`: literal run of `a * 2` bytes following the token.
      - `b > 0`: backreference copying `(a - 1) * 2` bytes from `dist = b * 4`
        bytes back in the output buffer (supports overlapping RLE copies).
    """
    p = start
    out = bytearray()
    end = len(data)
    while p + 4 <= end and len(out) < usize:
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
    return bytes(out[:usize])


def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    for fn in sorted(glob.glob(os.path.join(INPUT_DIR, "*.mcr"))):
        with open(fn, "rb") as f:
            d = f.read()
        card = fn.split(".")[-2]
        for i in range(1, 16):
            fr = d[i * 128 : (i + 1) * 128]
            state, size, _ = struct.unpack_from("<IIH", fr, 0)
            if state not in (0x51, 0xA1):
                continue
            name = fr[0x0A:0x1E].split(b"\0")[0].decode("ascii", "replace").strip()
            nb = size // 8192
            blocks = []
            cur = i
            for _ in range(nb):
                blocks.append(cur)
                f2 = d[cur * 128 : (cur + 1) * 128]
                n2 = struct.unpack_from("<H", f2, 8)[0]
                if n2 == 0xFFFF:
                    break
                cur = n2 + 1
            data = b"".join(d[b * 8192 : (b + 1) * 8192] for b in blocks)
            tag = "del_" if state == 0xA1 else ""
            safe_name = name.replace(" ", "_").replace("/", "_")
            out_bin = os.path.join(OUT_DIR, f"card{card}_{tag}{safe_name}.bin")
            with open(out_bin, "wb") as f:
                f.write(data)

            payload = data[0x200:]
            c = collections.Counter(payload)
            ent = -sum(
                v / len(payload) * math.log2(v / len(payload)) for v in c.values()
            )
            z = data.count(0) / len(data)
            print(
                f"{os.path.basename(out_bin):44} blocks={blocks} "
                f"len={len(data):6} entropy={ent:.2f} zero%={z * 100:.0f}"
            )

            # Decompress multi-block RPG Maker System (RMSYS*) and Scenario (RMSCE*) saves
            if "RMSYS" in name or "RMSCE" in name:
                _, csize, usize = struct.unpack_from("<III", data, 0x180)
                dec = decompress_rmlz(data, 0x200, usize)
                out_dec = os.path.join(OUT_DIR, f"card{card}_{tag}{safe_name}.dec")
                with open(out_dec, "wb") as f:
                    f.write(dec)
                print(
                    f"  -> decompressed {os.path.basename(out_dec)} "
                    f"(csize={csize:#x}, usize={usize:#x}, actual={len(dec):#x})"
                )


if __name__ == "__main__":
    main()
