"""Pure-Python backend helpers for the Project Shinbun Desktop GUI Launcher.

Kept strictly free of `tkinter` imports so discovery, validation, settings
persistence, command construction, and streaming transcode execution remain
fully unit-testable in headless environments.
"""

from __future__ import annotations

import contextlib
import importlib.util
import io
import json
import os
import re
import shutil
import struct
import subprocess
import sys
import urllib.error
import urllib.request
import webbrowser
from dataclasses import asdict, dataclass, field
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Sequence, Tuple

from converter import __version__
from converter.app_paths import (
    GITHUB_RELEASES_API,
    GITHUB_RELEASES_PAGE,
    get_runtime_addon_dir,
    get_runtime_version,
    get_user_config_dir,
)
from converter.binary_structs import (
    RPG3_COMDATA_TABLE_OFFSET,
    RPG3_SAMPLE_SCE_COMDATA_IDX,
    RPG3_SAMPLE_SYS_COMDATA_IDX,
)
from converter.inspect_rom import find_rom_image
from converter.mcr_transcoder.mcr_reader import catalog_mcr_cards
from converter.rom_extractor.bgm_synth import HAS_NUMPY, can_synthesize_bgm
from converter.rom_extractor.comdata_extractor import parse_sample_game_metadata
from converter.rom_extractor.iso_reader import DiscImageReader, UnsupportedRomError, validate_rom_disc
from converter.transcode import DEFAULT_BUILD_DIR, DEFAULT_ROM_DIR, run_transcode, safe_slug_for_game

RENDERER_CHOICES: Tuple[str, ...] = ("compatibility", "mobile", "forward_plus")

RENDERER_LABELS: Dict[str, str] = {
    "compatibility": "Compatibility (Desktop / Web / Mobile)",
    "mobile": "Mobile (Vulkan / Metal)",
    "forward_plus": "Forward+ (Desktop 3D / High-End)",
}

_ARCHIVE_SUFFIXES: Tuple[str, ...] = (".7z", ".zip", ".rar")
_MACOS_GODOT_PATHS: Tuple[Path, ...] = (Path("/Applications/Godot.app/Contents/MacOS/Godot"),)
_ANSI_ESCAPE_RE = re.compile(r"\x1b\[[0-9;]*[A-Za-z]")
_SEMVER_RE = re.compile(r"^[vV]?(\d+(?:\.\d+)*)")
_RUNTIME_SKIP_DIRS = {".godot", "__pycache__"}
_RUNTIME_SKIP_SUFFIXES = {".import", ".pyc", ".pyo"}


def strip_ansi(text: str) -> str:
    """Remove ANSI terminal color/control escape sequences from subprocess output."""
    return _ANSI_ESCAPE_RE.sub("", text)


@dataclass(frozen=True)
class RomValidationResult:
    ok: bool
    path: Optional[Path]
    serial: str = ""
    title: str = ""
    exe_hash_matched: bool = False
    disc_format: str = ""
    error: str = ""
    sample_game_available: bool = False
    sample_game_title: str = ""
    sample_game_producer: str = ""
    sample_game_maps: int = 0
    sample_game_slug: str = "sample_game"


@dataclass(frozen=True)
class DetectedGameEntry:
    index: int
    slot_letter: str
    game_title: str
    producer: str
    signature_hex: str
    sys_card: str
    sys_block: int
    sce_card: str
    sce_block: int
    default_slug: str


@dataclass(frozen=True)
class McrScanResult:
    ok: bool
    mcr_paths: List[Path] = field(default_factory=list)
    games: List[DetectedGameEntry] = field(default_factory=list)
    anime_count: int = 0
    unpaired_count: int = 0
    deleted_unpaired_count: int = 0
    error: str = ""


@dataclass(frozen=True)
class EnvironmentStatus:
    ffmpeg_available: bool
    bgm_synth_ok: bool
    bgm_synth_reason: str
    godot_path: Optional[Path]
    pillow_ok: bool
    numpy_ok: bool


@dataclass(frozen=True)
class UpdateCheckResult:
    ok: bool
    current_version: str
    latest_version: str = ""
    update_available: bool = False
    release_url: str = ""
    release_name: str = ""
    error: str = ""


