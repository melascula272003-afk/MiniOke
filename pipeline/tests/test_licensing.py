import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from minioke_pipeline.licensing import (  # noqa: E402
    classify_license,
    validate_candidate,
    validate_license,
)
from minioke_pipeline.models import LicenseInfo, TrackCandidate  # noqa: E402


def good_license() -> LicenseInfo:
    return LicenseInfo(
        license_type="CC BY 4.0",
        license_source="Jamendo",
        rights_holder="The Artist",
        proof_url="https://creativecommons.org/licenses/by/4.0/",
        license_id="LIC-1",
        attribution='"Song" by The Artist - CC BY 4.0',
        allows_commercial=True,
        allows_derivatives=True,
    )


def candidate(**overrides) -> TrackCandidate:
    values = {
        "source": "fake",
        "source_track_id": "1",
        "title": "Song",
        "artist": "The Artist",
        "audio_url": "https://example.com/song.mp3",
        "license": good_license(),
    }
    values.update(overrides)
    return TrackCandidate(**values)


class LicenseValidationTest(unittest.TestCase):
    def test_valid_cc_by_passes(self):
        self.assertEqual(validate_license(good_license()), [])

    def test_missing_required_fields_are_rejected(self):
        reasons = validate_license(LicenseInfo())
        self.assertIn("missing_license_type", reasons)
        self.assertIn("missing_license_source", reasons)
        self.assertIn("missing_rights_holder", reasons)
        self.assertIn("missing_proof_or_license_id", reasons)

    def test_noncommercial_and_noderiv_are_rejected(self):
        nc = LicenseInfo(
            license_type="CC BY-NC 4.0",
            license_source="FMA",
            rights_holder="X",
            proof_url="https://example.com",
            allows_commercial=False,
            allows_derivatives=True,
        )
        self.assertTrue(any("noncommercial" in r or "restricted" in r for r in validate_license(nc)))

        nd = LicenseInfo(
            license_type="CC BY-ND 4.0",
            license_source="FMA",
            rights_holder="X",
            proof_url="https://example.com",
            allows_commercial=True,
            allows_derivatives=False,
        )
        self.assertTrue(any("derivative" in r for r in validate_license(nd)))

    def test_unknown_and_all_rights_reserved_are_rejected(self):
        for label in ("unknown", "All rights reserved", "YouTube standard"):
            lic = LicenseInfo(
                license_type=label,
                license_source="x",
                rights_holder="y",
                license_id="z",
                allows_commercial=True,
                allows_derivatives=True,
            )
            self.assertTrue(validate_license(lic), label)

    def test_classify(self):
        self.assertEqual(classify_license("CC0 1.0"), (True, True))
        self.assertEqual(classify_license("CC BY-NC-ND 4.0"), (False, False))
        self.assertEqual(classify_license("CC BY-SA 4.0"), (True, True))
        self.assertEqual(classify_license(""), (False, False))

    def test_lyrics_require_rights_proof(self):
        track = candidate(lrc_path=Path("song.lrc"))
        self.assertIn("lyrics_without_rights_proof", validate_candidate(track))
        track = candidate(
            lrc_path=Path("song.lrc"), lyrics_license_proof="https://example.com"
        )
        self.assertNotIn("lyrics_without_rights_proof", validate_candidate(track))


if __name__ == "__main__":
    unittest.main()
