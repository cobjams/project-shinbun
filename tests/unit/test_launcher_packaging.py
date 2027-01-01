"""Unit tests for in-app update checking, runtime-only updates, frozen paths, and packaging."""

from __future__ import annotations

import io
import json
import py_compile
import re
import struct
import sys
import tempfile
import unittest
import urllib.error
from pathlib import Path
from unittest import mock

from PIL import Image

import converter
from converter import app_paths, cli
from converter.gui_core import (
    LauncherSettings,
    check_for_updates,
    is_newer_version,
    load_launcher_settings,
    parse_semver,
    save_launcher_settings,
    update_project_runtime,
    validate_shinbun_project_dir,
)

ROOT = Path(__file__).resolve().parent.parent.parent
RUNTIME_ADDON = ROOT / "runtime" / "addons" / "shinbun_runtime"
ICONS_DIR = ROOT / "packaging" / "icons"


class _FakeResponse:
    def __init__(self, body: bytes) -> None:
        self._body = body

    def read(self) -> bytes:
        return self._body

    def __enter__(self) -> "_FakeResponse":
        return self

    def __exit__(self, *_args) -> bool:
        return False


class TestVersionAndPaths(unittest.TestCase):
    def test_version_consistent_across_repo(self) -> None:
        pyproject_text = (ROOT / "pyproject.toml").read_text(encoding="utf-8")
        m_py = re.search(r'^version\s*=\s*"([^"]+)"', pyproject_text, re.MULTILINE)
        self.assertIsNotNone(m_py)
        plugin_ver = app_paths.get_runtime_version(RUNTIME_ADDON)
        self.assertEqual(converter.__version__, m_py.group(1))
        self.assertEqual(converter.__version__, plugin_ver)

    def test_frozen_vs_source_path_resolution(self) -> None:
        with tempfile.TemporaryDirectory(prefix="shinbun_meipass_") as tmp:
            fake_meipass = Path(tmp) / "meipass"
            fake_meipass.mkdir()
            with mock.patch.object(sys, "frozen", True, create=True), mock.patch.object(
                sys, "_MEIPASS", str(fake_meipass), create=True
            ):
                self.assertTrue(app_paths.is_frozen())
                self.assertEqual(app_paths.get_bundle_root(), fake_meipass)
                self.assertEqual(app_paths.get_runtime_addon_dir(), fake_meipass / "runtime" / "addons" / "shinbun_runtime")
                # Writable paths must NOT live inside read-only _MEIPASS
                build_dir = app_paths.get_default_build_dir()
                audit_path = app_paths.get_default_audit_path()
                self.assertNotIn(fake_meipass, build_dir.parents)
                self.assertNotIn(fake_meipass, audit_path.parents)
                self.assertNotEqual(build_dir, fake_meipass)

        self.assertFalse(app_paths.is_frozen())
        self.assertEqual(app_paths.get_runtime_addon_dir(), RUNTIME_ADDON)

    def test_launcher_settings_persists_check_updates_flag(self) -> None:
        with tempfile.TemporaryDirectory(prefix="shinbun_cfg_") as tmp:
            cfg = Path(tmp) / "launcher.json"
            s = LauncherSettings(check_updates_on_startup=False)
            self.assertTrue(save_launcher_settings(s, cfg))
            loaded = load_launcher_settings(cfg)
            self.assertFalse(loaded.check_updates_on_startup)

            # Missing field in older JSON defaults to True
            cfg.write_text(json.dumps({"renderer": "compatibility"}), encoding="utf-8")
            self.assertTrue(load_launcher_settings(cfg).check_updates_on_startup)


