# MiniOke Upgrade Plan (v2)

- **Companion document:** [AUDIT.md](AUDIT.md)
- **Created:** 2026-12-13
- **Branch:** `upgrade/v2`
- **Working rule:** each phase ends with build + tests + lint green, a commit,
  a short report, and a pause for your approval before the next phase.
- **No code changes happen until you approve the audit.**

## 0. Guiding principles

1. **Keep what works.** The YIN engine, MIDI/LRC parsers, score engine, Riverpod
   structure and Supabase schema are upgraded, not rewritten.
2. **Content is the bottleneck.** No amount of player polish matters without a
   licensed catalog. Every track must carry `license_type`, `license_source`,
   `rights_holder` and a proof/license ID, or it is rejected.
3. **Offline-first means a local database is the source of truth** for browsing,
   search, favorites, queue and downloads; the network is a sync channel.
4. **Risk isolation.** Native audio DSP, pitch shifting and waveform mixing are
   the highest-risk work. They are staged behind capability flags with a
   documented fallback, never a broken default.
5. **Measure, don't claim.** Device-dependent metrics (latency, FPS, memory,
   cold start) are acceptance gates, not assumptions.
6. **Small commits, one concern each**, with characterization tests before
   refactors.

## 1. Risk scale

| Level | Meaning | Handling |
| --- | --- | --- |
| **L** | Localised, easily reversible, well-covered | Normal review |
| **M** | Cross-cutting, migration or UX impact | Feature flag + tests |
| **H** | Native DSP, ML pipeline, external services, legal | Spike first, flag, fallback, manual QA |
| **XL** | Depends on an external agreement/credential/device | Plan around it; do not fake completion |

## 2. Phase overview

| Phase | Theme | Size | Risk | Blocked by |
| --- | --- | --- | --- | --- |
| 1 | Stabilize the build | S | L | - |
| 2 | Data layer & migration | L | M | Phase 1 |
| 3 | Content pipeline (1000+ songs) | XL | H/XL | Phase 2 + provider access |
| 4 | Karaoke player upgrade | L | M-H | Phase 2 |
| 5 | Mic, effects, recording, scoring | XL | H | Phase 4 + device |
| 6 | Offline & downloads | L | M | Phase 2, 3 |
| 7 | UX & design overhaul | L | M | Phase 2 |
| 8 | Import your own songs | M | M-H | Phase 2, 5 |
| 9 | Quality, security, performance | L | M | All above |
| 10 | Release | M | L | Phase 9 |

Recommended order is 1 → 2 → (3 in parallel with 4/6/7) → 5 → 8 → 9 → 10.
Phase 3's *dry run* can start once Phase 2's schema exists; its *full run* waits
on real content access.

## 3. Cross-cutting architecture decisions (defaults)

These are my proposed defaults. Each is documented so you can override at review.

### 3.1 Local database

- SQLite with **FTS5** via `drift` (typed queries + migrations) using
  `sqlite3_flutter_libs` on Android/iOS/desktop.
- Web: drift's WASM SQLite worker where FTS5 is available; otherwise an
  IndexedDB/in-memory fallback with the same repository interface. Web is
  documented as a reduced-capability target if FTS5 cannot be shipped.
- Reason: sqflite does not support web and was already dropped from the project;
  drift supports all targets with one schema and tested migrations.

### 3.2 Source of truth

- **Catalog** (songs, artists, genres, lyrics, assets, licenses) is distributed
  by a versioned manifest and mirrored locally.
- **User data** (favorites, playlists, history, recordings, download jobs,
  settings) is local-first and synced through an outbox when signed in.
- Supabase keeps the canonical server catalog and per-user sync tables; the app
  remains fully usable with no Supabase configuration (existing offline mode).

### 3.3 Catalog distribution

- `catalog_manifest` table with monotonically increasing `version`.
- `GET /catalog/manifest?since=<version>` returns changed entries + tombstones
  (Edge Function or static JSON on CDN, same payload contract).
- Assets are addressed by SHA-256 and fetched only when streamed/downloaded.
- Signed, expiring URLs for audio; public URLs only for covers/previews that are
  explicitly licensed for that use.

### 3.4 Audio pipeline

- Python 3.11+ CLI under `pipeline/`, `SourceAdapter` protocol with
  `fetch_metadata`, `fetch_audio`, `fetch_license`.
- ffmpeg for decode/encode/loudness; Demucs for stems; librosa/pYIN for the
  reference contour; SHA-256 for identity; JSON report for rejections.
