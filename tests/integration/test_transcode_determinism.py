"""Integration & determinism tests using local ROM and .mcr inputs when present."""

from __future__ import annotations

import hashlib
import shutil
import subprocess
import unittest
from pathlib import Path
from typing import Dict

from converter.inspect_rom import find_rom_image
from converter.transcode import DEFAULT_BUILD_DIR, DEFAULT_MCR_DIR, DEFAULT_ROM_DIR, run_transcode


def _hash_tree(root_dir: Path) -> Dict[str, str]:
    hashes: Dict[str, str] = {}
    for p in sorted(root_dir.rglob("*")):
        if p.is_dir():
            continue
        rel = p.relative_to(root_dir).as_posix()
        if any(part == ".godot" for part in p.parts) or p.suffix == ".import":
            continue
        hashes[rel] = hashlib.sha256(p.read_bytes()).hexdigest()
    return hashes


class TestTranscodeDeterminism(unittest.TestCase):
    def _resolve_inputs(self):
        try:
            rom_path = find_rom_image(None, DEFAULT_ROM_DIR)
        except FileNotFoundError:
            self.skipTest(f"No .bin/.iso ROM found in {DEFAULT_ROM_DIR}")
        mcr_files = sorted(DEFAULT_MCR_DIR.glob("*.mcr"))
        if not mcr_files:
            self.skipTest(f"No .mcr files found in {DEFAULT_MCR_DIR}")
        return rom_path, DEFAULT_MCR_DIR

    def test_deterministic_transcode_and_godot_headless(self) -> None:
        rom_path, mcr_dir = self._resolve_inputs()
        out_a = DEFAULT_BUILD_DIR / "_test_det_a"
        out_b = DEFAULT_BUILD_DIR / "_test_det_b"
        audit_a = DEFAULT_BUILD_DIR / "_test_audit_a.md"
        audit_b = DEFAULT_BUILD_DIR / "_test_audit_b.md"
        for p in (out_a, out_b):
            if p.exists():
                shutil.rmtree(p)
        for p in (audit_a, audit_b):
            if p.exists():
                p.unlink()

        try:
            run_transcode(rom_path=rom_path, mcr_dir=mcr_dir, out_dir=out_a, audit_path=audit_a, synthesize_bgm=False)
            run_transcode(rom_path=rom_path, mcr_dir=mcr_dir, out_dir=out_b, audit_path=audit_b, synthesize_bgm=False)

            hashes_a = _hash_tree(out_a)
            hashes_b = _hash_tree(out_b)
            self.assertEqual(set(hashes_a.keys()), set(hashes_b.keys()))
            diffs = [k for k in sorted(hashes_a) if hashes_a[k] != hashes_b[k]]
            self.assertEqual(diffs, [], f"Non-deterministic output files: {diffs}")
            self.assertEqual(audit_a.read_bytes(), audit_b.read_bytes())

            project_godot_text = (out_a / "project.godot").read_text(encoding="utf-8")
            self.assertIn('"GL Compatibility"', project_godot_text)
            self.assertIn('renderer/rendering_method="gl_compatibility"', project_godot_text)
            self.assertIn("window/size/viewport_width=312", project_godot_text)
            self.assertIn("window/size/viewport_height=204", project_godot_text)

            map_scenes = sorted((out_a / "scenes" / "maps").glob("Map_*.tscn"))
            self.assertTrue(map_scenes)
            self.assertIn("YSortLayer2", map_scenes[0].read_text(encoding="utf-8"))
            self.assertTrue((out_a / "addons" / "shinbun_runtime" / "editor" / "EventInspectorDock.gd").exists())
            self.assertTrue((out_a / "assets" / "ui" / "ui_speech_balloon_body.png").exists())
            self.assertTrue((out_a / "assets" / "ui" / "ui_speech_balloon_tail.png").exists())
            self.assertTrue((out_a / "assets" / "ui" / "font_psx_ui.png").exists())
            self.assertTrue((out_a / "assets" / "ui" / "font_psx_ui_compact.png").exists())
            self.assertTrue((out_a / "assets" / "ui" / "ui_window_frame_blue.png").exists())
            self.assertTrue((out_a / "assets" / "ui" / "ui_window_frame_silver.png").exists())
            self.assertTrue((out_a / "assets" / "ui" / "ui_window_frame_dark.png").exists())
            self.assertTrue((out_a / "assets" / "tilesets" / "tileset_global_l2_anim.png").exists())

            gl2_tres = (out_a / "resources" / "tilesets" / "tileset_global_l2.tres").read_text(encoding="utf-8")
            self.assertIn("animation_columns =", gl2_tres)
            self.assertIn("animation_frame_0/duration =", gl2_tres)
            rec_tres_files = sorted((out_a / "resources" / "tilesets").glob("tileset_rec_*.tres"))
            self.assertTrue(
                any("animation_columns =" in p.read_text(encoding="utf-8") for p in rec_tres_files),
                "Expected animated tile definitions in at least one primary tileset .tres",
            )

            tres_text = (out_a / "resources" / "system_database.tres").read_text(encoding="utf-8")
            self.assertIn("audio_config = {", tres_text)
            self.assertIn('"pitch_table_semitones"', tres_text)
            self.assertIn('"bgm_loop_offsets"', tres_text)
            self.assertIn('"1": 3.829', tres_text)
            self.assertIn('"exp_table_0_22"', tres_text)
            self.assertIn("field_maps = [", tres_text)

            audit_text = audit_a.read_text(encoding="utf-8")
            self.assertNotIn("## 4. Known Engine Approximations", audit_text)
            self.assertIn("## 3. Known Engine Approximations", audit_text)

            godot_bin = shutil.which("godot")
            if godot_bin is not None:
                proc = subprocess.run(
                    [godot_bin, "--headless", "--path", str(out_a), "--quit"],
                    stdout=subprocess.PIPE,
                    stderr=subprocess.STDOUT,
                    text=True,
                    timeout=180,
                    check=False,
                )
                self.assertEqual(proc.returncode, 0, f"Godot headless failed:\n{proc.stdout}")
                self.assertNotIn("SCRIPT ERROR:", proc.stdout)
                self.assertNotIn("ERROR:", proc.stdout)
        finally:
            for p in (out_a, out_b):
                if p.exists():
                    shutil.rmtree(p)
            for p in (audit_a, audit_b):
                if p.exists():
                    p.unlink()

    def test_sample_game_transcode_determinism_and_godot_headless(self) -> None:
        try:
            rom_path = find_rom_image(None, DEFAULT_ROM_DIR)
        except FileNotFoundError:
            self.skipTest(f"No .bin/.iso ROM found in {DEFAULT_ROM_DIR}")

        out_a = DEFAULT_BUILD_DIR / "_test_sample_det_a"
        out_b = DEFAULT_BUILD_DIR / "_test_sample_det_b"
        audit_a = DEFAULT_BUILD_DIR / "_test_sample_audit_a.md"
        audit_b = DEFAULT_BUILD_DIR / "_test_sample_audit_b.md"
        for p in (out_a, out_b):
            if p.exists():
                shutil.rmtree(p)
        for p in (audit_a, audit_b):
            if p.exists():
                p.unlink()

        try:
            run_transcode(
                rom_path=rom_path,
                mcr_dir=None,
                out_dir=out_a,
                audit_path=audit_a,
                synthesize_bgm=False,
                sample_game=True,
            )
            run_transcode(
                rom_path=rom_path,
                mcr_dir=None,
                out_dir=out_b,
                audit_path=audit_b,
                synthesize_bgm=False,
                sample_game=True,
            )

            hashes_a = _hash_tree(out_a)
            hashes_b = _hash_tree(out_b)
            self.assertEqual(set(hashes_a.keys()), set(hashes_b.keys()))
            diffs = [k for k in sorted(hashes_a) if hashes_a[k] != hashes_b[k]]
            self.assertEqual(diffs, [], f"Non-deterministic sample game files: {diffs}")
            self.assertEqual(audit_a.read_bytes(), audit_b.read_bytes())

            self.assertTrue((out_a / "project.godot").is_file())
            map_scenes = sorted((out_a / "scenes" / "maps").glob("Map_*.tscn"))
            self.assertGreater(len(map_scenes), 0)

            godot_bin = shutil.which("godot")
            if godot_bin is not None:
                for cmd in (
                    [godot_bin, "--headless", "--path", str(out_a), "--quit"],
                    [godot_bin, "--headless", "--path", str(out_a), "--import", "--quit"],
                ):
                    proc = subprocess.run(
                        cmd,
                        stdout=subprocess.PIPE,
                        stderr=subprocess.STDOUT,
                        text=True,
                        timeout=180,
                        check=False,
                    )
                    self.assertEqual(proc.returncode, 0, f"Godot failed ({cmd}):\n{proc.stdout}")
                    self.assertNotIn("SCRIPT ERROR:", proc.stdout)
                    self.assertNotIn("ERROR:", proc.stdout)
        finally:
            for p in (out_a, out_b):
                if p.exists():
                    shutil.rmtree(p)
            for p in (audit_a, audit_b):
                if p.exists():
                    p.unlink()


if __name__ == "__main__":
    unittest.main()
