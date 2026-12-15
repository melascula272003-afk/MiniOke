# MiniOke Phase 0 Audit

> **Historical snapshot (Phase 0).** This audit predates the v2 upgrade work.
> Several findings are already fixed; see `CHANGELOG.md` and `docs/UPGRADE_PLAN.md`.

- **Date:** 2026-12-13
- **Repo:** `D:\MiniOke` (origin `https://github.com/melascula272003-afk/MiniOke.git`)
- **Baseline commit:** `f7b99cd` on local `master` (tracks `origin/main`)
- **Audit branch:** `upgrade/v2` (created from `master`; `main`/`master` untouched)
- **Environment:** Windows 11, Flutter 3.47.9 stable, Dart 3.13.7, Java 21, Android SDK 36.
  No Android device/emulator is attached; iOS builds require macOS.

This audit made **no source changes**. `flutter pub get` was run to resolve
dependencies; it rewrote `pubspec.lock` for this Flutter version, so that file is
restored before the audit is handed over.

---

## 1. Executive summary

MiniOke is a Flutter karaoke/pitch-training app backed by Supabase. It has good
technical bones: a working YIN pitch engine (native Kotlin/Swift and pure Dart),
MIDI and LRC parsers, a scoring engine, Riverpod state management, a real
Postgres schema for multiplayer/ranks, and CI workflows.

It is **not currently buildable from a clean checkout**, has **no licensed audio
at all**, and every one of its **16 catalog songs lacks license metadata**. The
karaoke backing comes from embedded YouTube videos or ad-hoc audio URLs; the
"offline-first" claim covers only 16 metadata-only songs plus SharedPreferences.

Baseline results: `flutter analyze` → 1 error; `flutter test` → 3 of 4 test files
fail to compile (4 tests pass); `flutter build web --release` → compile failure.
Root cause for all three is stale checked-in Freezed output for `Rank`.

The upgrade goal (1000+ licensed instrumental tracks, synced lyrics, key/tempo,
mic effects, recording, scoring, downloads, offline-first) is a multi-phase
rebuild of the content, data, player, audio and UX layers. The roadmap is in
[UPGRADE_PLAN.md](UPGRADE_PLAN.md).

---

## 2. Stack

| Layer | Technology | Version / notes |
| --- | --- | --- |
| Language | Dart | 3.13.7 installed; `pubspec.yaml` requires `^3.8.0` |
| Framework | Flutter (Material 3) | 3.47.9 stable |
| State management | flutter_riverpod + Notifier/AsyncNotifier | 3.5.0 |
| Models | Freezed + json_serializable | Freezed 3.1, json_annotation 4.12; snake_case JSON via `build.yaml` |
| Audio playback | just_audio | 0.10.6 |
| Backing video | youtube_player_iframe | 6.0.4 |
| Microphone capture | record (PCM stream) | 7.2.0 |
| Native pitch | Kotlin `YinPitchDetector`/`AudioRecordPlugin`, Swift `YinPitchDetector`/`AudioRecordingManager` | custom YIN implementations |
| Local storage | shared_preferences | 2.5.6 - **no local database** |
| Backend | Supabase: Postgres, Auth, Realtime, Storage, Edge Functions | 13 SQL migrations, 3 TypeScript functions |
| Web hosting | GitHub Pages and Vercel | two workflows |
| CI | GitHub Actions | `.github/workflows/ci.yml`, `maintenance_cron.yml`, `deploy-vercel.yml` |
| Android | Gradle 9.3.1, AGP 9.1.0, Kotlin 2.4.0, minSdk 24, target/compile 36 | Java 17 source/target |
| iOS | Xcode project, deployment target 15.0 | Swift audio code |
| Web | Flutter web | no CSP/headers on GitHub Pages |

---

## 3. Architecture

### 3.1 Folder map