- Instrumental AAC 128-192 kbps; guide vocal lower bitrate; 30 s preview;
  optional HLS packaging for adaptive streaming.
- Idempotent by content hash; resumable state file; bounded parallel workers.

### 3.5 Playback engines

- `just_audio` stays for the backing track; add `audio_service` (background,
  lock screen) and `audio_session` (focus, interruptions, Bluetooth).
- Tempo: `just_audio.setSpeed` (pitch-preserving).
- Key shift: native pitch parameter (ExoPlayer `PlaybackParameters` on Android,
  `AVAudioUnitTimePitch` on iOS, Web Audio on web) behind a capability flag.
  Fallback: transpose only the guide/reference notes (current behaviour) and say
  so in the UI.
- Guide vocal: second player kept in sync with the instrumental.
- Mic monitoring/effects: native audio graph (Oboe/AAudio on Android,
  AVAudioEngine on iOS, Web Audio on web). This is Phase 5's main risk.

### 3.6 Content policy defaults

- License allow-list: CC0/public domain, CC BY, CC BY-SA, and explicit
  royalty-free licenses that permit commercial use and derivative works.
- Reject (or require your written approval): CC BY-NC, CC BY-ND, unclear
  "free to use" claims, YouTube rips, anything without a proof URL/ID.
- Attribution is stored per track and rendered in a Credits screen.
- Existing 16 songs stay in place, marked `unverified`, until rights proof is
  supplied.

## 4. Phase details

### Phase 1 - Stabilize (S, risk L)

**Goal:** a clean checkout builds, analyzes and tests green.

- Run `build_runner`, commit regenerated Freezed/JSON output; add a CI check that
  generated files are current (`git diff --exit-code` after codegen).
- `dart format` all files; make CI formatting blocking.
- Upgrade the four outdated direct dependencies in small groups
  (http, supabase_flutter, build_runner, mockito), re-running tests each time.
- Remove dead packages (`riverpod_annotation`, `riverpod_generator`, `mockito`,
  `cupertino_icons`) after confirming no references; keep `riverpod` itself.
- Remove or wire the unused SVG assets; decide in Phase 7.
- Add characterization tests for `LocalStorageService` (favorites, history
  cap, backup round-trip, malformed entries) before touching it.
- Add structured logging (`logging` package or a thin logger) and crash
  reporting behind a `--dart-define` (Sentry/Crashlytics or a pluggable no-op).
- CI: analyze + test + web build + Android debug build in a PR job; keep deploy
  jobs on main only. Add a pre-commit hook (`dart format`, `flutter analyze`,
  fast tests) checked into `scripts/`.
- Triage the dirty git state: commit the Vercel config deliberately or ignore it;
  remove `supabase/.temp` from tracking; delete stale `tree.txt`.
- Fix the misleading `CertificatePinning` name or implement real pinning
  (decide in Phase 9; at minimum rename now).
- Move auth session storage to secure storage and exclude it from Android
  backup (small, high value; can be done here or Phase 9).

**Acceptance:** `flutter analyze` clean, 20+ tests pass, web build succeeds,
CI green on a PR, no behavior regressions.

### Phase 2 - Data layer & migration (L, risk M)

**Goal:** a local database that survives upgrades, plus a versioned server catalog.

**Target schema (local + mirrored server):**

```
artists(id, name, sort_name, created_at)
genres(id, name, slug)
songs(id, title, artist_id, album, language, bpm, key, duration_ms, difficulty,
      cover_url, is_featured, source, source_track_id, created_at, updated_at)
song_genres(song_id, genre_id)
lyrics(id, song_id, format, language, content, offset_ms, license_id,
       attribution, has_word_timing, updated_at)
audio_assets(id, song_id, kind /* instrumental|guide_vocal|preview|full */,
             storage_path, url, mime_type, bitrate, checksum_sha256, size_bytes,
             duration_ms, sample_rate, channels, is_downloadable, updated_at)
licenses(id, song_id, license_type, license_source, rights_holder,
         proof_url, license_id_external, attribution_text, allows_commercial,
         allows_derivatives, verified_at, status /* unverified|verified|rejected */)
favorites(song_id, created_at, updated_at, dirty)
playlists(id, name, cover_url, created_at, updated_at, server_id, dirty)
playlist_items(playlist_id, song_id, position, added_at)
history(id, song_id, mode, score, pitch_accuracy, timing_accuracy, played_at,
        duration_ms, dirty)
recordings(id, song_id, file_path, mime_type, duration_ms, created_at,
           server_id, dirty)
download_jobs(id, song_id, asset_id, state, bytes_total, bytes_done, attempts,
              next_retry_at, error, created_at, updated_at)
catalog_meta(key, value)          -- catalog_version, last_sync, schema_version
sync_outbox(id, entity, entity_id, op, payload, attempts, created_at)
settings(key, value)
```