class TestUpdateChecker(unittest.TestCase):
    def test_parse_and_compare_semver(self) -> None:
        self.assertEqual(parse_semver("v0.4.0"), (0, 4, 0))
        self.assertEqual(parse_semver("V1.2.3-rc1"), (1, 2, 3))
        self.assertEqual(parse_semver(""), ())
        self.assertEqual(parse_semver("invalid"), ())

        self.assertTrue(is_newer_version("v0.5.0", "0.4.0"))
        self.assertTrue(is_newer_version("0.4.1", "0.4.0"))
        self.assertTrue(is_newer_version("1.0", "0.9.9"))
        self.assertFalse(is_newer_version("v0.4.0", "0.4.0"))
        self.assertFalse(is_newer_version("v0.3.9", "0.4.0"))
        self.assertFalse(is_newer_version("bad", "0.4.0"))

    def test_check_for_updates_available_and_up_to_date(self) -> None:
        def opener_newer(_req, timeout=5.0):
            payload = {
                "tag_name": "v0.5.0",
                "name": "Project Shinbun v0.5.0",
                "html_url": "https://github.com/cobjams/project-shinbun/releases/tag/v0.5.0",
                "draft": False,
            }
            return _FakeResponse(json.dumps(payload).encode("utf-8"))

        res = check_for_updates(current_version="0.4.0", opener=opener_newer)
        self.assertTrue(res.ok)
        self.assertTrue(res.update_available)
        self.assertEqual(res.latest_version, "v0.5.0")
        self.assertIn("/releases/tag/v0.5.0", res.release_url)

        def opener_same(_req, timeout=5.0):
            payload = {"tag_name": "v0.4.0", "draft": False}
            return _FakeResponse(json.dumps(payload).encode("utf-8"))

        res2 = check_for_updates(current_version="0.4.0", opener=opener_same)
        self.assertTrue(res2.ok)
        self.assertFalse(res2.update_available)

    def test_check_for_updates_handles_draft_404_network_and_bad_json(self) -> None:
        def opener_draft(_req, timeout=5.0):
            return _FakeResponse(json.dumps({"tag_name": "v9.9.9", "draft": True}).encode("utf-8"))

        res_draft = check_for_updates(current_version="0.4.0", opener=opener_draft)
        self.assertTrue(res_draft.ok)
        self.assertFalse(res_draft.update_available)

        def opener_404(_req, timeout=5.0):
            raise urllib.error.HTTPError("https://example.invalid", 404, "Not Found", None, io.BytesIO(b""))

        res_404 = check_for_updates(current_version="0.4.0", opener=opener_404)
        self.assertTrue(res_404.ok)
        self.assertFalse(res_404.update_available)

        def opener_net(_req, timeout=5.0):
            raise urllib.error.URLError("offline")

        res_net = check_for_updates(current_version="0.4.0", opener=opener_net)
        self.assertFalse(res_net.ok)
        self.assertFalse(res_net.update_available)

        def opener_bad_json(_req, timeout=5.0):
            return _FakeResponse(b"{not-json")

        res_bad = check_for_updates(current_version="0.4.0", opener=opener_bad_json)
        self.assertFalse(res_bad.ok)
        self.assertFalse(res_bad.update_available)


