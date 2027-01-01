"""Unit tests for the v1 Desktop GUI Launcher (`gui_core.py`, `gui.py`, `shinbun gui`)."""

from __future__ import annotations

import json
import py_compile
import shutil
import struct
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

from converter import cli
from converter.binary_structs import (
    MCR_BLOCK_SIZE,
    MCR_FRAME_SIZE,
    MCR_TOTAL_SIZE,
    RPG3_BGM_COUNT,
    RPG3_BGM_TABLE_OFFSET,
    RPG3_SFX_COUNT,
    RPG3_SFX_TABLE_OFFSET,
    RPG3_SOUND0_TABLE_OFFSET,
)
from converter.gui import TkinterUnavailableError, get_tkinter_install_hint
from converter.gui_core import (
    DetectedGameEntry,
    LauncherSettings,
    TranscodeRequest,
    build_godot_import_command,
    build_open_folder_command,
    build_open_godot_command,
    default_output_dir_for_game,
    default_output_dir_for_sample_game,
    detect_environment,
    find_godot_binary,
    load_launcher_settings,
    needs_godot_import,
    run_godot_headless_import,
    run_transcode_job,
    save_launcher_settings,
    scan_mcr_source,
    strip_ansi,
    validate_rom_path,
)
from converter.inspect_rom import find_rom_image
from converter.mcr_transcoder.mcr_reader import xor_checksum
from converter.rom_extractor.audio_extractor import export_sfx_wavs, extract_all_audio
from converter.rom_extractor.comdata_extractor import extract_sample_game_payloads
from converter.rom_extractor.iso_reader import DiscImageReader, validate_rom_disc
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
            with mock.patch(
                "converter.gui.load_launcher_settings",
                return_value=LauncherSettings(check_updates_on_startup=False),
            ):
                with mock.patch("converter.gui.save_launcher_settings", return_value=True):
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

    def test_godot_import_helpers(self) -> None:
        self.assertEqual(strip_ansi("\x1b[92m[ DONE ]\x1b[39m\x1b[0m reimport"), "[ DONE ] reimport")
        with tempfile.TemporaryDirectory() as tmp:
            proj = Path(tmp)
            fake_godot = proj / "godot"
            fake_godot.write_text("#!/bin/sh\n", encoding="utf-8")
            self.assertFalse(needs_godot_import(proj))

            (proj / "project.godot").write_text("; dummy\n", encoding="utf-8")
            self.assertTrue(needs_godot_import(proj))

            imported_dir = proj / ".godot" / "imported"
            imported_dir.mkdir(parents=True)
            # Empty .godot/imported directory still needs import.
            self.assertTrue(needs_godot_import(proj))

            # Non-zero exit with clean output AND populated cache is treated as success.
            def _fake_run_success_after_nonzero(*_args, **_kwargs):
                (imported_dir / "asset.ctex").write_bytes(b"ok")
                return mock.Mock(
                    returncode=1,
                    stdout="\x1b[92m[ DONE ]\x1b[39m reimport\n\x1b[92m[ DONE ]\x1b[39m loading_editor_layout\n",
                )

            with mock.patch("converter.gui_core.subprocess.run", side_effect=_fake_run_success_after_nonzero):
                ok, err = run_godot_headless_import(fake_godot, proj)
                self.assertTrue(ok, err)
                self.assertEqual(err, "")

            self.assertFalse(needs_godot_import(proj))

            # Non-zero exit with SCRIPT ERROR fails and strips ANSI codes.
            def _fake_run_script_err(*_args, **_kwargs):
                return mock.Mock(
                    returncode=1,
                    stdout="\x1b[91mSCRIPT ERROR:\x1b[0m bad syntax\n",
                )

            with mock.patch("converter.gui_core.subprocess.run", side_effect=_fake_run_script_err):
                ok, err = run_godot_headless_import(fake_godot, proj)
                self.assertFalse(ok)
                self.assertIn("SCRIPT ERROR:", err)
                self.assertNotIn("\x1b[", err)

            godot_bin = Path("/usr/local/bin/godot")
            self.assertEqual(
                build_godot_import_command(godot_bin, proj),
                [str(godot_bin), "--headless", "--path", str(proj), "--import", "--quit"],
            )

    def test_sample_game_rom_validation_and_extraction(self) -> None:
        try:
            rom_path = find_rom_image(None, DEFAULT_ROM_DIR)
        except FileNotFoundError:
            self.skipTest(f"No ROM present in {DEFAULT_ROM_DIR}")

        res = validate_rom_path(rom_path)
        self.assertTrue(res.ok, res.error)
        self.assertTrue(res.sample_game_available)
        self.assertTrue(res.sample_game_title)
        self.assertGreater(res.sample_game_maps, 0)
        self.assertEqual(
            default_output_dir_for_sample_game(res, build_root=Path("/tmp/out")),
            Path("/tmp/out") / res.sample_game_slug,
        )

        with DiscImageReader(rom_path) as reader:
            disc_info = validate_rom_disc(reader)
            by_path = disc_info["entries_by_path"]
            exe_data = reader.read_file(by_path["/RPG3/RPG3.EXE"])
            com_data = reader.read_file(by_path["/RPG3/COMDATA.BIN"])
        sample = extract_sample_game_payloads(exe_data, com_data)
        self.assertEqual(sample["display_title"], res.sample_game_title)
        self.assertEqual(sample["active_maps"], res.sample_game_maps)
        self.assertGreater(sample["layout"].num_sys_blocks, 0)
        self.assertGreater(sample["sce_hdr"]["num_sce_blocks"], 0)

    def test_cli_sample_game_flags_and_request(self) -> None:
        parser = cli._build_parser()
        conv_args = parser.parse_args(["convert", "--sample-game", "--no-bgm-synth"])
        self.assertEqual(conv_args.command, "convert")
        self.assertTrue(conv_args.sample_game)
        self.assertTrue(conv_args.no_bgm_synth)

        gui_args = parser.parse_args(["gui", "--sample-game"])
        self.assertEqual(gui_args.command, "gui")
        self.assertTrue(gui_args.sample_game)

        captured = {}

        def _fake_run(**kwargs):
            captured.update(kwargs)
            return Path("/tmp/sample_out")

        req = TranscodeRequest(
            rom_path=Path("/roms/disc.bin"),
            mcr_dir=None,
            out_dir=Path("/tmp/sample_out"),
            sample_game=True,
            synthesize_bgm=False,
        )
        with mock.patch("converter.gui_core.run_transcode", side_effect=_fake_run):
            out = run_transcode_job(req)
        self.assertEqual(out, Path("/tmp/sample_out"))
        self.assertTrue(captured["sample_game"])
        self.assertIsNone(captured["mcr_dir"])

    def test_audio_extractor_progress_callback_and_determinism(self) -> None:
        # Build minimal synthetic SOUND0 + EXE tables with 1 VAB, 1 VAG, 1 SEQ.
        vh = bytearray(2080 + 512 + 512)
        struct.pack_into("<4sIIIHHHHBBBBI", vh, 0, b"pBAV", 7, 0, 16, 0, 1, 1, 1, 127, 64, 0, 0, 0)
        vh[32] = 1
        vh[33] = 127
        vh[36] = 64
        t_off = 2080
        vh[t_off + 2] = 127  # vol
        vh[t_off + 3] = 64   # pan
        vh[t_off + 4] = 60   # center
        vh[t_off + 6] = 0    # min
        vh[t_off + 7] = 127  # max
        struct.pack_into("<HH", vh, t_off + 20, 0, 1)  # prog 0, vag 1
        struct.pack_into("<H", vh, 2080 + 512 + 2, 2)  # vag[1] = 16 bytes

        vb = bytes([0x00, 0x01] + [0x00] * 14)
        seq = b"pQES\x00\x00\x00\x01\x01\xe0\x07\xa1\x20\x04\x02\x00\xff\x2f\x00"

        snd = bytearray()
        off_vh = 0
        snd.extend(vh)
        off_vb = len(snd)
        snd.extend(vb)
        off_seq = len(snd)
        snd.extend(seq)

        exe = bytearray(max(RPG3_BGM_TABLE_OFFSET + RPG3_BGM_COUNT * 10, RPG3_SFX_TABLE_OFFSET + RPG3_SFX_COUNT * 6) + 64)
        struct.pack_into("<II", exe, RPG3_SOUND0_TABLE_OFFSET + 0 * 8, off_vh, len(vh))
        struct.pack_into("<II", exe, RPG3_SOUND0_TABLE_OFFSET + 1 * 8, off_vb, len(vb))
        struct.pack_into("<II", exe, RPG3_SOUND0_TABLE_OFFSET + 2 * 8, off_seq, len(seq))
        for i in range(RPG3_BGM_COUNT):
            struct.pack_into("<5H", exe, RPG3_BGM_TABLE_OFFSET + i * 10, 0, 1, 2, 0, 0)
        for i in range(RPG3_SFX_COUNT):
            exe[RPG3_SFX_TABLE_OFFSET + i * 6 : RPG3_SFX_TABLE_OFFSET + (i + 1) * 6] = bytes([0, 0, 60, 0, 100, 60])

        sfx_events = []
        bgm_events = []
        with tempfile.TemporaryDirectory() as tmp:
            td = Path(tmp)
            out_a = td / "a"
            out_b = td / "b"

            export_sfx_wavs(
                bytes(exe),
                bytes(snd),
                out_a,
                update_manifest=False,
                progress_callback=lambda c, t, m: sfx_events.append((c, t, m)),
            )
            self.assertEqual(len(sfx_events), RPG3_SFX_COUNT)
            self.assertIn("sfx_001.wav", sfx_events[0][2])

            extract_all_audio(
                bytes(exe),
                bytes(snd),
                out_a,
                synthesize_bgm=False,
                progress_callback=lambda c, t, m: bgm_events.append((c, t, m)),
            )
            extract_all_audio(
                bytes(exe),
                bytes(snd),
                out_b,
                synthesize_bgm=False,
            )

            self.assertTrue(bgm_events)
            self.assertTrue(any("bgm_01.mid" in m for _, _, m in bgm_events))
            self.assertTrue(any("sfx_001.wav" in m for _, _, m in bgm_events))
            self.assertEqual((out_a / "manifest.json").read_bytes(), (out_b / "manifest.json").read_bytes())

    def test_launcher_scripts_exist_and_syntax(self) -> None:
        root = Path(__file__).resolve().parent.parent.parent
        bat = root / "Launch Shinbun.bat"
        cmd = root / "Launch Shinbun.command"
        sh = root / "scripts" / "launch_shinbun.sh"
        self.assertTrue(bat.is_file())
        self.assertTrue(cmd.is_file())
        self.assertTrue(sh.is_file())

        bat_text = bat.read_text(encoding="utf-8")
        self.assertIn("converter gui", bat_text)
        self.assertIn("winget", bat_text)

        for script in (cmd, sh):
            script_text = script.read_text(encoding="utf-8")
            self.assertTrue(script_text.startswith("#!/"), f"Missing shebang in {script}")
            self.assertIn("converter gui", script_text)
            if sys.platform != "win32" and shutil.which("bash") is not None:
                proc = subprocess.run(
                    ["bash", "-n", str(script)],
                    stdout=subprocess.PIPE,
                    stderr=subprocess.STDOUT,
                    text=True,
                    check=False,
                )
                self.assertEqual(proc.returncode, 0, f"bash -n failed for {script}:\n{proc.stdout}")

    def test_bgm_synth_suppresses_console_window_on_windows(self) -> None:
        from converter.rom_extractor import bgm_synth

        if not bgm_synth.HAS_NUMPY:
            self.skipTest("numpy is not installed")

        captured_kwargs = {}

        def _fake_run(*_args, **kwargs):
            captured_kwargs.update(kwargs)
            return mock.Mock(stdout=b"OggS", stderr=b"")

        with tempfile.TemporaryDirectory() as tmp:
            out_ogg = Path(tmp) / "test.ogg"
            vab_info = {"programs": {}, "tones_by_prog": {}}
            seq_info = {"duration_sec": 0.5, "voices": []}
            with mock.patch.object(bgm_synth, "can_synthesize_bgm", return_value=(True, "")):
                with mock.patch.object(bgm_synth.sys, "platform", "win32"):
                    with mock.patch.object(bgm_synth.subprocess, "CREATE_NO_WINDOW", 0x08000000, create=True):
                        with mock.patch.object(bgm_synth.subprocess, "run", side_effect=_fake_run):
                            bgm_synth.synthesize_bgm_ogg(vab_info, {}, seq_info, out_ogg)

            self.assertEqual(captured_kwargs.get("creationflags"), 0x08000000)
            self.assertEqual(captured_kwargs.get("stderr"), subprocess.PIPE)


if __name__ == "__main__":
    unittest.main()