**Work:**

- Non-destructive server migrations: add `artists`, `genres`, `song_genres`,
  `lyrics`, `audio_assets`, `licenses`, `catalog_versions`, user `favorites`,
  `playlists`, `playlist_items`; backfill artists/genres from the existing text
  columns; keep `songs.artist/genre` for one deprecation window.
- Mark all existing songs `unverified` with empty license rows (do not delete).
- Client migration chain: v0 (SharedPreferences JSON) → v1 (SQLite). Import
  favorites, custom songs, history (cap 50), latency offset and backup v1 JSON.
  Fixtures for the oldest backup format; a test upgrades each fixture and
  asserts data equality.
- FTS5 virtual table over title/artist/lyrics with triggers; repository search
  API with ranking and filters.
- Manifest sync client: version check, delta apply, tombstones, atomic
  transaction, conflict handling with local dirty rows.
- Repository interfaces so the UI never talks to drift directly.

**Acceptance:** migration tests pass; an old-format backup restored into v1 keeps
all favorites/playlists/history; offline search works over the seeded catalog;
manifest delta sync is idempotent and tested with a fake server.

### Phase 3 - Content pipeline, 1000+ songs (XL, risk H/XL)

**Goal:** a legal, reproducible, idempotent pipeline and 1000+ validated tracks.

- `pipeline/` Python package: CLI `ingest.py`, config via env, dry-run, target
  count, concurrency, resumable state, JSON report of rejected tracks + reasons.
- `SourceAdapter` protocol and dataclasses (`TrackCandidate`, `LicenseInfo`,
  `AudioResult`).
- Adapters: `JamendoAdapter` (CC catalog), `LocalFolderAdapter`, stub
  `LicensedProviderAdapter` (interface + config; no scraping).
- Validation gate: required license fields, allow-list check, attribution text,
  duplicate hash check, duration/format checks.
- Processing: loudness normalisation to -14 LUFS, Demucs stems, AAC transcode,
  SHA-256, preview clip, optional LRC only where rights allow, storage upload,
  DB insert with license row.
- Reports and metrics; failed tracks retriable; no partial DB rows.
- Dry run of 20 tracks is the Phase 3 gate. The 1000+ full run requires a real
  source, compute for Demucs and storage budget.

**Acceptance:** 20-track dry run passes with per-track attribution and rejection
report; then 1000+ tracks in the catalog with attribution stored for each.

**External blockers (XL):** provider credentials/agreement, GPU or long CPU time
for Demucs, storage/CDN budget, and your license policy decision.

### Phase 4 - Karaoke player upgrade (L, risk M-H)

- Extract a `KaraokeController` from `singing_page.dart`: media player, clock,
  lyric engine, queue, scoring tap, persistence. Unit-test it without widgets.
- Lyrics: active-line highlight (exists), optional word timing (partial
  `[mm:ss.xx]` word tags or enhanced LRC), countdown intro, font size, ±ms offset
  control persisted per song.
- Key shift -6..+6 (audio where the platform supports it, guide always), tempo
  0.7-1.3x, guide-vocal toggle + volume, A-B loop, mixer (music/mic/echo).
- Queue: add, reorder, remove, play next, shuffle, auto-advance; persisted.
- Background playback, lock-screen controls, audio focus/interruptions,
  Bluetooth routing, position resume after crash (DB).
- LRC parser: metadata tags, offset tag, multiple timestamps per line, word
  tags; fixtures and drift tests (<50 ms with a synthetic clock).
- Manual QA checklist in `docs/QA.md`.

**Acceptance:** parser/sync unit tests with drift < 50 ms; queue tests; manual
checklist on Android (and web where supported).

### Phase 5 - Mic, effects, recording, scoring (XL, risk H)

- Permission flow with rationale and settings link; headphone detection warning;
  low-latency monitoring (Oboe/AAudio, AVAudioEngine, Web Audio).
- Latency calibration screen (click → record → measured offset), replacing the
  slider-only card.
