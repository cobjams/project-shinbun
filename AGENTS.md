# AGENTS.md — `project-shinbun` Architectural & Coding Standards

## 1. Project Mission
`project-shinbun` is an open-source, deterministic transcoder that replaces the PlayStation 1 RPG Maker platform with **Godot 4**. Users provide their `.mcr` memory card save files (and point to their own legal ROM dump once to extract base RTP graphics/audio) to generate a complete, unrestricted, human-readable Godot 4 project—exposing previously hardcoded engine settings, limits, and mechanics for open-ended development.

## 2. Core Design Philosophy: "Emulate the Feel, Not the Cage"
- **Complete Engine Fidelity:** Replicate all original RPG Maker PSX behaviors—exact fade curves, frame-accurate wait timings, caterpillar follower queues, menu focus rules, audio pitch/looping, and battle formulas—by reverse-engineering the PSX ROM's actual logic rather than guessing. Mark any temporary approximations explicitly in code and in `/converter/unhandled_opcodes_audit.md`.
- **No Hardcoded Engine Limits:** Expose those replicated parameters as editable Godot Inspector properties, autoload configs, and dynamic arrays (no fixed party caps, resolution locks, or PS1 memory ceilings).
- **Native Godot 4 Idioms:** Emit clean, typed GDScript 2.0 (`await`, signals, `TileMapLayer`, `Tween`, `AudioStreamPlayer`) and standard `.tscn`/`.tres` files.
- **Deterministic Output:** Running `/converter` twice on the same inputs must produce byte-identical Godot project files.

## 3. Repository Structure
- `/converter/rom_extractor`: Inspects and validates the RPG Maker PSX disc image to extract base RTP graphics/audio/fonts, optional SPU wavetable BGM synthesis, and engine opcode/database/timing tables.
- `/converter/mcr_transcoder`: Parses `.mcr` save files, pairs matching `RMSYS*`/`RMSCE*` saves, extracts Anime Maker assets, and emits Godot scenes, scripts, and resources wired into `shinbun_runtime`.
- `/converter/inspect`: Optional visualization and inspection utilities (such as composite PNG map rendering).
- `/runtime`: Standalone Godot 4.3 project containing the self-contained `/runtime/addons/shinbun_runtime` plugin/runtime framework and a synthetic demo map for headless verification.
- `/input/rom` & `/input/memory_cards`: Local gitignored directories where users place their legal disc image (`.bin`/`.cue` or `.iso`) and `.mcr` memory cards.
- `/build`: Default gitignored output directory for generated Godot 4 projects.

## 4. Non-Negotiable Agent Rules
1. **Preserve Reverse-Engineered Knowledge:** Keep all working map, graphic, audio, and event decoding logic cleanly modularized inside `/converter` and `/runtime`.
2. **Fix the Pattern, Not the Instance:** Never apply one-off manual hacks to generated scenes or hardcode single-game names/slots. Fix missing engine behaviors in `/runtime` and update data-driven emission rules in `/converter`.
3. **Zero Silent Failures:** Any unmapped event opcode, audio command, or ROM data block must be logged to `/converter/unhandled_opcodes_audit.md` and emitted as `# TODO [UNHANDLED OPCODE: 0xXX]` in generated GDScript.
4. **Mandatory Headless Verification:** After creating or modifying any `.gd` or `.tscn` file, run:
   `godot --headless --path ./runtime --quit`
   and verify generated projects with `godot --headless --path <generated_dir> --quit`. Fix all parser, type, or scene-loading errors before finishing.

## 5. Binary Parsing Conventions
- Account for raw CD-ROM Mode 2 / Form 1 & Form 2 2352-byte sectors (sync headers, EDC/ECC) when reading `.bin` disc images directly.
- Use `construct` or documented little-endian `struct.unpack` definitions—never undocumented magic offsets.
- Record all discovered ROM archive formats, PSX MIPS opcode tables, and `.mcr` block structures in `/converter/SPEC.md`.

## 6. Local Dev & Test Environment
- **Python 3.8 compatibility:** Keep converter, test, and helper scripts compatible with Python 3.8 (include `from __future__ import annotations`, avoid backslashes inside f-string expressions, and avoid `match`/`case`).
- **Test runner:** `pytest` is not installed by default; use `python3 -m unittest`:
  `python3 -m unittest tests/unit/test_no_hardcoded_game.py tests/unit/test_binary_parsers.py tests/unit/test_playtest_debug_mode.py tests/unit/test_runtime_upgrades.py`
- **No single-game hardcodes:** `tests/unit/test_no_hardcoded_game.py` scans `converter/`, `runtime/`, `scripts/`, and core docs—keep code, comments, and skills completely game-agnostic.
- **Project Skills (`.agents/skills/`):**
  - `psx-re` — reusable MIPS R3000A disassembler, opcode lookup, `OVERLAY.BIN` string search, and `.mcr` event inspector (`scripts/inspect_psx_rom.py`).
  - `sync-and-push-build` — runtime sync (`scripts/sync_runtime.py`), audio-safe verification, and dual-repo push (`origin main` + `shinbun-build`).
