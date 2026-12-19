"""Reflow PS1 fixed-width dialogue and scrolling messages for native Godot 4 rendering."""

from __future__ import annotations

import re
from typing import List, Optional, Tuple

_NON_SPEAKER_TAIL_WORDS = frozenset({
    "the", "a", "an", "to", "of", "in", "for", "with", "at", "by", "on", "as",
    "is", "are", "was", "were", "called", "says", "said", "found", "hint",
    "follows", "following",
})
_SPEAKER_NAME_RE = re.compile(r"^[A-Za-z0-9][A-Za-z0-9 .'\-#]*$")
_TRAIL_HYPHEN_RE = re.compile(r"[A-Za-z]-$")
_LOWER_START_RE = re.compile(r"^[a-z]")
_MULTI_SPACE_RE = re.compile(r" {2,}")
_DIVIDER_RE = re.compile(r"^[\-\=\*\.\!\?\s]+$")
_DIAGRAM_GAP_RE = re.compile(r"\S {3,}\S")
_TERMINAL_PUNCT = (".", "!", "?", '"', "\u201d", "'", "-", ":")


def is_speaker_header(line: str) -> bool:
    """Return True if `line` is a standalone `Speaker:` header line."""
    s = line.strip()
    if not s.endswith(":"):
        return False
    name = s[:-1].strip()
    if not name or len(name) > 22 or ":" in name:
        return False
    if not _SPEAKER_NAME_RE.match(name):
        return False
    words = name.split()
    if not (1 <= len(words) <= 3):
        return False
    if words[-1].lower() in _NON_SPEAKER_TAIL_WORDS:
        return False
    return True


def _dehyphenate_and_join(prev: str, nxt: str) -> str:
    """Join `nxt` onto `prev`, stripping line-wrap hyphens between letters."""
    prev_r = prev.rstrip()
    nxt_s = nxt.strip()
    if not prev_r:
        return nxt_s
    if not nxt_s:
        return prev_r
    if _TRAIL_HYPHEN_RE.search(prev_r) and _LOWER_START_RE.match(nxt_s):
        return prev_r[:-1] + nxt_s
    return prev_r + " " + nxt_s


def _leading_spaces(raw: str) -> int:
    return len(raw) - len(raw.lstrip(" "))


def _normalize_prose(text: str) -> str:
    return _MULTI_SPACE_RE.sub(" ", text.strip())


def _format_body_paragraphs(body_lines: List[str]) -> List[str]:
    paragraphs: List[str] = []
    cur = ""
    for raw in body_lines:
        stripped = raw.strip()
        if not stripped:
            if cur:
                paragraphs.append("  " + _normalize_prose(cur))
                cur = ""
            continue
        lead = _leading_spaces(raw)
        if cur and lead >= 2 and cur.rstrip().endswith(_TERMINAL_PUNCT):
            paragraphs.append("  " + _normalize_prose(cur))
            cur = stripped
        else:
            cur = _dehyphenate_and_join(cur, stripped) if cur else stripped
    if cur:
        paragraphs.append("  " + _normalize_prose(cur))
    return paragraphs


def format_dialogue_windows(lines: List[str]) -> List[str]:
    """Reflow Style 0 PSX dialogue lines into clean per-speaker Godot windows.

    - Each `Speaker:` header starts a new dialogue window with `Speaker:` on line 1.
    - First word of each paragraph is indented (`"  "`).
    - Line-wrap hyphens across lines are removed for natural Godot wrapping.
    """
    if not lines:
        return [""]

    sections: List[Tuple[Optional[str], List[str]]] = []
    cur_speaker: Optional[str] = None
    cur_body: List[str] = []

    for idx, raw in enumerate(lines):
        has_more_text = any(ln.strip() for ln in lines[idx + 1 :])
        if is_speaker_header(raw) and has_more_text:
            if cur_speaker is not None or any(ln.strip() for ln in cur_body):
                sections.append((cur_speaker, cur_body))
            cur_speaker = raw.strip()
            cur_body = []
        else:
            cur_body.append(raw)

    if cur_speaker is not None or any(ln.strip() for ln in cur_body):
        sections.append((cur_speaker, cur_body))

    windows: List[str] = []
    for speaker, body in sections:
        paras = _format_body_paragraphs(body)
        if speaker and paras:
            windows.append(speaker + "\n" + "\n".join(paras))
        elif speaker:
            windows.append(speaker)
        elif paras:
            windows.append("\n".join(paras))

    return windows or [""]


