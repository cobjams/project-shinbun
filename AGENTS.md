# AGENTS.md — `project-shinbun` Architectural & Coding Standards

## 1. Project Mission
`project-shinbun` is an open-source, deterministic transcoder that replaces the PlayStation 1 RPG Maker platform with **Godot 4**. Users provide their `.mcr` memory card save files (and point to their own legal ROM dump once to extract base RTP graphics/audio) to generate a complete, unrestricted, human-readable Godot 4 project—exposing previously hardcoded engine settings, limits, and mechanics for open-ended development.

## 2. Core Design Philosophy: "Emulate the Feel, Not the Cage"
- **Complete Engine Fidelity:** Replicate all original RPG Maker PSX behaviors—exact fade curves, frame-accurate wait timings, caterpillar follower queues, menu focus rules, audio pitch/looping, and battle formulas—by reverse-engineering the PSX ROM's actual logic rather than guessing.
- **No Hardcoded Engine Limits:** Expose those replicated parameters as editable Godot Inspector properties, autoload configs, and dynamic arrays (no fixed party caps, resolution locks, or PS1 memory ceilings).
- **Native Godot 4 Idioms:** Emit clean, typed GDScript 2.0 (`await`, signals, `TileMapLayer`, `Tween`, `AudioStreamPlayer`) and standard `.tscn`/`.tres` files.
- **Deterministic Output:** Running `/converter` twice on the same inputs must produce byte-identical Godot project files.

## 3. Repository Structure
- `/converter/rom_extractor`: Inspects the RPG Maker PSX disc image to extract base RTP graphics/audio/fonts and document/extract engine opcode tables, default databases, and timing/physics constants.
- `/converter/mcr_transcoder`: Parses `.mcr` save files and emits Godot scenes, scripts, and resources wired into `/runtime`.
- `/runtime`: Standalone Godot 4 compatibility framework replicating the PSX engine's runtime systems.
- `/tests/fixtures`: Local gitignored folder for test ROMs and `.mcr` files.

## 4. Non-Negotiable Agent Rules
1. **Preserve Reverse-Engineered Knowledge:** Audit the existing codebase first and migrate all working map, graphic, audio, and event decoding logic into `/converter` and `/runtime`.
2. **Fix the Pattern, Not the Instance:** Never apply one-off manual hacks to generated scenes. Fix missing engine behaviors in `/runtime` and update emission rules in `/converter`.
3. **Zero Silent Failures:** Any unmapped event opcode, audio command, or ROM data block must be logged to `/converter/unhandled_opcodes_audit.md` and emitted as `# TODO [UNHANDLED OPCODE: 0xXX]` in generated GDScript.
4. **Mandatory Headless Verification:** After creating or modifying any `.gd` or `.tscn` file, run:
   `godot --headless --path ./runtime --quit`
   Fix all parser, type, or scene-loading errors before finishing.

## 5. Binary Parsing Conventions
- Account for raw CD-ROM Mode 2 / Form 1 & Form 2 2352-byte sectors (sync headers, EDC/ECC) when reading `.bin` disc images directly.
- Use `construct` or documented little-endian `struct.unpack` definitions—never undocumented magic offsets.
- Record all discovered ROM archive formats, PSX MIPS opcode tables, and `.mcr` block structures in `/converter/SPEC.md`.
