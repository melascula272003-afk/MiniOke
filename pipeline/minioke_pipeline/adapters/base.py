"""Pluggable content sources. No adapter may scrape unlicensed audio."""

from __future__ import annotations

from pathlib import Path
from typing import Iterator, Protocol

from ..models import LicenseInfo, TrackCandidate


class SourceAdapter(Protocol):
    """Contract every content source must implement."""

    name: str

    def fetch_metadata(self, limit: int) -> Iterator[TrackCandidate]:
        """Yields candidates with license metadata attached."""
        ...

    def fetch_audio(self, track: TrackCandidate, destination: Path) -> Path:
        """Downloads/copies the source audio to destination."""
        ...

    def fetch_license(self, track: TrackCandidate) -> LicenseInfo:
        """Returns the authoritative license for a track."""
        ...
