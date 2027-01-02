"""Stdlib-only unit tests for Windows VERSIONINFO generation, SignPath wiring, and policy docs."""

from __future__ import annotations

import importlib.util
import py_compile
import re
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
WIN_VERSION_PATH = ROOT / "packaging" / "win_version_info.py"
SPEC_PATH = ROOT / "packaging" / "shinbun.spec"
INSTALLER_PATH = ROOT / "packaging" / "shinbun_installer.iss"
RELEASE_WF_PATH = ROOT / ".github" / "workflows" / "release.yml"
POLICY_PATH = ROOT / "docs" / "CODE_SIGNING_POLICY.md"
README_PATH = ROOT / "README.md"


def _load_win_version_module():
    spec = importlib.util.spec_from_file_location("shinbun_win_version_info_test", str(WIN_VERSION_PATH))
    mod = importlib.util.module_from_spec(spec)
    assert spec.loader is not None
    spec.loader.exec_module(mod)
    return mod


class _Node:
    def __init__(self, kind, *args, **kwargs):
        self.kind = kind
        self.args = args
        self.kwargs = kwargs


def _eval_version_info(text: str) -> _Node:
    env = {
        "__builtins__": {},
        "VSVersionInfo": lambda **kw: _Node("VSVersionInfo", **kw),
        "FixedFileInfo": lambda **kw: _Node("FixedFileInfo", **kw),
        "StringFileInfo": lambda kids: _Node("StringFileInfo", kids),
        "StringTable": lambda name, entries: _Node("StringTable", name, entries),
        "StringStruct": lambda key, val: _Node("StringStruct", key, val),
        "VarFileInfo": lambda kids: _Node("VarFileInfo", kids),
        "VarStruct": lambda key, val: _Node("VarStruct", key, val),
    }
    return eval(text, env, {})


