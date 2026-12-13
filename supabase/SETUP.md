# Supabase Production Setup Guide

## Prerequisites

- Supabase CLI installed: `npm install -g supabase` or `brew install supabase/tap/supabase`
- Supabase account at https://supabase.com
- GitHub repository with Actions enabled

## 1. Create Supabase Project

```bash
# Login to Supabase
supabase login

# Initialize local project (if not already done)
supabase init

# Create new project on Supabase Dashboard
# Go to https://supabase.com/dashboard → New Project
# Note down: Project URL, anon key, service_role key
```

## 2. Link Local Project to Remote

```bash
# Link to your project (get project ref from dashboard URL)
supabase link --project-ref YOUR_PROJECT_REF
```

## 3. Run Migrations

```bash
# Push all migrations to remote
supabase db push

# Or run individually if needed
supabase migration up
```

### Migration Order (15 total):
1. `202611030001_create_songs.sql` - Initial public song catalog
2. `202611270001_profiles.sql` - User profiles
3. `202611270002_songs.sql` - Song metadata and MIDI references
4. `202611270003_ranks.sql` - Rank tiers, seasons, and MMR
5. `202611270004_rooms_matches.sql` - Rooms, participants, matches, and scores
6. `202611270005_leaderboards.sql` - Leaderboards
7. `202611270006_mmr_functions.sql` - MMR calculations
8. `202611270007_anticheat.sql` - Replay validation
9. `202611280001_room_rpcs.sql` - Safe transactional room operations
10. `202611280002_profile_bootstrap.sql` - Profile/rank creation for new accounts
11. `202612030001_audit_fixes.sql` - Security and ranking fixes
12. `202612030002_multiplayer_complete.sql` - Host transfer and abandoned matches
13. `202612040001_phase2_fixes.sql` - Leaderboard uniqueness and maintenance RPCs
14. `202612040002_track_c_features.sql` - Starter catalog and friends
15. `202612130001_catalog_v2.sql` - License-aware catalog, manifest, user sync tables

## 4. Configure Auth Providers

In Supabase Dashboard → Authentication → Providers:
- Enable **Email** (email/password)
- Enable **Google** OAuth (for easy sign-in)
- Enable **Apple** OAuth (iOS requirement)
- Configure redirect URLs:
  - `com.minioke.app://auth/callback` (deep link)
  - `http://localhost:3000/auth/callback` (web testing)

## 5. Configure Storage

The migrations create and secure the `avatars`, `match-replays`, and `midi-refs`
buckets. Do not create a separate `replays` bucket. To reapply bucket settings,
run `supabase/storage_buckets.sql`; policies remain managed by the migrations.

## 6. Edge Functions (Not Production-Ready)

Do not deploy the current `matchmaking`, `validate-score`, or
`update-leaderboards` functions. They still reference tables, columns, and RPCs
that are not present in the migrations, and the score-validation flow is not
connected to the app's verified scoring pipeline. Competitive matchmaking and
ranked scoring are therefore not production-ready. Deploying them requires
reconciling each function with the database schema, enforcing caller identity,
and testing the complete flow against a Supabase project.

## 7. Configure GitHub Actions Secrets

Go to GitHub Repository → Settings → Secrets and variables → Actions

### Required Secrets:

| Secret | Description | How to Get |
|--------|-------------|------------|
| `PLAY_STORE_KEYSTORE_BASE64` | Base64-encoded upload keystore | `base64 -w 0 android/keystore/minioke-upload.keystore` |
| `PLAY_STORE_KEYSTORE_PASSWORD` | Keystore store password | From keystore generation |
| `PLAY_STORE_KEY_PASSWORD` | Key password | From keystore generation |
| `PLAY_STORE_KEY_ALIAS` | Key alias (default: upload) | From keystore generation |
| `PLAY_SERVICE_ACCOUNT_JSON` | Google Play Service Account JSON | Google Cloud Console → IAM → Service Accounts |
| `SUPABASE_URL` | Supabase project URL | Dashboard → Settings → API |
| `SUPABASE_PUBLISHABLE_KEY` | Supabase publishable key | Dashboard → Settings → API |
| `YOUTUBE_API_KEY` | YouTube Data API v3 key | Google Cloud Console → APIs → YouTube Data API |

### Environment Variables (for CI):

Add these as **Repository Variables** (not secrets):
- `FLUTTER_VERSION`: `3.47.9`
- `JAVA_VERSION`: `17`

## 8. Google Play Console Setup

1. Create app in Play Console: `com.minioke.app`
2. Set up **Internal Testing** track
3. Create Service Account:
   - Google Cloud Console → IAM → Service Accounts
   - Grant "Release Manager" role for Play Console
   - Download JSON key → add to `PLAY_SERVICE_ACCOUNT_JSON` secret
4. Configure **App Signing** (Play App Signing recommended):
   - Upload the `minioke-upload.keystore` as upload key
   - Play manages the app signing key

## 9. Generate Keystore (if not exists)

```bash
cd android/keystore
chmod +x generate_keystore.sh
./generate_keystore.sh
```

This creates:
- `minioke-upload.keystore` (keep secure!)
- `key.properties` (add to .gitignore)

## 10. Local Development Config

Pass public Flutter configuration at run/build time:

```powershell
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY --dart-define=YOUTUBE_API_KEY=YOUR_API_KEY
```

Configure `SUPABASE_SERVICE_ROLE_KEY` only as a Supabase Edge Function secret.
Never pass it to Flutter or store it in GitHub build variables.

## 11. Verify Setup

```bash
# Test database connection
supabase db remote commit

# Test auth
supabase functions serve  # If using Edge Functions

# Test build
flutter build apk --release
```

## 12. First Deployment

```bash
# Push to main triggers CI
git push origin main

# Or manually trigger workflow
gh workflow run ci.yml -f environment=internal
```

Check GitHub Actions for build status. AAB will be uploaded to Play Console Internal Testing.

---

## Troubleshooting

### Migration Fails
```bash
# Check migration status
supabase migration list

# Reset local DB (careful - destroys data)
supabase db reset

# Re-push
supabase db push
```

### Build Fails - Keystore
Ensure `key.properties` exists in `android/` with correct paths:
```
storePassword=your_store_password
keyPassword=your_key_password
keyAlias=upload
storeFile=../keystore/minioke-upload.keystore
```

### Play Console Upload Fails
- Verify Service Account has "Release Manager" role
- Verify package name matches: `com.minioke.app`
- Check track exists (internal/closed/production)

### Supabase Connection Fails
- Verify URL and keys in GitHub secrets
- Check RLS policies allow authenticated access
- Verify auth providers configured correctly
```