"""Audio processing helpers. External binaries are optional for dry runs."""

from __future__ import annotations

import hashlib
import json
import shutil
import subprocess
from pathlib import Path


class MissingToolError(RuntimeError):
    pass


def require_binary(name: str) -> str:
    path = shutil.which(name)
    if not path:
        raise MissingToolError(
            f"'{name}' was not found on PATH. Install it to process audio."
        )
    return path


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def _run(args: list[str]) -> None:
    result = subprocess.run(args, capture_output=True, text=True)
    if result.returncode != 0:
        raise RuntimeError(
            f"Command failed ({result.returncode}): {' '.join(args)}\n{result.stderr[-2000:]}"
        )


def probe_duration_ms(path: Path) -> int:
    ffprobe = require_binary("ffprobe")
    result = subprocess.run(
        [
            ffprobe,
            "-v",
            "error",
            "-show_entries",
            "format=duration",
            "-of",
            "json",
            str(path),
        ],
        capture_output=True,
        text=True,
        check=True,
    )
    data = json.loads(result.stdout or "{}")
    seconds = float(data.get("format", {}).get("duration") or 0)
    return int(seconds * 1000)


def normalize_loudness(source: Path, destination: Path) -> Path:
    """Normalizes to -14 LUFS (streaming target)."""
    ffmpeg = require_binary("ffmpeg")
    destination.parent.mkdir(parents=True, exist_ok=True)
    _run(
        [
            ffmpeg,
            "-y",
            "-i",
            str(source),
            "-af",
            "loudnorm=I=-14:TP=-1.5:LRA=11",
            "-ar",
            "44100",
            str(destination),
        ]
    )
    return destination


def separate_stems(source: Path, output_dir: Path) -> tuple[Path, Path]:
    """Runs Demucs. Returns (instrumental, guide_vocal)."""
    demucs = require_binary("demucs")
    output_dir.mkdir(parents=True, exist_ok=True)
    _run(
        [
            demucs,
            "--two-stems=vocals",
            "--out",
            str(output_dir),
            str(source),
        ]
    )
    matches = sorted(output_dir.rglob("vocals.wav"))
    if not matches:
        raise RuntimeError("Demucs produced no vocals stem")
    vocals = matches[0]
    instrumental = vocals.with_name("no_vocals.wav")
    if not instrumental.exists():
        raise RuntimeError("Demucs produced no instrumental stem")
    return instrumental, vocals


def transcode_aac(source: Path, destination: Path, bitrate: str = "160k") -> Path:
    ffmpeg = require_binary("ffmpeg")
    destination.parent.mkdir(parents=True, exist_ok=True)
    _run(
        [
            ffmpeg,
            "-y",
            "-i",
            str(source),
            "-vn",
            "-c:a",
            "aac",
            "-b:a",
            bitrate,
            "-movflags",
            "+faststart",
            str(destination),
        ]
    )
    return destination


def make_preview(source: Path, destination: Path, seconds: int = 30) -> Path:
    ffmpeg = require_binary("ffmpeg")
    destination.parent.mkdir(parents=True, exist_ok=True)
    _run(
        [
            ffmpeg,
            "-y",
            "-i",
            str(source),
            "-t",
            str(seconds),
            "-c:a",
            "aac",
            "-b:a",
            "128k",
            "-movflags",
            "+faststart",
            str(destination),
        ]
    )
    return destination