- Effects: reverb/echo/EQ presets (Studio, Hall, Bathroom, Dry); mixer gains.
- Record voice to file, mix with instrumental, export M4A/MP3, save and share.
- Scoring: reference f0 contour precomputed in the pipeline (pYIN on the vocal
  stem) stored per song; client compares pitch + timing; live meter; final
  breakdown. Synthetic-signal tests (perfect fifth, vibrato, silence, noise).
- Capability flags per platform; graceful fallback to practice mode.

**Acceptance:** recordings stay in sync; synthetic scoring tests pass; latency
measured on a real device.

### Phase 6 - Offline & downloads (L, risk M)

- Download manager: single/playlist/genre pack, queue, pause/resume, Wi-Fi-only,
  retry with backoff, checksum verification, notifications.
- Storage manager: usage by song/playlist, internal/SD choice, LRU auto-remove.
- Offline-first: browse, search, play downloaded songs, favorite and record
  offline; outbox sync with conflict resolution when back online.
- Delta catalog sync on launch and periodically.
- Airplane-mode integration test script.

**Acceptance:** airplane-mode script passes end to end (browse → download →
play → favorite → record → reconnect → sync).

### Phase 7 - UX & design overhaul (L, risk M)

- Keep Material 3; add light theme, responsive layouts, accessibility semantics,
  large-text and contrast checks.
- Split the 1,600-line home page into features; Home (trending, new, genres,
  continue singing, recommendations), Search (instant, filters, recent),
  Library, Downloads, Profile.
- Onboarding, empty/error/loading states, skeletons.
- Golden/widget tests per screen; before/after screenshots in `docs/screenshots/`.

**Acceptance:** per-screen widget/golden tests; no analyzer issues; accessibility
checklist.

### Phase 8 - Import your own songs (M, risk M-H)

- On-device center-channel cancellation by default (spectral mid/side), optional
  cloud Demucs only with explicit opt-in.
- Audio + LRC import, private app storage only, per-user scope, rights notice,
  delete-all option.
- Tests with synthetic stereo mixes.

**Acceptance:** import → reduce → sing → delete works offline; nothing leaves
the device by default.

### Phase 9 - Quality, security, performance (L, risk M)

- 80%+ coverage on core logic (defined exclusion list for generated/boilerplate);
  integration tests for the main flows.
- Performance targets: cold start < 2 s on a mid-range phone, 60 fps scrolling,
  no memory growth in a 1-hour playback test; compare to the Phase 0 baseline
  (which must be re-measured once a runnable build exists).
- Security: secure token storage + backup exclusion, signed expiring URLs,
  dependency audit in CI, input validation, CSP/headers, secret scan.
- Opt-in privacy-friendly analytics.

**Acceptance:** documented measurements vs targets; security checklist closed.

### Phase 10 - Release (M, risk L)

- Credits screen with attribution for every CC track.
- Privacy policy and terms templates updated for new data (downloads,
  recordings, analytics).
- App icon and splash from `assets/icons/app_icon.svg`, signed release build,
  versioning, changelog, store listing draft, README (setup, env vars, pipeline,
  adding a licensed provider).

**Acceptance:** signed artifact, store-ready listing, final QA sign-off.

## 5. Test strategy

| Layer | Tool | Target |
| --- | --- | --- |
| Pure logic (parsers, scoring, sync, manifest) | `flutter test` | 80%+ |
| Repositories / migrations | `flutter test` with in-memory SQLite | all migration fixtures |
| Widgets / screens | widget + golden tests | one per screen |
| Integration | `integration_test` on Android | main flows (sing, download, offline, import) |
| Pipeline | `pytest` | adapters, license gate, idempotency |
| Performance | DevTools + integration timings | documented thresholds |

## 6. External inputs needed

These cannot be invented by me and will block specific phases:

1. A licensed catalog provider API/agreement (Phase 3 full catalog).
2. CC source API credentials (Jamendo client ID) and a decision on
   commercial-use license policy.
3. A GPU or acceptable CPU budget for Demucs on 1000+ tracks.
4. Storage/CDN budget for audio.
5. An Android test device (or emulator image) for latency/audio QA, and a Mac
   for iOS verification.
6. Your sign-off on the existing 16 songs' rights (or a decision to keep them
   unverified in practice mode only).

## 7. Definition of done per phase

- Build, tests and lint run and pass (or documented exceptions with reasons).
- No regression in existing features; risky changes behind flags.
- Commit(s) on `upgrade/v2`, one concern each.
- A short report: what changed, how to run it, test results, known limitations.
- Wait for "next".
