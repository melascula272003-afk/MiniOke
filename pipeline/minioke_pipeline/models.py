"""Shared data models for the MiniOke content pipeline."""

from __future__ import annotations

from dataclasses import dataclass, field
from pathlib import Path
from typing import Any


@dataclass(frozen=True)
class LicenseInfo:
    """Rights metadata required for every track.

    A track is rejected unless license_type, license_source, rights_holder and
    a proof/license id are all present and the license allows this use.
    """

    license_type: str = ""
    license_source: str = ""
    rights_holder: str = ""
    proof_url: str = ""
    license_id: str = ""
    attribution: str = ""
    allows_commercial: bool = False
    allows_derivatives: bool = False

    def to_dict(self) -> dict[str, Any]:
        return {
            "license_type": self.license_type,
            "license_source": self.license_source,
            "rights_holder": self.rights_holder,
            "proof_url": self.proof_url,
            "license_id": self.license_id,
            "attribution": self.attribution,
            "allows_commercial": self.allows_commercial,
            "allows_derivatives": self.allows_derivatives,
        }


@dataclass
class TrackCandidate:
    """A track offered by a SourceAdapter before processing."""

    source: str
    source_track_id: str
    title: str
    artist: str
    audio_url: str = ""
    local_path: Path | None = None
    duration_seconds: float = 0.0
    genre: str = ""
    language: str = ""
    cover_url: str = ""
    bpm: int | None = None
    license: LicenseInfo = field(default_factory=LicenseInfo)
    lrc_path: Path | None = None
    lyrics_license_proof: str = ""
    extra: dict[str, Any] = field(default_factory=dict)

    @property
    def key(self) -> str:
        return f"{self.source}:{self.source_track_id}"


@dataclass
class Rejection:
    track: TrackCandidate
    reasons: list[str]

    def to_dict(self) -> dict[str, Any]:
        return {
            "source": self.track.source,
            "source_track_id": self.track.source_track_id,
            "title": self.track.title,
            "artist": self.track.artist,
            "reasons": self.reasons,
        }


@dataclass
class ProcessedTrack:
    track: TrackCandidate
    instrumental_path: Path | None = None
    guide_vocal_path: Path | None = None
    preview_path: Path | None = None
    contour_path: Path | None = None
    checksum_sha256: str = ""
    duration_ms: int = 0
    lyrics: str | None = None
    warnings: list[str] = field(default_factory=list)

    def to_dict(self) -> dict[str, Any]:
        return {
            "source": self.track.source,
            "source_track_id": self.track.source_track_id,
            "title": self.track.title,
            "artist": self.track.artist,
            "checksum_sha256": self.checksum_sha256,
            "duration_ms": self.duration_ms,
            "instrumental": str(self.instrumental_path or ""),
            "guide_vocal": str(self.guide_vocal_path or ""),
            "preview": str(self.preview_path or ""),
            "reference_contour": str(self.contour_path or ""),
            "has_lyrics": self.lyrics is not None,
            "license": self.track.license.to_dict(),
            "warnings": self.warnings,
        }
