---
name: psx-re
description: >-
  Reverse-engineer PS1 RPG Maker (SLUS-00640) ROM logic and inspect raw .mcr
  RMSCE event bytecode. Use this skill when investigating opcodes, engine flags,
  RAM handlers in RPG3.EXE, strings in OVERLAY.BIN, or raw event pages in .mcr
  memory cards.
---

# PSX ROM & `.mcr` Reverse-Engineering Runbook

Use [inspect_psx_rom.py](./scripts/inspect_psx_rom.py) instead of writing ad-hoc disassembly scripts. It handles raw Mode 2 / 2352-byte disc images via `DiscImageReader`, runs under Python 3.8+, and reads the ROM/memory cards in `input/rom/` and `input/memory_cards/`.

## Commands

- **Disassemble an `RPG3.EXE` handler by RAM address:**
  ```bash
  python3 .agents/skills/psx-re/scripts/inspect_psx_rom.py disasm 0x8003BFDC --count 50
  ```
- **Look up and disassemble an event opcode handler (via `converter/unhandled_opcodes_audit.md`):**
  ```bash
  python3 .agents/skills/psx-re/scripts/inspect_psx_rom.py opcode 0x43 --count 40
  ```
- **Find memory instructions touching a struct offset (optionally near the save-state pointer `-22000` / `0xAA10`):**
  ```bash
  python3 .agents/skills/psx-re/scripts/inspect_psx_rom.py find-offset 102 --ops lbu,sb --near-imm 0xAA10
  ```
- **Search `RPG3.EXE`, `OVERLAY.BIN`, or any other disc file for UI/engine strings:**
  ```bash
  python3 .agents/skills/psx-re/scripts/inspect_psx_rom.py strings OVERLAY.BIN "Monster Appearance" --limit 5
  ```
- **Dump raw `.mcr` `RMSCE*` bytes for a map event (verifies parser/truncation vs runtime bugs):**
  ```bash
  python3 .agents/skills/psx-re/scripts/inspect_psx_rom.py mcr-event 14 74
  ```
  Pass `--game "<title>"` or `--slot A` when multiple saves exist in `input/memory_cards/`.

## Key `RPG3.EXE` Landmarks

- File offset conversion: `file_off = (ram_addr - t_addr) + 0x800` where `t_addr` is `u32_le` at EXE header `0x18`.
- Save-state pointer: `*(0x800CAA10)` (frequently loaded as `lw reg, -22000(v0)` after `lui v0, 0x800D`).
  - `state+0x65..0x66` (`101`, `102`): inverted Game System flags (`bit == 0` ON, `bit == 1` OFF).
- Hero database table pointer: `lw reg, -15284(v0)` after `lui v0, 0x800A`.
- Active party actor table pointer: `lw reg, -604(v0)` after `lui v0, 0x800B`.

## Validation & Persistence

1. Always record newly verified addresses, struct layouts, and opcode behaviors in [SPEC.md](../../../converter/SPEC.md).
2. Keep findings and code comments game-agnostic (`tests/unit/test_no_hardcoded_game.py`).