@dataclass(frozen=True)
class RuntimeUpdateResult:
    ok: bool
    project_dir: Path
    previous_version: str = ""
    new_version: str = ""
    copied_files: List[str] = field(default_factory=list)
    removed_files: List[str] = field(default_factory=list)
    unchanged_count: int = 0
    error: str = ""


@dataclass
class LauncherSettings:
    rom_path: str = ""
    mcr_dir: str = ""
    out_dir: str = ""
    godot_path: str = ""
    renderer: str = "compatibility"
    synthesize_bgm: bool = True
    render_maps: bool = False
    include_deleted: bool = False
    use_sample_game: bool = False
    check_updates_on_startup: bool = True


@dataclass
class TranscodeRequest:
    rom_path: Path
    mcr_dir: Optional[Path] = None
    mcr_paths: Optional[List[Path]] = None
    out_dir: Optional[Path] = None
    slot: Optional[str] = None
    game_name: Optional[str] = None
    synthesize_bgm: bool = True
    render_map_pngs: bool = False
    renderer: str = "compatibility"
    sample_game: bool = False


def find_godot_binary(custom_path: Optional[str] = None) -> Optional[Path]:
    """Locate a Godot 4 executable via an explicit override, PATH, or standard macOS bundle."""
    if custom_path and custom_path.strip():
        candidate = Path(custom_path.strip()).expanduser()
        if candidate.is_file():
            return candidate

    for name in ("godot", "godot4", "godot-4"):
        resolved = shutil.which(name)
        if resolved:
            return Path(resolved)

    if sys.platform == "darwin":
        for mac_path in _MACOS_GODOT_PATHS:
            if mac_path.is_file():
                return mac_path

    return None


def detect_environment(custom_godot_path: Optional[str] = None) -> EnvironmentStatus:
    """Probe optional tools (FFmpeg, NumPy, Pillow, Godot 4) for launcher status display."""
    ffmpeg_available = shutil.which("ffmpeg") is not None
    bgm_synth_ok, bgm_synth_reason = can_synthesize_bgm()
    pillow_ok = importlib.util.find_spec("PIL") is not None
    godot_path = find_godot_binary(custom_godot_path)
    return EnvironmentStatus(
        ffmpeg_available=ffmpeg_available,
        bgm_synth_ok=bgm_synth_ok,
        bgm_synth_reason=bgm_synth_reason,
        godot_path=godot_path,
        pillow_ok=pillow_ok,
        numpy_ok=bool(HAS_NUMPY),
    )


def discover_default_rom(rom_dir: Path = DEFAULT_ROM_DIR) -> Optional[Path]:
    """Return the first `.bin` or `.iso` ROM discovered in `rom_dir`, or `None`."""
    try:
        return find_rom_image(None, rom_dir)
    except (FileNotFoundError, ValueError):
        return None


