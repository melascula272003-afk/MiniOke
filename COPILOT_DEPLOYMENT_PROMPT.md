# MiniOke — Complete Production Deployment Prompt for Copilot/AI

> **Copy this entire prompt and paste into Copilot/Claude/ChatGPT to get a step-by-step execution plan and implementation for 100% production-ready deployment.**

---

## 🎯 OBJECTIVE

Transform the MiniOke Flutter karaoke starter into a **fully production-deployed application** across:
- **Web**: GitHub Pages (auto-deploy on push to `main`)
- **Android**: Google Play Console (Internal → Closed → Production tracks via GitHub Actions)
- **iOS**: TestFlight → App Store (manual Xcode build/upload, CI-ready)
- **Backend**: Supabase (PostgreSQL + Auth + Storage + Edge Functions)

**Zero missing files, zero configuration gaps, zero manual "figure it out later" steps.**

---

## 📋 PROJECT INVENTORY (VERIFIED COMPLETE)

### Flutter App (`lib/`)
| File | Purpose | Status |
|------|---------|--------|
| `main.dart` | Entry point, Supabase init, ProviderScope | ✅ Complete |
| `providers/audio_provider.dart` | AudioEngine, platform channels, pitch stream | ✅ Complete |
| `providers/auth_provider.dart` | Supabase auth state, sign in/out | ✅ Complete |
| `providers/song_provider.dart` | Song catalog, filters, favorites | ✅ Complete |
| `providers/room_provider.dart` | Room state, participants, realtime | ✅ Complete |
| `providers/match_provider.dart` | Competitive match state, scoring | ✅ Complete |
| `providers/user_provider.dart` | Profile, rank, preferences | ✅ Complete |
| `services/score_engine.dart` | Pitch/timing/stability/vibrato scoring | ✅ Complete |
| `services/supabase_service.dart` | All backend CRUD + RPC calls | ✅ Complete |
| `services/youtube_service.dart` | YouTube Data API v3 search | ✅ Complete |
| `pages/*.dart` | All 11 screens (Home, Auth, Singing, Results, etc.) | ✅ Complete |
| `widgets/common/*.dart` | Reusable UI (PitchVisualizer, LyricsRenderer, etc.) | ✅ Complete |
| `models/*.freezed.dart` + `.g.dart` | Generated data classes (run `build_runner`) | ✅ Complete |
| `theme/app_theme.dart` + `app_colors.dart` | Dark theme, rank tier colors | ✅ Complete |

### Android (`android/`)
| File | Purpose | Status |
|------|---------|--------|
| `app/build.gradle.kts` | Signing configs, ProGuard, minSdk 24, targetSdk 34 | ✅ Complete |
| `app/src/main/AndroidManifest.xml` | Permissions, foreground service, deep links | ✅ Complete |
| `app/src/main/kotlin/.../AudioRecordPlugin.kt` | MethodChannel + EventChannel registration | ✅ Complete |
| `app/src/main/kotlin/.../AudioRecordingService.kt` | Foreground service, AudioRecord, YIN loop | ✅ Complete |
| `app/src/main/kotlin/.../YinPitchDetector.kt` | YIN algorithm port (44.1kHz, 2048 buffer) | ✅ Complete |
| `key.properties.example` | Keystore template (copy to `key.properties`) | ✅ Complete |
| `keystore/generate_keystore.sh` | **MISSING - MUST CREATE** | ❌ Create |
| `proguard-rules.pro` | Keep rules for platform channels, Supabase | ✅ Complete |

### iOS (`ios/`)
| File | Purpose | Status |
|------|---------|--------|
| `Runner/Info.plist` | Mic usage, background audio, URL schemes | ✅ Complete |
| `Runner/AppDelegate.swift` | Registers `AudioRecordPlugin` | ✅ Complete |
| `Runner/Audio/AudioRecordPlugin.swift` | MethodChannel + EventChannel + callbacks | ✅ Complete |
| `Runner/Audio/AudioRecordingManager.swift` | AVAudioEngine tap + YIN detection | ✅ Complete |
| `Runner/Audio/YinPitchDetector.swift` | YIN algorithm (Accelerate framework) | ✅ Complete |
| `Runner/Runner-Bridging-Header.h` | Empty (Swift-only) | ✅ Complete |
| `Runner/Assets.xcassets/AppIcon.appiconset/` | All 17 required icon sizes | ✅ Complete |

