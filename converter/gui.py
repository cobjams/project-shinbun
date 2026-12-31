"""Zero-dependency desktop GUI launcher for Project Shinbun (`shinbun gui`).

Uses Python's built-in `tkinter` / `ttk` widgets and delegates all discovery,
validation, persistence, and transcoding orchestration to `converter.gui_core`.
`tkinter` is imported lazily so this module can be imported safely in headless
environments without Tcl/Tk installed.
"""

from __future__ import annotations

import argparse
import queue
import sys
import threading
import time
import traceback
from pathlib import Path
from typing import Any, List, Optional, Tuple

from converter import __version__
from converter.app_paths import get_app_icon_png, get_runtime_version
from converter.gui_core import (
    RENDERER_CHOICES,
    RENDERER_LABELS,
    DetectedGameEntry,
    EnvironmentStatus,
    LauncherSettings,
    McrScanResult,
    RomValidationResult,
    RuntimeUpdateResult,
    TranscodeRequest,
    UpdateCheckResult,
    check_for_updates,
    default_output_dir_for_game,
    default_output_dir_for_sample_game,
    detect_environment,
    discover_default_rom,
    launch_in_godot,
    load_launcher_settings,
    needs_godot_import,
    open_in_file_manager,
    open_url_in_browser,
    run_godot_headless_import,
    run_transcode_job,
    save_launcher_settings,
    scan_mcr_source,
    update_project_runtime,
    validate_rom_path,
    validate_shinbun_project_dir,
)
from converter.transcode import DEFAULT_BUILD_DIR, DEFAULT_MCR_DIR, DEFAULT_ROM_DIR


class TkinterUnavailableError(RuntimeError):
    """Raised when Python's `tkinter` GUI toolkit is not installed."""


def get_tkinter_install_hint(platform_name: Optional[str] = None) -> str:
    """Return concise OS-specific instructions for installing `tkinter`."""
    plat = platform_name if platform_name is not None else sys.platform
    if plat == "darwin":
        hint = "Install Tcl/Tk support (for Homebrew Python: `brew install python-tk`)."
    elif plat == "win32":
        hint = "Re-run the Python installer and enable the 'tcl/tk and IDLE' optional feature."
    else:
        hint = (
            "Install the system Tk package (for Debian/Ubuntu: `sudo apt install python3-tk`, "
            "Fedora: `sudo dnf install python3-tkinter`, Arch: `sudo pacman -S tk`)."
        )
    return f"tkinter is not available in this Python environment.\n{hint}"


def _import_tk() -> Tuple[Any, Any, Any, Any]:
    try:
        import tkinter as tk
        from tkinter import filedialog, messagebox, ttk
    except ImportError as exc:
        raise TkinterUnavailableError(get_tkinter_install_hint()) from exc
    return tk, ttk, filedialog, messagebox


def _format_elapsed(seconds: float) -> str:
    secs = max(0, int(seconds))
    mins, rem = divmod(secs, 60)
    return f"{mins:02d}:{rem:02d}"


