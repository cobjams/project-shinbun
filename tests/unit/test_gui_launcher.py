"""Unit tests for the v1 Desktop GUI Launcher (`gui_core.py`, `gui.py`, `shinbun gui`)."""

from __future__ import annotations

import json
import py_compile
import struct
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

from converter import cli
from converter.binary_structs import MCR_BLOCK_SIZE, MCR_FRAME_SIZE, MCR_TOTAL_SIZE
from converter.gui import TkinterUnavailableError, get_tkinter_install_hint
from converter.gui_core import (
    DetectedGameEntry,
    LauncherSettings,
    TranscodeRequest,
    build_open_folder_command,
    build_open_godot_command,
    default_output_dir_for_game,
    detect_environment,
    find_godot_binary,
    load_launcher_settings,
    run_transcode_job,
    save_launcher_settings,
    scan_mcr_source,
    validate_rom_path,
)
from converter.inspect_rom import find_rom_image
from converter.mcr_transcoder.mcr_reader import xor_checksum
from converter.transcode import DEFAULT_ROM_DIR


def _build_synthetic_mcr(
    path: Path,
    game_title: str = "Demo Quest",
    producer: str = "Studio Alpha",
    slot_letter: str = "A",
    sig_byte: int = 0x42,
) -> Path:
    """Create a minimal valid 128 KB PS1 `.mcr` containing one paired RMSYS + RMSCE save."""
    card = bytearray(MCR_TOTAL_SIZE)

    # Frame 0 header: "MC" magic + XOR checksum
    card[0:2] = b"MC"
    card[127] = xor_checksum(bytes(card[:MCR_FRAME_SIZE]))

    # Mark remaining blocks 3..15 as FREE (0xA0)
    for blk in range(1, 16):
        off = blk * MCR_FRAME_SIZE
        struct.pack_into("<I", card, off, 0xA0)
        card[off + 127] = xor_checksum(bytes(card[off : off + MCR_FRAME_SIZE]))

    sig_meta = b"\x00" * 4 + bytes([sig_byte]) * 16
    title_bytes = game_title.encode("ascii")[:20].ljust(20, b"\x00")
    prod_bytes = producer.encode("ascii")[:16].ljust(16, b"\x00")

    entries = [
        (1, f"BASLUS-00640RMSYS{slot_letter}"),
        (2, f"BASLUS-00640RMSCE{slot_letter}"),
    ]
    for blk, fname in entries:
        dir_off = blk * MCR_FRAME_SIZE
        frame = bytearray(MCR_FRAME_SIZE)
        struct.pack_into(
            "<IIH21s",
            frame,
            0,
            0x51,
            MCR_BLOCK_SIZE,
            0xFFFF,
            fname.encode("ascii")[:20].ljust(21, b"\x00"),
        )
        frame[127] = xor_checksum(bytes(frame))
        card[dir_off : dir_off + MCR_FRAME_SIZE] = frame

        pay_off = blk * MCR_BLOCK_SIZE
        sc_hdr = bytearray(MCR_FRAME_SIZE)
        sc_hdr[0:2] = b"SC"
        sc_hdr[2] = 0x11
        sc_hdr[3] = 0x01
        sjis_title = game_title.encode("shift_jis", "replace")[:64]
        sc_hdr[4 : 4 + len(sjis_title)] = sjis_title
        card[pay_off : pay_off + MCR_FRAME_SIZE] = sc_hdr

        comp_hdr = struct.pack(
            "<III20s16s20s",
            0x12345678,
            64,
            128,
            sig_meta,
            prod_bytes,
            title_bytes,
        )
        card[pay_off + 0x180 : pay_off + 0x180 + len(comp_hdr)] = comp_hdr

    path.write_bytes(bytes(card))
    return path


