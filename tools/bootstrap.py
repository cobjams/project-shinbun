#!/usr/bin/env python3
"""
End-to-end bootstrap & verification runner for Project Shinbun ("- W A R R I O R -").
Verifies the SHA-256 checksums of all source PS1 Memory Card images (`input/*.mcr`)
and the PS1 RPG Maker disc archive (`input/RPG Maker (USA).7z`), unpacks `input/unpacked/`
if missing, and runs the complete extraction, map rendering, and playable port pipeline.
"""

import hashlib
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

EXPECTED_SHA256 = {
    "input/mednafen_psx_libretro_shared.2.mcr": "cc700edae3a79b70a33e18ec868d40eea9e1ec6e32563831486f4f0f2e7f2860",
    "input/mednafen_psx_libretro_shared.3.mcr": "eec483092d6fa911cc021dbaa8e6f025f40b2453a9c72ac0023b14ed63bfee4f",
    "input/mednafen_psx_libretro_shared.4.mcr": "ac9edd588c04b5cb3aa1aeaf34e88871068397df1d87bfc0a1edcea7a8f8cad0",
    "input/RPG Maker (USA).7z": "788e1f1b7700c4bc5e2e2872581a749319aac7f070f0ec16c7bdcf0aba878179",
}

PIPELINE_STEPS = [
    ("Unpack PS1 Memory Card Saves & Decompress LZSS", "tools/dump_saves.py"),
    ("Extract PS1 RPG Maker ISO9660 Filesystem", "tools/iso_extract.py"),
    ("Extract Custom Anime Maker Sprites, Monsters & Title Screen", "tools/extract_anime_maker.py"),
    ("Extract Built-in Tilesets, Monsters, Sprites & Battle BGs", "tools/extract_comdata.py"),
    ("Extract PS1 BGM MIDI Sequences & SPU ADPCM Sound Effects", "tools/extract_audio.py"),
    ("Export Game Data JSONs & Render Full-Resolution Map PNGs", "tools/export_game_data.py"),
    ("Build Playable HTML5/Canvas Port & Godot 4 Project", "tools/build_ports.py"),
]


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        while True:
            chunk = f.read(1024 * 1024)
            if not chunk:
                break
            h.update(chunk)
    return h.hexdigest()


def verify_inputs() -> bool:
    print("=== 1. Verifying Source Input Files (SHA-256) ===")
    ok = True
    for rel, expected in EXPECTED_SHA256.items():
        fpath = ROOT / rel
        if not fpath.exists():
            print(f"  [MISSING] {rel}")
            ok = False
            continue
        actual = sha256_file(fpath)
        if actual != expected:
            print(f"  [MISMATCH] {rel}: expected {expected[:16]}..., got {actual[:16]}...")
            ok = False
        else:
            print(f"  [OK] {rel} ({actual[:16]}...)")
    return ok


def main():
    if not verify_inputs():
        print("Input verification failed. Ensure `input/` files are present.", file=sys.stderr)
        sys.exit(1)

    print("\n=== 2. Executing Full Reverse-Engineering & Port Pipeline ===")
    for idx, (label, script_rel) in enumerate(PIPELINE_STEPS, start=1):
        print(f"\n[{idx}/{len(PIPELINE_STEPS)}] {label} ({script_rel})...")
        subprocess.run([sys.executable, str(ROOT / script_rel)], cwd=str(ROOT), check=True)

    print("\n=== Pipeline Complete! ===")
    print("  - Playable Web Port & Explorer : output/web/index.html")
    print("  - Godot 4 Project              : output/godot_project/project.godot")
    print("  - Exported Game Data JSONs     : output/data/system.json & output/data/maps/")
    print("  - Full-Resolution Map Renders  : output/maps/ & docs/assets/")


if __name__ == "__main__":
    main()
