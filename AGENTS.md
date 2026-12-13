# AGENTS.md - MiniOke contributor & agent guide

MiniOke is a Flutter karaoke + pitch-training app (Android, iOS, Web) with a
Supabase backend. This file lists the commands and conventions an agent or
contributor needs. The full Phase 0 findings live in `docs/AUDIT.md`; the
roadmap lives in `docs/UPGRADE_PLAN.md`.

## Toolchain (verified on the dev machine)

| Tool | Version |
| --- | --- |
| Flutter | 3.47.9 (stable) |
| Dart | 3.13.7 |
| Java | Temurin 21 (project compiles with Java 17 source/target) |
| Android SDK | 36 (compile/target 36, min SDK 24) |
| iOS deployment target | 15.0 |
| Gradle / AGP / Kotlin | 9.3.1 / 9.1.0 / 2.4.0 |

No Android emulator or physical device is available in this workspace, and iOS
builds require macOS. Web (Chrome) and Windows desktop are the only runnable
targets here.

Android builds on Windows use `kotlin.incremental=false` and
`kotlin.compiler.execution.strategy=in-process` (see
`android/gradle.properties`) because Kotlin's incremental cache can fail to
close on this filesystem.

## Setup

```powershell
flutter pub get
git config core.hooksPath .githooks   # enables the pre-commit hook (format + analyze)
```

## Code generation (REQUIRED before analyze/test/build)

Freezed / json_serializable output is checked in. It can go stale after model
changes, which breaks compilation. Always regenerate first:

```powershell
dart run build_runner build
```

(build_runner 2.17 removed `--delete-conflicting-outputs`; it is now ignored.)

Never hand-edit `*.freezed.dart` or `*.g.dart`. Regenerated output must be
committed: CI fails if `git diff -- lib` is non-empty after codegen.

## Lint, format, test

```powershell
flutter analyze                 # lint (CI uses --fatal-infos)
dart format .                   # format (CI enforces lib/ and test/)
flutter test                    # unit + widget tests
flutter test --coverage         # writes coverage/lcov.info
```

Run a single test file: `flutter test test/core_upgrades_test.dart`.

## Run & build

```powershell
# Web (dev)
flutter run -d chrome --web-port=5353

# With backend/config defines (all optional; app falls back to offline mode)
flutter run -d chrome --web-port=5353 `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co `
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY `
  --dart-define=YOUTUBE_API_KEY=YOUR_OPTIONAL_YOUTUBE_KEY

# Web release
flutter build web --release

# Android release (needs android/key.properties or CI env vars for signing)
flutter build apk --release
flutter build appbundle --release
```

Backend (Supabase CLI, only when a project is linked):

```powershell
supabase db push                # apply supabase/migrations (never on a production DB without review)
supabase functions deploy <name>
```

Read `supabase/SETUP.md` first: the Edge Functions are documented there as not
production-ready.

## Content pipeline

The licensed-content pipeline lives under `pipeline/` (see
`pipeline/README.md`). Every track must carry `license_type`, `license_source`,
`rights_holder`, and a proof/license ID or it is rejected. Do not scrape YouTube
or any other service for audio.

```powershell
python -m unittest discover -s pipeline/tests -v
python pipeline/ingest.py --source local --folder "D:\Music\Licensed" --target 20 --dry-run
```

## Local database

SQLite (drift) with an FTS5 search index. Web needs `web/sqlite3.wasm` and
`web/drift_worker.js` (committed). Schema changes require codegen and a new
`schemaVersion` with a tested migration in `lib/data/local/app_database.dart`.

## Conventions

- Default branch for this upgrade: `upgrade/v2`. Do not push to `main`/`master`.
- One concern per commit; small reviewable changes.
- Add characterization tests before refactoring existing behavior.
- Keep generated files out of manual edits; commit regenerated output only when
  the generator version changes.
- Secrets never go in the repo. Use `--dart-define` for public config and
  GitHub/Supabase secrets for private values. `android/key.properties` and
  `*.keystore` are gitignored - keep them that way.
- The app must keep working offline with no Supabase configuration
  (`SupabaseService(null)` path).
- Known baseline problem: on a clean checkout `flutter analyze`, `flutter test`
  and `flutter build web` fail until `build_runner` is run (stale Freezed code).
  See `docs/AUDIT.md` finding A-01.