class TestGuiLauncher(unittest.TestCase):
    def test_gui_module_compiles_for_python38(self) -> None:
        root = Path(__file__).resolve().parent.parent.parent
        for rel in ("converter/transcode.py", "converter/cli.py", "converter/gui_core.py", "converter/gui.py"):
            compiled = py_compile.compile(str(root / rel), doraise=True)
            self.assertTrue(compiled)

    def test_validate_rom_path_errors(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            td = Path(tmp)

            missing = validate_rom_path(td / "nonexistent.bin")
            self.assertFalse(missing.ok)
            self.assertIn("not found", missing.error.lower())

            as_dir = validate_rom_path(td)
            self.assertFalse(as_dir.ok)
            self.assertIn("directory", as_dir.error.lower())

            archive = td / "disc.7z"
            archive.write_bytes(b"7z\xbc\xaf\x27\x1c")
            arch_res = validate_rom_path(archive)
            self.assertFalse(arch_res.ok)
            self.assertIn(".7z", arch_res.error)

            bogus = td / "invalid.iso"
            bogus.write_bytes(b"\x00" * 4096)
            bogus_res = validate_rom_path(bogus)
            self.assertFalse(bogus_res.ok)
            self.assertTrue(bogus_res.error)

    def test_validate_rom_path_real_rom_if_present(self) -> None:
        try:
            rom_path = find_rom_image(None, DEFAULT_ROM_DIR)
        except FileNotFoundError:
            self.skipTest(f"No ROM present in {DEFAULT_ROM_DIR}")
        res = validate_rom_path(rom_path)
        self.assertTrue(res.ok, res.error)
        self.assertEqual(res.serial, "SLUS_006.40")
        self.assertEqual(res.title, "RPG Maker (USA)")
        self.assertTrue(res.disc_format)

    def test_scan_mcr_source_empty_and_missing(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            td = Path(tmp)
            missing = scan_mcr_source(mcr_dir=td / "missing")
            self.assertFalse(missing.ok)
            self.assertIn("not found", missing.error.lower())

            empty_dir = td / "empty"
            empty_dir.mkdir()
            empty = scan_mcr_source(mcr_dir=empty_dir)
            self.assertFalse(empty.ok)
            self.assertIn("no .mcr", empty.error.lower())

    def test_scan_mcr_source_synthetic_and_explicit_files(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            td = Path(tmp)
            mcr = _build_synthetic_mcr(
                td / "slot_card.mcr",
                game_title="Star Trail!",
                producer="Pixel Forge",
                slot_letter="B",
                sig_byte=0x7A,
            )

            res_dir = scan_mcr_source(mcr_dir=td)
            self.assertTrue(res_dir.ok, res_dir.error)
            self.assertEqual(len(res_dir.mcr_paths), 1)
            self.assertEqual(len(res_dir.games), 1)
            g = res_dir.games[0]
            self.assertEqual(g.index, 1)
            self.assertEqual(g.slot_letter, "B")
            self.assertEqual(g.game_title, "Star Trail!")
            self.assertEqual(g.producer, "Pixel Forge")
            self.assertEqual(g.default_slug, "Star_Trail")
            self.assertEqual(g.sys_block, 1)
            self.assertEqual(g.sce_block, 2)

            res_files = scan_mcr_source(explicit_files=[mcr])
            self.assertTrue(res_files.ok, res_files.error)
            self.assertEqual(len(res_files.games), 1)
            self.assertEqual(res_files.games[0].game_title, "Star Trail!")

    def test_default_output_dir_for_game(self) -> None:
        game = DetectedGameEntry(
            index=1,
            slot_letter="A",
            game_title="My RPG",
            producer="Creator",
            signature_hex="aa" * 16,
            sys_card="c.mcr",
            sys_block=1,
            sce_card="c.mcr",
            sce_block=2,
            default_slug="My_RPG",
        )
        root = Path("/tmp/shinbun_out")
        self.assertEqual(default_output_dir_for_game(game, build_root=root), root / "My_RPG")
        self.assertEqual(default_output_dir_for_game(None, build_root=root), root / "rpg_maker_game")

    def test_launcher_settings_roundtrip_and_corrupt_json(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            cfg = Path(tmp) / "sub" / "launcher.json"
            # Missing returns defaults
            defaults = load_launcher_settings(cfg)
            self.assertEqual(defaults.renderer, "compatibility")

            settings = LauncherSettings(
                rom_path="/roms/game.bin",
                mcr_dir="/cards",
                out_dir="/out/demo",
                godot_path="/usr/bin/godot",
                renderer="mobile",
                synthesize_bgm=False,
                render_maps=True,
                include_deleted=True,
            )
            self.assertTrue(save_launcher_settings(settings, cfg))
            loaded = load_launcher_settings(cfg)
            self.assertEqual(loaded, settings)

            # Bad renderer falls back to compatibility
            cfg.write_text(json.dumps({"renderer": "invalid_backend"}), encoding="utf-8")
            self.assertEqual(load_launcher_settings(cfg).renderer, "compatibility")

            # Corrupt JSON falls back cleanly
            cfg.write_text("{not valid json", encoding="utf-8")
            self.assertEqual(load_launcher_settings(cfg), LauncherSettings())

    def test_detect_environment_and_godot_discovery(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            fake_godot = Path(tmp) / "godot_custom"
            fake_godot.write_text("#!/bin/sh\n", encoding="utf-8")
            self.assertEqual(find_godot_binary(str(fake_godot)), fake_godot)

            with mock.patch("converter.gui_core.can_synthesize_bgm", return_value=(False, "missing ffmpeg")):
                with mock.patch("converter.gui_core.shutil.which", return_value=None):
                    env = detect_environment(custom_godot_path=str(fake_godot))
                    self.assertFalse(env.ffmpeg_available)
                    self.assertFalse(env.bgm_synth_ok)
                    self.assertEqual(env.bgm_synth_reason, "missing ffmpeg")
                    self.assertEqual(env.godot_path, fake_godot)

    def test_platform_commands(self) -> None:
        p = Path("/games/demo")
        self.assertEqual(build_open_folder_command(p, platform_name="darwin"), ["open", str(p)])
        self.assertEqual(build_open_folder_command(p, platform_name="win32"), ["explorer", str(p)])
        self.assertEqual(build_open_folder_command(p, platform_name="linux"), ["xdg-open", str(p)])

        godot_bin = Path("/usr/local/bin/godot")
        self.assertEqual(
            build_open_godot_command(godot_bin, p, run_game=False),
            [str(godot_bin), "--editor", "--path", str(p)],
        )
        self.assertEqual(
            build_open_godot_command(godot_bin, p, run_game=True),
            [str(godot_bin), "--path", str(p)],
        )

    def test_run_transcode_job_streams_logs_and_progress(self) -> None:
        logs = []
        progress = []
        captured_kwargs = {}

        def _fake_run_transcode(**kwargs):
            captured_kwargs.update(kwargs)
            print("sub-module diagnostic line")
            if kwargs.get("log_callback"):
                kwargs["log_callback"]("stage log line")
            if kwargs.get("progress_callback"):
                kwargs["progress_callback"](1, 2, "halfway")
                kwargs["progress_callback"](2, 2, "done")
            return Path("/tmp/out_proj")

        req = TranscodeRequest(
            rom_path=Path("/roms/disc.bin"),
            mcr_dir=Path("/cards"),
            mcr_paths=[Path("/cards/a.mcr")],
            out_dir=Path("/tmp/out_proj"),
            slot="1",
            synthesize_bgm=False,
            render_map_pngs=True,
            renderer="compatibility",
        )
        with mock.patch("converter.gui_core.run_transcode", side_effect=_fake_run_transcode):
            out = run_transcode_job(req, on_progress=lambda s, t, m: progress.append((s, t, m)), on_log=logs.append)

        self.assertEqual(out, Path("/tmp/out_proj"))
        self.assertEqual(captured_kwargs["mcr_paths"], [Path("/cards/a.mcr")])
        self.assertEqual(captured_kwargs["slot"], "1")
        self.assertFalse(captured_kwargs["synthesize_bgm"])
        self.assertTrue(captured_kwargs["render_map_pngs"])
        self.assertIn("sub-module diagnostic line", logs)
        self.assertIn("stage log line", logs)
        self.assertEqual(progress, [(1, 2, "halfway"), (2, 2, "done")])

    def test_cli_gui_parsing_and_missing_tkinter_handling(self) -> None:
        parser = cli._build_parser()
        args = parser.parse_args(["gui", "--rom", "r.bin", "--mcr-dir", "cards", "--out", "build/x"])
        self.assertEqual(args.command, "gui")
        self.assertEqual(args.rom, Path("r.bin"))
        self.assertEqual(args.mcr_dir, Path("cards"))
        self.assertEqual(args.out, Path("build/x"))

        hint = get_tkinter_install_hint("linux")
        self.assertIn("python3-tk", hint)
        self.assertIn("python-tk", get_tkinter_install_hint("darwin"))
        self.assertIn("tcl/tk", get_tkinter_install_hint("win32").lower())

        with mock.patch("converter.gui.launch_gui", side_effect=TkinterUnavailableError(hint)):
            with mock.patch.object(sys, "stderr") as fake_err:
                code = cli.main(["gui"])
                self.assertEqual(code, 1)
                written = "".join(call.args[0] for call in fake_err.write.call_args_list)
                self.assertIn("python3-tk", written)

    def test_gui_app_smoke_if_tk_and_display_available(self) -> None:
        try:
            import tkinter as tk
            from tkinter import filedialog, messagebox, ttk
        except ImportError:
            self.skipTest("tkinter is not installed in this environment")

        try:
            root = tk.Tk()
            root.withdraw()
        except Exception as exc:
            self.skipTest(f"No usable display for Tk smoke test: {exc}")

        from converter.gui import ShinbunLauncherApp

        with tempfile.TemporaryDirectory() as tmp:
            app = ShinbunLauncherApp(
                root=root,
                tk_mod=tk,
                ttk_mod=ttk,
                filedialog_mod=filedialog,
                messagebox_mod=messagebox,
                initial_mcr_dir=Path(tmp),
            )
            root.update_idletasks()
            app._on_close()


if __name__ == "__main__":
    unittest.main()