def validate_rom_path(rom_path: Path) -> RomValidationResult:
    """Validate a user-selected PS1 RPG Maker disc image without raising."""
    candidate = Path(rom_path).expanduser()
    if not str(candidate).strip():
        return RomValidationResult(ok=False, path=None, error="Select a disc image (.bin or .iso).")
    if not candidate.exists():
        return RomValidationResult(ok=False, path=candidate, error=f"File not found: {candidate}")
    if candidate.is_dir():
        return RomValidationResult(
            ok=False,
            path=candidate,
            error="Selected path is a directory; choose a .bin or .iso disc image file.",
        )
    if candidate.suffix.lower() in _ARCHIVE_SUFFIXES:
        return RomValidationResult(
            ok=False,
            path=candidate,
            error=(
                f"Compressed archive '{candidate.suffix}' is not supported directly. "
                "Extract the .bin/.cue or .iso disc image first."
            ),
        )

    try:
        with DiscImageReader(candidate) as reader:
            disc_info = validate_rom_disc(reader)
            sample_available = False
            sample_title = ""
            sample_producer = ""
            sample_maps = 0
            sample_slug = "sample_game"
            try:
                by_path = disc_info["entries_by_path"]
                exe_entry = by_path["/RPG3/RPG3.EXE"]
                com_entry = by_path["/RPG3/COMDATA.BIN"]
                tbl_bytes = reader.read_file_slice(
                    exe_entry,
                    RPG3_COMDATA_TABLE_OFFSET + RPG3_SAMPLE_SCE_COMDATA_IDX * 8,
                    16,
                )
                sce_off, sce_sz, sys_off, sys_sz = struct.unpack_from("<4I", tbl_bytes, 0)
                if RPG3_SAMPLE_SYS_COMDATA_IDX == RPG3_SAMPLE_SCE_COMDATA_IDX + 1 and sce_sz > 0 and sys_sz > 0:
                    sce_raw = reader.read_file_slice(com_entry, sce_off, sce_sz)
                    sys_raw = reader.read_file_slice(com_entry, sys_off, sys_sz)
                    meta = parse_sample_game_metadata(sys_raw, sce_raw)
                    sample_available = True
                    sample_title = str(meta["display_title"])
                    sample_producer = str(meta["producer"])
                    sample_maps = int(meta["active_maps"])
                    sample_slug = safe_slug_for_game(sample_title, fallback="sample_game")
            except (KeyError, ValueError, OSError, struct.error):
                sample_available = False

            return RomValidationResult(
                ok=True,
                path=candidate,
                serial=str(disc_info["serial"]),
                title=str(disc_info["title"]),
                exe_hash_matched=bool(disc_info["exe_hash_matched"]),
                disc_format=str(reader.disc_format),
                sample_game_available=sample_available,
                sample_game_title=sample_title,
                sample_game_producer=sample_producer,
                sample_game_maps=sample_maps,
                sample_game_slug=sample_slug,
            )
    except (UnsupportedRomError, ValueError, OSError) as exc:
        return RomValidationResult(ok=False, path=candidate, error=str(exc))


def scan_mcr_source(
    mcr_dir: Optional[Path] = None,
    explicit_files: Optional[Sequence[Path]] = None,
    include_deleted: bool = False,
) -> McrScanResult:
    """Scan a directory of `.mcr` files or an explicit file list and return paired games."""
    paths: List[Path] = []
    if explicit_files is not None and len(explicit_files) > 0:
        paths = sorted(Path(p).expanduser() for p in explicit_files)
        missing = [p for p in paths if not p.is_file()]
        if missing:
            return McrScanResult(
                ok=False,
                error=f"Memory card file not found: {missing[0]}",
            )
    elif mcr_dir is not None:
        folder = Path(mcr_dir).expanduser()
        if not folder.exists():
            return McrScanResult(ok=False, error=f"Memory card folder not found: {folder}")
        if not folder.is_dir():
            return McrScanResult(ok=False, error=f"Not a directory: {folder}")
        paths = sorted(p for p in folder.glob("*.mcr") if p.is_file())
        if not paths:
            return McrScanResult(
                ok=False,
                error=f"No .mcr files found in {folder}.",
            )
    else:
        return McrScanResult(
            ok=False,
            error="Select a folder containing .mcr memory cards or pick .mcr files directly.",
        )

    try:
        catalog = catalog_mcr_cards(paths, include_deleted=include_deleted)
    except (ValueError, OSError) as exc:
        return McrScanResult(ok=False, mcr_paths=paths, error=str(exc))

    games: List[DetectedGameEntry] = []
    for idx, pair in enumerate(catalog["pairs"], start=1):
        games.append(
            DetectedGameEntry(
                index=idx,
                slot_letter=pair.slot_letter,
                game_title=pair.game_title,
                producer=pair.producer,
                signature_hex=pair.signature_hex,
                sys_card=pair.sys_info.card_path.name,
                sys_block=pair.sys_info.block,
                sce_card=pair.sce_info.card_path.name,
                sce_block=pair.sce_info.block,
                default_slug=safe_slug_for_game(pair.game_title),
            )
        )

    unpaired = list(catalog["unpaired_sys"]) + list(catalog["unpaired_sce"])
    deleted_unpaired = sum(1 for item in unpaired if item.is_deleted)
    anime_count = len(catalog["anime_saves"])

    return McrScanResult(
        ok=True,
        mcr_paths=paths,
        games=games,
        anime_count=anime_count,
        unpaired_count=len(unpaired),
        deleted_unpaired_count=deleted_unpaired,
    )


