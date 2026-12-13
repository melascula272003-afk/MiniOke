"""Adapter for a folder of user-owned audio files.

Each audio file needs a sidecar `<name>.license.json` with the rights fields.
A file without a license sidecar is still listed, but the pipeline rejects it -
that is intentional.
"""

from __future__ import annotations

import json
import shutil
from pathlib import Path
from typing import Iterator

from ..models import LicenseInfo, TrackCandidate
from .base import SourceAdapter

_AUDIO_EXTENSIONS = {".mp3", ".wav", ".flac", ".m4a", ".aac", ".ogg", ".opus"}


class LocalFolderAdapter(SourceAdapter):
    name = "local"

    def __init__(self, folder: str | Path):
        self.folder = Path(folder)
        if not self.folder.is_dir():
            raise NotADirectoryError(f"Local source folder not found: {self.folder}")

    def fetch_metadata(self, limit: int) -> Iterator[TrackCandidate]:
        count = 0
        for path in sorted(self.folder.rglob("*")):
            if count >= limit:
                return
            if not path.is_file() or path.suffix.lower() not in _AUDIO_EXTENSIONS:
                continue
            sidecar = path.with_suffix(".license.json")
            metadata: dict = {}
            if sidecar.exists():
                metadata = json.loads(sidecar.read_text(encoding="utf-8"))
            lyric_path = path.with_suffix(".lrc")
            license_data = metadata.get("license") or {}
            yield TrackCandidate(
                source=self.name,
                source_track_id=path.stem,
                title=str(metadata.get("title") or path.stem),
                artist=str(metadata.get("artist") or "Unknown artist"),
                local_path=path,
                duration_seconds=float(metadata.get("duration_seconds") or 0),
                genre=str(metadata.get("genre") or ""),
                language=str(metadata.get("language") or ""),
                bpm=metadata.get("bpm"),
                license=LicenseInfo(
                    license_type=str(license_data.get("license_type") or ""),
                    license_source=str(license_data.get("license_source") or ""),
                    rights_holder=str(license_data.get("rights_holder") or ""),
                    proof_url=str(license_data.get("proof_url") or ""),
                    license_id=str(license_data.get("license_id") or ""),
                    attribution=str(license_data.get("attribution") or ""),
                    allows_commercial=bool(
                        license_data.get("allows_commercial", False)
                    ),
                    allows_derivatives=bool(
                        license_data.get("allows_derivatives", False)
                    ),
                ),
                lrc_path=lyric_path if lyric_path.exists() else None,
                lyrics_license_proof=str(
                    metadata.get("lyrics_license_proof") or ""
                ),
            )
            count += 1

    def fetch_audio(self, track: TrackCandidate, destination: Path) -> Path:
        if track.local_path is None:
            raise ValueError("Local track has no path")
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(track.local_path, destination)
        return destination

    def fetch_license(self, track: TrackCandidate) -> LicenseInfo:
        return track.license
