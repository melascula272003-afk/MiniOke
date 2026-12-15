# MiniOke Deployment Guide

Complete step-by-step checklist to take the codebase from **local build** → **production apps on Play Store & App Store** with live Supabase backend.

---

## 📋 Prerequisites (One-Time Setup)

### Required Accounts
- [ ] **Supabase** account → [supabase.com](https://supabase.com)
- [ ] **GitHub** repo with Actions enabled → your fork/origin
- [ ] **Google Play Console** developer account ($25 one-time)
- [ ] **Apple Developer Program** ($99/year) — for iOS/App Store
- [ ] **YouTube Data API v3** key → [Google Cloud Console](https://console.cloud.google.com/apis/library/youtube.googleapis.com)

### Required Tools (Install Locally)
```bash
# Windows (PowerShell)
# Flutter SDK already installed per flutter doctor

# Supabase CLI
scoop install supabase     # or: npm i -g supabase / choco install supabase

# GitHub CLI
winget install GitHub.cli  # or: scoop install gh

# Java 17 (for Android signing)
# Already configured per flutter doctor output

# macOS only (for iOS):
# xcode-select --install
# brew install cocoapods
```

---

## 🗄️ Phase 1: Supabase Project Setup

### 1.1 Create Project
1. Go to [supabase.com/dashboard](https://supabase.com/dashboard)
2. **New Project** → choose org, name `minioke`, set DB password, pick region
3. Wait ~2 min for provisioning
4. Copy **Project Ref** (e.g., `abcdefghijklmnop`) from URL: `https://supabase.com/dashboard/project/abcdefghijklmnop`

### 1.2 Link Local Repo to Supabase
```bash
cd "D:\MiniOke"

supabase login
# Opens browser → authorize

supabase link --project-ref YOUR_PROJECT_REF
# Creates .supabase/config.toml locally
```

### 1.3 Run Migrations (every file in `supabase/migrations`)
```bash
supabase db push
# Applies all files in supabase/migrations/ in order
# Verify in Dashboard → SQL Editor → "Migrations" tab
```

### 1.4 Storage Buckets
`avatars`, `match-replays`, `midi-refs` and `song-audio` are created by the
migrations. `song-audio` is **private** - licensed audio is delivered with
short-lived signed URLs, never public links.

```bash
# Verify in Dashboard → Storage → Buckets (no manual creation needed)
```

Create a bucket only if you add a new feature that needs one.

### 1.5 Enable Realtime
**Option A: Dashboard (easiest)**
1. Dashboard → Realtime → **Replication** tab
2. Toggle ON for tables: `rooms`, `matches`, `room_participants`

**Option B: SQL Editor**
```sql
-- Run in Dashboard → SQL Editor
ALTER PUBLICATION supabase_realtime ADD TABLE rooms, matches, room_participants;
```

### 1.6 Deploy Edge Functions
```bash
# From project root
supabase functions deploy validate-score --no-verify-jwt
supabase functions deploy matchmaking --no-verify-jwt
supabase functions deploy update-leaderboards --no-verify-jwt
supabase functions deploy catalog-manifest --no-verify-jwt

# Verify in Dashboard → Edge Functions → list shows 4 functions
# Read supabase/SETUP.md first: ranked scoring and matchmaking still have
# documented production-readiness blockers.
```

### 1.7 Set Up pg_cron for Leaderboard Refresh
In **Dashboard → SQL Editor**, run:
```sql
-- Enable pg_cron extension (if not already)
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Schedule refresh_leaderboards() every 5 minutes
SELECT cron.schedule(
  'refresh-leaderboards',
  '*/5 * * * *',
  'SELECT refresh_leaderboards();'
);

-- Verify
SELECT * FROM cron.job;
```

### 1.8 Capture Supabase Credentials for GitHub Secrets
From **Dashboard → Project Settings → API**:
| Secret Name | Value |
|-------------|-------|
| `SUPABASE_URL` | `https://YOUR_PROJECT_REF.supabase.co` |
| `SUPABASE_PUBLISHABLE_KEY` | `eyJhbGciOiJIUzI1NiIs...` (anon/public key) |
| `SUPABASE_SERVICE_ROLE_KEY` | `eyJhbGciOiJIUzI1NiIs...` (secret — **never commit**) |

---

## 🔐 Phase 2: GitHub Repository & Secrets

### 2.1 Push Code to GitHub (if not already)
```bash
cd "D:\MiniOke"

git remote add origin https://github.com/YOUR_USERNAME/MiniOke.git
git push -u origin master
# Or if main branch: git push -u origin main
```

### 2.2 Add GitHub Secrets via CLI
```bash
# Supabase
gh secret set SUPABASE_URL --body "https://YOUR_PROJECT_REF.supabase.co"
gh secret set SUPABASE_PUBLISHABLE_KEY --body "YOUR_ANON_KEY"
gh secret set YOUTUBE_API_KEY --body "YOUR_YOUTUBE_API_KEY"

# Android Signing (generate keystore first — see Phase 3.1)
gh secret set PLAY_STORE_KEYSTORE_BASE64 --body "<BASE64_KEYSTORE>"
gh secret set PLAY_STORE_KEYSTORE_PASSWORD --body "YOUR_KEYSTORE_PASSWORD"
gh secret set PLAY_STORE_KEY_PASSWORD --body "YOUR_KEY_PASSWORD"
gh secret set PLAY_STORE_KEY_ALIAS --body "minioke-upload"

# Play Console Service Account (see Phase 4.1)
gh secret set PLAY_SERVICE_ACCOUNT_JSON --body "<SERVICE_ACCOUNT_JSON>"
```

### 2.3 Verify Secrets
```bash
gh secret list
# Should show all 8 secrets above
```

### 2.4 Configure GitHub Environments
In **GitHub Repo → Settings → Environments**, create 3 environments:
| Environment | Protection Rules |
|-------------|------------------|
| `github-pages` | Required reviewers: none (auto-deploy) |
| `internal-testing` | Required reviewers: you |
| `closed-testing` | Required reviewers: you |
| `production` | Required reviewers: you + wait timer (e.g., 1hr) |

---

## 📱 Phase 3: Android Release Build & Play Console

### 3.1 Generate Upload Keystore (One-Time)
```bash
cd "D:\MiniOke"

# Create keystore directory
mkdir -p android/keystore

# Generate keystore (remember passwords!)
keytool -genkey -v \
  -keystore android/keystore/minioke-upload.keystore \
  -alias minioke-upload \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -storepass YOUR_KEYSTORE_PASSWORD \
  -keypass YOUR_KEY_PASSWORD \
  -dname "CN=MiniOke, OU=Engineering, O=MiniOke, L=City, ST=State, C=US"

# Verify
keytool -list -v -keystore android/keystore/minioke-upload.keystore -alias minioke-upload
```

### 3.2 Create `key.properties` (Local Only — Gitignored)
```bash
cd "D:\MiniOke"

cp android/key.properties.example android/key.properties

# Edit android/key.properties with your values:
# storePassword=YOUR_KEYSTORE_PASSWORD
# keyPassword=YOUR_KEY_PASSWORD
# keyAlias=minioke-upload
# storeFile=../keystore/minioke-upload.keystore
```

### 3.3 Base64-Encode Keystore for GitHub Secret
```bash
# PowerShell
$bytes = [System.IO.File]::ReadAllBytes("android\keystore\minioke-upload.keystore")
[System.Convert]::ToBase64String($bytes) | Set-Clipboard
# Paste into: gh secret set PLAY_STORE_KEYSTORE_BASE64 --body "<PASTE>"
```

### 3.4 Local Release Build Test
```bash
cd "D:\MiniOke"

flutter build appbundle --release \
  --dart-define="SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co" \
  --dart-define="SUPABASE_PUBLISHABLE_KEY=YOUR_ANON_KEY" \
  --dart-define="YOUTUBE_API_KEY=YOUR_YOUTUBE_API_KEY" \
  --obfuscate --split-debug-info=build/app/outputs/symbols

# Output: build/app/outputs/bundle/release/app-release.aab
# Also: flutter build apk --release --split-per-abi
```

### 3.5 Google Play Console Setup
1. Go to [play.google.com/console](https://play.google.com/console)
2. **Create App** → `MiniOke` → `com.minioke.app`
3. **Setup → App Integrity → Play App Signing**
   - Choose "Let Google manage and protect your app signing key"
   - **Upload key**: Use the keystore you just generated
   - Download `pepk.jar` tool if prompted (for key upload)
4. **Testing → Internal Testing** → Create release → Upload `app-release.aab`
5. **Testing → Closed Testing** → Create track (e.g., `beta`) → Add testers by email
6. **Release → Production** → Configure rollout (5% → 100%)

### 3.6 Play Console Service Account (for CI Deploy)
1. **Play Console → Setup → API Access** → Link Google Cloud Project
2. **Google Cloud Console → IAM → Service Accounts** → Create Service Account
   - Name: `github-actions-deploy`
   - Role: **Release Manager** (or custom: `playcustomapp.customAppReleaseManager`)
3. **Keys → Add Key → JSON** → Download `service-account.json`
4. Copy entire JSON content → `gh secret set PLAY_SERVICE_ACCOUNT_JSON --body "<PASTE_JSON>"`

---

## 🍎 Phase 4: iOS / App Store (Requires macOS)

> **Skip if Windows-only.** Run on macOS with Xcode 15+.

### 4.1 Certificates & Provisioning
1. **Apple Developer Portal → Certificates, Identifiers & Profiles**
2. **Identifiers** → Register `com.minioke.app` (App ID)
3. **Certificates** → Create **Apple Distribution** certificate → Download `.cer`
4. **Profiles** → Create **App Store** provisioning profile for `com.minioke.app` → Download `.mobileprovision`
5. Double-click both to install in Keychain / Xcode

### 4.2 Xcode Configuration
```bash
cd "C:\Users\Renan Lumbao\Desktop\MiniOke\ios"

pod install
open Runner.xcworkspace
```

In Xcode:
1. **Runner Target → Signing & Capabilities**
   - Team: Your Apple Developer Team
   - Bundle Identifier: `com.minioke.app`
   - **Automatically manage signing** ✓ (or manual with downloaded profile)
2. **Build Settings → Code Signing**
   - Release: Your Distribution certificate + App Store profile
3. **Product → Archive** → Wait for build → **Distribute App** → App Store Connect

### 4.3 App Store Connect
1. [appstoreconnect.apple.com](https://appstoreconnect.apple.com) → **My Apps** → `+`
2. Platform: iOS → Name: `MiniOke` → Bundle ID: `com.minioke.app` → SKU: `minioke`
3. Fill **App Information**, **Pricing**, **App Privacy** (microphone usage)
4. **TestFlight** → Internal Testing → Add build from Xcode archive
5. **App Store** → Prepare for Submission → Screenshots, Description, Keywords
6. Submit for Review

---

## 🌐 Phase 5: Web Deployment (GitHub Pages)

### 5.1 Enable GitHub Pages
1. Repo → **Settings → Pages**
2. Source: **GitHub Actions** (not Deploy from branch)
3. The workflow `.github/workflows/ci.yml` already has `deploy-web` job

### 5.2 Verify Web Build Works Locally
```bash
cd "D:\MiniOke"

flutter build web --release \
  --dart-define="SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co" \
  --dart-define="SUPABASE_PUBLISHABLE_KEY=YOUR_ANON_KEY" \
  --dart-define="YOUTUBE_API_KEY=YOUR_YOUTUBE_API_KEY" \
  --base-href="/MiniOke/"

# Test: npx serve build/web
# Visit http://localhost:3000/MiniOke/
```

### 5.3 Auto-Deploy on Push to Main
Push to `main` branch → GitHub Actions runs `build-web` → `deploy-web` → Live at:
```
https://YOUR_USERNAME.github.io/MiniOke/
```

---

## 🔄 Phase 6: CI/CD Verification

### 6.1 Trigger Full Pipeline
```bash
cd "D:\MiniOke"

# Make a small change to trigger
echo "# Deploy trigger" >> README.md
git commit -am "chore: trigger CI"
git push origin main
```

### 6.2 Watch GitHub Actions
Go to **Repo → Actions** → Verify all jobs pass:
- ✅ `analyze` (flutter analyze)
- ✅ `test` (flutter test)
- ✅ `build-web` + `deploy-web`
- ✅ `build-android` (AAB + APKs)
- ✅ `deploy-internal` (to Play Console Internal Testing)

### 6.3 Manual Deploy to Closed/Production
```bash
# Via GitHub UI: Actions → CI/CD Pipeline → Run workflow
# Select environment: "closed" or "production"

# Or via CLI:
gh workflow run ci.yml -f environment=closed
gh workflow run ci.yml -f environment=production
```

---

## ✅ Phase 7: Post-Launch Checklist

| Item | Status | Notes |
|------|--------|-------|
| Supabase project live | ☐ | Migrations applied, buckets created, Realtime enabled |
| Edge Functions deployed | ☐ | `validate-score`, `matchmaking`, `update-leaderboards` |
| pg_cron scheduled | ☐ | `refresh_leaderboards()` every 5 min |
| GitHub secrets set | ☐ | All 8 secrets in repo settings |
| GitHub environments created | ☐ | `github-pages`, `internal-testing`, `closed-testing`, `production` |
| Android keystore generated | ☐ | Stored locally + base64 in GitHub secret |
| Play Console app created | ☐ | Internal + Closed tracks configured |
| Service account JSON added | ☐ | Release Manager role |
| iOS certificates/profiles | ☐ | (macOS only) |
| App Store Connect app | ☐ | (macOS only) |
| Web deployed to Pages | ☐ | Auto on push to main |
| First Internal Test build | ☐ | Install on device, test full flow |
| First Closed Beta build | ☐ | Distribute to testers |
| Production rollout started | ☐ | 5% → monitor → 100% |

---

## 🛠️ Troubleshooting Quick Reference

### Supabase Issues
| Problem | Fix |
|---------|-----|
| `supabase db push` fails | Check migration order; run `supabase db reset` locally first |
| Edge Function 500 | Check logs in Dashboard → Edge Functions → Logs |
| Realtime not working | Verify `supabase_realtime` publication includes tables |
| RLS blocking queries | Check policies in Dashboard → Authentication → Policies |

### Android Build Issues
| Problem | Fix |
|---------|-----|
| Keystore not found | Verify `android/key.properties` path + passwords |
| `flutter build appbundle` fails | Run `flutter clean && flutter pub get` first |
| Play Console upload fails | Check service account has Release Manager role |

### iOS Build Issues
| Problem | Fix |
|---------|-----|
| Provisioning profile mismatch | Ensure Bundle ID matches exactly (`com.minioke.app`) |
| Archive fails | Check Signing & Capabilities → correct team + profile |
| App Store Connect missing build | Wait 10-30 min after Xcode upload; refresh |

### GitHub Actions Issues
| Problem | Fix |
|---------|-----|
| `flutter analyze` fails locally but passes CI | Run `dart fix --apply` locally |
| Web deploy 404 | Check `--base-href="/RepoName/"` matches repo name |
| Secret not found | `gh secret list` → verify spelling |

---

## 📞 Support Commands

```bash
# View Supabase logs
supabase functions logs validate-score --project-ref YOUR_REF

# Test Edge Function locally
supabase functions serve validate-score --env-file=.env.local

# Check GitHub Actions status
gh run list --workflow=ci.yml --limit=5

# Download build artifacts
gh run download RUN_ID --name=app-release-aab

# Re-run failed job
gh run rerun RUN_ID --failed
```

---

## 🎯 You're Done When...

- [ ] Internal testers can install from Play Console → sing a song → see scored results
- [ ] Closed beta testers can matchmake → play competitive → MMR updates
- [ ] Leaderboards refresh every 5 min (check `cron.job_run_details`)
- [ ] Web app loads at `https://USERNAME.github.io/MiniOke/`
- [ ] iOS TestFlight build installs and records audio (mic permission works)
- [ ] Production rollout at 100% with <1% crash rate

---

**Generated for MiniOke v1.0.0** — All code complete, only infrastructure deployment remains.