def default_output_dir_for_game(
    game: Optional[DetectedGameEntry],
    build_root: Path = DEFAULT_BUILD_DIR,
) -> Path:
    """Compute the default Godot output folder for a selected game entry."""
    slug = game.default_slug if game is not None else "rpg_maker_game"
    return Path(build_root) / slug


def default_output_dir_for_sample_game(
    rom_res: Optional[RomValidationResult],
    build_root: Path = DEFAULT_BUILD_DIR,
) -> Path:
    """Compute the default Godot output folder for the built-in ROM sample game."""
    slug = rom_res.sample_game_slug if (rom_res is not None and rom_res.sample_game_slug) else "sample_game"
    return Path(build_root) / slug


def default_config_path() -> Path:
    """Return the platform-appropriate JSON config path for launcher preferences."""
    return get_user_config_dir() / "launcher.json"


def parse_semver(version_str: str) -> Tuple[int, ...]:
    """Parse leading dotted integer version components (e.g. 'v0.4.0-rc1' -> (0, 4, 0))."""
    cleaned = (version_str or "").strip()
    match = _SEMVER_RE.match(cleaned)
    if not match:
        return ()
    return tuple(int(part) for part in match.group(1).split("."))


def is_newer_version(latest: str, current: str) -> bool:
    """Return True if `latest` represents a strictly newer version than `current`."""
    latest_parts = parse_semver(latest)
    current_parts = parse_semver(current)
    if not latest_parts or not current_parts:
        return False
    width = max(len(latest_parts), len(current_parts))
    padded_latest = latest_parts + (0,) * (width - len(latest_parts))
    padded_current = current_parts + (0,) * (width - len(current_parts))
    return padded_latest > padded_current


def check_for_updates(
    current_version: str = __version__,
    api_url: str = GITHUB_RELEASES_API,
    timeout_sec: float = 5.0,
    opener: Optional[Callable[..., Any]] = None,
) -> UpdateCheckResult:
    """Check GitHub Releases for a newer version without raising on network/API errors."""
    req = urllib.request.Request(
        api_url,
        headers={
            "User-Agent": f"project-shinbun/{current_version}",
            "Accept": "application/vnd.github+json",
        },
    )
    open_fn = opener if opener is not None else urllib.request.urlopen
    try:
        resp = open_fn(req, timeout=timeout_sec)
        if hasattr(resp, "__enter__"):
            with resp as handle:
                raw_bytes = handle.read()
        else:
            raw_bytes = resp.read()
        payload = json.loads(raw_bytes.decode("utf-8"))
    except urllib.error.HTTPError as exc:
        if getattr(exc, "code", None) == 404:
            return UpdateCheckResult(
                ok=True,
                current_version=current_version,
                update_available=False,
            )
        return UpdateCheckResult(
            ok=False,
            current_version=current_version,
            error=f"HTTP {exc.code}: {exc.reason}",
        )
    except (urllib.error.URLError, TimeoutError, OSError, ValueError, UnicodeDecodeError) as exc:
        return UpdateCheckResult(
            ok=False,
            current_version=current_version,
            error=str(exc),
        )

    if not isinstance(payload, dict):
        return UpdateCheckResult(
            ok=False,
            current_version=current_version,
            error="Unexpected release metadata response.",
        )

    if payload.get("draft") is True:
        return UpdateCheckResult(
            ok=True,
            current_version=current_version,
            update_available=False,
        )

    tag_name = str(payload.get("tag_name") or "").strip()
    release_name = str(payload.get("name") or tag_name).strip()
    release_url = str(payload.get("html_url") or GITHUB_RELEASES_PAGE).strip()
    if not tag_name or not parse_semver(tag_name):
        return UpdateCheckResult(
            ok=True,
            current_version=current_version,
            update_available=False,
        )

    return UpdateCheckResult(
        ok=True,
        current_version=current_version,
        latest_version=tag_name,
        update_available=is_newer_version(tag_name, current_version),
        release_url=release_url,
        release_name=release_name,
    )


