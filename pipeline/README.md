# Content pipeline

Legal, reproducible ingestion of licensed karaoke content.

**Rules enforced here (non-negotiable):** every track must have
`license_type`, `license_source`, `rights_holder` and a proof URL or license ID.
Tracks whose license forbids commercial use or derivatives are rejected. Lyrics
are only ingested with an explicit rights proof. No adapter scrapes audio.

## Quick start (no audio tools needed)

```bash
# 20-track dry run from a folder of your own files (license sidecars required)
python pipeline/ingest.py --source local --folder "D:\Music\Licensed" --target 20 --dry-run
```

A file without `<name>.license.json` is listed and **rejected** with
`missing_license_type`, `missing_license_source`, ... - that is the point.

## Full processing

Requires `ffmpeg`/`ffprobe` on PATH and Demucs for stem separation:

```bash
pip install demucs
python pipeline/ingest.py --source local --folder "D:\Music\Licensed" --target 20
```

Outputs go to `pipeline/out/` by default; the JSON report is
`pipeline/report.json`, the resumable state is `pipeline/state.json`, and one
JSON line per accepted track is appended to `pipeline/out/catalog.jsonl`.

## Sources

| Adapter | Status | Notes |
| --- | --- | --- |
| `local` | ready | Sidecar `<name>.license.json` supplies rights metadata |
| `jamendo` | ready | Needs `JAMENDO_CLIENT_ID`; CC catalog only |
| `licensed` | stub | Needs a provider agreement, base URL and API key |

### License sidecar example

```json
{
  "title": "My Song",
  "artist": "Me",
  "genre": "OPM",
  "license": {
    "license_type": "CC BY 4.0",
    "license_source": "Jamendo",
    "rights_holder": "Me",
    "proof_url": "https://example.com/license/123",
    "license_id": "LIC-123",
    "attribution": "\"My Song\" by Me - CC BY 4.0",
    "allows_commercial": true,
    "allows_derivatives": true
  },
  "lyrics_license_proof": "https://example.com/lyrics-license"
}
```

## Processing steps

1. License + metadata validation (always, even in dry runs).
2. Download/copy audio.
3. Loudness normalisation to -14 LUFS.
4. Demucs stem separation (instrumental + guide vocal).
5. AAC transcode (instrumental 160k, guide 96k, 30 s preview).
6. SHA-256 identity hash, duration probe.
7. Reference vocal contour (pYIN via librosa) written as JSON for client
   scoring; skipped with a warning when librosa is not installed.
8. LRC validation (only with rights proof).
9. Upload to storage (local folder by default, Supabase with `--upload`).
10. Append to the catalog sink.

Processing is idempotent (content hash/state) and resumable; a rejected track is
reported with reasons and never half-written.

## Storage & upload

- Default: local `pipeline/out/`.
- `--upload`: Supabase Storage `song-audio` bucket using
  `SUPABASE_URL` + `SUPABASE_SERVICE_ROLE_KEY` (never ship that key in the app).

## Tests

```bash
python -m unittest discover -s pipeline/tests -v
```