def _is_standalone_scroll_line(stripped: str) -> bool:
    if _DIVIDER_RE.match(stripped):
        return True
    if len(stripped) <= 36 and (stripped.endswith(" -") or stripped.endswith(":")):
        return True
    if len(stripped) <= 32 and stripped.startswith("- "):
        return True
    if (
        len(stripped) <= 24
        and stripped.upper() == stripped
        and any(c.isalpha() for c in stripped)
        and not stripped.endswith((",", ";", "..."))
    ):
        return True
    return False


def format_scrolling_text(lines: List[str]) -> str:
    """Reflow Style 3 PSX scrolling message lines into clean paragraphs."""
    if not lines:
        return ""

    out: List[str] = []
    cur = ""

    def flush_para() -> None:
        nonlocal cur
        if cur:
            out.append("  " + _normalize_prose(cur))
            cur = ""

    for idx, raw in enumerate(lines):
        stripped = raw.strip()
        if not stripped:
            flush_para()
            if out and out[-1] != "":
                out.append("")
            continue
        if (
            cur
            and not cur.lstrip().startswith(("'", '"', "\u201c"))
            and not cur.rstrip().endswith(_TERMINAL_PUNCT)
            and stripped.endswith(":")
            and not _DIVIDER_RE.match(stripped)
            and (idx + 1 >= len(lines) or not lines[idx + 1].strip())
        ):
            combined = _normalize_prose(_dehyphenate_and_join(cur, stripped))
            if len(combined) <= 44:
                cur = ""
                out.append(combined)
                continue
        lead = _leading_spaces(raw)
        is_indented_colon_para_start = (
            stripped.endswith(":")
            and lead >= 2
            and idx + 1 < len(lines)
            and bool(lines[idx + 1].strip())
            and _leading_spaces(lines[idx + 1]) < 2
        )
        is_wrapped_dash_cont = (
            stripped.startswith("- ")
            and not stripped.endswith(" -")
            and (
                (bool(cur) and not cur.rstrip().endswith(_TERMINAL_PUNCT))
                or (
                    idx + 1 < len(lines)
                    and bool(lines[idx + 1].strip())
                    and _leading_spaces(lines[idx + 1]) < 2
                )
            )
        )
        if _is_standalone_scroll_line(stripped) and not is_indented_colon_para_start and not is_wrapped_dash_cont:
            flush_para()
            out.append(_normalize_prose(stripped))
            continue
        if cur and lead >= 2 and cur.rstrip().endswith(_TERMINAL_PUNCT[:-2]):
            flush_para()
            cur = stripped
        else:
            cur = _dehyphenate_and_join(cur, stripped) if cur else stripped

    flush_para()
    while out and out[-1] == "":
        out.pop()
    return "\n".join(out)


def format_banner_text(lines: List[str]) -> str:
    """Reflow Style 4 (Message 2) lines using the same heading/paragraph rules as Style 3."""
    if not lines:
        return ""

    start = 0
    while start < len(lines) and not lines[start].strip():
        start += 1
    end = len(lines)
    while end > start and not lines[end - 1].strip():
        end -= 1
    trimmed = lines[start:end]
    if not trimmed:
        return ""

    if any(_DIAGRAM_GAP_RE.search(ln.strip()) for ln in trimmed):
        return "\n".join(ln.strip() for ln in trimmed)

    if len(trimmed) == 1:
        s = _normalize_prose(trimmed[0])
        is_single_sentence = s.endswith(".") and not s.endswith("...")
        if len(s) <= 44 and not s.startswith(("'", '"', "\u201c")) and not is_single_sentence:
            return s
        return "  " + s

    return format_scrolling_text(trimmed)