class ShinbunLauncherApp:
    """Compact tabbed Tkinter desktop window for converting PS1 RPG Maker games to Godot 4."""

    _POLL_INTERVAL_MS = 60
    _PULSE_FRAMES: Tuple[str, ...] = ("\u25cf\u25cb\u25cb", "\u25cb\u25cf\u25cb", "\u25cb\u25cb\u25cf", "\u25cb\u25cf\u25cb")

    def __init__(
        self,
        root: Any,
        tk_mod: Any,
        ttk_mod: Any,
        filedialog_mod: Any,
        messagebox_mod: Any,
        initial_rom: Optional[Path] = None,
        initial_mcr_dir: Optional[Path] = None,
        initial_out_dir: Optional[Path] = None,
        initial_sample_game: bool = False,
    ) -> None:
        self.root = root
        self.tk = tk_mod
        self.ttk = ttk_mod
        self.filedialog = filedialog_mod
        self.messagebox = messagebox_mod

        self._settings: LauncherSettings = load_launcher_settings()
        self._initial_sample_game = bool(initial_sample_game)
        self._env: EnvironmentStatus = detect_environment(self._settings.godot_path or None)
        self._rom_result: Optional[RomValidationResult] = None
        self._mcr_result: Optional[McrScanResult] = None
        self._selected_game: Optional[DetectedGameEntry] = None
        self._explicit_mcr_files: Optional[List[Path]] = None
        self._mcr_dir_path: Optional[Path] = None
        self._last_output_dir: Optional[Path] = None

        self._busy = False
        self._updating_out_var = False
        self._out_dir_manual = False
        self._poll_after_id: Optional[str] = None
        self._work_start_monotonic: Optional[float] = None
        self._pulse_tick = 0
        self._update_release_url = ""
        self._icon_image: Any = None
        self._queue: "queue.Queue[Tuple[str, Any]]" = queue.Queue()

        self._label_to_renderer = {RENDERER_LABELS[k]: k for k in RENDERER_CHOICES}
        self._renderer_to_label = {k: RENDERER_LABELS[k] for k in RENDERER_CHOICES}

        self._configure_window()
        self._init_vars()
        self._build_ui()
        self._apply_initial_inputs(initial_rom, initial_mcr_dir, initial_out_dir)
        self._refresh_env_badges()
        self._update_action_states()

        self.root.protocol("WM_DELETE_WINDOW", self._on_close)
        self._schedule_poll()
        if self._settings.check_updates_on_startup:
            self._start_update_check()

    def _configure_window(self) -> None:
        self.root.title(f"Project Shinbun v{__version__} \u2014 PS1 RPG Maker to Godot 4 Launcher")
        self.root.geometry("860x540")
        self.root.minsize(740, 480)
        icon_png = get_app_icon_png()
        if icon_png is not None:
            try:
                self._icon_image = self.tk.PhotoImage(file=str(icon_png))
                self.root.iconphoto(True, self._icon_image)
            except Exception:
                self._icon_image = None

        style = self.ttk.Style(self.root)
        try:
            current = style.theme_use()
            if sys.platform != "win32" and sys.platform != "darwin" and current in ("default", "alt"):
                if "clam" in style.theme_names():
                    style.theme_use("clam")
        except Exception:
            pass

        style.configure("Title.TLabel", font=("TkDefaultFont", 12, "bold"))
        style.configure("Subtitle.TLabel", font=("TkDefaultFont", 9))
        style.configure("StatusOk.TLabel", foreground="#1b7f37")
        style.configure("StatusWarn.TLabel", foreground="#9a6700")
        style.configure("StatusErr.TLabel", foreground="#cf222e")
        style.configure("Activity.TLabel", font=("TkFixedFont", 9, "bold"), foreground="#0969da")
        style.configure("Primary.TButton", font=("TkDefaultFont", 9, "bold"))
        style.configure("UpdateBanner.TFrame", background="#dbeafe")
        style.configure("UpdateBanner.TLabel", background="#dbeafe", foreground="#0a3069", font=("TkDefaultFont", 9, "bold"))

    def _init_vars(self) -> None:
        self.rom_var = self.tk.StringVar(value="")
        self.rom_status_var = self.tk.StringVar(value="Select your RPG Maker (USA) disc image (.bin or .iso).")

        self.mcr_var = self.tk.StringVar(value="")
        self.mcr_summary_var = self.tk.StringVar(value="No memory cards scanned yet.")
        self.include_deleted_var = self.tk.BooleanVar(value=self._settings.include_deleted)
        start_sample = self._initial_sample_game or self._settings.use_sample_game
        self.source_mode_var = self.tk.StringVar(value="sample" if start_sample else "mcr")

        self.out_var = self.tk.StringVar(value="")
        self.out_var.trace_add("write", self._on_out_var_changed)

        default_synth = self._settings.synthesize_bgm if self._env.bgm_synth_ok else False
        self.synth_bgm_var = self.tk.BooleanVar(value=default_synth)
        self.render_maps_var = self.tk.BooleanVar(value=self._settings.render_maps)

        renderer_key = self._settings.renderer if self._settings.renderer in RENDERER_CHOICES else "compatibility"
        self.renderer_label_var = self.tk.StringVar(value=self._renderer_to_label[renderer_key])

        self.ffmpeg_badge_var = self.tk.StringVar(value="")
        self.godot_badge_var = self.tk.StringVar(value="")
        self.update_banner_var = self.tk.StringVar(value="")
        self.progress_var = self.tk.DoubleVar(value=0.0)
        self.progress_meta_var = self.tk.StringVar(value="0%")
        self.activity_icon_var = self.tk.StringVar(value="")
        self.progress_text_var = self.tk.StringVar(value="Ready")
        self.toggle_log_text_var = self.tk.StringVar(value="View Log")

    def _build_ui(self) -> None:
        main = self.ttk.Frame(self.root, padding=10)
        main.pack(fill=self.tk.BOTH, expand=True)
        main.columnconfigure(0, weight=1)
        main.rowconfigure(2, weight=1)

        # Compact 1-row header
        hdr = self.ttk.Frame(main)
        hdr.grid(row=0, column=0, sticky="ew", pady=(0, 6))
        hdr.columnconfigure(1, weight=1)

        title_box = self.ttk.Frame(hdr)
        title_box.grid(row=0, column=0, sticky="w", padx=(0, 12))
        self.ttk.Label(title_box, text="Project Shinbun", style="Title.TLabel").pack(side=self.tk.LEFT)
        self.ttk.Label(
            title_box,
            text=f"  v{__version__}  \u2022  PS1 RPG Maker \u2192 Godot 4",
            style="Subtitle.TLabel",
        ).pack(side=self.tk.LEFT, pady=(2, 0))

        env_bar = self.ttk.Frame(hdr)
        env_bar.grid(row=0, column=1, sticky="e")

        self.ffmpeg_badge = self.ttk.Label(env_bar, textvariable=self.ffmpeg_badge_var)
        self.ffmpeg_badge.pack(side=self.tk.LEFT, padx=(0, 10))

        self.godot_badge = self.ttk.Label(env_bar, textvariable=self.godot_badge_var)
        self.godot_badge.pack(side=self.tk.LEFT, padx=(0, 8))

        self.set_godot_btn = self.ttk.Button(env_bar, text="Set Godot...", command=self._browse_godot)
        self.set_godot_btn.pack(side=self.tk.LEFT, padx=(0, 6))

        self.update_runtime_btn = self.ttk.Button(
            env_bar,
            text="Update Runtime...",
            command=self._prompt_update_runtime,
        )
        self.update_runtime_btn.pack(side=self.tk.LEFT)

        # Dismissible update notification banner (shown only when a newer release exists)
        self.update_banner = self.ttk.Frame(main, padding=(8, 4), style="UpdateBanner.TFrame")
        self.update_banner.columnconfigure(0, weight=1)
        self.update_banner_label = self.ttk.Label(
            self.update_banner,
            textvariable=self.update_banner_var,
            style="UpdateBanner.TLabel",
        )
        self.update_banner_label.grid(row=0, column=0, sticky="w")
        self.update_download_btn = self.ttk.Button(
            self.update_banner,
            text="Download Update...",
            command=self._open_update_url,
        )
        self.update_download_btn.grid(row=0, column=1, padx=(8, 4))
        self.update_dismiss_btn = self.ttk.Button(
            self.update_banner,
            text="\u00d7",
            width=3,
            command=self._dismiss_update_banner,
        )
        self.update_dismiss_btn.grid(row=0, column=2)

        # Tabbed center pane
        self.notebook = self.ttk.Notebook(main)
        self.notebook.grid(row=2, column=0, sticky="nsew", pady=(0, 8))

        setup_tab = self.ttk.Frame(self.notebook, padding=8)
        setup_tab.columnconfigure(0, weight=1)
        setup_tab.rowconfigure(1, weight=1)
        self.notebook.add(setup_tab, text="Setup & Games")

        log_tab = self.ttk.Frame(self.notebook, padding=8)
        log_tab.columnconfigure(0, weight=1)
        log_tab.rowconfigure(0, weight=1)
        self.notebook.add(log_tab, text="Conversion Log")

        self.notebook.bind("<<NotebookTabChanged>>", self._on_tab_changed)

        # --- Tab 1: Setup & Games ---
        rom_frame = self.ttk.LabelFrame(setup_tab, text="1. Disc Image (ROM)", padding=6)
        rom_frame.grid(row=0, column=0, sticky="ew", pady=(0, 6))
        rom_frame.columnconfigure(0, weight=1)

        self.rom_entry = self.ttk.Entry(rom_frame, textvariable=self.rom_var)
        self.rom_entry.grid(row=0, column=0, sticky="ew", padx=(0, 6))

        self.browse_rom_btn = self.ttk.Button(rom_frame, text="Browse ROM...", command=self._browse_rom)
        self.browse_rom_btn.grid(row=0, column=1, padx=(0, 6))

        self.validate_rom_btn = self.ttk.Button(rom_frame, text="Validate", command=self._validate_current_rom)
        self.validate_rom_btn.grid(row=0, column=2)

        self.rom_status_label = self.ttk.Label(rom_frame, textvariable=self.rom_status_var, wraplength=760)
        self.rom_status_label.grid(row=1, column=0, columnspan=3, sticky="w", pady=(4, 0))

        mcr_frame = self.ttk.LabelFrame(setup_tab, text="2. Game Source & Selection", padding=6)
        mcr_frame.grid(row=1, column=0, sticky="nsew", pady=(0, 6))
        mcr_frame.columnconfigure(0, weight=1)
        mcr_frame.rowconfigure(2, weight=1)

        src_row = self.ttk.Frame(mcr_frame)
        src_row.grid(row=0, column=0, sticky="ew", pady=(0, 5))
        self.src_mcr_radio = self.ttk.Radiobutton(
            src_row,
            text="Memory Cards (.mcr)",
            value="mcr",
            variable=self.source_mode_var,
            command=self._on_source_mode_changed,
        )
        self.src_mcr_radio.pack(side=self.tk.LEFT, padx=(0, 14))
        self.src_sample_radio = self.ttk.Radiobutton(
            src_row,
            text="Built-in ROM Sample Game (no .mcr needed)",
            value="sample",
            variable=self.source_mode_var,
            command=self._on_source_mode_changed,
        )
        self.src_sample_radio.pack(side=self.tk.LEFT)

        mcr_top = self.ttk.Frame(mcr_frame)
        mcr_top.grid(row=1, column=0, sticky="ew")
        mcr_top.columnconfigure(0, weight=1)

        self.mcr_entry = self.ttk.Entry(mcr_top, textvariable=self.mcr_var)
        self.mcr_entry.grid(row=0, column=0, sticky="ew", padx=(0, 6))

        self.browse_mcr_dir_btn = self.ttk.Button(
            mcr_top, text="Folder...", command=self._browse_mcr_folder
        )
        self.browse_mcr_dir_btn.grid(row=0, column=1, padx=(0, 4))

        self.pick_mcr_files_btn = self.ttk.Button(
            mcr_top, text="Files...", command=self._pick_mcr_files
        )
        self.pick_mcr_files_btn.grid(row=0, column=2, padx=(0, 4))

        self.rescan_mcr_btn = self.ttk.Button(mcr_top, text="Rescan", command=self._scan_current_mcr)
        self.rescan_mcr_btn.grid(row=0, column=3, padx=(0, 6))

        self.include_deleted_chk = self.ttk.Checkbutton(
            mcr_top,
            text="Deleted",
            variable=self.include_deleted_var,
            command=self._scan_current_mcr,
        )
        self.include_deleted_chk.grid(row=0, column=4)

        tree_wrap = self.ttk.Frame(mcr_frame)
        tree_wrap.grid(row=2, column=0, sticky="nsew", pady=(5, 0))
        tree_wrap.columnconfigure(0, weight=1)
        tree_wrap.rowconfigure(0, weight=1)

        cols = ("slot", "title", "producer", "cards")
        self.games_tree = self.ttk.Treeview(
            tree_wrap, columns=cols, show="headings", selectmode="browse", height=4
        )
        self.games_tree.heading("slot", text="Slot")
        self.games_tree.heading("title", text="Game Title")
        self.games_tree.heading("producer", text="Producer")
        self.games_tree.heading("cards", text="Save Locations (RMSYS / RMSCE)")
        self.games_tree.column("slot", width=50, anchor="center", stretch=False)
        self.games_tree.column("title", width=220, anchor="w")
        self.games_tree.column("producer", width=140, anchor="w")
        self.games_tree.column("cards", width=330, anchor="w")
        self.games_tree.grid(row=0, column=0, sticky="nsew")

        tree_scroll = self.ttk.Scrollbar(tree_wrap, orient="vertical", command=self.games_tree.yview)
        tree_scroll.grid(row=0, column=1, sticky="ns")
        self.games_tree.configure(yscrollcommand=tree_scroll.set)
        self.games_tree.bind("<<TreeviewSelect>>", self._on_game_selected)

        self.mcr_summary_label = self.ttk.Label(mcr_frame, textvariable=self.mcr_summary_var, wraplength=760)
        self.mcr_summary_label.grid(row=3, column=0, sticky="w", pady=(4, 0))

        opt_frame = self.ttk.LabelFrame(setup_tab, text="3. Output & Conversion Options", padding=6)
        opt_frame.grid(row=2, column=0, sticky="ew")
        opt_frame.columnconfigure(0, weight=1)

        out_row = self.ttk.Frame(opt_frame)
        out_row.grid(row=0, column=0, sticky="ew")
        out_row.columnconfigure(1, weight=1)

        self.ttk.Label(out_row, text="Output Folder:").grid(row=0, column=0, sticky="w", padx=(0, 6))
        self.out_entry = self.ttk.Entry(out_row, textvariable=self.out_var)
        self.out_entry.grid(row=0, column=1, sticky="ew", padx=(0, 6))
        self.browse_out_btn = self.ttk.Button(out_row, text="Browse...", command=self._browse_output_dir)
        self.browse_out_btn.grid(row=0, column=2)

        opts_row = self.ttk.Frame(opt_frame)
        opts_row.grid(row=1, column=0, sticky="ew", pady=(6, 0))
        opts_row.columnconfigure(2, weight=1)

        self.synth_bgm_chk = self.ttk.Checkbutton(
            opts_row,
            text="Synthesize .ogg BGM",
            variable=self.synth_bgm_var,
        )
        self.synth_bgm_chk.grid(row=0, column=0, sticky="w", padx=(0, 14))

        self.render_maps_chk = self.ttk.Checkbutton(
            opts_row,
            text="Render map PNGs",
            variable=self.render_maps_var,
        )
        self.render_maps_chk.grid(row=0, column=1, sticky="w", padx=(0, 14))

        renderer_box = self.ttk.Frame(opts_row)
        renderer_box.grid(row=0, column=2, sticky="e")
        self.ttk.Label(renderer_box, text="Renderer:").grid(row=0, column=0, padx=(0, 6))
        self.renderer_combo = self.ttk.Combobox(
            renderer_box,
            textvariable=self.renderer_label_var,
            values=[self._renderer_to_label[k] for k in RENDERER_CHOICES],
            state="readonly",
            width=32,
        )
        self.renderer_combo.grid(row=0, column=1)

        # --- Tab 2: Conversion Log ---
        log_wrap = self.ttk.Frame(log_tab)
        log_wrap.grid(row=0, column=0, sticky="nsew")
        log_wrap.columnconfigure(0, weight=1)
        log_wrap.rowconfigure(0, weight=1)

        self.log_text = self.tk.Text(
            log_wrap,
            wrap="word",
            state="disabled",
            font=("TkFixedFont", 9),
        )
        self.log_text.grid(row=0, column=0, sticky="nsew")

        log_scroll = self.ttk.Scrollbar(log_wrap, orient="vertical", command=self.log_text.yview)
        log_scroll.grid(row=0, column=1, sticky="ns")
        self.log_text.configure(yscrollcommand=log_scroll.set)

        log_actions = self.ttk.Frame(log_tab)
        log_actions.grid(row=1, column=0, sticky="e", pady=(6, 0))
        self.ttk.Button(log_actions, text="Copy Log", command=self._copy_log).pack(side=self.tk.LEFT, padx=(0, 6))
        self.ttk.Button(log_actions, text="Clear Log", command=self._clear_log).pack(side=self.tk.LEFT)

        # --- Persistent Footer Bar ---
        footer = self.ttk.Frame(main)
        footer.grid(row=3, column=0, sticky="ew")
        footer.columnconfigure(0, weight=1)

        btn_row = self.ttk.Frame(footer)
        btn_row.grid(row=0, column=0, sticky="ew")

        self.convert_btn = self.ttk.Button(
            btn_row,
            text="Convert to Godot 4",
            style="Primary.TButton",
            command=self._start_conversion,
        )
        self.convert_btn.pack(side=self.tk.LEFT, padx=(0, 8))

        self.open_folder_btn = self.ttk.Button(
            btn_row,
            text="Open Output Folder",
            command=self._open_output_folder,
        )
        self.open_folder_btn.pack(side=self.tk.LEFT, padx=(0, 6))

        self.open_godot_btn = self.ttk.Button(
            btn_row,
            text="Open in Godot Editor",
            command=lambda: self._open_in_godot(run_game=False),
        )
        self.open_godot_btn.pack(side=self.tk.LEFT, padx=(0, 6))

        self.play_godot_btn = self.ttk.Button(
            btn_row,
            text="Play in Godot",
            command=lambda: self._open_in_godot(run_game=True),
        )
        self.play_godot_btn.pack(side=self.tk.LEFT)

        self.toggle_log_btn = self.ttk.Button(
            btn_row,
            textvariable=self.toggle_log_text_var,
            command=self._toggle_log_tab,
        )
        self.toggle_log_btn.pack(side=self.tk.RIGHT)

        prog_row = self.ttk.Frame(footer)
        prog_row.grid(row=1, column=0, sticky="ew", pady=(6, 0))
        prog_row.columnconfigure(0, weight=1)

        self.progressbar = self.ttk.Progressbar(
            prog_row, variable=self.progress_var, maximum=100.0, mode="determinate"
        )
        self.progressbar.grid(row=0, column=0, sticky="ew", padx=(0, 8))

        self.progress_meta_label = self.ttk.Label(prog_row, textvariable=self.progress_meta_var, width=12, anchor="e")
        self.progress_meta_label.grid(row=0, column=1, sticky="e")

        status_row = self.ttk.Frame(footer)
        status_row.grid(row=2, column=0, sticky="ew", pady=(3, 0))
        status_row.columnconfigure(1, weight=1)

        self.activity_icon_label = self.ttk.Label(
            status_row, textvariable=self.activity_icon_var, style="Activity.TLabel", width=4, anchor="w"
        )
        self.activity_icon_label.grid(row=0, column=0, sticky="w")

        self.progress_label = self.ttk.Label(status_row, textvariable=self.progress_text_var, wraplength=740)
        self.progress_label.grid(row=0, column=1, sticky="w")

    def _on_tab_changed(self, _event: Any = None) -> None:
        try:
            idx = self.notebook.index(self.notebook.select())
        except Exception:
            idx = 0
        self.toggle_log_text_var.set("Back to Setup" if idx == 1 else "View Log")

    def _toggle_log_tab(self) -> None:
        try:
            idx = self.notebook.index(self.notebook.select())
        except Exception:
            idx = 0
        self.notebook.select(0 if idx == 1 else 1)

    def _set_log_tab_state(self, state: str) -> None:
        if state == "running":
            self.notebook.tab(1, text="Conversion Log (Running)")
        elif state == "error":
            self.notebook.tab(1, text="Conversion Log (Error)")
        else:
            self.notebook.tab(1, text="Conversion Log")

    def _set_activity(self, mode: str, text: Optional[str] = None) -> None:
        if mode == "busy":
            self.activity_icon_label.configure(style="Activity.TLabel")
            self.activity_icon_var.set(self._PULSE_FRAMES[self._pulse_tick % len(self._PULSE_FRAMES)])
        elif mode == "ok":
            self.activity_icon_label.configure(style="StatusOk.TLabel")
            self.activity_icon_var.set("\u2713")
        elif mode == "error":
            self.activity_icon_label.configure(style="StatusErr.TLabel")
            self.activity_icon_var.set("\u2717")
        else:
            self.activity_icon_label.configure(style="TLabel")
            self.activity_icon_var.set("")
        if text is not None:
            self.progress_text_var.set(text)

    def _update_progress_meta(self) -> None:
        pct = int(round(min(100.0, max(0.0, float(self.progress_var.get())))))
        if self._work_start_monotonic is not None:
            elapsed = _format_elapsed(time.monotonic() - self._work_start_monotonic)
            self.progress_meta_var.set(f"{pct}%  {elapsed}")
        else:
            self.progress_meta_var.set(f"{pct}%")

    def _apply_initial_inputs(
        self,
        initial_rom: Optional[Path],
        initial_mcr_dir: Optional[Path],
        initial_out_dir: Optional[Path],
    ) -> None:
        rom_candidate: Optional[Path] = None
        if initial_rom is not None:
            rom_candidate = Path(initial_rom).expanduser()
        elif self._settings.rom_path:
            saved_rom = Path(self._settings.rom_path).expanduser()
            if saved_rom.exists():
                rom_candidate = saved_rom
        if rom_candidate is None:
            rom_candidate = discover_default_rom(DEFAULT_ROM_DIR)
        if rom_candidate is not None:
            self.rom_var.set(str(rom_candidate))
            self._validate_current_rom()

        if initial_out_dir is not None:
            self._set_out_var_auto(str(Path(initial_out_dir).expanduser()))
            self._out_dir_manual = True
        elif self._settings.out_dir:
            self._set_out_var_auto(self._settings.out_dir)
            self._out_dir_manual = True

        mcr_candidate: Optional[Path] = None
        if initial_mcr_dir is not None:
            mcr_candidate = Path(initial_mcr_dir).expanduser()
        elif self._settings.mcr_dir:
            saved_mcr = Path(self._settings.mcr_dir).expanduser()
            if saved_mcr.is_dir():
                mcr_candidate = saved_mcr
        if mcr_candidate is None and DEFAULT_MCR_DIR.is_dir():
            if any(DEFAULT_MCR_DIR.glob("*.mcr")):
                mcr_candidate = DEFAULT_MCR_DIR

        if mcr_candidate is not None:
            self._mcr_dir_path = mcr_candidate
            self._explicit_mcr_files = None
            self.mcr_var.set(str(mcr_candidate))
            if self.source_mode_var.get() == "mcr":
                self._scan_current_mcr()

        if self.source_mode_var.get() == "sample":
            self._populate_sample_game_view()
        elif self._mcr_result is None and self._rom_result is not None and self._rom_result.sample_game_available:
            self.mcr_summary_var.set(
                "No .mcr files found \u2014 pick a folder or switch to Built-in ROM Sample Game."
            )
            self.mcr_summary_label.configure(style="TLabel")

    def _set_out_var_auto(self, value: str) -> None:
        self._updating_out_var = True
        try:
            self.out_var.set(value)
        finally:
            self._updating_out_var = False

    def _on_out_var_changed(self, *_args: Any) -> None:
        if not self._updating_out_var:
            self._out_dir_manual = bool(self.out_var.get().strip())
        self._update_action_states()

    def _refresh_env_badges(self) -> None:
        self._env = detect_environment(self._settings.godot_path or None)
        if self._env.bgm_synth_ok:
            self.ffmpeg_badge_var.set("\u2713 FFmpeg + NumPy")
            self.ffmpeg_badge.configure(style="StatusOk.TLabel")
        else:
            reason = self._env.bgm_synth_reason or "unavailable"
            self.ffmpeg_badge_var.set(f"\u26a0 No .ogg BGM ({reason})")
            self.ffmpeg_badge.configure(style="StatusWarn.TLabel")

        if self._env.godot_path is not None:
            self.godot_badge_var.set(f"\u2713 {self._env.godot_path.name}")
            self.godot_badge.configure(style="StatusOk.TLabel")
        else:
            self.godot_badge_var.set("\u26a0 Godot not found")
            self.godot_badge.configure(style="StatusWarn.TLabel")

    def _current_renderer_key(self) -> str:
        return self._label_to_renderer.get(self.renderer_label_var.get(), "compatibility")

    def _is_sample_mode(self) -> bool:
        return self.source_mode_var.get() == "sample"

    def _on_source_mode_changed(self) -> None:
        if self._is_sample_mode():
            self._populate_sample_game_view()
        else:
            self._scan_current_mcr()
        self._update_action_states()

    def _populate_sample_game_view(self) -> None:
        for item_id in self.games_tree.get_children():
            self.games_tree.delete(item_id)
        self._selected_game = None

        if self._rom_result is None or not self._rom_result.ok:
            self.mcr_summary_var.set(
                "Select a valid RPG Maker (USA) ROM above to use the built-in sample game."
            )
            self.mcr_summary_label.configure(style="StatusWarn.TLabel")
            self._update_action_states()
            return

        if not self._rom_result.sample_game_available:
            self.mcr_summary_var.set(
                "\u2717 Built-in ROM sample game (COMDATA[800..801]) was not detected in this disc image."
            )
            self.mcr_summary_label.configure(style="StatusErr.TLabel")
            self._update_action_states()
            return

        title = self._rom_result.sample_game_title or "Sample Game"
        producer = self._rom_result.sample_game_producer or "\u2014"
        loc = f"Built-in ROM (COMDATA[800..801], {self._rom_result.sample_game_maps} maps)"
        self.games_tree.insert("", "end", iid="rom_sample", values=("ROM", title, producer, loc))
        self.games_tree.selection_set("rom_sample")
        self.games_tree.focus("rom_sample")
        if not self._out_dir_manual:
            self._set_out_var_auto(str(default_output_dir_for_sample_game(self._rom_result)))
        self.mcr_summary_var.set(
            f"\u2713 Built-in ROM sample game ready: '{title}' \u2014 no .mcr memory card files required."
        )
        self.mcr_summary_label.configure(style="StatusOk.TLabel")
        self._update_action_states()

    def _collect_settings(self) -> LauncherSettings:
        mcr_dir_str = str(self._mcr_dir_path) if self._mcr_dir_path is not None else self._settings.mcr_dir
        return LauncherSettings(
            rom_path=self.rom_var.get().strip(),
            mcr_dir=mcr_dir_str,
            out_dir=self.out_var.get().strip() if self._out_dir_manual else "",
            godot_path=self._settings.godot_path,
            renderer=self._current_renderer_key(),
            synthesize_bgm=bool(self.synth_bgm_var.get()),
            render_maps=bool(self.render_maps_var.get()),
            include_deleted=bool(self.include_deleted_var.get()),
            use_sample_game=self._is_sample_mode(),
            check_updates_on_startup=bool(self._settings.check_updates_on_startup),
        )

    def _browse_godot(self) -> None:
        if self._busy:
            return
        filetypes = [("Godot executable", "*.exe *.app *"), ("All files", "*.*")]
        selected = self.filedialog.askopenfilename(title="Select Godot 4 Executable", filetypes=filetypes)
        if not selected:
            return
        self._settings.godot_path = selected
        save_launcher_settings(self._collect_settings())
        self._refresh_env_badges()
        self._update_action_states()

    def _browse_rom(self) -> None:
        if self._busy:
            return
        initial_dir = str(DEFAULT_ROM_DIR) if DEFAULT_ROM_DIR.is_dir() else str(Path.home())
        current = self.rom_var.get().strip()
        if current:
            p = Path(current).expanduser()
            if p.parent.is_dir():
                initial_dir = str(p.parent)
        selected = self.filedialog.askopenfilename(
            title="Select PS1 RPG Maker Disc Image",
            initialdir=initial_dir,
            filetypes=[("PlayStation Disc Image", "*.bin *.iso"), ("All files", "*.*")],
        )
        if selected:
            self.rom_var.set(selected)
            self._validate_current_rom()

    def _validate_current_rom(self) -> None:
        raw = self.rom_var.get().strip()
        if not raw:
            self._rom_result = None
            self.rom_status_var.set("Select your RPG Maker (USA) disc image (.bin or .iso).")
            self.rom_status_label.configure(style="TLabel")
            self._update_action_states()
            return

        res = validate_rom_path(Path(raw))
        self._rom_result = res
        if res.ok:
            hash_note = "SHA-256 verified" if res.exe_hash_matched else "serial matched"
            sample_note = f" \u2014 sample game: {res.sample_game_title}" if res.sample_game_available else ""
            self.rom_status_var.set(
                f"\u2713 {res.title} ({res.serial}) \u2014 {res.disc_format} \u2014 {hash_note}{sample_note}"
            )
            self.rom_status_label.configure(style="StatusOk.TLabel")
        else:
            self.rom_status_var.set(f"\u2717 {res.error}")
            self.rom_status_label.configure(style="StatusErr.TLabel")
        if self._is_sample_mode():
            self._populate_sample_game_view()
        self._update_action_states()

    def _browse_mcr_folder(self) -> None:
        if self._busy:
            return
        initial_dir = str(DEFAULT_MCR_DIR) if DEFAULT_MCR_DIR.is_dir() else str(Path.home())
        if self._mcr_dir_path is not None and self._mcr_dir_path.is_dir():
            initial_dir = str(self._mcr_dir_path)
        selected = self.filedialog.askdirectory(
            title="Select Folder Containing .mcr Memory Cards",
            initialdir=initial_dir,
        )
        if selected:
            self._explicit_mcr_files = None
            self._mcr_dir_path = Path(selected)
            self.mcr_var.set(selected)
            self._scan_current_mcr()

    def _pick_mcr_files(self) -> None:
        if self._busy:
            return
        initial_dir = str(DEFAULT_MCR_DIR) if DEFAULT_MCR_DIR.is_dir() else str(Path.home())
        selected = self.filedialog.askopenfilenames(
            title="Select One or More .mcr Memory Card Files",
            initialdir=initial_dir,
            filetypes=[("PlayStation Memory Card", "*.mcr"), ("All files", "*.*")],
        )
        if selected:
            paths = sorted(Path(p) for p in selected)
            self._explicit_mcr_files = paths
            self._mcr_dir_path = paths[0].parent
            self.mcr_var.set(f"<{len(paths)} selected .mcr file(s)>")
            self._scan_current_mcr()

    def _scan_current_mcr(self) -> None:
        include_del = bool(self.include_deleted_var.get())
        if self._explicit_mcr_files:
            res = scan_mcr_source(explicit_files=self._explicit_mcr_files, include_deleted=include_del)
        else:
            raw = self.mcr_var.get().strip()
            if not raw or raw.startswith("<"):
                self._mcr_result = None
                self._populate_games_tree([])
                self.mcr_summary_var.set("Select a folder containing .mcr memory cards or pick .mcr files directly.")
                self.mcr_summary_label.configure(style="TLabel")
                self._update_action_states()
                return
            self._mcr_dir_path = Path(raw).expanduser()
            res = scan_mcr_source(mcr_dir=self._mcr_dir_path, include_deleted=include_del)

        self._mcr_result = res
        if not res.ok:
            self._populate_games_tree([])
            self.mcr_summary_var.set(f"\u2717 {res.error}")
            self.mcr_summary_label.configure(style="StatusErr.TLabel")
            self._update_action_states()
            return

        self._populate_games_tree(res.games)
        summary = (
            f"Found {len(res.games)} paired game(s), {res.anime_count} Anime Maker asset(s) "
            f"across {len(res.mcr_paths)} .mcr card(s)."
        )
        if res.unpaired_count > 0:
            summary += f" ({res.unpaired_count} unpaired"
            if res.deleted_unpaired_count > 0:
                summary += f", {res.deleted_unpaired_count} deleted"
            summary += ")"
        self.mcr_summary_var.set(summary)
        self.mcr_summary_label.configure(style="StatusOk.TLabel" if res.games else "StatusWarn.TLabel")
        self._update_action_states()

    def _populate_games_tree(self, games: List[DetectedGameEntry]) -> None:
        for item_id in self.games_tree.get_children():
            self.games_tree.delete(item_id)
        self._selected_game = None

        for game in games:
            slot_disp = game.slot_letter or f"#{game.index}"
            cards_disp = f"{game.sys_card} (b{game.sys_block}) / {game.sce_card} (b{game.sce_block})"
            self.games_tree.insert(
                "",
                "end",
                iid=str(game.index),
                values=(slot_disp, game.game_title or "(Untitled)", game.producer or "\u2014", cards_disp),
            )

        if games:
            first_iid = str(games[0].index)
            self.games_tree.selection_set(first_iid)
            self.games_tree.focus(first_iid)
            self._set_selected_game(games[0])

    def _on_game_selected(self, _event: Any = None) -> None:
        if self._is_sample_mode():
            return
        if self._mcr_result is None or not self._mcr_result.games:
            return
        sel = self.games_tree.selection()
        if not sel:
            self._selected_game = None
            self._update_action_states()
            return
        try:
            idx = int(sel[0])
        except ValueError:
            return
        for game in self._mcr_result.games:
            if game.index == idx:
                self._set_selected_game(game)
                break

    def _set_selected_game(self, game: DetectedGameEntry) -> None:
        self._selected_game = game
        if not self._out_dir_manual:
            self._set_out_var_auto(str(default_output_dir_for_game(game)))
        self._update_action_states()

    def _browse_output_dir(self) -> None:
        if self._busy:
            return
        current = self.out_var.get().strip()
        initial_dir = str(Path(current).parent) if current and Path(current).parent.is_dir() else str(Path.home())
        selected = self.filedialog.askdirectory(
            title="Select Output Godot 4 Project Folder",
            initialdir=initial_dir,
        )
        if selected:
            self._set_out_var_auto(selected)
            self._out_dir_manual = True
            self._update_action_states()

    def _effective_output_dir(self) -> Optional[Path]:
        raw = self.out_var.get().strip()
        if raw:
            return Path(raw).expanduser()
        if self._last_output_dir is not None:
            return self._last_output_dir
        return None

    def _update_action_states(self) -> None:
        widget_state = "disabled" if self._busy else "normal"
        sample_mode = self._is_sample_mode()
        mcr_state = "disabled" if (self._busy or sample_mode) else "normal"
        for btn in (
            self.browse_rom_btn,
            self.validate_rom_btn,
            self.src_mcr_radio,
            self.src_sample_radio,
            self.browse_out_btn,
            self.synth_bgm_chk,
            self.render_maps_chk,
            self.set_godot_btn,
            self.update_runtime_btn,
            self.rom_entry,
            self.out_entry,
        ):
            btn.configure(state=widget_state)
        for btn in (
            self.browse_mcr_dir_btn,
            self.pick_mcr_files_btn,
            self.rescan_mcr_btn,
            self.include_deleted_chk,
            self.mcr_entry,
        ):
            btn.configure(state=mcr_state)
        self.renderer_combo.configure(state="disabled" if self._busy else "readonly")

        if sample_mode:
            can_convert = (
                not self._busy
                and self._rom_result is not None
                and self._rom_result.ok
                and self._rom_result.sample_game_available
            )
        else:
            can_convert = (
                not self._busy
                and self._rom_result is not None
                and self._rom_result.ok
                and self._selected_game is not None
            )
        self.convert_btn.configure(state="normal" if can_convert else "disabled")

        out_dir = self._effective_output_dir()
        has_folder = not self._busy and out_dir is not None and out_dir.exists()
        has_project = not self._busy and out_dir is not None and (out_dir / "project.godot").is_file()
        self.open_folder_btn.configure(state="normal" if has_folder else "disabled")
        self.open_godot_btn.configure(state="normal" if has_project else "disabled")
        self.play_godot_btn.configure(state="normal" if has_project else "disabled")

    def _append_log(self, line: str) -> None:
        self.log_text.configure(state="normal")
        self.log_text.insert("end", line + "\n")
        self.log_text.see("end")
        self.log_text.configure(state="disabled")

    def _clear_log(self) -> None:
        self.log_text.configure(state="normal")
        self.log_text.delete("1.0", "end")
        self.log_text.configure(state="disabled")

    def _copy_log(self) -> None:
        content = self.log_text.get("1.0", "end").strip()
        if not content:
            return
        self.root.clipboard_clear()
        self.root.clipboard_append(content)
        self.progress_text_var.set("Log copied to clipboard.")

    def _start_conversion(self) -> None:
        if self._busy:
            return
        if self._rom_result is None or not self._rom_result.ok or self._rom_result.path is None:
            self.messagebox.showerror("Invalid ROM", "Please select a valid RPG Maker (USA) disc image first.")
            return
        if self._is_sample_mode():
            if not self._rom_result.sample_game_available:
                self.messagebox.showerror(
                    "Sample Game Unavailable",
                    "The built-in ROM sample game (COMDATA[800..801]) was not detected in this ROM.",
                )
                return
            out_str = self.out_var.get().strip()
            out_dir = (
                Path(out_str).expanduser()
                if out_str
                else default_output_dir_for_sample_game(self._rom_result)
            )
            self._set_out_var_auto(str(out_dir))
            title_label = self._rom_result.sample_game_title or "ROM Sample Game"
            request = TranscodeRequest(
                rom_path=self._rom_result.path,
                mcr_dir=None,
                mcr_paths=None,
                out_dir=out_dir,
                slot=None,
                game_name=None,
                synthesize_bgm=bool(self.synth_bgm_var.get()),
                render_map_pngs=bool(self.render_maps_var.get()),
                renderer=self._current_renderer_key(),
                sample_game=True,
            )
        else:
            if self._selected_game is None:
                self.messagebox.showerror("No Game Selected", "Please select a paired RPG Maker game to convert.")
                return

            out_str = self.out_var.get().strip()
            out_dir = Path(out_str).expanduser() if out_str else default_output_dir_for_game(self._selected_game)
            self._set_out_var_auto(str(out_dir))

            if self._explicit_mcr_files:
                mcr_dir = self._explicit_mcr_files[0].parent
                mcr_paths: Optional[List[Path]] = list(self._explicit_mcr_files)
            else:
                mcr_dir = self._mcr_dir_path if self._mcr_dir_path is not None else DEFAULT_MCR_DIR
                mcr_paths = None

            title_label = self._selected_game.game_title
            request = TranscodeRequest(
                rom_path=self._rom_result.path,
                mcr_dir=mcr_dir,
                mcr_paths=mcr_paths,
                out_dir=out_dir,
                slot=str(self._selected_game.index),
                game_name=None,
                synthesize_bgm=bool(self.synth_bgm_var.get()),
                render_map_pngs=bool(self.render_maps_var.get()),
                renderer=self._current_renderer_key(),
                sample_game=False,
            )

        save_launcher_settings(self._collect_settings())

        self._busy = True
        self._last_output_dir = None
        self._work_start_monotonic = time.monotonic()
        self._pulse_tick = 0
        self.progressbar.configure(mode="determinate")
        self.progress_var.set(0.0)
        self._set_log_tab_state("running")
        self._set_activity("busy", "Starting conversion...")
        self._update_progress_meta()
        self._clear_log()
        self._append_log(f"Starting transcode for '{title_label}' -> {out_dir}")
        self._update_action_states()

        worker = threading.Thread(target=self._run_worker, args=(request,), daemon=True)
        worker.start()

    def _run_worker(self, request: TranscodeRequest) -> None:
        try:
            out_path = run_transcode_job(
                request,
                on_progress=lambda step, total, msg: self._queue.put(("progress", (step, total, msg))),
                on_log=lambda line: self._queue.put(("log", line)),
            )
            self._queue.put(("done", out_path))
        except Exception as exc:
            self._queue.put(("log", traceback.format_exc().rstrip()))
            self._queue.put(("error", str(exc)))

    def _run_godot_import_worker(self, godot_bin: Path, out_dir: Path, run_game: bool) -> None:
        ok, err = run_godot_headless_import(godot_bin, out_dir)
        if ok:
            self._queue.put(("godot_ready", (godot_bin, out_dir, run_game)))
        else:
            self._queue.put(("log", f"Godot import failed:\n{err}"))
            self._queue.put(("error", f"Godot first-launch import failed:\n{err}"))

    def _start_update_check(self) -> None:
        def _worker() -> None:
            res = check_for_updates(current_version=__version__)
            if res.ok and res.update_available:
                self._queue.put(("update_available", res))

        threading.Thread(target=_worker, daemon=True).start()

    def _show_update_banner(self, res: UpdateCheckResult) -> None:
        self._update_release_url = res.release_url
        self.update_banner_var.set(
            f"Update available: Project Shinbun {res.latest_version} (you have v{res.current_version})"
        )
        self.update_banner.grid(row=1, column=0, sticky="ew", pady=(0, 6))

    def _dismiss_update_banner(self) -> None:
        self.update_banner.grid_forget()

    def _open_update_url(self) -> None:
        if not self._update_release_url:
            return
        ok, err = open_url_in_browser(self._update_release_url)
        if not ok:
            self.messagebox.showerror("Open Browser Failed", err)

    def _prompt_update_runtime(self) -> None:
        if self._busy:
            return
        current_out = self._effective_output_dir()
        if current_out is not None and current_out.is_dir():
            initial_dir = str(current_out)
        elif DEFAULT_BUILD_DIR.is_dir():
            initial_dir = str(DEFAULT_BUILD_DIR)
        else:
            initial_dir = str(Path.home())

        selected = self.filedialog.askdirectory(
            title="Select Existing Shinbun Godot Project to Update Runtime",
            initialdir=initial_dir,
        )
        if not selected:
            return
        proj_dir = Path(selected)
        ok, err = validate_shinbun_project_dir(proj_dir)
        if not ok:
            self.messagebox.showerror("Invalid Shinbun Project", err)
            return

        prev_v = get_runtime_version(proj_dir / "addons" / "shinbun_runtime") or "unknown"
        new_v = get_runtime_version() or __version__
        confirmed = self.messagebox.askyesno(
            "Update Runtime Only",
            f"Update addons/shinbun_runtime/ in:\n{proj_dir}\n\n"
            f"Installed runtime: v{prev_v}\n"
            f"Bundled runtime:   v{new_v}\n\n"
            "Only addons/shinbun_runtime/ will be modified.\n"
            "Your maps, scripts, .tres resources, assets, and audio/ will remain untouched.",
        )
        if not confirmed:
            return

        self._busy = True
        self._work_start_monotonic = time.monotonic()
        self._pulse_tick = 0
        self.progressbar.configure(mode="indeterminate")
        self.progressbar.start(12)
        self._set_log_tab_state("running")
        self._set_activity("busy", f"Updating shinbun_runtime in {proj_dir.name}...")
        self._clear_log()
        self._append_log(f"Updating addons/shinbun_runtime/ in {proj_dir} ({prev_v} -> {new_v})...")
        self._update_action_states()

        def _worker() -> None:
            res = update_project_runtime(
                project_dir=proj_dir,
                remove_stale=True,
                log_callback=lambda line: self._queue.put(("log", line)),
            )
            self._queue.put(("runtime_updated", res))

        threading.Thread(target=_worker, daemon=True).start()

    def _schedule_poll(self) -> None:
        try:
            self._poll_after_id = self.root.after(self._POLL_INTERVAL_MS, self._poll_queue)
        except Exception:
            self._poll_after_id = None

    def _poll_queue(self) -> None:
        while True:
            try:
                kind, payload = self._queue.get_nowait()
            except queue.Empty:
                break

            if kind == "log":
                self._append_log(str(payload))
            elif kind == "progress":
                step, total, msg = payload
                pct = (float(step) / float(max(1.0, float(total)))) * 100.0
                self.progress_var.set(min(100.0, max(0.0, pct)))
                self.progress_text_var.set(str(msg))
                self._update_progress_meta()
            elif kind == "done":
                self._busy = False
                self._last_output_dir = Path(payload)
                self.progress_var.set(100.0)
                self._set_log_tab_state("idle")
                self._set_activity("ok", f"Conversion complete! Project ready at {self._last_output_dir}")
                self._update_progress_meta()
                self._work_start_monotonic = None
                self._update_action_states()
            elif kind == "update_available":
                self._show_update_banner(payload)
            elif kind == "runtime_updated":
                res: RuntimeUpdateResult = payload
                self._busy = False
                try:
                    self.progressbar.stop()
                except Exception:
                    pass
                self.progressbar.configure(mode="determinate")
                self._work_start_monotonic = None
                if not res.ok:
                    self._set_log_tab_state("error")
                    self._set_activity("error", f"Runtime update failed: {res.error}")
                    self._update_progress_meta()
                    self._update_action_states()
                    self.notebook.select(1)
                    self.messagebox.showerror("Runtime Update Failed", res.error)
                else:
                    self.progress_var.set(100.0)
                    self._set_log_tab_state("idle")
                    prev_v = res.previous_version or "unknown"
                    new_v = res.new_version or __version__
                    summary = (
                        f"Runtime updated ({prev_v} \u2192 {new_v}): "
                        f"{len(res.copied_files)} file(s) updated, "
                        f"{len(res.removed_files)} stale removed, "
                        f"{res.unchanged_count} unchanged."
                    )
                    self._append_log(summary)
                    self._set_activity("ok", summary)
                    self._update_progress_meta()
                    self._update_action_states()
                    self.messagebox.showinfo("Runtime Updated", f"{res.project_dir}\n\n{summary}")
            elif kind == "godot_ready":
                godot_bin, out_dir, run_game = payload
                self._busy = False
                self.progressbar.stop()
                self.progressbar.configure(mode="determinate")
                self.progress_var.set(100.0)
                self._set_log_tab_state("idle")
                self._set_activity("ok", f"Launching Godot for {out_dir}...")
                self._update_progress_meta()
                self._work_start_monotonic = None
                self._update_action_states()
                ok, err = launch_in_godot(godot_bin, out_dir, run_game=run_game)
                if not ok:
                    self._set_activity("error", f"Launch Godot failed: {err}")
                    self.messagebox.showerror("Launch Godot Failed", err)
            elif kind == "error":
                self._busy = False
                try:
                    self.progressbar.stop()
                except Exception:
                    pass
                self.progressbar.configure(mode="determinate")
                self._set_log_tab_state("error")
                self._set_activity("error", f"Failed: {payload}")
                self._update_progress_meta()
                self._work_start_monotonic = None
                self._update_action_states()
                self.notebook.select(1)
                self.messagebox.showerror("Error", str(payload))

        if self._busy:
            self._pulse_tick += 1
            if self._pulse_tick % 3 == 0:
                frame = self._PULSE_FRAMES[(self._pulse_tick // 3) % len(self._PULSE_FRAMES)]
                self.activity_icon_var.set(frame)
            self._update_progress_meta()

        self._schedule_poll()

    def _open_output_folder(self) -> None:
        out_dir = self._effective_output_dir()
        if out_dir is None:
            return
        ok, err = open_in_file_manager(out_dir)
        if not ok:
            self.messagebox.showerror("Open Folder Failed", err)

    def _open_in_godot(self, run_game: bool = False) -> None:
        out_dir = self._effective_output_dir()
        if out_dir is None or not (out_dir / "project.godot").is_file():
            self.messagebox.showerror("Project Not Found", "Convert a game first so project.godot exists.")
            return
        godot_bin = self._env.godot_path
        if godot_bin is None:
            self._browse_godot()
            godot_bin = self._env.godot_path
        if godot_bin is None:
            return

        if run_game and needs_godot_import(out_dir):
            self._busy = True
            self._work_start_monotonic = time.monotonic()
            self._pulse_tick = 0
            self.progressbar.configure(mode="indeterminate")
            self.progressbar.start(12)
            self._set_log_tab_state("running")
            self._set_activity("busy", "Importing project assets into Godot cache (first launch)...")
            self._append_log(f"Running first-launch Godot import for {out_dir}...")
            self._update_action_states()
            worker = threading.Thread(
                target=self._run_godot_import_worker,
                args=(godot_bin, out_dir, True),
                daemon=True,
            )
            worker.start()
            return

        ok, err = launch_in_godot(godot_bin, out_dir, run_game=run_game)
        if not ok:
            self.messagebox.showerror("Launch Godot Failed", err)

    def _on_close(self) -> None:
        save_launcher_settings(self._collect_settings())
        if self._poll_after_id is not None:
            try:
                self.root.after_cancel(self._poll_after_id)
            except Exception:
                pass
            self._poll_after_id = None
        self.root.destroy()


def launch_gui(
    rom_path: Optional[Path] = None,
    mcr_dir: Optional[Path] = None,
    out_dir: Optional[Path] = None,
    sample_game: bool = False,
) -> int:
    """Create and run the Project Shinbun desktop GUI window."""
    tk, ttk, filedialog, messagebox = _import_tk()
    root = tk.Tk()
    ShinbunLauncherApp(
        root=root,
        tk_mod=tk,
        ttk_mod=ttk,
        filedialog_mod=filedialog,
        messagebox_mod=messagebox,
        initial_rom=rom_path,
        initial_mcr_dir=mcr_dir,
        initial_out_dir=out_dir,
        initial_sample_game=sample_game,
    )
    root.mainloop()
    return 0


def _build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="shinbun-gui",
        description="Launch the Project Shinbun desktop GUI wizard.",
    )
    parser.add_argument("--rom", type=Path, default=None, help="Pre-populate ROM disc image path")
    parser.add_argument("--mcr-dir", type=Path, default=None, help="Pre-populate .mcr memory card directory")
    parser.add_argument("--out", type=Path, default=None, help="Pre-populate output Godot project directory")
    parser.add_argument(
        "--sample-game",
        action="store_true",
        help="Pre-select the built-in ROM sample game source",
    )
    return parser


def main(argv: Optional[List[str]] = None) -> int:
    args = _build_parser().parse_args(argv)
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


if __name__ == "__main__":
    raise SystemExit(main())