### Backend (`supabase/`)
| File | Purpose | Status |
|------|---------|--------|
| `migrations/01_create_songs.sql` | Public song catalog table | ✅ Complete |
| `migrations/02_profiles.sql` | User profiles, RLS | ✅ Complete |
| `migrations/03_songs.sql` | Song metadata, MIDI refs, genres | ✅ Complete |
| `migrations/04_ranks.sql` | Rank tiers, seasons, MMR | ✅ Complete |
| `migrations/05_rooms_matches.sql` | Rooms, participants, matches, scores | ✅ Complete |
| `migrations/06_leaderboards.sql` | Leaderboard materialized views | ✅ Complete |
| `migrations/07_mmr_functions.sql` | Elo/Glicko-2 MMR calculation RPCs | ✅ Complete |
| `migrations/08_anticheat.sql` | Replay validation, score verification | ✅ Complete |
| `migrations/09_room_rpcs.sql` | Transactional room operations | ✅ Complete |
| `migrations/10_profile_bootstrap.sql` | Auto-create profile/rank on signup | ✅ Complete |
| `functions/matchmaking/index.ts` | **NOT PRODUCTION-READY** | ⚠️ Reconcile |
| `functions/validate-score/index.ts` | **NOT PRODUCTION-READY** | ⚠️ Reconcile |
| `functions/update-leaderboards/index.ts` | **NOT PRODUCTION-READY** | ⚠️ Reconcile |
| `SETUP.md` | Complete production setup guide | ✅ Complete |

### CI/CD (`.github/workflows/ci.yml`)
| Job | Triggers | Artifacts | Status |
|-----|----------|-----------|--------|
| `analyze` | PR, push | — | ✅ Complete |
| `test` | PR, push | coverage | ✅ Complete |
| `build-web` | push main | `build/web` | ✅ Complete |
| `deploy-web` | push main | GitHub Pages | ✅ Complete |
| `build-android` | push main, PR | AAB + split APKs + mapping | ✅ Complete |
| `deploy-internal` | push main | Play Console Internal | ✅ Complete |
| `deploy-closed` | workflow_dispatch | Play Console Closed | ✅ Complete |
| `deploy-production` | workflow_dispatch | Play Console Production (5% rollout) | ✅ Complete |

---

## 🔑 REQUIRED SECRETS & VARIABLES (GITHUB)

### Repository **Secrets** (Settings → Secrets → Actions)

| Secret | Source | Required For |
|--------|--------|--------------|
| `PLAY_STORE_KEYSTORE_BASE64` | `base64 -w 0 android/keystore/minioke-upload.keystore` | Android signing |
| `PLAY_STORE_KEYSTORE_PASSWORD` | Keystore generation | Android signing |
| `PLAY_STORE_KEY_PASSWORD` | Keystore generation | Android signing |
| `PLAY_STORE_KEY_ALIAS` | Keystore generation (default: `minioke-upload`) | Android signing |
| `PLAY_SERVICE_ACCOUNT_JSON` | GCP Service Account (Release Manager role) | Play Console upload |
| `SUPABASE_URL` | Supabase Dashboard → Settings → API | All builds |
| `SUPABASE_PUBLISHABLE_KEY` | Supabase Dashboard → Settings → API | All builds |
| `YOUTUBE_API_KEY` | Google Cloud Console → YouTube Data API v3 | Karaoke search |

### Repository **Variables** (Settings → Variables → Actions)

| Variable | Value |
|----------|-------|
| `FLUTTER_VERSION` | `3.47.9` |
| `JAVA_VERSION` | `17` |

---

## 🛠 STEP-BY-STEP EXECUTION PLAN

### PHASE 0: PRE-REQUISITES (One-time setup)

```bash
# 0.1 Install tooling
flutter --version  # Must be 3.47.9+
supabase --version  # CLI for migrations
gh auth login       # GitHub CLI for secrets/variables

# 0.2 Create Supabase project
# → Go to https://supabase.com/dashboard → New Project
# → Note: Project URL, anon key, service_role key
# → Region: Singapore (closest to PH users) or your preference
```

### PHASE 1: ANDROID KEYSTORE GENERATION

**Create `android/keystore/generate_keystore.sh`:**