class TestWinVersionInfo(unittest.TestCase):
    def setUp(self) -> None:
        self.mod = _load_win_version_module()

    def test_parse_windows_version_tuple(self) -> None:
        cases = [
            ("0.5.1", (0, 5, 1, 0)),
            ("v1.2.3", (1, 2, 3, 0)),
            ("V2.4.6-rc1+build9", (2, 4, 6, 0)),
            ("1.2.3.4", (1, 2, 3, 4)),
            ("1.2.3.4.5", (1, 2, 3, 4)),
            ("70000.1.99999.0", (65535, 1, 65535, 0)),
            ("", (0, 0, 0, 0)),
            ("invalid", (0, 0, 0, 0)),
        ]
        for raw, expected in cases:
            with self.subTest(raw=raw):
                self.assertEqual(self.mod.parse_windows_version_tuple(raw), expected)

    def test_render_version_info_evaluates_cleanly(self) -> None:
        rendered = self.mod.render_version_info("v0.5.1-beta2")
        self.assertTrue(rendered.startswith("# UTF-8\n"))
        tree = _eval_version_info(rendered)
        self.assertEqual(tree.kind, "VSVersionInfo")

        ffi = tree.kwargs["ffi"]
        self.assertEqual(ffi.kwargs["filevers"], (0, 5, 1, 0))
        self.assertEqual(ffi.kwargs["prodvers"], (0, 5, 1, 0))

        kids = tree.kwargs["kids"]
        sfi = kids[0]
        self.assertEqual(sfi.kind, "StringFileInfo")
        table = sfi.args[0][0]
        self.assertEqual(table.args[0], "040904B0")
        kv = {entry.args[0]: entry.args[1] for entry in table.args[1]}
        self.assertEqual(
            kv,
            {
                "CompanyName": "Project Shinbun",
                "FileDescription": "Project Shinbun - PS1 RPG Maker to Godot 4 Transcoder",
                "FileVersion": "0.5.1.0",
                "InternalName": "Project-Shinbun",
                "LegalCopyright": "MIT License - Copyright (c) 2026 cobjams",
                "OriginalFilename": "Project-Shinbun.exe",
                "ProductName": "Project Shinbun",
                "ProductVersion": "0.5.1.0",
            },
        )

        vfi = kids[1]
        self.assertEqual(vfi.kind, "VarFileInfo")
        var_struct = vfi.args[0][0]
        self.assertEqual(var_struct.args[0], "Translation")
        self.assertEqual(var_struct.args[1], [1033, 1200])

    def test_write_version_info_file_is_deterministic(self) -> None:
        with tempfile.TemporaryDirectory(prefix="shinbun_verinfo_") as tmp:
            out_a = Path(tmp) / "sub" / "a.txt"
            out_b = Path(tmp) / "b.txt"
            self.mod.write_version_info_file(out_a, "0.5.1")
            self.mod.write_version_info_file(out_b, "0.5.1")
            self.assertEqual(out_a.read_bytes(), out_b.read_bytes())
            self.assertNotIn(b"\r\n", out_a.read_bytes())

    def test_spec_wires_win_version_info(self) -> None:
        py_compile.compile(str(WIN_VERSION_PATH), doraise=True)
        py_compile.compile(str(SPEC_PATH), doraise=True)
        spec_text = SPEC_PATH.read_text(encoding="utf-8")
        self.assertIn("win_version_info.py", spec_text)
        self.assertIn("version=str(win_version_file)", spec_text)
        self.assertNotIn("from packaging.win_version_info", spec_text)

        win32_start = spec_text.index('elif sys.platform == "win32":')
        win32_end = spec_text.index("\nelse:", win32_start)
        win32_block = spec_text[win32_start:win32_end]
        self.assertIn("exclude_binaries=True", win32_block)
        self.assertIn("COLLECT(", win32_block)

    def test_inno_setup_script_structure(self) -> None:
        self.assertTrue(INSTALLER_PATH.is_file())
        iss_text = INSTALLER_PATH.read_text(encoding="utf-8")
        for token in (
            "[Setup]",
            "[Files]",
            "[Icons]",
            "[Run]",
            "PrivilegesRequired=lowest",
            "ArchitecturesAllowed=x64compatible",
            r"..\dist\Project-Shinbun\*",
            "VersionInfoVersion={#AppVersionQuad}",
            r"SetupIconFile=icons\shinbun_icon.ico",
        ):
            self.assertIn(token, iss_text, f"shinbun_installer.iss missing {token}")

    def test_release_workflow_inno_setup_and_no_signpath(self) -> None:
        wf_text = RELEASE_WF_PATH.read_text(encoding="utf-8")
        for token in (
            "packaging/shinbun_installer.iss",
            "Project-Shinbun-*-windows-x64-setup.exe",
            "pattern: shinbun-*",
        ):
            self.assertIn(token, wf_text, f"release.yml missing {token}")
        self.assertNotIn("signpath/github-action-submit-signing-request", wf_text)

        self.assertFalse(POLICY_PATH.exists())
        readme_text = README_PATH.read_text(encoding="utf-8")
        self.assertNotIn("SignPath.io", readme_text)
        self.assertNotIn("docs/CODE_SIGNING_POLICY.md", readme_text)

    def test_version_files_match_without_pil(self) -> None:
        init_text = (ROOT / "converter" / "__init__.py").read_text(encoding="utf-8")
        pyproject_text = (ROOT / "pyproject.toml").read_text(encoding="utf-8")
        plugin_text = (
            ROOT / "runtime" / "addons" / "shinbun_runtime" / "plugin.cfg"
        ).read_text(encoding="utf-8")

        m_init = re.search(r'^__version__\s*=\s*"([^"]+)"', init_text, re.MULTILINE)
        m_py = re.search(r'^version\s*=\s*"([^"]+)"', pyproject_text, re.MULTILINE)
        m_plugin = re.search(r'^version\s*=\s*"([^"]+)"', plugin_text, re.MULTILINE)

        self.assertIsNotNone(m_init)
        self.assertIsNotNone(m_py)
        self.assertIsNotNone(m_plugin)
        self.assertEqual(m_init.group(1), m_py.group(1))
        self.assertEqual(m_init.group(1), m_plugin.group(1))
        self.assertEqual(m_init.group(1), "0.5.2")


if __name__ == "__main__":
    unittest.main()
