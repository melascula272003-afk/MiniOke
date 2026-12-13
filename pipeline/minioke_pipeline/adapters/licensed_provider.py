"""Stub for a future licensed catalog provider.

This is intentionally a stub: a real integration needs a commercial agreement,
credentials and API documentation from the provider. It never scrapes.
"""

from __future__ import annotations

import os
from pathlib import Path
from typing import Iterator

from ..models import LicenseInfo, TrackCandidate
from .base import SourceAdapter


class AdapterNotConfigured(RuntimeError):
    pass


class LicensedProviderAdapter(SourceAdapter):
    name = "licensed"

    def __init__(self, base_url: str | None = None, api_key: str | None = None):
        self.base_url = base_url or os.environ.get("MINIOKE_PROVIDER_BASE_URL", "")
        self.api_key = api_key or os.environ.get("MINIOKE_PROVIDER_API_KEY", "")

    def _require_config(self) -> None:
        if not self.base_url or not self.api_key:
            raise AdapterNotConfigured(
                "Licensed provider is not configured. Set "
                "MINIOKE_PROVIDER_BASE_URL and MINIOKE_PROVIDER_API_KEY and "
                "implement the provider's API contract."
            )

    def fetch_metadata(self, limit: int) -> Iterator[TrackCandidate]:
        self._require_config()
        raise NotImplementedError(
            "Implement the licensed provider API mapping in this adapter."
        )

    def fetch_audio(self, track: TrackCandidate, destination: Path) -> Path:
        self._require_config()
        raise NotImplementedError

    def fetch_license(self, track: TrackCandidate) -> LicenseInfo:
        self._require_config()
        raise NotImplementedError
