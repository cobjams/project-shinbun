# -*- mode: python ; coding: utf-8 -*-
"""PyInstaller spec for Project Shinbun standalone desktop launcher (.exe / .app / Linux)."""

import importlib.util
import re
import sys
from pathlib import Path

ROOT = Path(SPECPATH).resolve().parent
INIT_PY = ROOT / "converter" / "__init__.py"
VERSION_MATCH = re.search(r'__version__\s*=\s*"([^"]+)"', INIT_PY.read_text(encoding="utf-8"))
APP_VERSION = VERSION_MATCH.group(1) if VERSION_MATCH else "0.0.0"

SKIP_DIRS = {".godot", "__pycache__"}
SKIP_SUFFIXES = {".import", ".pyc", ".pyo"}

datas = []
addon_root = ROOT / "runtime" / "addons" / "shinbun_runtime"
for src_path in sorted(addon_root.rglob("*")):
    if src_path.is_dir():
        continue
    rel = src_path.relative_to(ROOT)
    if any(part in SKIP_DIRS for part in rel.parts):
        continue
    if src_path.suffix.lower() in SKIP_SUFFIXES:
        continue
    datas.append((str(src_path), rel.parent.as_posix()))

icon_png = ROOT / "packaging" / "icons" / "shinbun_icon.png"
icon_ico = ROOT / "packaging" / "icons" / "shinbun_icon.ico"
icon_icns = ROOT / "packaging" / "icons" / "shinbun_icon.icns"
if icon_png.is_file():
    datas.append((str(icon_png), "packaging/icons"))

a = Analysis(
    [str(ROOT / "packaging" / "shinbun_launcher.py")],
    pathex=[str(ROOT)],
    binaries=[],
    datas=datas,
    hiddenimports=[
        "converter.gui",
        "converter.gui_core",
        "converter.app_paths",
        "converter.transcode",
        "PIL._tkinter_finder",
    ],
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=["pytest", "unittest"],
    noarchive=False,
)

pyz = PYZ(a.pure, a.zipped_data)

if sys.platform == "darwin":
    exe = EXE(
        pyz,
        a.scripts,
        [],
        exclude_binaries=True,
        name="Project Shinbun",
        debug=False,
        bootloader_ignore_signals=False,
        strip=False,
        upx=False,
        console=False,
        icon=str(icon_icns) if icon_icns.is_file() else None,
    )
    coll = COLLECT(
        exe,
        a.binaries,
        a.zipfiles,
        a.datas,
        strip=False,
        upx=False,
        name="Project Shinbun",
    )
    app = BUNDLE(
        coll,
        name="Project Shinbun.app",
        icon=str(icon_icns) if icon_icns.is_file() else None,
        bundle_identifier="io.github.cobjams.project-shinbun",
        info_plist={
            "CFBundleShortVersionString": APP_VERSION,
            "CFBundleVersion": APP_VERSION,
            "NSHighResolutionCapable": True,
        },
    )
elif sys.platform == "win32":
    win_version_script = ROOT / "packaging" / "win_version_info.py"
    win_version_spec = importlib.util.spec_from_file_location(
        "shinbun_win_version_info", str(win_version_script)
    )
    win_version_mod = importlib.util.module_from_spec(win_version_spec)
    win_version_spec.loader.exec_module(win_version_mod)
    win_version_file = Path(workpath) / "win_version_info.txt"
    win_version_mod.write_version_info_file(win_version_file, APP_VERSION)
    exe = EXE(
        pyz,
        a.scripts,
        [],
        exclude_binaries=True,
        name="Project-Shinbun",
        debug=False,
        bootloader_ignore_signals=False,
        strip=False,
        upx=False,
        console=False,
        icon=str(icon_ico) if icon_ico.is_file() else None,
        version=str(win_version_file),
    )
    coll = COLLECT(
        exe,
        a.binaries,
        a.zipfiles,
        a.datas,
        strip=False,
        upx=False,
        name="Project-Shinbun",
    )
else:
    exe = EXE(
        pyz,
        a.scripts,
        a.binaries,
        a.zipfiles,
        a.datas,
        [],
        name="project-shinbun",
        debug=False,
        bootloader_ignore_signals=False,
        strip=False,
        upx=False,
        console=False,
        icon=str(icon_png) if icon_png.is_file() else None,
    )
