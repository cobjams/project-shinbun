"""Regression test guarding against reintroducing single-game hardcodes."""

from __future__ import annotations

import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent

SCAN_DIRS = ("converter", "runtime", "scripts")
SCAN_FILES = ("AGENTS.md", "README.md", "input/README.md", "pyproject.toml")
SKIP_DIR_NAMES = {"__pycache__", ".godot", ".git"}
TEXT_SUFFIXES = {".py", ".gd", ".tscn", ".tres", ".cfg", ".md", ".toml", ".txt", ".sh"}

DENYLIST_PATTERNS = [
    (re.compile(r"\bNSK\b"), "Hardcoded studio/factory name"),
    (re.compile(r"WARRIOR", re.IGNORECASE), "Hardcoded single-game title"),
    (re.compile(r"KEEN\s*FINE", re.IGNORECASE), "Hardcoded single-game edition"),
    (re.compile(r"molasses", re.IGNORECASE), "Hardcoded single-game producer"),
    (re.compile(r"\b(?:Shenkle|Coburn|Olsen|Huddle|Crabs)\b", re.IGNORECASE), "Hardcoded personal/NPC name"),
    (re.compile(r"\b(?:Cafeteria|LLHord|L_Dean|M_Cut|S_P-3)\b"), "Hardcoded map/monster asset name"),
    (re.compile(r"\b(?:Tim|Jim|James|Colby|Craig|Vend|Cart)\b"), "Hardcoded custom character slot name"),
    (re.compile(r"card[234]_", re.IGNORECASE), "Hardcoded Mednafen card tag"),
    (re.compile(r"mednafen", re.IGNORECASE), "Hardcoded emulator filename"),
    (re.compile(r"\bJuke\b"), "Hardcoded game-specific magic term"),
    (re.compile(r"\bWhimsy\b"), "Hardcoded game-specific exp term"),
    (re.compile(r"PREBUILT_BGM_DIR"), "Legacy output/audio/bgm dependency"),
    (re.compile(r'default_currency_name\s*=\s*"Change"'), "Hardcoded game-specific currency default"),
]


class TestNoHardcodedGame(unittest.TestCase):
    def test_no_single_game_hardcodes_in_source(self) -> None:
        targets = []
        for d in SCAN_DIRS:
            base = ROOT / d
            if not base.exists():
                continue
            for p in sorted(base.rglob("*")):
                if p.is_dir() or any(part in SKIP_DIR_NAMES for part in p.parts):
                    continue
                if p.suffix.lower() in TEXT_SUFFIXES:
                    targets.append(p)
        for f in SCAN_FILES:
            p = ROOT / f
            if p.exists():
                targets.append(p)

        violations = []
        for path in targets:
            rel = path.relative_to(ROOT).as_posix()
            text = path.read_text(encoding="utf-8", errors="replace")
            for idx, line in enumerate(text.splitlines(), start=1):
                for rx, desc in DENYLIST_PATTERNS:
                    if rx.search(line):
                        violations.append(f"{rel}:{idx} [{desc}] -> {line.strip()}")

        self.assertEqual(violations, [], "Single-game hardcodes found:\n" + "\n".join(violations))


if __name__ == "__main__":
    unittest.main()
