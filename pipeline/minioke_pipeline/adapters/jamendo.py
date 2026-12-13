"""Jamendo adapter (CC-licensed catalog).

Requires a Jamendo client id: https://devportal.jamendo.com/
API docs: https://developer.jamendo.com/v3.0
"""

from __future__ import annotations

import json
import os
import urllib.parse
import urllib.request
from pathlib import Path
from typing import Iterator

from ..models import LicenseInfo, TrackCandidate
from .base import SourceAdapter

_API = "https://api.jamendo.com/v3.0/tracks/"


def _license_from_url(url: str) -> str:
    lowered = (url or "").lower()
    if "publicdomain/zero" in lowered or "/zero/" in lowered:
        return "CC0 1.0"
    if "licenses/by-sa" in lowered:
        return "CC BY-SA 4.0"
    if "licenses/by" in lowered:
        return "CC BY 4.0"
    if "licenses/" in lowered:
        return "Creative Commons (unrecognized)"
    return "unknown"


class JamendoAdapter(SourceAdapter):
    name = "jamendo"

    def __init__(self, client_id: str | None = None, timeout: int = 30):
        self.client_id = client_id or os.environ.get("JAMENDO_CLIENT_ID", "")
        self.timeout = timeout
        if not self.client_id:
            raise RuntimeError(
                "JAMENDO_CLIENT_ID is not set. Create an app at devportal.jamendo.com."
            )

    def fetch_metadata(self, limit: int) -> Iterator[TrackCandidate]:
        page_size = min(200, max(1, limit))
        offset = 0
        yielded = 0
        while yielded < limit:
            params = {
                "client_id": self.client_id,
                "format": "json",
                "limit": page_size,
                "offset": offset,
                "audioformat": "mp32",
                "include": "licenses musicinfo",
                "order": "popularity_total",
            }
            url = f"{_API}?{urllib.parse.urlencode(params)}"
            with urllib.request.urlopen(url, timeout=self.timeout) as response:
                payload = json.load(response)
            results = payload.get("results") or []
            if not results:
                return
            for item in results:
                if yielded >= limit:
                    return
                yield self._to_candidate(item)
                yielded += 1
            offset += page_size

    def _to_candidate(self, item: dict) -> TrackCandidate:
        license_url = str(item.get("license_ccurl") or "")
        license_type = _license_from_url(license_url)
        musicinfo = item.get("musicinfo") or {}
        tags = musicinfo.get("tags") or {}
        genres = tags.get("genres") or []
        artist = str(item.get("artist_name") or "")
        title = str(item.get("name") or "")
        return TrackCandidate(
            source=self.name,
            source_track_id=str(item.get("id") or ""),
            title=title,
            artist=artist,
            audio_url=str(item.get("audio") or ""),
            duration_seconds=float(item.get("duration") or 0),
            genre=str(genres[0]) if genres else "",
            language=str(item.get("lang") or ""),
            cover_url=str(item.get("image") or ""),
            bpm=int(tags["bpm"]) if str(tags.get("bpm") or "").isdigit() else None,
            license=LicenseInfo(
                license_type=license_type,
                license_source="Jamendo",
                rights_holder=artist,
                proof_url=license_url,
                license_id=f"jamendo:track:{item.get('id')}",
                attribution=f'"{title}" by {artist} (Jamendo) - {license_type}',
                allows_commercial="by" in license_type.lower()
                or "cc0" in license_type.lower(),
                allows_derivatives="nd" not in license_type.lower(),
            ),
            extra={"share_url": item.get("shareurl") or ""},
        )

    def fetch_audio(self, track: TrackCandidate, destination: Path) -> Path:
        if not track.audio_url:
            raise ValueError(f"Jamendo track {track.source_track_id} has no audio URL")
        destination.parent.mkdir(parents=True, exist_ok=True)
        urllib.request.urlretrieve(track.audio_url, destination)
        return destination

    def fetch_license(self, track: TrackCandidate) -> LicenseInfo:
        return track.license
