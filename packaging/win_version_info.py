"""Generate PyInstaller VSVersionInfo metadata for Windows builds."""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path
from typing import Optional, Sequence, Tuple

_VERSION_PREFIX_RE = re.compile(r"^[vV]?(\d+(?:\.\d+)*)")
_INIT_VERSION_RE = re.compile(r'__version__\s*=\s*"([^"]+)"')


def parse_windows_version_tuple(version_str: str) -> Tuple[int, int, int, int]:
    """Parse a version string into a 4-part Windows version tuple clamped to 0..65535."""
    raw = (version_str or "").strip()
    if not raw:
        return (0, 0, 0, 0)
    raw = re.split(r"[-+]", raw, maxsplit=1)[0].strip()
    match = _VERSION_PREFIX_RE.match(raw)
    if not match:
        return (0, 0, 0, 0)
    parts = [min(65535, max(0, int(seg))) for seg in match.group(1).split(".")[:4]]
    while len(parts) < 4:
        parts.append(0)
    return (parts[0], parts[1], parts[2], parts[3])


def render_version_info(
    version: str,
    *,
    company_name: str = "Project Shinbun",
    file_description: str = "Project Shinbun - PS1 RPG Maker to Godot 4 Transcoder",
    internal_name: str = "Project-Shinbun",
    legal_copyright: str = "MIT License - Copyright (c) 2026 cobjams",
    original_filename: str = "Project-Shinbun.exe",
    product_name: str = "Project Shinbun",
) -> str:
    """Render a deterministic PyInstaller VSVersionInfo expression string."""
    ver_tuple = parse_windows_version_tuple(version)
    file_ver_str = ".".join(str(part) for part in ver_tuple)
    entries = [
        ("CompanyName", company_name),
        ("FileDescription", file_description),
        ("FileVersion", file_ver_str),
        ("InternalName", internal_name),
        ("LegalCopyright", legal_copyright),
        ("OriginalFilename", original_filename),
        ("ProductName", product_name),
        ("ProductVersion", file_ver_str),
    ]
    struct_lines = ",\n                        ".join(
        f"StringStruct({key!r}, {value!r})" for key, value in entries
    )
    return (
        "# UTF-8\n"
        "VSVersionInfo(\n"
        "    ffi=FixedFileInfo(\n"
        f"        filevers={ver_tuple!r},\n"
        f"        prodvers={ver_tuple!r},\n"
        "        mask=0x3F,\n"
        "        flags=0x0,\n"
        "        OS=0x40004,\n"
        "        fileType=0x1,\n"
        "        subtype=0x0,\n"
        "        date=(0, 0),\n"
        "    ),\n"
        "    kids=[\n"
        "        StringFileInfo(\n"
        "            [\n"
        "                StringTable(\n"
        "                    '040904B0',\n"
        "                    [\n"
        f"                        {struct_lines},\n"
        "                    ],\n"
        "                )\n"
        "            ]\n"
        "        ),\n"
        "        VarFileInfo([VarStruct('Translation', [1033, 1200])]),\n"
        "    ],\n"
        ")\n"
    )


def write_version_info_file(output_path: Path, version: str, **kwargs: str) -> Path:
    """Write a rendered VSVersionInfo file as UTF-8 with LF newlines."""
    dest = Path(output_path)
    dest.parent.mkdir(parents=True, exist_ok=True)
    content = render_version_info(version, **kwargs)
    with dest.open("w", encoding="utf-8", newline="\n") as fh:
        fh.write(content)
    return dest


def read_repo_version(root: Optional[Path] = None) -> str:
    """Read __version__ from converter/__init__.py."""
    base = Path(root) if root is not None else Path(__file__).resolve().parent.parent
    init_py = base / "converter" / "__init__.py"
    text = init_py.read_text(encoding="utf-8")
    match = _INIT_VERSION_RE.search(text)
    if not match:
        raise ValueError(f"Could not find __version__ in {init_py}")
    return match.group(1)


def main(argv: Optional[Sequence[str]] = None) -> int:
    parser = argparse.ArgumentParser(
        description="Generate a PyInstaller VSVersionInfo resource file for Windows builds."
    )
    parser.add_argument(
        "--version",
        default=None,
        help="Version string to embed (defaults to converter/__init__.py __version__).",
    )
    parser.add_argument(
        "--out",
        default=None,
        help="Optional output file path (prints to stdout when omitted).",
    )
    args = parser.parse_args(argv)
    version = args.version if args.version is not None else read_repo_version()
    if args.out:
        write_version_info_file(Path(args.out), version)
    else:
        sys.stdout.write(render_version_info(version))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
