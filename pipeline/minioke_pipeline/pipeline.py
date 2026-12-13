"""Pipeline orchestrator: validate -> fetch -> normalise -> stems -> encode ->
hash -> store -> sink, with resumable state and a rejection report."""

from __future__ import annotations

import json
import shutil
import time
from concurrent.futures import FIRST_COMPLETED, Future, ThreadPoolExecutor, wait
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any

from . import audio
from .adapters.base import SourceAdapter
from .licensing import validate_candidate
from .lyrics import load_lrc
from .models import ProcessedTrack, Rejection, TrackCandidate
from .sinks import CatalogSink
from .state import PipelineState
from .storage import StorageBackend


@dataclass
class PipelineConfig:
    adapter: SourceAdapter
    target: int = 1000
    dry_run: bool = False
    work_dir: Path = Path("pipeline/work")
    output_dir: Path = Path("pipeline/out")
    report_path: Path = Path("pipeline/report.json")
    state_path: Path = Path("pipeline/state.json")
    concurrency: int = 4
    keep_working: bool = False
    storage: StorageBackend | None = None
    sink: CatalogSink | None = None


@dataclass
class PipelineReport:
    source: str
    target: int
    dry_run: bool
    processed: list[ProcessedTrack] = field(default_factory=list)
    rejected: list[Rejection] = field(default_factory=list)
    skipped: int = 0
    started_at: float = field(default_factory=time.time)
    finished_at: float = 0.0

    def to_dict(self) -> dict[str, Any]:
        return {
            "source": self.source,
            "target": self.target,
            "dry_run": self.dry_run,
            "started_at": self.started_at,
            "finished_at": self.finished_at,
            "summary": {
                "processed": len(self.processed),
                "rejected": len(self.rejected),
                "skipped": self.skipped,
            },
            "processed": [p.to_dict() for p in self.processed],
            "rejected": [r.to_dict() for r in self.rejected],
        }

    def write(self, path: Path) -> None:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(
            json.dumps(self.to_dict(), indent=2, ensure_ascii=False),
            encoding="utf-8",
        )


class Pipeline:
    def __init__(self, config: PipelineConfig):
        self.config = config
        self.state = PipelineState(config.state_path)
        self.report = PipelineReport(
            source=config.adapter.name,
            target=config.target,
            dry_run=config.dry_run,
        )

    def run(self) -> PipelineReport:
        pool = ThreadPoolExecutor(max_workers=max(1, self.config.concurrency))
        pending: set[Future] = set()
        tracks = iter(self.config.adapter.fetch_metadata(self.config.target))
        exhausted = False

        try:
            while True:
                while (
                    len(pending) < max(1, self.config.concurrency)
                    and not exhausted
                    and len(self.report.processed) < self.config.target
                ):
                    try:
                        track = next(tracks)
                    except StopIteration:
                        exhausted = True
                        break
                    pending.add(pool.submit(self._process_one, track))

                if not pending:
                    break

                done, pending = wait(pending, return_when=FIRST_COMPLETED)
                for future in done:
                    self._collect(future)

                if exhausted and not pending:
                    break
                if len(self.report.processed) >= self.config.target:
                    break
        finally:
            pool.shutdown(wait=True, cancel_futures=True)
            self.report.finished_at = time.time()
            self.report.write(self.config.report_path)

        return self.report

    def _collect(self, future: Future) -> None:
        kind, payload = future.result()
        if kind == "processed":
            self.report.processed.append(payload)
        elif kind == "rejected":
            self.report.rejected.append(payload)
        elif kind == "skipped":
            self.report.skipped += 1

    def _process_one(self, track: TrackCandidate) -> tuple[str, Any]:
        if self.state.is_done(track.key):
            return ("skipped", track)

        reasons = validate_candidate(track)
        if reasons:
            return ("rejected", Rejection(track=track, reasons=reasons))

        if self.config.dry_run:
            return ("processed", ProcessedTrack(track=track, warnings=["dry_run"]))

        processed = self._process_audio(track)
        self.state.mark_done(
            track.key,
            {"checksum_sha256": processed.checksum_sha256, "title": track.title},
        )
        return ("processed", processed)

    def _process_audio(self, track: TrackCandidate) -> ProcessedTrack:
        work = self.config.work_dir / _safe_name(track.key)
        work.mkdir(parents=True, exist_ok=True)
        try:
            raw = self.config.adapter.fetch_audio(track, work / "source")
            normalized = audio.normalize_loudness(raw, work / "normalized.wav")
            instrumental, vocal = audio.separate_stems(normalized, work / "stems")

            asset_dir = self.config.output_dir / "assets" / _safe_name(track.key)
            instrumental_out = audio.transcode_aac(
                instrumental, asset_dir / "instrumental.m4a", "160k"
            )
            guide_out = audio.transcode_aac(vocal, asset_dir / "guide_vocal.m4a", "96k")
            preview_out = audio.make_preview(
                instrumental, asset_dir / "preview.m4a", 30
            )
            checksum = audio.sha256_file(instrumental_out)
            duration_ms = audio.probe_duration_ms(instrumental_out)

            warnings: list[str] = []
            contour_path: Path | None = None
            try:
                contour_path = audio.extract_pitch_contour(
                    vocal, asset_dir / "reference_contour.json"
                )
            except audio.MissingToolError:
                warnings.append("reference_contour_skipped (librosa not installed)")

            lyrics: str | None = None
            if track.lrc_path is not None:
                lyrics = load_lrc(track.lrc_path)

            if self.config.storage is not None:
                prefix = f"{_safe_name(track.key)}"
                self.config.storage.put(instrumental_out, f"{prefix}/instrumental.m4a")
                self.config.storage.put(guide_out, f"{prefix}/guide_vocal.m4a")
                self.config.storage.put(preview_out, f"{prefix}/preview.m4a")

            processed = ProcessedTrack(
                track=track,
                instrumental_path=instrumental_out,
                guide_vocal_path=guide_out,
                preview_path=preview_out,
                contour_path=contour_path,
                checksum_sha256=checksum,
                duration_ms=duration_ms,
                lyrics=lyrics,
                warnings=warnings,
            )
            if self.config.sink is not None:
                self.config.sink.record(processed)
            return processed
        finally:
            if not self.config.keep_working:
                shutil.rmtree(work, ignore_errors=True)


def _safe_name(value: str) -> str:
    return "".join(c if c.isalnum() or c in "-_." else "-" for c in value)[:120]
