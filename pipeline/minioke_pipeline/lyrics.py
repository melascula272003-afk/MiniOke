"""LRC validation. Lyrics are only ingested when rights are proven."""

from __future__ import annotations

import re
from pathlib import Path

_TIMESTAMP = re.compile(r"\[(\d{1,3}):(\d{2})(?:\.(\d{1,3}))?\]")


def parse_lrc(text: str) -> list[tuple[float, str]]:
    """Returns (seconds, text) entries in file order. Raises on invalid input."""
    entries: list[tuple[float, str]] = []
    for line in text.splitlines():
        matches = list(_TIMESTAMP.finditer(line))
        if not matches:
            continue
        lyric = _TIMESTAMP.sub("", line).strip()
        if not lyric:
            continue
        for match in matches:
            minutes = int(match.group(1))
            seconds = int(match.group(2))
            fraction = match.group(3) or "0"
            millis = int(fraction.ljust(3, "0")[:3])
            entries.append((minutes * 60 + seconds + millis / 1000, lyric))
    if not entries:
        raise ValueError("LRC contains no timestamped lyric lines")
    return entries


def load_lrc(path: Path) -> str:
    text = path.read_text(encoding="utf-8-sig")
    parse_lrc(text)  # validate
    return text
