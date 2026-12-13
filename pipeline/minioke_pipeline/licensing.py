"""License validation gate.

Non-negotiable rule: every track must have license_type, license_source,
rights_holder and a proof or license ID. Tracks under licenses that forbid
commercial use or derivatives are rejected by default.
"""

from __future__ import annotations

from .models import LicenseInfo, TrackCandidate

REQUIRED_FIELDS = ("license_type", "license_source", "rights_holder")

# Licenses we accept without further review.
_ALLOWED_MARKERS = (
    "cc0",
    "public domain",
    "cc by",
    "cc-by",
    "creative commons attribution",
    "attribution 4.0",
    "attribution-sharealike",
    "attribution 3.0",
    "royalty free",
    "royalty-free",
)

# Markers that always require explicit human approval.
_BLOCKED_MARKERS = (
    "noncommercial",
    "non-commercial",
    "nc",
    "noderiv",
    "no derivative",
    "nd",
    "all rights reserved",
    "youtube",
    "unknown",
)


def classify_license(license_type: str) -> tuple[bool, bool]:
    """Returns (allows_commercial, allows_derivatives) for a license label."""

    label = license_type.strip().lower()
    if not label:
        return (False, False)
    if any(marker in label for marker in ("cc0", "public domain")):
        return (True, True)
    allows_commercial = not any(
        marker in label
        for marker in ("noncommercial", "non-commercial", "nc", "all rights reserved")
    )
    allows_derivatives = not any(
        marker in label for marker in ("noderiv", "no derivative", "nd")
    )
    return (allows_commercial, allows_derivatives)


def validate_license(license: LicenseInfo) -> list[str]:
    """Returns human-readable rejection reasons (empty means accepted)."""

    reasons: list[str] = []
    for name in REQUIRED_FIELDS:
        if not getattr(license, name).strip():
            reasons.append(f"missing_{name}")
    if not license.proof_url.strip() and not license.license_id.strip():
        reasons.append("missing_proof_or_license_id")

    label = license.license_type.strip().lower()
    if label and not any(marker in label for marker in _ALLOWED_MARKERS):
        reasons.append(f"license_not_allowlisted:{license.license_type}")
    if any(marker in label for marker in _BLOCKED_MARKERS):
        reasons.append(f"license_restricted:{license.license_type}")
    if label and not license.allows_commercial:
        reasons.append("commercial_use_not_allowed")
    if label and not license.allows_derivatives:
        reasons.append("derivatives_not_allowed")
    return reasons


def validate_lyrics(track: TrackCandidate) -> list[str]:
    """Lyrics are only accepted with an explicit rights proof."""

    if track.lrc_path is None:
        return []
    reasons: list[str] = []
    if not track.lyrics_license_proof.strip():
        reasons.append("lyrics_without_rights_proof")
    if not track.license.license_source.strip():
        reasons.append("lyrics_without_license_source")
    return reasons


def validate_candidate(track: TrackCandidate) -> list[str]:
    reasons = validate_license(track.license)
    reasons.extend(validate_lyrics(track))
    if not track.title.strip():
        reasons.append("missing_title")
    if not track.artist.strip():
        reasons.append("missing_artist")
    if not track.audio_url.strip() and track.local_path is None:
        reasons.append("missing_audio")
    return reasons
