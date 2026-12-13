"""Catalog sinks: where processed tracks are recorded after storage."""

from __future__ import annotations

import json
import threading
from pathlib import Path
from typing import Protocol

from .models import ProcessedTrack


class CatalogSink(Protocol):
    def record(self, track: ProcessedTrack) -> None: ...


class JsonlSink:
    """Appends one JSON object per track (easy to inspect and replay)."""

    def __init__(self, path: str | Path):
        self.path = Path(path)
        self.path.parent.mkdir(parents=True, exist_ok=True)
        self._lock = threading.Lock()

    def record(self, track: ProcessedTrack) -> None:
        with self._lock:
            with self.path.open("a", encoding="utf-8") as handle:
                handle.write(json.dumps(track.to_dict(), ensure_ascii=False) + "\n")


class SupabaseCatalogSink:
    """Placeholder for writing catalog rows through Supabase.

    Implement once the service-role credentials and the final server schema are
    confirmed; the local JsonlSink keeps the pipeline runnable meanwhile.
    """

    def __init__(self, *_: object, **__: object):
        raise NotImplementedError(
            "SupabaseCatalogSink is not implemented yet. Use JsonlSink or wire "
            "the catalog rows through the Supabase REST API."
        )

    def record(self, track: ProcessedTrack) -> None:  # pragma: no cover
        raise NotImplementedError