| Path | Purpose |
| --- | --- |
| `lib/main.dart` | Entry point; initialises Supabase (optional), defines `MaterialApp` + room deep links |
| `lib/pages/` | 10 screens: Home (4 tabs), Song preview, Singing, Results, Casual rooms, Competitive rooms, Room lobby, Rank, Auth, Vocal warm-up |
| `lib/providers/` | Riverpod providers: auth, songs/filter, user/rank/leaderboard, rooms, matches, audio engine, local storage |
| `lib/services/` | `SupabaseService` (all backend access), `LocalStorageService` (prefs), YIN detector, MIDI/LRC parsers, score engine, reference-note generator |
| `lib/models/` | Freezed models: `Song`, `Room`, `Match`, `Rank`, `UserProfile`, `LeaderboardEntry`; POJOs for pitch/timing/MIDI notes |
| `lib/widgets/common/` | Lyrics renderer, pitch visualizer, song/rank/leaderboard widgets, shimmer |
| `lib/theme/` | Dark Material 3 theme + colors |
| `lib/utils/` | HTTP client factory (misnamed "certificate pinning") |
| `lib/data/sample_songs.dart` | Hard-coded 16-song catalog + 6 plain lyric sets + 2 LRC sets |
| `lib/youtube_karaoke.dart` | YouTube search/player/library screen |
| `android/`, `ios/` | Platform projects incl. native audio recording/pitch code |
| `supabase/` | Migrations, Edge Functions, setup docs |
| `test/` | 4 test files, 20 tests total |
| `web/`, `docs/`, `scripts/` | Web shell, privacy/terms docs, deployment scripts |

Hand-written Dart: **48 files / ~14,184 lines**. Checked-in generated Dart:
**12 files / ~4,832 lines**. `home_page.dart` alone is **~1,600 lines / 54 KB**.

### 3.2 Screens and navigation

- `HomePage` with bottom nav: **Discover**, **Karaoke** (YouTube), **Rank**, **Profile**.
- Discover → song cards → `SongPreviewPage` → `SingingPage` (solo) or room creation
  (`CasualPage` / `CompetitivePage` → `RoomLobbyPage` → `SingingPage`).
- `SingingPage` → `ResultsPage` ("Sing again" / "Back to home").
- `RankPage`: rank summary, global/region/friends leaderboard, tier list, local history.
- `AuthPage`: email/password + OAuth (Supabase).
- `VocalWarmupPage`: pitch trainer.
- Deep link `minioke://room/CODE` handled in `main.dart`.

### 3.3 How data flows today

- **Catalog:** `SupabaseService.getSongs()` queries Postgres `songs` when
  configured; otherwise filters the const `sampleSongs` list. Both paths are
  capped by `limit`/`offset`; the Supabase path has a bounded 30-entry, 30-second
  in-memory cache.
- **Lyrics:** hard-coded maps in `sample_songs.dart`, keyed by song ID. No lyrics
  table, no lyrics API, no word-level timing. `LrcParser` parses `[mm:ss.xx]`
  lines; `LrcParser.fromPlainLines` spaces plain lines evenly.
- **Backing audio:** `SingingPage` extracts a YouTube video ID from `coverUrl`
  (or a custom URL) and embeds a YouTube player, or plays `coverUrl` /
  `backingAudioUrl` with `just_audio` if it is a direct audio URL. There are **no
  audio files** in the repo or storage buckets for songs.
- **Pitch capture:** native Android/iOS audio plugin or `record` PCM stream on
  web/desktop → `AudioEngine` broadcast stream → `PitchVisualizer` / scoring.
  Timestamps are normalised to seconds.
