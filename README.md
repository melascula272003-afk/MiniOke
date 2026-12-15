# MiniOke

**MiniOke** is a free (\$0-cost), cross-platform Flutter karaoke, real-time vocal pitch practice, and 1v1 competitive singing app for **Android, iOS, and Web**.

- **Live Web App (GitHub Pages):** https://melascula272003-afk.github.io/MiniOke/
- **Backend:** Supabase Free Tier (Postgres, Auth, Realtime, Storage, Edge Functions) + full offline-first local mode.

## Key Features
- **Real-Time Pitch Detection Everywhere (\$0):** Native Kotlin (Android) and Swift (iOS) YIN pitch engines, plus a pure-Dart YIN pitch detector for Web & Desktop.
- **Offline Solo Mode:** Sing solo, track pitch/timing/stability/vibrato scores, save favorite songs, customize mic latency (`-250ms` to `+250ms`), and view local performance history with zero account required.
- **Zero-Key YouTube Karaoke:** Paste any YouTube karaoke URL or Video ID for instant official embedded playback + free oEmbed metadata lookup + live pitch meter overlay (optional `YOUTUBE_API_KEY` unlocks in-app keyword search).
- **Synced `.lrc` Lyrics & `.mid` Pitch Reference:** Pure-Dart Standard MIDI File (SMF) parser and timestamped `.lrc` renderer, plus `just_audio` backing-track playback.
- **Casual & Ranked 1v1 Multiplayer:** Create or join rooms by 6-char code or `minioke://room/CODE` invite links, Quick Ranked Matchmaking, BO1/BO3/BO5 series, Glicko-2 MMR, Global/Region/Friends leaderboards, and automated anti-cheat validation.

## V2 Upgrade (in progress)

The `upgrade/v2` branch is the karaoke-product upgrade. See
[docs/AUDIT.md](docs/AUDIT.md) for the baseline, [docs/UPGRADE_PLAN.md](docs/UPGRADE_PLAN.md)
for the roadmap, [CHANGELOG.md](CHANGELOG.md) for what has landed, and
[docs/RELEASE_CHECKLIST.md](docs/RELEASE_CHECKLIST.md) before shipping.
Licensed content is ingested with the pipeline in `pipeline/` (see
`pipeline/README.md`).

## Local Development

```powershell
flutter pub get
git config core.hooksPath .githooks   # optional pre-commit format + analyze
dart run build_runner build
flutter analyze
flutter test

# Content pipeline tests
python -m unittest discover -s pipeline/tests -v
```

Run with optional Supabase and YouTube Data API v3 keys:
```powershell
flutter run -d chrome --web-port=5353 \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY \
  --dart-define=YOUTUBE_API_KEY=YOUR_OPTIONAL_YOUTUBE_KEY
```

## Free Deployment (\$0)
- **Web & Android CI/CD:** Pushing to `main` automatically runs `flutter analyze`, `flutter test`, builds release Android APKs/AAB, and deploys Web to GitHub Pages via [.github/workflows/ci.yml](.github/workflows/ci.yml).
- **Backend Migrations & Edge Functions:** Push all migrations in `supabase/migrations/` with `supabase db push --remote` and deploy `validate-score`, `matchmaking`, `update-leaderboards` and `catalog-manifest` via Supabase CLI (read `supabase/SETUP.md` for known blockers).
- **Free Maintenance Cron:** [.github/workflows/maintenance_cron.yml](.github/workflows/maintenance_cron.yml) refreshes leaderboards, cleans up abandoned matches, and applies rank decay every 6 hours on GitHub Actions Free Tier.

## Privacy & Legal
- [Privacy Policy](docs/PRIVACY_POLICY.md)
- [Terms of Service](docs/TERMS_OF_SERVICE.md)