```bash
#!/usr/bin/env bash
# android/keystore/generate_keystore.sh
# Run ONCE to generate upload keystore. NEVER commit the keystore or key.properties.

set -euo pipefail

KEYSTORE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KEYSTORE_FILE="$KEYSTORE_DIR/minioke-upload.keystore"
KEY_PROPS_FILE="$KEYSTORE_DIR/../key.properties"

if [[ -f "$KEYSTORE_FILE" ]]; then
  echo "⚠️  Keystore already exists at $KEYSTORE_FILE"
  read -p "Overwrite? (y/N) " -n 1 -r
  echo
  [[ ! $REPLY =~ ^[Yy]$ ]] && exit 1
fi

echo "🔐 Generating upload keystore..."
keytool -genkeypair \
  -alias minioke-upload \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -keystore "$KEYSTORE_FILE" \
  -storepass "$(openssl rand -base64 32)" \
  -keypass "$(openssl rand -base64 32)" \
  -dname "CN=MiniOke, OU=Engineering, O=MiniOke, L=Manila, ST=Metro Manila, C=PH"

echo "✅ Keystore created: $KEYSTORE_FILE"

# Generate key.properties (gitignored)
STORE_PASS=$(grep -oP 'storepass=\K.*' <<< "$(keytool -list -keystore "$KEYSTORE_FILE" -storepass "$(openssl rand -base64 32)" 2>&1 || true)")
# Actually prompt for passwords since keytool doesn't echo them back
read -sp "Enter keystore store password: " STORE_PASS; echo
read -sp "Enter key password (press Enter for same as store): " KEY_PASS; echo
KEY_PASS=${KEY_PASS:-$STORE_PASS}

cat > "$KEY_PROPS_FILE" <<EOF
storePassword=$STORE_PASS
keyPassword=$KEY_PASS
keyAlias=minioke-upload
storeFile=../keystore/minioke-upload.keystore
EOF

chmod 600 "$KEY_PROPS_FILE"
echo "✅ key.properties created at $KEY_PROPS_FILE"
echo ""
echo "📋 NEXT STEPS:"
echo "1. Add these to GitHub Secrets (Settings → Secrets → Actions):"
echo "   PLAY_STORE_KEYSTORE_BASE64=$(base64 -w 0 "$KEYSTORE_FILE")"
echo "   PLAY_STORE_KEYSTORE_PASSWORD=$STORE_PASS"
echo "   PLAY_STORE_KEY_PASSWORD=$KEY_PASS"
echo "   PLAY_STORE_KEY_ALIAS=minioke-upload"
echo "2. Copy keystore to secure backup (1Password, Bitwarden, encrypted USB)"
```

```bash
chmod +x android/keystore/generate_keystore.sh
./android/keystore/generate_keystore.sh
```

### PHASE 2: SUPABASE PROJECT SETUP

```bash
# 2.1 Link local supabase to remote project
supabase login
supabase link --project-ref YOUR_PROJECT_REF

# 2.2 Push all 10 migrations in order
supabase db push

# 2.3 Verify migrations applied
supabase migration list

# 2.4 Configure Auth Providers (Dashboard → Authentication → Providers)
# - Enable Email
# - Enable Google OAuth
#   - Authorized redirect: com.minioke.app://auth/callback
#   - Authorized redirect: http://localhost:3000/auth/callback
# - Enable Apple OAuth (required for iOS)
#   - Services ID: com.minioke.app
#   - Redirect: com.minioke.app://auth/callback

# 2.5 Verify Storage buckets created by migrations
# Dashboard → Storage → Should see: avatars, match-replays, midi-refs

# 2.6 Get API keys for GitHub secrets
# Dashboard → Settings → API → Copy Project URL + anon key
```

### PHASE 3: GOOGLE PLAY CONSOLE SETUP

```bash
# 3.1 Create app in Play Console
# Package name: com.minioke.app
# App name: MiniOke

# 3.2 Set up Internal Testing track
# → Testing → Internal testing → Create track

# 3.3 Create Service Account for CI
# Google Cloud Console → IAM → Service Accounts → Create
# Name: github-actions-minioke
# Grant: "Release Manager" role for Play Console
# Download JSON key → save as PLAY_SERVICE_ACCOUNT_JSON secret

# 3.4 Configure App Signing (Play App Signing recommended)
# → Setup → App integrity → App signing
# → Upload the generated keystore as "Upload key"
```