def open_url_in_browser(url: str) -> Tuple[bool, str]:
    """Open `url` in the system default web browser."""
    target = (url or "").strip()
    if not target:
        return False, "No URL provided."
    try:
        opened = webbrowser.open(target)
        if not opened:
            return False, f"Could not open browser for: {target}"
        return True, ""
    except Exception as exc:
        return False, str(exc)


def validate_shinbun_project_dir(project_dir: Path) -> Tuple[bool, str]:
    """Verify `project_dir` is a Godot project using `shinbun_runtime`."""
    proj = Path(project_dir).expanduser()
    if not str(proj).strip():
        return False, "Select a generated Godot project directory."
    if not proj.exists():
        return False, f"Directory does not exist: {proj}"
    if not proj.is_dir():
        return False, f"Not a directory: {proj}"
    godot_file = proj / "project.godot"
    if not godot_file.is_file():
        return False, f"No project.godot found in {proj}."
    addon_dir = proj / "addons" / "shinbun_runtime"
    if addon_dir.is_dir():
        return True, ""
    try:
        text = godot_file.read_text(encoding="utf-8", errors="replace")
    except OSError as exc:
        return False, str(exc)
    if "shinbun_runtime" in text:
        return True, ""
    return False, f"{proj} does not appear to use addons/shinbun_runtime."


def update_project_runtime(
    project_dir: Path,
    runtime_addon_src: Optional[Path] = None,
    dry_run: bool = False,
    remove_stale: bool = True,
    log_callback: Optional[Callable[[str], None]] = None,
) -> RuntimeUpdateResult:
    """Safely refresh ONLY `<project_dir>/addons/shinbun_runtime/` in an existing project.

    Never touches maps, scripts, `.tres` resources, assets, audio, or `project.godot`.
    """
    proj = Path(project_dir).expanduser()
    ok, err = validate_shinbun_project_dir(proj)
    if not ok:
        return RuntimeUpdateResult(ok=False, project_dir=proj, error=err)

    src_dir = Path(runtime_addon_src).expanduser() if runtime_addon_src is not None else get_runtime_addon_dir()
    if not src_dir.is_dir():
        return RuntimeUpdateResult(
            ok=False,
            project_dir=proj,
            error=f"Bundled runtime addon not found: {src_dir}",
        )

    dst_dir = proj / "addons" / "shinbun_runtime"
    previous_version = get_runtime_version(dst_dir)
    new_version = get_runtime_version(src_dir)

    copied_files: List[str] = []
    removed_files: List[str] = []
    unchanged_count = 0
    expected_rel_paths = set()

    def _emit(msg: str) -> None:
        if log_callback is not None:
            log_callback(msg)

    try:
        for src_file in sorted(src_dir.rglob("*")):
            if src_file.is_dir():
                continue
            rel = src_file.relative_to(src_dir)
            if any(part in _RUNTIME_SKIP_DIRS for part in rel.parts):
                continue
            if src_file.suffix.lower() in _RUNTIME_SKIP_SUFFIXES:
                continue
            rel_posix = rel.as_posix()
            expected_rel_paths.add(rel_posix)
            dst_file = dst_dir / rel
            if dst_file.exists() and dst_file.read_bytes() == src_file.read_bytes():
                unchanged_count += 1
                continue
            copied_files.append(rel_posix)
            if not dry_run:
                dst_file.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(src_file, dst_file)
            _emit(f"{'Would update' if dry_run else 'Updated'}: addons/shinbun_runtime/{rel_posix}")

        if remove_stale and dst_dir.is_dir():
            for dst_file in sorted(dst_dir.rglob("*")):
                if dst_file.is_dir():
                    continue
                rel = dst_file.relative_to(dst_dir)
                if any(part in _RUNTIME_SKIP_DIRS for part in rel.parts):
                    continue
                rel_posix = rel.as_posix()
                if rel_posix in expected_rel_paths:
                    continue
                if dst_file.suffix.lower() == ".import":
                    base_rel = rel_posix[:-7]
                    if base_rel in expected_rel_paths:
                        continue
                removed_files.append(rel_posix)
                if not dry_run:
                    dst_file.unlink()
                _emit(f"{'Would remove stale' if dry_run else 'Removed stale'}: addons/shinbun_runtime/{rel_posix}")

            if not dry_run:
                for sub_dir in sorted((p for p in dst_dir.rglob("*") if p.is_dir()), reverse=True):
                    try:
                        if not any(sub_dir.iterdir()):
                            sub_dir.rmdir()
                    except OSError:
                        pass
    except OSError as exc:
        return RuntimeUpdateResult(
            ok=False,
            project_dir=proj,
            previous_version=previous_version,
            new_version=new_version,
            error=str(exc),
        )

    return RuntimeUpdateResult(
        ok=True,
        project_dir=proj,
        previous_version=previous_version,
        new_version=new_version,
        copied_files=copied_files,
        removed_files=removed_files,
        unchanged_count=unchanged_count,
    )


