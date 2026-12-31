"""Shared path and version helpers supporting both source and PyInstaller-frozen runs."""

from __future__ import annotations

import os
import re
import sys
from pathlib import Path
from typing import Optional

GITHUB_REPO = "cobjams/project-shinbun"
GITHUB_RELEASES_API = f"https://api.github.com/repos/{GITHUB_REPO}/releases/latest"
GITHUB_RELEASES_PAGE = f"https://github.com/{GITHUB_REPO}/releases/latest"

_PLUGIN_VERSION_RE = re.compile(r'^\s*version\s*=\s*"([^"]*)"', re.MULTILINE)


def is_frozen() -> bool:
    """Return True when running inside a PyInstaller frozen executable/bundle."""
    return bool(getattr(sys, "frozen", False) and hasattr(sys, "_MEIPASS"))


def get_bundle_root() -> Path:
    """Return the root directory containing bundled read-only data files."""
    if is_frozen():
        return Path(getattr(sys, "_MEIPASS"))
    return Path(__file__).resolve().parent.parent


def get_runtime_dir() -> Path:
    """Return the directory containing `addons/shinbun_runtime/`."""
    return get_bundle_root() / "runtime"


def get_runtime_addon_dir() -> Path:
    """Return the bundled `runtime/addons/shinbun_runtime/` directory."""
    return get_runtime_dir() / "addons" / "shinbun_runtime"


def get_app_icon_png() -> Optional[Path]:
    """Return the bundled PNG application icon path if it exists."""
    candidate = get_bundle_root() / "packaging" / "icons" / "shinbun_icon.png"
    return candidate if candidate.is_file() else None


def get_user_config_dir(platform_name: Optional[str] = None) -> Path:
    """Return the platform-appropriate writable user config directory."""
    plat = platform_name if platform_name is not None else sys.platform
    if plat == "win32":
        base = Path(os.environ.get("APPDATA", str(Path.home())))
        return base / "project-shinbun"
    if plat == "darwin":
        return Path.home() / "Library" / "Application Support" / "project-shinbun"
    base = Path(os.environ.get("XDG_CONFIG_HOME", str(Path.home() / ".config")))
    return base / "project-shinbun"


def get_default_build_dir() -> Path:
    """Return the default writable output directory for generated Godot projects."""
    if is_frozen():
        return Path.home() / "Project Shinbun" / "projects"
    return get_bundle_root() / "build"


def get_default_audit_path() -> Path:
    """Return the default writable path for `unhandled_opcodes_audit.md`."""
    if is_frozen():
        return get_user_config_dir() / "unhandled_opcodes_audit.md"
    return get_bundle_root() / "converter" / "unhandled_opcodes_audit.md"


def get_default_rom_dir() -> Path:
    """Return the default directory to browse for ROM disc images."""
    if is_frozen():
        return Path.home()
    return get_bundle_root() / "input" / "rom"


def get_default_mcr_dir() -> Path:
    """Return the default directory to browse for `.mcr` memory cards."""
    if is_frozen():
        return Path.home()
    return get_bundle_root() / "input" / "memory_cards"


def get_runtime_version(addon_dir: Optional[Path] = None) -> str:
    """Read `version="..."` from `<addon_dir>/plugin.cfg`, returning `""` if unavailable."""
    base = Path(addon_dir) if addon_dir is not None else get_runtime_addon_dir()
    cfg_path = base / "plugin.cfg"
    if not cfg_path.is_file():
        return ""
    try:
        text = cfg_path.read_text(encoding="utf-8", errors="replace")
    except OSError:
        return ""
    match = _PLUGIN_VERSION_RE.search(text)
    return match.group(1).strip() if match else ""