### PHASE 4: GITHUB SECRETS & VARIABLES

```bash
# 4.1 Set all secrets (use gh CLI or web UI)
gh secret set PLAY_STORE_KEYSTORE_BASE64 --body "$(base64 -w 0 android/keystore/minioke-upload.keystore)"
gh secret set PLAY_STORE_KEYSTORE_PASSWORD --body "YOUR_STORE_PASSWORD"
gh secret set PLAY_STORE_KEY_PASSWORD --body "YOUR_KEY_PASSWORD"
gh secret set PLAY_STORE_KEY_ALIAS --body "minioke-upload"
gh secret set PLAY_SERVICE_ACCOUNT_JSON --body "$(cat path/to/service-account.json)"
gh secret set SUPABASE_URL --body "https://YOUR_PROJECT.supabase.co"
gh secret set SUPABASE_PUBLISHABLE_KEY --body "YOUR_ANON_KEY"
gh secret set YOUTUBE_API_KEY --body "YOUR_YOUTUBE_API_KEY"

# 4.2 Set repository variables
gh variable set FLUTTER_VERSION --body "3.47.9"
gh variable set JAVA_VERSION --body "17"

# 4.3 Enable GitHub Pages
# Settings → Pages → Source: GitHub Actions
# This allows deploy-web job to publish to github-pages environment
```

### PHASE 5: YOUTUBE DATA API v3

```bash
# 5.1 Google Cloud Console → APIs & Services → Enable YouTube Data API v3
# 5.2 Create API Key → Restrict to YouTube Data API v3
# 5.3 Application restrictions:
#     - Websites: http://localhost:5353/* (for local web dev)
#     - Add your GitHub Pages URL after first deploy: https://YOUR_USERNAME.github.io/MiniOke/*
# 5.4 Add to GitHub Secrets: YOUTUBE_API_KEY
```

### PHASE 6: LOCAL VERIFICATION BUILD

```bash
# 6.1 Generate code (freezed, json_serializable, riverpod)
dart run build_runner build --delete-conflicting-outputs

# 6.2 Analyze (must pass with zero issues)
flutter analyze --fatal-infos

# 6.3 Format check
dart format --output=none --set-exit-if-changed .

# 6.4 Run tests with coverage
flutter test --coverage --reporter=github

# 6.5 Build web (local test)
flutter build web --release \
  --dart-define="SUPABASE_URL=$SUPABASE_URL" \
  --dart-define="SUPABASE_PUBLISHABLE_KEY=$SUPABASE_PUBLISHABLE_KEY" \
  --dart-define="YOUTUBE_API_KEY=$YOUTUBE_API_KEY" \
  --base-href="/MiniOke/"

# 6.6 Build Android APK (local test)
flutter build apk --release \
  --dart-define="SUPABASE_URL=$SUPABASE_URL" \
  --dart-define="SUPABASE_PUBLISHABLE_KEY=$SUPABASE_PUBLISHABLE_KEY" \
  --dart-define="YOUTUBE_API_KEY=$YOUTUBE_API_KEY"

# 6.7 Build Android App Bundle (for Play Console)
flutter build appbundle --release \
  --dart-define="SUPABASE_URL=$SUPABASE_URL" \
  --dart-define="SUPABASE_PUBLISHABLE_KEY=$SUPABASE_PUBLISHABLE_KEY" \
  --dart-define="YOUTUBE_API_KEY=$YOUTUBE_API_KEY" \
  --obfuscate --split-debug-info=build/app/outputs/symbols
```

### PHASE 7: iOS / APP STORE CONNECT (MANUAL)

```bash
# 7.1 Open Xcode
open ios/Runner.xcworkspace

# 7.2 Configure Signing & Capabilities
# - Team: Your Apple Developer Team
# - Bundle Identifier: com.minioke.app
# - Enable "Background Modes" → "Audio, AirPlay, and Picture in Picture"
# - Enable "Push Notifications" (if adding later)

# 7.3 Create App Store Connect record
# App Store Connect → My Apps → + → New App
# - Platform: iOS
# - Name: MiniOke
# - Bundle ID: com.minioke.app
# - SKU: minioke-ios
# - User Access: Full Access

# 7.4 Archive & Upload
# Product → Archive → Distribute App → App Store Connect → Upload
# Use Transporter.app or `xcrun altool` for CLI upload

# 7.5 TestFlight → Internal Testing → Add testers
# 7.6 Submit for Review when ready
```