- **Scoring:** `ScoreEngine` compares pitch frames against reference notes.
  Reference notes come from an optional MIDI file or are **synthesised** by
  `ReferenceNoteGenerator` from key/BPM/genre heuristics (a sine-like melody,
  not the song's actual vocal line).
- **Local state:** favorites, sing history (max 50), custom songbook, mic latency
  offset and JSON backup are stored as JSON in SharedPreferences.
- **Online state:** Supabase Auth session; profiles/ranks/rooms/matches/scores/
  leaderboards in Postgres; Realtime streams for rooms/participants/matches.

### 3.4 Backend schema (Supabase migrations)

13 migrations create: `songs`, `profiles`, `ranks`, `seasons`, `rooms`,
`room_participants`, `matches`, `scores`, `casual_scores`, `leaderboards`,
`leaderboards_archive`, `glicko_ratings`, `replay_validations`, `friendships`,
storage buckets (`avatars`, `match-replays`, `midi-refs`) and RPCs for rooms,
MMR, leaderboards, decay, anti-cheat and season reset.

**There are no tables for lyrics, audio assets, licenses, favorites, playlists,
downloads, recordings or download jobs.** Favorites/playlists/downloads do not
exist server-side; favorites and history are local-only.

### 3.5 Native/platform code

- Android: `MainActivity.kt`, `AudioRecordPlugin.kt`, `AudioRecordingService.kt`
  (foreground microphone service), `YinPitchDetector.kt`.
- iOS: `AppDelegate`, `SceneDelegate`, `AudioRecordPlugin.swift`,
  `AudioRecordingManager.swift`, `YinPitchDetector.swift`.
- No web-specific DSP beyond the pure-Dart YIN detector.

---

## 4. Baseline: build, lint, tests, coverage

### 4.1 Commands run

| Command | Result | Detail |
| --- | --- | --- |
| `flutter pub get` | **PASS** | Resolved; lockfile refreshed for Flutter 3.47.9 |
| `flutter analyze` | **FAIL** | 1 error: `lib/models/rank.dart:195` `redirect_to_invalid_function_type` |
| `flutter test` | **FAIL** | 4 tests pass (YouTube service); 3 of 4 files fail to load: `widget_test`, `offline_catalog_test`, `core_upgrades_test` |
| `flutter build web --release` | **FAIL** | `Error: Compilation failed` at `lib/models/rank.dart:195` |
| `dart format --output=none --set-exit-if-changed lib test` | **FAIL** | 23 of 64 files would change |
| `flutter build apk` / `appbundle` | **Not run** | Same Dart compile error blocks every target; Android toolchain is otherwise healthy |
| iOS build | **Not run** | Requires macOS |

### 4.2 Root cause of the red baseline

`Rank` is a Freezed model with `@Default(...)` fields. The checked-in
`lib/models/rank.freezed.dart` was generated by an older Freezed version, so its
`_Rank` constructor requires every field while `rank.dart` declares defaults.
Regenerating with `dart run build_runner build --delete-conflicting-outputs`
fixes it. **Verified in a throwaway copy of the project**: after regeneration,
`flutter analyze` reported "No issues found" and `flutter test` passed all 20
tests. The red baseline is therefore a stale-generated-code problem, not a
logic failure. CI runs codegen before analyze/test, which hides this from CI
while breaking every clean local checkout.

### 4.3 Test inventory (20 tests)

| File | Tests | Status in this checkout | After regeneration (temp copy) |
| --- | --- | --- | --- |
| `test/youtube_karaoke_test.dart` | 4 | PASS | PASS |
| `test/core_upgrades_test.dart` | 12 (SongFilter 2, Dart YIN 2, ScoreEngine 1, YouTube helpers 2, MIDI 1, LRC 1, snake_case JSON 3) | Blocked by compile error | PASS |
| `test/offline_catalog_test.dart` | 2 | Blocked by compile error | PASS |
| `test/widget_test.dart` | 2 (smoke + nav tabs) | Blocked by compile error | PASS |

There are **no tests** for: audio engine, native pitch code, local storage,
backup/import, Supabase service, room/match flows, auth, download (none), theme,
accessibility, or performance.

### 4.4 Coverage

The checked-in `coverage/lcov.info` is from 2026-11-28 and shows **10.6% line
coverage (77 / 724 lines)** - stale. In the throwaway copy with regenerated code,
`flutter test --coverage` gives the current baseline: **14.7% line coverage
(873 / 5,929 lines)**. Coverage of core logic is far below the 80% target, and
most of it comes from widget smoke tests rather than audio/backend logic.

---

## 5. Feature inventory

### 5.1 WORKS (implemented; verified by unit test or by reading the code)

- YIN pitch detection in pure Dart (unit-tested: 440 Hz within 3 Hz, silence
  returns 0 Hz/no NaN); native Kotlin/Swift equivalents exist.
- LRC parsing into timed line intervals (unit-tested).
- Standard MIDI file parsing with tempo map (unit-tested).
- Score engine (pitch/timing/stability/vibrato) on synthetic frames (unit-tested).
- YouTube URL/ID extraction, HTML entity decoding, search error handling
  (unit-tested).
- Offline catalog fallback over the 16 built-in songs: filter, search,
  pagination, detail lookup (unit-tested).
- Snake-case JSON deserialisation for `Song`, `Rank`, `Room`, `UserProfile`
  (unit-tested).
- Local favorites, sing history, custom songbook, mic latency offset, JSON
  backup export/import via SharedPreferences.
- Singing flow: 3-2-1 countdown, line-highlighted lyrics, progress bar, live
  pitch visualizer, key transpose of the pitch reference (-6..+6), finish and
  score, results screen, local history.
- Supabase integration code: auth screens, profiles, ranks/seasons,
  leaderboards, friends, rooms/lobby, matchmaking, score validation.
- Android/iOS/web project scaffolding, GitHub Actions CI, Vercel/Pages deploy,
  Supabase maintenance cron.

### 5.2 BROKEN / WEAK

- **Build is red** in a clean checkout (stale generated Freezed code); codegen
  is mandatory but not documented at the top level.
- **Test suite mostly does not compile**; coverage ~10.6%.
- **23/64 Dart files are not formatted**; CI treats formatting as advisory.
- **Scoring is not against the real song.** `ReferenceNoteGenerator` invents a
  melody from key/BPM/genre; only songs with a MIDI ref use real notes, and none
  ship one. Scores therefore measure pitch to an arbitrary contour.
- **Key shift only transposes the reference/guide, not the backing audio.**
- **Lyrics are limited** to 6 plain sets + 2 LRC sets; no per-song lyrics in the
  database, no offset control, no font-size control, no word-level highlight.
- **Mic latency calibration** is a slider (-250..+250 ms); it is applied to the
  final score, not to lyric display, and there is no acoustic calibration flow.
- **Backing tracks are YouTube embeds** (unlicensed) or arbitrary URLs; no
  instrumental/guide-vocal assets.
- **Custom songbook** stores metadata only (optionally a YouTube URL) - it cannot
  import an audio file, lyrics or stems.
- **No playback queue**, auto-advance, shuffle, A-B loop, tempo control, vocal
  guide, mixer or background/lock-screen controls.
- **No position resume** after a crash/background kill.
- **No recording of the voice**: `record` is used only to obtain PCM for pitch
  detection; nothing is saved or mixed.
- **No mic effects**: no reverb/echo/EQ/monitoring.
- **No downloads/offline audio**, storage manager or sync queue; offline mode is
  just the built-in catalog plus prefs.
- **No connectivity awareness**: "offline" is inferred from Supabase being
  unconfigured, not from the network state.
- **Competitive results are incomplete**: the main results path passes
  `opponentScore: 0` and `isWinner: room == null || !room.isCompetitive`.
- **Two/three sources of truth for songs**: Dart const list, SQL seeds in three
  migrations, and live rows.
- **Monolithic UI**: `home_page.dart` ~1,600 lines; singing page ~900 lines.
- **Edge Functions are documented as not production-ready** in
  `supabase/SETUP.md`, while `DEPLOYMENT_GUIDE.md` tells users to deploy them.
- **Web build directory is polluted**: `build/web/apk` is a 113.6 MB Android
  artifact inside the web output (total 154 MB).
- **Git noise**: tracked `supabase/.temp/cli-latest`, untracked Supabase temp
  files, a stale `tree.txt` referencing `E:\MiniOke`, and uncommitted Vercel
  config/workflow.
- **Dead assets/deps**: `assets/ranks/*.svg` and `assets/icons/app_icon.svg` are
  declared but nothing references them (no `flutter_svg`). `riverpod_annotation`,
  `riverpod_generator`, `mockito` and `cupertino_icons` appear unused.
- **No localisation** despite an empty `lib/l10n/` folder; hard-coded English UI.
- **Dark theme only**; limited accessibility semantics.

### 5.3 MISSING compared with the upgrade goal

- 1000+ licensed songs with instrumental ("minus vocal") and guide-vocal tracks.
- License fields/enforcement, attribution and credits.
- Streaming + downloaded audio assets, catalog manifest and delta sync.
- Download manager, storage manager, offline playback, sync queue.
- Local database with FTS5 search and non-destructive migrations.
- Word-level synced lyrics with offset/font controls and a sync-accuracy harness.
- Real key shift, tempo change, guide-vocal volume, A-B loop and mixer.
- Queue (add/reorder/remove/play-next/shuffle/auto-advance).
- Background playback, lock-screen controls, audio focus, Bluetooth, resume.
- Low-latency mic monitoring, effects, calibration, headphone/feedback warning.
- Voice recording, mixdown, M4A/MP3 export and share.
- Precomputed reference pitch contour, live pitch meter and score breakdown from
  the real vocal line.
- On-device vocal reduction, LRC import, private user-library storage, rights
  notice.
- UX overhaul: Home/Search/Library/Downloads/Profile, onboarding, empty/error
  states, accessibility, light mode.
- Crash reporting, structured logging, analytics (opt-in), security hardening.
- Custom app icon/splash, changelog, store listing, release signing docs.
- 80%+ core coverage, integration and performance tests.

---

## 6. Baseline measurements

| Metric | Baseline | How obtained |
| --- | --- | --- |
| Cold start | **NOT MEASURED** | No device/emulator; web build is broken. Cannot be measured honestly in this workspace. |
| APK size (arm64-v8a) | 19.9 MB | Existing artifact `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` (2026-11-29) |
| APK size (armeabi-v7a) | 17.5 MB | Existing artifact |
| APK size (x86_64) | 21.4 MB | Existing artifact |
| APK size (universal release) | 54.8 MB | Existing artifact |
| AAB size | 51.1 MB | Existing artifact |
| Debug APK | 197.7 MB | Existing artifact |
| Web bundle | **Build fails now**; last artifact `main.dart.js` 3.0 MB, CanvasKit 36.1 MB; `build/web` 154 MB including a stray 113.6 MB APK folder | Existing artifacts + failed build |
| Memory during playback | **NOT MEASURED** | No device/emulator |
| Current song count | 16 catalog entries, 0 instrumental/audio assets, 0 licensed tracks, 6 plain lyric sets, 2 LRC sets | Code + migrations |
| Offline support | Partial: browse/search 16 songs, favorites, history, custom songbook, backup; no audio download/playback offline except embedded media not cached | Code |
| Lyric sync accuracy | **NOT MEASURED** | No harness; only LRC parser unit test; no offset control |
| Scrolling FPS | **NOT MEASURED** | No device/emulator |
| Test coverage | 14.7% (873 / 5,929 lines) after regeneration; stale checked-in report says 10.6% | `flutter test --coverage` in temp copy |

Nothing above is a claim that the app runs well. Device-dependent metrics are
open items for Phase 9 once a runnable build exists.

---

## 7. Content & licensing audit

**Non-negotiable rules:** every track needs `license_type`, `license_source`,
`rights_holder` and proof/license ID; never scrape/embed unlicensed audio;
allowed sources are a licensed provider adapter, attributable CC/royalty-free
music, or private user imports. Nothing was deleted.

### 7.1 Existing songs - ALL FLAGGED

The app contains **16 songs** (`song-001`..`song-016`, mirrored in
`lib/data/sample_songs.dart` and three SQL seed migrations). **None** has
`license_type`, `license_source`, `rights_holder`, or a proof/license ID - the
`Song` model and `songs` table have no such columns. Titles/artists look
fictional/placeholder ("Bituin" by "Clara Sol", "Paper Skies" by "June Harbor",
...), but there is **no documented ownership or proof** either way.

| Song IDs | Titles | License metadata | Audio asset |
| --- | --- | --- | --- |
| song-001..006 | Bituin, Paper Skies, Dahan-Dahan, Midnight Radio, Golden Hourglass, Tahanan | **MISSING** | none |
| song-007..016 | Harana sa Ulap, Neon Manila, Silver Rain, Electric Heartbeat, Huling Sayaw ng Gabi, Velvet Groove, Wildfire Skies, Buhangin at Alon, Starlight Encore, Gintong Umaga | **MISSING** | none |

Also flagged:

- **Lyrics:** 6 plain lyric sets + 2 LRC sets are labelled "original practice
  lyrics" in a code comment, but there is no author, license or proof.
- **YouTube content:** the Karaoke tab and the custom songbook embed/point at
  third-party YouTube videos. This is not an allowed catalog source under the
  rules; keep the feature only behind a clear user-initiated path and do not use
  it to populate the licensed catalog.
- **MIDI references:** a public `midi-refs` bucket allows uploads with no rights
  check.
- **No repository LICENSE file.**

**Recommendation:** treat all existing content as *unverified* until rights
documents are supplied. Add license columns and mark these rows
`license_status = 'unverified'` in Phase 2; do not publish them as licensed
content. No deletion until you decide.

---

## 8. Dependencies & technical debt

### 8.1 Outdated direct dependencies (`flutter pub outdated`)

| Package | Current | Latest |
| --- | --- | --- |
| http | 1.6.0 | 1.7.0 |
| supabase_flutter | 2.18.3 | 2.18.5 |
| build_runner (dev) | 2.16.2 | 2.17.1 |
| mockito (dev) | 5.8.1 | 5.9.0 |

25 transitive packages are pinned older by the lockfile. Nothing is
drastically outdated; the main risk is version drift of codegen tools
(Freezed/build_runner), which is exactly what broke the build.

### 8.2 Known vulnerabilities

- No automated vulnerability scanning in CI.
- A direct-dependency check against the OSV database (14 direct packages,
  2026-12-13) returned **no known advisories**. Transitive dependencies were not
  scanned.

### 8.3 Structural debt

1. Checked-in generated code that goes stale (build breaker).
2. No local database: structured data lives in SharedPreferences JSON.
3. Song catalog duplicated between Dart and three SQL seeds.
4. Monolithic UI files; mixed presentation/business logic.
5. No client-data migration/versioning (backup JSON has `version: 1` but no
   migration code).
6. Supabase migrations have no automated migration tests; `supabase db reset`
   requires Docker and was not run.
7. Multiple deploy targets (GitHub Pages, Vercel, Play Store) with overlapping
   workflows and contradictory docs.
8. `tree.txt` is stale and points at `E:\MiniOke`.
9. Empty `lib/l10n/`; no localisation tooling.
10. Declared-but-unused assets and packages.
11. `supabase/.temp/` files tracked/untracked in git.
12. No `LICENSE` file.

---

## 9. Security review

Verified good:

- **No secrets committed.** `git grep` for service-role keys, JWTs, API keys and
  private keys found only placeholders and `${{ secrets.* }}` references.
- `android/key.properties` and `android/keystore/*.keystore` exist locally but are
  **gitignored** (confirmed via `git ls-files`).
- Edge Functions verify the caller with `auth.getUser()` before using the
  service-role client.
- Private `match-replays` bucket with signed URLs; RLS enabled on all app tables.
- Supabase public config is passed with `--dart-define` (publishable key only).

Issues:

| Severity | Finding |
| --- | --- |
| High | Auth session is stored by `supabase_flutter` in SharedPreferences, and Android `allowBackup="true"` with backup rules that **include all shared preferences** - session tokens can be cloud-backed. Use secure storage and exclude auth data from backup. |
| Medium | `CertificatePinning` does not pin anything; it is a timeout-configured `HttpClient`. The name is misleading and there is no pin set to maintain. |
| Medium | Edge Function rate limiting is an in-memory `Map` per isolate - ineffective across instances/restarts. No persistent rate limit. |
| Medium | No CSP or security headers on GitHub Pages; Vercel has only three headers. |
| Medium | No dependency-vulnerability scanning in CI (OSV check was manual). |
| Low | `supabase/.temp/project-ref` and other CLI temp files are visible in the tree; not secrets, but should be cleaned. |
| Low | Public `midi-refs` bucket accepts arbitrary uploads (rights and abuse risk). |
| Low | No input size limits documented for score payloads (Edge Function parses JSON before validation). |

Privacy notes: the app sends numeric pitch frames to the backend for ranked
validation (documented), embeds YouTube (third-party tracking), and has no
analytics today. No crash reporting means no telemetry either.

---

## 10. Performance review (static - nothing runtime-measured)

Risks to address before benchmarking:

- `main()` awaits `Supabase.initialize()` before `runApp`, so cold start depends
  on network/SDK init when configured.
- Web payload: CanvasKit ~36 MB (cached), `main.dart.js` ~3 MB; no deferred
  loading or route-based code splitting.
- Singing page calls `setState` at 10 Hz for elapsed time, rebuilding the whole
  page (lyrics list, controls) every 100 ms.
- No image caching dependency (cover URLs re-fetched); no `cached_network_image`.
- Catalog search uses `ilike '%term%'` with only b-tree indexes - full scans;
  will not scale to 1000+ songs (needs FTS).
- Positive: pitch frames are bounded (10k), songs cache is bounded (30 entries),
  pitch stream is broadcast and the visualizer isolates rebuilds.
- No memory-growth or 60 fps test exists.

---

## 11. Findings register

| ID | Severity | Finding | Target phase |
| --- | --- | --- | --- |
| A-01 | Critical | Clean checkout does not compile: stale `rank.freezed.dart` | 1 |
| A-02 | Critical | 3/4 test files fail in a clean checkout; coverage 14.7%; no tests for core services | 1 |
| A-03 | Critical | All 16 songs lack license metadata/proof; no LICENSE file | 2-3 |
| A-04 | Critical | No licensed audio/instrumental assets; YouTube-backed playback | 3-4 |
| A-05 | High | No local DB, FTS, downloads or offline audio | 2, 6 |
| A-06 | High | Player lacks audio key shift, tempo, guide vocal, mixer, loop, queue, background controls, resume | 4 |
| A-07 | High | No mic monitoring/effects/recording/export | 5 |
| A-08 | High | Scoring contour is synthetic, not the song's vocal line | 5 |
| A-09 | High | No download/storage/sync manager | 6 |
| A-10 | High | Auth tokens in SharedPreferences + Android backup; pinning is a no-op | 9 (token part in 1) |
| A-11 | Medium | No crash reporting or structured logging | 1 |
| A-12 | Medium | Monolithic UI, duplicated catalogs, contradictory docs | 1, 7 |
| A-13 | Medium | Generated code checked in and stale; codegen step undocumented | 1 |
| A-14 | Medium | Edge Functions not production-ready; in-memory rate limit | 9 |
| A-15 | Medium | No localisation, dark-only theme, accessibility gaps | 7 |
| A-16 | Medium | No custom app icon/splash wiring; unused SVG assets | 10 |
| A-17 | Medium | Web output polluted (113 MB APK inside `build/web`); no CSP | 1, 9 |
| A-18 | Low | Git noise: temp files, stale `tree.txt`, uncommitted Vercel config | 1 |
| A-19 | Medium | No dependency scanning in CI | 9 |
| A-20 | Medium | Limited mic permission flow; no headphone/feedback warning | 5 |
| A-21 | Medium | No connectivity awareness | 6 |
| A-22 | Medium | No playlist/queue feature at all | 4 |
| A-23 | Low | LRC parser lacks offset/metadata/word tags | 4 |

---

## 12. Limits of this audit

- No Android device/emulator and no macOS/Xcode: cold start, memory, FPS,
  Bluetooth, audio latency, background playback and iOS specifics were **not**
  measured.
- The build is red, so runtime behaviour of the current commit could not be
  exercised at all. All "works" items above are code/test-level, not a claim that
  the shipped app behaves correctly on a device.
- Supabase backend behaviour was reviewed from SQL/TypeScript source; it was not
  run against a live project in this audit.
- Only direct dependencies were checked against OSV.
- The stale coverage report was the only coverage data available.

---

## 13. Decisions I need from you (Phase 1 defaults proposed)

1. **Platform priority.** Default: Android is the primary target for the
   audio-heavy upgrades (it is the only mobile toolchain available here); iOS
   and web get best-effort parity with documented limitations. Say if you want a
   different priority.
2. **Existing 16 songs.** Default: keep them, add license columns, mark them
   `unverified`, and keep them in offline practice until rights proof exists.
3. **Local database.** Default: SQLite (FTS5) via a cross-platform Flutter
   package on mobile/desktop, with a web fallback - exact package decided in
   Phase 2 with a spike.

Everything else follows the plan with sensible defaults documented in
`docs/UPGRADE_PLAN.md`.