def load_launcher_settings(config_path: Optional[Path] = None) -> LauncherSettings:
    """Load persisted launcher preferences, falling back safely to defaults on error."""
    target = config_path if config_path is not None else default_config_path()
    if not target.is_file():
        return LauncherSettings()
    try:
        raw = json.loads(target.read_text(encoding="utf-8"))
        if not isinstance(raw, dict):
            return LauncherSettings()
    except (ValueError, OSError):
        return LauncherSettings()

    renderer = str(raw.get("renderer", "compatibility"))
    if renderer not in RENDERER_CHOICES:
        renderer = "compatibility"

    return LauncherSettings(
        rom_path=str(raw.get("rom_path", "")),
        mcr_dir=str(raw.get("mcr_dir", "")),
        out_dir=str(raw.get("out_dir", "")),
        godot_path=str(raw.get("godot_path", "")),
        renderer=renderer,
        synthesize_bgm=bool(raw.get("synthesize_bgm", True)),
        render_maps=bool(raw.get("render_maps", False)),
        include_deleted=bool(raw.get("include_deleted", False)),
        use_sample_game=bool(raw.get("use_sample_game", False)),
        check_updates_on_startup=bool(raw.get("check_updates_on_startup", True)),
    )


def save_launcher_settings(
    settings: LauncherSettings,
    config_path: Optional[Path] = None,
) -> bool:
    """Persist launcher preferences to JSON without crashing on filesystem errors."""
    target = config_path if config_path is not None else default_config_path()
    data = asdict(settings)
    if data.get("renderer") not in RENDERER_CHOICES:
        data["renderer"] = "compatibility"
    try:
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(json.dumps(data, indent=2, sort_keys=True) + "\n", encoding="utf-8")
        return True
    except OSError:
        return False


def build_open_folder_command(path: Path, platform_name: Optional[str] = None) -> List[str]:
    """Build the OS command used to reveal a folder in the native file manager."""
    plat = platform_name if platform_name is not None else sys.platform
    if plat == "darwin":
        return ["open", str(path)]
    if plat == "win32":
        return ["explorer", str(path)]
    return ["xdg-open", str(path)]


def open_in_file_manager(path: Path) -> Tuple[bool, str]:
    """Open `path` in the OS file manager, returning `(ok, error_message)`."""
    target = Path(path).expanduser()
    if not target.exists():
        return False, f"Folder does not exist: {target}"
    try:
        if sys.platform == "win32" and hasattr(os, "startfile"):
            os.startfile(str(target))  # type: ignore[attr-defined]
        else:
            subprocess.Popen(build_open_folder_command(target))
        return True, ""
    except OSError as exc:
        return False, str(exc)


def _has_imported_assets(project_dir: Path) -> bool:
    imported = Path(project_dir).expanduser() / ".godot" / "imported"
    if not imported.is_dir():
        return False
    try:
        return any(imported.iterdir())
    except OSError:
        return False


def needs_godot_import(project_dir: Path) -> bool:
    """Return True if a generated Godot project has not been imported yet."""
    proj = Path(project_dir).expanduser()
    return (proj / "project.godot").is_file() and not _has_imported_assets(proj)


def build_godot_import_command(godot_bin: Path, project_dir: Path) -> List[str]:
    """Build the headless Godot command that primes `.godot/imported` cache."""
    return [str(godot_bin), "--headless", "--path", str(project_dir), "--import", "--quit"]