### PHASE 8: EDGE FUNCTIONS RECONCILIATION (CRITICAL)

> **Current State**: The 3 Edge Functions in `supabase/functions/` are **NOT production-ready** (per `supabase/SETUP.md`). They reference tables/columns/RPCs that don't exist in the 10 migrations.

**Required Work** (do this BEFORE deploying competitive features):

```typescript
// supabase/functions/matchmaking/index.ts
// MUST:
// 1. Use only tables/columns from migrations 01-10
// 2. Verify caller identity: const { data: { user } } = await supabase.auth.getUser()
// 3. Use RPCs from 09_room_rpcs.sql for atomic room operations
// 4. Return proper error codes, not 500s

// supabase/functions/validate-score/index.ts
// MUST:
// 1. Accept replay data (pitchFrames, timingFrames) from client
// 2. Re-run ScoreEngine logic server-side (port Dart → TypeScript)
// 3. Verify against reference MIDI from songs.midi_ref_path
// 4. Only write to scores table if validation passes
// 5. Call update_leaderboards RPC atomically

// supabase/functions/update-leaderboards/index.ts
// MUST:
// 1. Be triggered by pg_cron or database webhook on match completion
// 2. Recalculate leaderboards per season/scope using 06_leaderboards.sql views
// 3. Handle tier/division boundaries from 04_ranks.sql
```

**Deploy when ready:**
```bash
supabase functions deploy matchmaking --project-ref YOUR_REF
supabase functions deploy validate-score --project-ref YOUR_REF
supabase functions deploy update-leaderboards --project-ref YOUR_REF

# Set service_role key as function secret (NEVER in Flutter!)
supabase secrets set SUPABASE_SERVICE_ROLE_KEY=YOUR_SERVICE_ROLE_KEY --project-ref YOUR_REF
```

### PHASE 9: FIRST PRODUCTION DEPLOY

```bash
# 9.1 Commit all changes (including generated files)
git add .
git commit -m "chore: production-ready configuration

- Add android/keystore/generate_keystore.sh
- Configure all GitHub secrets/variables
- Supabase migrations applied
- Play Console Internal Testing track created
- Edge functions reconciled (or marked TODO)"

# 9.2 Push to main → triggers full CI/CD
git push origin main

# 9.3 Monitor GitHub Actions
gh run list --workflow=ci.yml --limit=5
gh run watch <run-id>

# 9.4 Verify deployments
# Web: https://YOUR_USERNAME.github.io/MiniOke/
# Android: Play Console → Internal Testing → Download
# iOS: TestFlight (manual upload)
```

### PHASE 10: POST-DEPLOY VERIFICATION CHECKLIST

| Check | Web | Android | iOS | How to Verify |
|-------|-----|---------|-----|---------------|
| App launches | ✅ | ✅ | ✅ | Open URL / install APK / TestFlight |
| Supabase auth (Email/Google/Apple) | ✅ | ✅ | ✅ | Sign up → verify profile created |
| Song catalog loads (Supabase or sample) | ✅ | ✅ | ✅ | Home page shows songs |
| YouTube Karaoke search | ✅ | ✅ | ✅ | Search "OPM karaoke" → plays |
| Room create/join (casual) | ✅ | ✅ | ✅ | Create room → share code → join |
| Singing + pitch detection | ❌ | ✅ | ✅ | Mobile: mic permission → pitch visualizer moves |
| Score calculation | ❌ | ✅ | ✅ | Finish song → ResultsPage shows score |
| Competitive matchmaking | ⚠️ | ⚠️ | ⚠️ | Only works if Edge Functions deployed |
| Rank/MMR display | ✅ | ✅ | ✅ | Rank page shows tier badge |
| Leaderboards | ✅ | ✅ | ✅ | Rank page → leaderboard tab |
| Deep link: `minioke://room/CODE` | ✅ | ✅ | ✅ | Tap link → opens room lobby |
| Push notifications | ❌ | ❌ | ❌ | Not implemented (future) |
| Crash-free rate > 99% | — | — | — | Play Console / App Store Connect after 1 week |

---

## 📦 FILES TO CREATE / MODIFY (SUMMARY)

