# Changelog

All notable changes to MiniOke. Format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [2.0.0] - 2026-12-13

V2 upgrade branch: `upgrade/v2`. See `docs/AUDIT.md` for the baseline and
`docs/UPGRADE_PLAN.md` for the roadmap.

### Added

- **Local data layer:** SQLite via drift with an FTS5 search index, a
  repository API, catalog/lyrics/assets/licenses/favorites/playlists/history/
  recordings/download-job/outbox tables, and atomic manifest delta sync.
- **Versioned catalog distribution:** `get_catalog_manifest(since)` RPC,
  catalog versioning/tombstones, and a `catalog-manifest` Edge Function.
- **Non-destructive server migration:** license-aware catalog and user sync
  tables; existing songs are preserved and marked `unverified`.
- **Legacy import:** one-time, idempotent SharedPreferences → SQLite import of
  favorites, custom songs, history and latency offset.
- **Licensed content pipeline** (`pipeline/`): `SourceAdapter` contract,
  Jamendo/local-folder/licensed-provider adapters, mandatory license gate,
  loudness normalisation, Demucs stems, AAC transcode, previews, SHA-256,
  resumable state, parallel batches and a JSON rejection report.
- **Richer lyric sync:** LRC metadata/offset tags, enhanced word timings,
  binary line lookup, word-level highlighting, lyric offset and font-size
  controls, and tempo control in the singing screen.
- **Reference vocal contour:** `PitchContour`/`ContourScorer` for real-melody
  scoring, plus pYIN contour extraction in the pipeline (best effort).
- **Offline downloads core:** resumable DB-backed download queue with HTTP
  Range resume, SHA-256 verification, retry backoff, Wi-Fi-only guard,
  progress events, storage usage and LRU eviction.
- **Quality tooling:** CI enforcement of generated-code freshness and
  formatting, a pre-commit hook, structured logging and crash-reporter hooks,
  characterization tests for local storage, observability, database
  migrations/search, LRC sync and downloads.
- Web SQLite wasm/worker assets for offline-first web.
- `AGENTS.md`, `docs/QA.md`, this changelog.

### Changed

- Upgraded direct dependencies; removed unused `riverpod_annotation`,
  `riverpod_generator` and `mockito`.
- Renamed the misleading `CertificatePinning` client to `AppHttpClient`
  (it never pinned certificates).
- `build_runner` commands no longer pass the removed
  `--delete-conflicting-outputs` flag.

### Fixed

- Regenerated stale Freezed output for `Rank` that broke `flutter analyze`,
  `flutter test` and `flutter build web` on a clean checkout.
- Formatting across the Dart codebase (23 files).
- Download queue no longer retries an exhausted job forever.

### Security

- Confirmed no secrets are committed; keystore and `key.properties` remain
  gitignored.
- Auth sessions now use platform secure storage (Keystore/Keychain/WebCrypto)
  with a one-time migration from SharedPreferences; secure-storage prefs are
  excluded from Android backup/transfer.
- Removed Supabase CLI temp files from git tracking.
- Direct dependencies checked against OSV: no known advisories at the
  audited versions.

### Known limitations

- Real audio key shift, mic monitoring/effects, voice recording/mixdown and
  guide-vocal playback are not implemented yet (need native DSP + a device).
- No licensed catalog is bundled; the existing 16 songs remain unverified
  placeholders and the YouTube path remains for user-initiated playback only.
- Server SQL migrations were reviewed but not executed here (no Docker or
  Supabase CLI in this environment).
- Cold start, memory, FPS and mic latency are unmeasured (no device/emulator).
