#!/usr/bin/env python3
"""Unified CLI entry point (`shinbun` / `python3 -m converter`) for project-shinbun."""

from __future__ import annotations

import argparse
import sys
from pathlib import Path
from typing import List, Optional

from converter.inspect.render_maps import render_maps
from converter.inspect_mcr import DEFAULT_MCR_DIR, format_save_catalog_summary, inspect_mcr_card
from converter.inspect_rom import DEFAULT_OUT as DEFAULT_ROM_INVENTORY, DEFAULT_ROM_DIR, find_rom_image, run_inspect_rom
from converter.transcode import DEFAULT_AUDIT, run_transcode


def _build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="shinbun",
        description="PS1 RPG Maker (SLUS-00640) ROM + .mcr -> Godot 4 transcoder and inspection suite.",
    )
    sub = parser.add_subparsers(dest="command", required=True)

    p_rom = sub.add_parser("inspect-rom", help="Validate ROM disc image and write ROM_INVENTORY.md")
    p_rom.add_argument("--rom", type=Path, default=None, help="Path to .bin or .iso disc image")
    p_rom.add_argument("--out", type=Path, default=DEFAULT_ROM_INVENTORY, help="Output markdown path")

    p_saves = sub.add_parser("list-saves", help="Scan .mcr files and list paired RPG Maker games and Anime Maker assets")
    p_saves.add_argument("--mcr-dir", type=Path, default=DEFAULT_MCR_DIR, help="Directory containing .mcr files")
    p_saves.add_argument("--include-deleted", action="store_true", help="Include recoverable deleted (0xA1) slots")
    p_saves.add_argument("--report-out", type=Path, default=None, help="Optional detailed markdown report output path")

    p_conv = sub.add_parser("convert", help="Transcode ROM + .mcr saves into a standalone Godot 4 project")
    p_conv.add_argument("--rom", type=Path, default=None, help="Path to .bin or .iso disc image")
    p_conv.add_argument("--mcr-dir", type=Path, default=DEFAULT_MCR_DIR, help="Directory containing .mcr files")
    p_conv.add_argument("--out", type=Path, default=None, help="Target Godot 4 project directory (default: build/<game>)")
    p_conv.add_argument("--game", type=str, default=None, help="Game title filter when multiple games exist")
    p_conv.add_argument("--slot", type=str, default=None, help="Save slot letter (e.g. A) or 1-based index")
    p_conv.add_argument("--audit-out", type=Path, default=DEFAULT_AUDIT, help="Unhandled opcodes audit markdown path")
    p_conv.add_argument("--no-bgm-synth", action="store_true", help="Skip BGM .ogg synthesis and emit .mid only")
    p_conv.add_argument("--render-maps", action="store_true", help="Render composite map PNGs into <out>/maps_rendered/")
    p_conv.add_argument(
        "--sample-game",
        action="store_true",
        help="Transcode the built-in ROM sample RPG (COMDATA[800..801]) without needing .mcr memory cards",
    )
    p_conv.add_argument(
        "--renderer",
        choices=("compatibility", "mobile", "forward_plus"),
        default="compatibility",
        help="Godot 4 rendering method (default: compatibility for Desktop/Web/Mobile export freedom)",
    )

    p_maps = sub.add_parser("render-maps", help="Render composite map PNGs from an existing transcoded project")
    p_maps.add_argument("--project-dir", type=Path, required=True, help="Path to generated Godot project directory")
    p_maps.add_argument("--out", type=Path, default=None, help="Output directory for PNGs (default: <project>/maps_rendered)")

    p_gui = sub.add_parser(
        "gui",
        help="Launch the Desktop GUI wizard for selecting ROM, .mcr cards, and converting",
    )
    p_gui.add_argument("--rom", type=Path, default=None, help="Pre-populate ROM disc image path")
    p_gui.add_argument("--mcr-dir", type=Path, default=None, help="Pre-populate .mcr memory card directory")
    p_gui.add_argument("--out", type=Path, default=None, help="Pre-populate output Godot project directory")
    p_gui.add_argument(
        "--sample-game",
        action="store_true",
        help="Pre-select the built-in ROM sample game source",
    )

    p_upd = sub.add_parser(
        "update-runtime",
        help="Refresh only addons/shinbun_runtime/ in an existing Godot project",
    )
    p_upd.add_argument("--project-dir", type=Path, required=True, help="Path to generated Godot project directory")
    p_upd.add_argument("--dry-run", action="store_true", help="List files that would be updated without writing")
    p_upd.add_argument(
        "--keep-stale",
        action="store_true",
        help="Do not delete obsolete files under addons/shinbun_runtime/",
    )

    return parser


def main(argv: Optional[List[str]] = None) -> int:
    parser = _build_parser()
    args = parser.parse_args(argv)

    if args.command == "inspect-rom":
        run_inspect_rom(rom_path=args.rom, out_path=args.out)
        return 0

    if args.command == "list-saves":
        mcr_paths = sorted(args.mcr_dir.glob("*.mcr"))
        if not mcr_paths:
            print(f"No .mcr files found in {args.mcr_dir}", file=sys.stderr)
            return 1
        print(format_save_catalog_summary(mcr_paths, include_deleted=args.include_deleted))
        if args.report_out is not None:
            report = "\n".join(inspect_mcr_card(p) for p in mcr_paths)
            args.report_out.parent.mkdir(parents=True, exist_ok=True)
            args.report_out.write_text(report, encoding="utf-8")
            print(f"\nWrote detailed MCR report to {args.report_out}")
        return 0

    if args.command == "convert":
        rom_path = find_rom_image(args.rom, DEFAULT_ROM_DIR)
        run_transcode(
            rom_path=rom_path,
            mcr_dir=args.mcr_dir,
            out_dir=args.out,
            game_name=args.game,
            slot=args.slot,
            audit_path=args.audit_out,
            synthesize_bgm=not args.no_bgm_synth,
            render_map_pngs=args.render_maps,
            renderer=args.renderer,
            sample_game=args.sample_game,
        )
        return 0

    if args.command == "render-maps":
        rendered = render_maps(args.project_dir, out_dir=args.out)
        out_dir = args.out if args.out is not None else (args.project_dir / "maps_rendered")
        print(f"Rendered {len(rendered)} composite map PNG(s) to {out_dir}")
        return 0

    if args.command == "gui":
        from converter.gui import TkinterUnavailableError, launch_gui

        try:
            return launch_gui(
                rom_path=args.rom,
                mcr_dir=args.mcr_dir,
                out_dir=args.out,
                sample_game=args.sample_game,
            )
        except TkinterUnavailableError as exc:
            print(str(exc), file=sys.stderr)
            return 1

    if args.command == "update-runtime":
        from converter.gui_core import update_project_runtime

        res = update_project_runtime(
            project_dir=args.project_dir,
            dry_run=args.dry_run,
            remove_stale=not args.keep_stale,
            log_callback=print,
        )
        if not res.ok:
            print(f"Error: {res.error}", file=sys.stderr)
            return 1
        prev_v = res.previous_version or "unknown"
        new_v = res.new_version or "unknown"
        action = "Would update" if args.dry_run else "Updated"
        print(
            f"{action} runtime in {res.project_dir} ({prev_v} -> {new_v}): "
            f"{len(res.copied_files)} file(s) copied, {len(res.removed_files)} stale removed, "
            f"{res.unchanged_count} unchanged."
        )
        return 0

    parser.print_help()
    return 2


if __name__ == "__main__":
    raise SystemExit(main())