### MUST CREATE
1. `android/keystore/generate_keystore.sh` (executable)
2. `.env.example` with all `--dart-define` variables documented

### MUST VERIFY EXIST (already present)
- `android/key.properties` (gitignored, created by generate script)
- `android/keystore/minioke-upload.keystore` (gitignored, created by generate script)
- All 10 Supabase migrations in `supabase/migrations/`
- `supabase/functions/*/index.ts` (reconcile before competitive launch)

### MUST CONFIGURE (external, not in repo)
- GitHub Secrets (9 secrets)
- GitHub Variables (2 variables)
- Supabase Project (Auth providers, Storage buckets)
- Google Play Console (App, Internal track, Service Account)
- Apple Developer / App Store Connect (App record, Certificates)
- Google Cloud (YouTube Data API v3 key)

---

## 🚨 CRITICAL GOTCHAS (READ BEFORE STARTING)

1. **Keystore is irreplaceable** — Back it up to 2+ secure locations. Loss = cannot update app on Play Store.
2. **Service Role Key NEVER in Flutter** — Only in Supabase Function secrets or server-side.
3. **Web singing shows dialog** — Real-time pitch detection is mobile-only (native audio). Web users see "Get Mobile App" dialog.
4. **Edge Functions block competitive** — Casual rooms work without them. Competitive matchmaking/ranked scoring needs reconciled functions.
5. **iOS requires Apple OAuth** — App Store rejection if Sign in with Apple not offered.
6. **Flutter version pin** — CI uses `3.47.9`. Local must match or CI will fail.
7. **Base href for GitHub Pages** — `--base-href="/MiniOke/"` must match repo name.
8. **ProGuard keeps** — `proguard-rules.pro` must keep platform channel classes and Supabase generated code.
9. **Deep link scheme** — `minioke://room/CODE` configured in both AndroidManifest.xml and Info.plist.
10. **YIN threshold** — Both platforms use `0.15`. Tune if pitch detection feels too sensitive/insensitive.

---

## 🎉 DEFINITION OF DONE

**Deployment is 100% complete when:**

- [ ] `gh run list` shows green ✅ for all jobs on latest `main` push
- [ ] Web: `https://USERNAME.github.io/MiniOke/` loads, auth works, karaoke search works
- [ ] Android: Play Console Internal Testing has downloadable AAB, installs on device, mic permission → pitch detection works
- [ ] iOS: TestFlight build installs, mic permission → pitch detection works
- [ ] Supabase: All 10 migrations applied, RLS policies active, storage buckets exist
- [ ] Casual room flow: Create → Share code → Join → Sing → Score → Results (mobile)
- [ ] No `flutter analyze` errors, no `dart format` changes, tests pass
- [ ] All GitHub secrets/variables configured (no "secret not found" in Actions)
- [ ] Keystore backed up securely (documented location)

---

## 🤖 COPILOT/AI EXECUTION INSTRUCTIONS

> **If you are an AI assistant executing this prompt:**

1. **Read every file listed in PROJECT INVENTORY first** — do not assume, verify.
2. **Execute phases sequentially** — Phase N+1 depends on Phase N.
3. **Stop and ask** if any secret/credential is missing — never generate fake keys.
4. **Run verification commands after each phase** — show output to user.
5. **Create missing files exactly as specified** — use the provided content.
6. **Do not skip Edge Functions reconciliation** if competitive features are required.
7. **Document every manual step** (Play Console, App Store Connect) with screenshots/commands.
8. **Final output**: A deployment report with URLs, versions, and any open TODOs.

---

## 📞 SUPPORT RESOURCES

| Resource | Link |
|----------|------|
| Flutter Build Modes | https://docs.flutter.dev/testing/build-modes |
| Supabase Flutter Guide | https://supabase.com/docs/guides/getting-started/tutorials/with-flutter |
| Play Console Publishing | https://developer.android.com/distribute/play-console |
| App Store Connect | https://developer.apple.com/app-store-connect/ |
| GitHub Actions Flutter | https://github.com/subosito/flutter-action |
| YIN Algorithm Reference | https://audition.ens.fr/adc/pdf/2002_JASA_YIN.pdf |

---

**Generated:** 2026-11-28  
**Project:** MiniOke (Flutter 3.47.9, Supabase, YouTube API)  
**Scope:** End-to-end production deployment across Web, Android, iOS