class TestRuntimeUpdater(unittest.TestCase):
    def _create_fake_project(self, root: Path) -> Path:
        proj = root / "MyGame"
        (proj / "addons" / "shinbun_runtime" / "sub").mkdir(parents=True)
        (proj / "scenes" / "maps").mkdir(parents=True)
        (proj / "scripts" / "maps").mkdir(parents=True)
        (proj / "resources").mkdir(parents=True)
        (proj / "audio" / "bgm").mkdir(parents=True)

        (proj / "project.godot").write_text(
            '[application]\nconfig/name="MyGame"\n[editor_plugins]\nenabled=PackedStringArray("res://addons/shinbun_runtime/plugin.cfg")\n',
            encoding="utf-8",
        )
        (proj / "addons" / "shinbun_runtime" / "plugin.cfg").write_text(
            '[plugin]\nname="Project Shinbun Runtime"\nversion="0.3.0"\n',
            encoding="utf-8",
        )
        (proj / "addons" / "shinbun_runtime" / "same.gd").write_text("# same\n", encoding="utf-8")
        (proj / "addons" / "shinbun_runtime" / "sub" / "obsolete.gd").write_text("# old\n", encoding="utf-8")
        (proj / "addons" / "shinbun_runtime" / "sub" / "obsolete.gd.import").write_text("[remap]\n", encoding="utf-8")

        # User-owned files that MUST remain byte-identical
        (proj / "scenes" / "maps" / "Map_01_Town.tscn").write_text("# user edited map\n", encoding="utf-8")
        (proj / "scripts" / "maps" / "map_01_Town_events.gd").write_text("# user script\n", encoding="utf-8")
        (proj / "resources" / "system_database.tres").write_text("# user db\n", encoding="utf-8")
        (proj / "audio" / "bgm" / "bgm_01.ogg").write_bytes(b"OggS\x00user-audio")
        (proj / "audio" / "manifest.json").write_text('{"bgm_tracks": [{"ogg_file": "bgm/bgm_01.ogg"}]}\n', encoding="utf-8")
        return proj

    def _create_fake_source(self, root: Path) -> Path:
        src = root / "src_addon"
        (src / "new_dir").mkdir(parents=True)
        (src / "__pycache__").mkdir(parents=True)
        (src / "plugin.cfg").write_text(
            '[plugin]\nname="Project Shinbun Runtime"\nversion="0.4.0"\n',
            encoding="utf-8",
        )
        (src / "same.gd").write_text("# same\n", encoding="utf-8")
        (src / "new_dir" / "added.gd").write_text("# added\n", encoding="utf-8")
        (src / "__pycache__" / "junk.pyc").write_bytes(b"junk")
        return src

    def test_validate_shinbun_project_dir(self) -> None:
        with tempfile.TemporaryDirectory(prefix="shinbun_val_") as tmp:
            root = Path(tmp)
            self.assertFalse(validate_shinbun_project_dir(root / "missing")[0])

            empty = root / "empty"
            empty.mkdir()
            self.assertFalse(validate_shinbun_project_dir(empty)[0])

            plain_godot = root / "plain_godot"
            plain_godot.mkdir()
            (plain_godot / "project.godot").write_text('[application]\nconfig/name="Other"\n', encoding="utf-8")
            self.assertFalse(validate_shinbun_project_dir(plain_godot)[0])

            proj = self._create_fake_project(root)
            self.assertTrue(validate_shinbun_project_dir(proj)[0])

    def test_update_runtime_preserves_user_files_and_is_idempotent(self) -> None:
        with tempfile.TemporaryDirectory(prefix="shinbun_upd_") as tmp:
            root = Path(tmp)
            proj = self._create_fake_project(root)
            src = self._create_fake_source(root)

            # Dry-run must not mutate anything
            dry = update_project_runtime(proj, runtime_addon_src=src, dry_run=True, remove_stale=True)
            self.assertTrue(dry.ok)
            self.assertEqual(dry.previous_version, "0.3.0")
            self.assertEqual(dry.new_version, "0.4.0")
            self.assertIn("plugin.cfg", dry.copied_files)
            self.assertIn("new_dir/added.gd", dry.copied_files)
            self.assertIn("sub/obsolete.gd", dry.removed_files)
            self.assertTrue((proj / "addons" / "shinbun_runtime" / "sub" / "obsolete.gd").exists())
            self.assertFalse((proj / "addons" / "shinbun_runtime" / "new_dir" / "added.gd").exists())

            # Real update
            res = update_project_runtime(proj, runtime_addon_src=src, dry_run=False, remove_stale=True)
            self.assertTrue(res.ok)
            self.assertEqual(res.unchanged_count, 1)
            self.assertEqual(app_paths.get_runtime_version(proj / "addons" / "shinbun_runtime"), "0.4.0")
            self.assertTrue((proj / "addons" / "shinbun_runtime" / "new_dir" / "added.gd").is_file())
            self.assertFalse((proj / "addons" / "shinbun_runtime" / "sub").exists())
            self.assertFalse((proj / "addons" / "shinbun_runtime" / "__pycache__").exists())

            # Verify user files are completely untouched
            self.assertEqual((proj / "scenes" / "maps" / "Map_01_Town.tscn").read_text(encoding="utf-8"), "# user edited map\n")
            self.assertEqual((proj / "scripts" / "maps" / "map_01_Town_events.gd").read_text(encoding="utf-8"), "# user script\n")
            self.assertEqual((proj / "resources" / "system_database.tres").read_text(encoding="utf-8"), "# user db\n")
            self.assertEqual((proj / "audio" / "bgm" / "bgm_01.ogg").read_bytes(), b"OggS\x00user-audio")
            self.assertIn("bgm/bgm_01.ogg", (proj / "audio" / "manifest.json").read_text(encoding="utf-8"))

            # Idempotent second pass
            res2 = update_project_runtime(proj, runtime_addon_src=src, dry_run=False, remove_stale=True)
            self.assertTrue(res2.ok)
            self.assertEqual(res2.copied_files, [])
            self.assertEqual(res2.removed_files, [])
            self.assertEqual(res2.unchanged_count, 3)

    def test_cli_update_runtime_subcommand(self) -> None:
        with tempfile.TemporaryDirectory(prefix="shinbun_cli_upd_") as tmp:
            root = Path(tmp)
            proj = self._create_fake_project(root)
            rc_dry = cli.main(["update-runtime", "--project-dir", str(proj), "--dry-run"])
            self.assertEqual(rc_dry, 0)
            self.assertEqual(app_paths.get_runtime_version(proj / "addons" / "shinbun_runtime"), "0.3.0")

            rc_real = cli.main(["update-runtime", "--project-dir", str(proj)])
            self.assertEqual(rc_real, 0)
            self.assertEqual(app_paths.get_runtime_version(proj / "addons" / "shinbun_runtime"), converter.__version__)
            self.assertEqual((proj / "audio" / "bgm" / "bgm_01.ogg").read_bytes(), b"OggS\x00user-audio")


