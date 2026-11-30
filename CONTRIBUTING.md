# Contributing to Project Shinbun

Thank you for your interest in contributing to **Project Shinbun**! Whether you are testing old `.mcr` memory cards, documenting PS1 RPG Maker quirks, improving `shinbun_runtime`, or expanding the transcoder, contributions are welcome.

---

## Legal & Clean-Room Policy

- **Never commit or attach copyrighted files** to issues, pull requests, or repository commits. This includes PlayStation BIOS dumps, `RPG Maker` disc images (`.bin`/`.cue`/`.iso`), extracted RTP graphics/audio, or personal `.mcr` saves unless you own the save content and strip copyrighted assets.
- All user-supplied inputs belong strictly inside the gitignored `input/` directory.

---

## Ways to Contribute

- **Test & Report:** Run `shinbun convert` on your own memory card games and open a Bug Report if an event, transition, battle formula, or audio track behaves differently from original PS1 hardware.
- **Documentation & Guides:** Clarify setup steps, add troubleshooting tips, or improve Godot editing docs under [`docs/`](docs/USER_GUIDE.md).
- **Converter & Runtime PRs:** Improve binary decoding under `converter/` or native Godot 4 features under `runtime/addons/shinbun_runtime/`.

---

## Development Setup

```bash
git clone https://github.com/cobjams/project-shinbun.git
cd project-shinbun
./scripts/install.sh
source .venv/bin/activate
```

Also install **Godot 4.3+** (and ensure `godot` is on your `PATH` for headless verification).

---

## Coding & Architectural Standards

Before making code changes, read:
- [`AGENTS.md`](AGENTS.md) — Core design principles ("Emulate the Feel, Not the Cage") and non-negotiable rules
- [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) — Module layout and CLI reference
- [`converter/SPEC.md`](converter/SPEC.md) — Verified PS1 binary formats and MIPS tables

Key rules to keep in mind:
1. **Fix the Pattern, Not the Instance:** Never hardcode single-game names, slot letters, or one-off workarounds (`tests/unit/test_no_hardcoded_game.py` enforces this).
2. **Deterministic Output:** Running `shinbun convert` twice on identical inputs must produce byte-identical files.
3. **Zero Silent Failures:** Log any unmapped opcode or data block in `converter/unhandled_opcodes_audit.md` and emit `# TODO [UNHANDLED OPCODE: 0xXX]` in generated GDScript.

---

## Verification Before Opening a PR

Run the unit tests and standalone Godot runtime check:

```bash
python3 -m unittest discover -s tests/unit -v
godot --headless --path ./runtime --quit
```

If you have local ROM + `.mcr` files in `input/`, also run the full suite (including the determinism & headless transcode integration test) and verify your generated project:

```bash
python3 -m unittest discover -s tests -v
godot --headless --path build/<game_title> --quit
```
