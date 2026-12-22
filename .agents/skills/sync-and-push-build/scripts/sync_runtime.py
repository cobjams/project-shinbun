#!/usr/bin/env python3
"""Sync runtime/addons/shinbun_runtime into a generated build directory (Python 3.8+).

Preserves generated audio (BGM .ogg files and audio/manifest.json), maps, and assets.
"""

from __future__ import annotations

import argparse
import shutil
import sys
from pathlib import Path
from typing import List, Optional

ROOT = Path(__file__).resolve().parents[4]
DEFAULT_RUNTIME_ADDON = ROOT / "runtime" / "addons" / "shinbun_runtime"
DEFAULT_BUILD_ROOT = ROOT / "build"

SKIP_DIR_NAMES = {".godot", "__pycache__"}
SKIP_SUFFIXES = {".import", ".pyc", ".pyo"}


def _resolve_build_dir(raw_arg: Optional[str]) -> Path:
    if raw_arg:
        p = Path(raw_arg)
        if not p.is_absolute():
            p = ROOT / p
        if not p.is_dir():
            raise FileNotFoundError("Build directory does not exist: %s" % p)
        return p
    if not DEFAULT_BUILD_ROOT.is_dir():
        raise FileNotFoundError("No build/ directory found at %s" % DEFAULT_BUILD_ROOT)
    candidates = sorted(
        d for d in DEFAULT_BUILD_ROOT.iterdir()
        if d.is_dir() and not d.name.startswith(".") and not d.name.startswith("_")
    )
    if len(candidates) == 1:
        return candidates[0]
    if not candidates:
        raise FileNotFoundError("No generated project directories found under %s" % DEFAULT_BUILD_ROOT)
    names = ", ".join(d.name for d in candidates)
    raise RuntimeError("Multiple build directories found (%s); specify one explicitly." % names)


def sync_runtime(build_dir: Path, dry_run: bool = False) -> List[Path]:
    target_addon = build_dir / "addons" / "shinbun_runtime"
    synced: List[Path] = []
    for src in sorted(DEFAULT_RUNTIME_ADDON.rglob("*")):
        if src.is_dir():
            continue
        if any(part in SKIP_DIR_NAMES for part in src.parts):
            continue
        if src.suffix.lower() in SKIP_SUFFIXES:
            continue
        rel = src.relative_to(DEFAULT_RUNTIME_ADDON)
        dst = target_addon / rel
        if not dst.exists() or dst.read_bytes() != src.read_bytes():
            synced.append(rel)
            if not dry_run:
                dst.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(src, dst)
    return synced


def main(argv: Optional[List[str]] = None) -> int:
    parser = argparse.ArgumentParser(description="Sync shinbun_runtime into a generated build directory.")
    parser.add_argument("build_dir", nargs="?", default=None, help="Generated build dir (auto-detected if only one exists)")
    parser.add_argument("--dry-run", action="store_true", help="List files that would be copied without writing")
    args = parser.parse_args(argv)

    build_dir = _resolve_build_dir(args.build_dir)
    changed = sync_runtime(build_dir, dry_run=args.dry_run)
    prefix = "Would sync" if args.dry_run else "Synced"
    if not changed:
        print("No runtime changes to sync (%s)." % build_dir.relative_to(ROOT))
        return 0
    for rel in changed:
        print("%s: %s" % (prefix, rel.as_posix()))
    print("Total %d file(s) %s to %s." % (len(changed), "pending" if args.dry_run else "synced", build_dir))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