class TestPackagingAssets(unittest.TestCase):
    def test_generated_icons_exist_and_are_valid(self) -> None:
        png_path = ICONS_DIR / "shinbun_icon.png"
        ico_path = ICONS_DIR / "shinbun_icon.ico"
        icns_path = ICONS_DIR / "shinbun_icon.icns"

        self.assertTrue(png_path.is_file())
        self.assertTrue(ico_path.is_file())
        self.assertTrue(icns_path.is_file())

        with Image.open(png_path) as im:
            self.assertEqual(im.size, (512, 512))

        ico_bytes = ico_path.read_bytes()
        self.assertEqual(ico_bytes[0:4], b"\x00\x00\x01\x00")
        ico_count = struct.unpack_from("<H", ico_bytes, 4)[0]
        self.assertEqual(ico_count, 6)

        icns_bytes = icns_path.read_bytes()
        self.assertEqual(icns_bytes[0:4], b"icns")
        total_len = struct.unpack_from(">I", icns_bytes, 4)[0]
        self.assertEqual(total_len, len(icns_bytes))

    def test_packaging_scripts_compile(self) -> None:
        targets = [
            ROOT / "converter" / "app_paths.py",
            ROOT / "converter" / "gui.py",
            ROOT / "converter" / "gui_core.py",
            ROOT / "packaging" / "shinbun_launcher.py",
            ROOT / "packaging" / "shinbun.spec",
            ROOT / "packaging" / "win_version_info.py",
            ROOT / "scripts" / "generate_icons.py",
        ]
        for path in targets:
            self.assertTrue(path.is_file(), f"Missing {path}")
            py_compile.compile(str(path), doraise=True)

    def test_release_workflow_structure(self) -> None:
        wf = ROOT / ".github" / "workflows" / "release.yml"
        ci_wf = ROOT / ".github" / "workflows" / "ci.yml"
        self.assertTrue(wf.is_file())
        self.assertTrue(ci_wf.is_file())
        text = wf.read_text(encoding="utf-8")
        ci_text = ci_wf.read_text(encoding="utf-8")
        for token in (
            'tags:',
            'windows-latest',
            'macos-latest',
            'ubuntu-latest',
            'packaging/shinbun.spec',
            'SHA256SUMS.txt',
            'softprops/action-gh-release@v3',
        ):
            self.assertIn(token, text, f"release.yml missing {token}")
        deprecated = (
            "actions/checkout@v4",
            "actions/setup-python@v5",
            "actions/upload-artifact@v4",
            "actions/download-artifact@v4",
        )
        for name, content in (("ci.yml", ci_text), ("release.yml", text)):
            for pin in deprecated:
                self.assertNotIn(pin, content, f"{name} still uses deprecated {pin}")


if __name__ == "__main__":
    unittest.main()
