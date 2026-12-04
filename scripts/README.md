# MiniOke Deployment Scripts

Helper scripts to automate the deployment process. Run in order:

## Script Execution Order

### 1. Supabase Setup (Run First)
```powershell
# Prerequisites: supabase login
.\scripts\setup_supabase.ps1 -ProjectRef "YOUR_PROJECT_REF"
```
- Runs all 10 migrations
- Creates 3 storage buckets (public)
- Deploys 3 Edge Functions
- Copies Realtime + pg_cron SQL to clipboard → paste in Dashboard

### 2. Android Keystore Generation (Run Once)
```powershell
.\scripts\setup_keystore.ps1 -KeystorePassword "YOUR_PASSWORD" -KeyPassword "YOUR_KEY_PASSWORD"
```
- Generates `android/keystore/minioke-upload.keystore`
- Creates `android/key.properties` (gitignored)
- Copies base64 keystore to clipboard → use in next step

### 3. GitHub Secrets Setup
```powershell
.\scripts\setup_github_secrets.ps1 `
  -SupabaseUrl "https://YOUR_PROJECT.supabase.co" `
  -SupabaseAnonKey "YOUR_ANON_KEY" `
  -YoutubeApiKey "YOUR_YOUTUBE_API_KEY" `
  -KeystoreBase64 "PASTE_FROM_CLIPBOARD" `
  -KeystorePassword "YOUR_KEYSTORE_PASSWORD" `
  -KeyPassword "YOUR_KEY_PASSWORD" `
  -KeyAlias "minioke-upload" `
  -PlayServiceAccountJson "PASTE_FULL_JSON"
```
- Sets all 8 required GitHub Secrets

### 4. Verify Local Build
```powershell
flutter build appbundle --release `
  --dart-define="SUPABASE_URL=https://YOUR_PROJECT.supabase.co" `
  --dart-define="SUPABASE_PUBLISHABLE_KEY=YOUR_ANON_KEY" `
  --dart-define="YOUTUBE_API_KEY=YOUR_YOUTUBE_API_KEY" `
  --obfuscate --split-debug-info=build/app/outputs/symbols
```

### 5. Trigger CI/CD
```powershell
git commit --allow-empty -m "chore: trigger CI"
git push origin main
```
- Watch GitHub Actions → all jobs should pass
- Internal Testing deploy auto-triggers

## Files Created

| Script | Purpose |
|--------|---------|
| `setup_supabase.ps1` | Migrations, buckets, functions, Realtime SQL |
| `setup_keystore.ps1` | Android release keystore + key.properties |
| `setup_github_secrets.ps1` | All 8 GitHub Secrets via `gh` CLI |
| `../DEPLOYMENT_GUIDE.md` | Complete manual step-by-step guide |
| `../supabase/config.toml.example` | Local Supabase dev config template |

## Prerequisites

Install before running scripts:
```powershell
# Windows (PowerShell as Admin)
scoop install supabase gh
# OR: winget install Supabase.supabase GitHub.cli

# Verify
supabase --version
gh --version
flutter doctor
```

## Security Notes

- **Never commit**: `android/key.properties`, `android/keystore/*.keystore`, `.env*`
- **Backup keystore** to secure location (password manager, encrypted USB)
- **Rotate secrets** if ever exposed
- **Service account JSON** has Play Console Release Manager access — treat as password

## Troubleshooting

| Issue | Fix |
|-------|-----|
| `supabase db push` fails | Check migration order in `supabase/migrations/` |
| Keystore generation fails | Ensure `keytool` in PATH (comes with JDK 17) |
| `gh secret set` fails | Run `gh auth login` first |
| Edge Function 500 | Check logs: `supabase functions logs FUNCTION_NAME` |
| Play Console upload fails | Verify service account has "Release Manager" role |

## Support

Full documentation: `../DEPLOYMENT_GUIDE.md`