def run_godot_headless_import(
    godot_bin: Path,
    project_dir: Path,
    timeout_sec: int = 180,
) -> Tuple[bool, str]:
    """Run a headless Godot import pass so first-time Play launches cleanly."""
    exe = Path(godot_bin).expanduser()
    proj = Path(project_dir).expanduser()
    if not exe.is_file():
        return False, f"Godot executable not found: {exe}"
    if not (proj / "project.godot").is_file():
        return False, f"Generated project not found: {proj / 'project.godot'}"

    cmd = build_godot_import_command(exe, proj)
    kwargs: Dict[str, object] = {}
    if sys.platform == "win32":
        flags = getattr(subprocess, "CREATE_NO_WINDOW", 0)
        if flags:
            kwargs["creationflags"] = flags
    try:
        proc = subprocess.run(
            cmd,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=timeout_sec,
            check=False,
            **kwargs,
        )
    except (OSError, subprocess.SubprocessError) as exc:
        return False, str(exc)

    clean_out = strip_ansi(proc.stdout or "").strip()
    if proc.returncode == 0:
        return True, ""

    # Godot 4.3 headless editor can return non-zero on Windows after completing reimport cleanly.
    if (
        _has_imported_assets(proj)
        and "SCRIPT ERROR:" not in clean_out
        and "Parse Error:" not in clean_out
    ):
        return True, ""

    detail = clean_out
    if len(detail) > 600:
        detail = detail[-600:]
    return False, detail or f"Godot import exited with code {proc.returncode}"


def build_open_godot_command(
    godot_bin: Path,
    project_dir: Path,
    run_game: bool = False,
) -> List[str]:
    """Build the command to open a generated project in Godot Editor or run it directly."""
    if run_game:
        return [str(godot_bin), "--path", str(project_dir)]
    return [str(godot_bin), "--editor", "--path", str(project_dir)]


def launch_in_godot(
    godot_bin: Path,
    project_dir: Path,
    run_game: bool = False,
) -> Tuple[bool, str]:
    """Launch a generated Godot project in the editor or player."""
    exe = Path(godot_bin).expanduser()
    proj = Path(project_dir).expanduser()
    if not exe.is_file():
        return False, f"Godot executable not found: {exe}"
    if not (proj / "project.godot").is_file():
        return False, f"Generated project not found: {proj / 'project.godot'}"

    cmd = build_open_godot_command(exe, proj, run_game=run_game)
    try:
        kwargs = {}
        if sys.platform != "win32":
            kwargs["start_new_session"] = True
        subprocess.Popen(cmd, **kwargs)
        return True, ""
    except OSError as exc:
        return False, str(exc)


class _CallbackStream(io.TextIOBase):
    """Line-buffered stdout proxy forwarding print() output to a log callback."""

    def __init__(self, callback: Callable[[str], None]) -> None:
        super().__init__()
        self._callback = callback
        self._buffer = ""

    def write(self, s: str) -> int:
        if not s:
            return 0
        self._buffer += s
        while "\n" in self._buffer:
            line, self._buffer = self._buffer.split("\n", 1)
            line = line.rstrip("\r")
            if line:
                self._callback(line)
        return len(s)

    def flush(self) -> None:
        if self._buffer:
            rem = self._buffer.rstrip("\r\n")
            self._buffer = ""
            if rem:
                self._callback(rem)


def run_transcode_job(
    request: TranscodeRequest,
    on_progress: Optional[Callable[[float, float, str], None]] = None,
    on_log: Optional[Callable[[str], None]] = None,
) -> Path:
    """Execute `run_transcode()` while streaming stdout diagnostics and progress events."""
    kwargs = dict(
        rom_path=request.rom_path,
        mcr_dir=request.mcr_dir,
        mcr_paths=request.mcr_paths,
        out_dir=request.out_dir,
        game_name=request.game_name,
        slot=request.slot,
        synthesize_bgm=request.synthesize_bgm,
        render_map_pngs=request.render_map_pngs,
        renderer=request.renderer,
        progress_callback=on_progress,
        log_callback=on_log,
        sample_game=request.sample_game,
    )
    if on_log is None:
        return run_transcode(**kwargs)

    stream = _CallbackStream(on_log)
    with contextlib.redirect_stdout(stream):
        result = run_transcode(**kwargs)
        stream.flush()
    return result
