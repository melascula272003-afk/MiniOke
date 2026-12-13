"""Resumable pipeline state (JSON, keyed by source:track id)."""

from __future__ import annotations

import json
import threading
from pathlib import Path
from typing import Any


class PipelineState:
    def __init__(self, path: Path):
        self.path = path
        self._lock = threading.Lock()
        self._data: dict[str, Any] = {"completed": {}}
        if path.exists():
            try:
                self._data = json.loads(path.read_text(encoding="utf-8"))
            except json.JSONDecodeError:
                self._data = {"completed": {}}
            self._data.setdefault("completed", {})

    def is_done(self, key: str) -> bool:
        return key in self._data["completed"]

    def mark_done(self, key: str, payload: dict[str, Any]) -> None:
        with self._lock:
            self._data["completed"][key] = payload
            self.save()

    def save(self) -> None:
        self.path.parent.mkdir(parents=True, exist_ok=True)
        temp = self.path.with_suffix(".tmp")
        temp.write_text(json.dumps(self._data, indent=2), encoding="utf-8")
        temp.replace(self.path)

    def completed_count(self) -> int:
        return len(self._data["completed"])
