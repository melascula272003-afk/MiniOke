import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from minioke_pipeline.adapters.local_folder import LocalFolderAdapter  # noqa: E402
from minioke_pipeline.audio import sha256_file  # noqa: E402
from minioke_pipeline.lyrics import parse_lrc  # noqa: E402
from minioke_pipeline.models import LicenseInfo, TrackCandidate  # noqa: E402
from minioke_pipeline.pipeline import Pipeline, PipelineConfig  # noqa: E402


class FakeAdapter:
    name = "fake"

    def __init__(self, tracks):
        self.tracks = tracks

    def fetch_metadata(self, limit):
        yield from self.tracks[:limit]

    def fetch_audio(self, track, destination):
        raise AssertionError("dry runs must not fetch audio")

    def fetch_license(self, track):
        return track.license


def license_for(index: int) -> LicenseInfo:
    return LicenseInfo(
        license_type="CC BY 4.0",
        license_source="test",
        rights_holder=f"artist-{index}",
        proof_url=f"https://example.com/license/{index}",
        license_id=f"LIC-{index}",
        allows_commercial=True,
        allows_derivatives=True,
    )


def track(index: int, licensed: bool = True) -> TrackCandidate:
    return TrackCandidate(
        source="fake",
        source_track_id=str(index),
        title=f"Song {index}",
        artist=f"Artist {index}",
        audio_url=f"https://example.com/{index}.mp3",
        license=license_for(index) if licensed else LicenseInfo(),
    )


class PipelineDryRunTest(unittest.TestCase):
    def test_dry_run_of_20_tracks_reports_rejections(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            adapter = FakeAdapter([track(i, licensed=i % 4 != 0) for i in range(20)])
            report_path = root / "report.json"
            config = PipelineConfig(
                adapter=adapter,
                target=20,
                dry_run=True,
                report_path=report_path,
                state_path=root / "state.json",
                work_dir=root / "work",
                output_dir=root / "out",
                concurrency=1,
            )
            report = Pipeline(config).run()

            self.assertEqual(len(report.processed), 15)
            self.assertEqual(len(report.rejected), 5)
            self.assertTrue(report.processed[0].warnings == ["dry_run"])

            data = json.loads(report_path.read_text())
            self.assertEqual(data["summary"]["processed"], 15)
            self.assertEqual(data["summary"]["rejected"], 5)
            self.assertIn("missing_license_type", data["rejected"][0]["reasons"])

            # Dry runs must not be recorded as completed work.
            self.assertFalse(config.state_path.exists())

    def test_stops_at_target(self):
        with tempfile.TemporaryDirectory() as tmp:
            adapter = FakeAdapter([track(i) for i in range(20)])
            report = Pipeline(
                PipelineConfig(
                    adapter=adapter,
                    target=5,
                    dry_run=True,
                    report_path=Path(tmp) / "r.json",
                    state_path=Path(tmp) / "s.json",
                    work_dir=Path(tmp) / "w",
                    output_dir=Path(tmp) / "o",
                    concurrency=2,
                )
            ).run()
            self.assertEqual(len(report.processed), 5)


class LocalFolderAdapterTest(unittest.TestCase):
    def test_reads_sidecar_and_flags_missing_license(self):
        with tempfile.TemporaryDirectory() as tmp:
            folder = Path(tmp)
            (folder / "licensed.mp3").write_bytes(b"not real audio")
            (folder / "licensed.license.json").write_text(
                json.dumps(
                    {
                        "title": "Licensed",
                        "artist": "Owner",
                        "license": {
                            "license_type": "CC0 1.0",
                            "license_source": "self",
                            "rights_holder": "Owner",
                            "license_id": "OWN-1",
                            "allows_commercial": True,
                            "allows_derivatives": True,
                        },
                    }
                )
            )
            (folder / "unlicensed.mp3").write_bytes(b"not real audio")

            adapter = LocalFolderAdapter(folder)
            tracks = {t.source_track_id: t for t in adapter.fetch_metadata(10)}
            self.assertEqual(tracks["licensed"].license.license_type, "CC0 1.0")
            self.assertEqual(tracks["unlicensed"].license.license_type, "")

            report = Pipeline(
                PipelineConfig(
                    adapter=adapter,
                    target=10,
                    dry_run=True,
                    report_path=folder / "r.json",
                    state_path=folder / "s.json",
                    work_dir=folder / "w",
                    output_dir=folder / "o",
                    concurrency=1,
                )
            ).run()
            self.assertEqual(len(report.processed), 1)
            self.assertEqual(len(report.rejected), 1)
            self.assertIn("missing_license_type", report.rejected[0].reasons)


class HelpersTest(unittest.TestCase):
    def test_lrc_parsing(self):
        entries = parse_lrc("[00:01.50]Hello\n[00:05.00]World\n")
        self.assertEqual(entries[0], (1.5, "Hello"))
        self.assertEqual(entries[1], (5.0, "World"))
        with self.assertRaises(ValueError):
            parse_lrc("no timestamps here")

    def test_sha256(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "f.bin"
            path.write_bytes(b"abc")
            self.assertEqual(
                sha256_file(path),
                "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad",
            )


if __name__ == "__main__":
    unittest.main()
