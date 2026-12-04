<#
.SYNOPSIS
  MiniOke 0-Cost All-in-One Verify, Backend Push & Release Build Script.
.DESCRIPTION
  Runs Flutter pub get, analyze, and tests; optionally pushes Supabase migrations
  and Edge Functions; and builds free Web + Android APK artifacts.
#>
param(
  [switch]$SkipBackend,
  [switch]$BuildRelease
)

$ErrorActionPreference = "Stop"

Write-Host "=== 1. Checking Flutter SDK ===" -ForegroundColor Cyan
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
  Write-Error "Flutter SDK not found in PATH. Install Flutter (free) from https://docs.flutter.dev/get-started/install/windows and re-run."
  exit 1
}

flutter pub get
flutter analyze
flutter test

if (-not $SkipBackend) {
  Write-Host "`n=== 2. Deploying Supabase Migrations & Edge Functions (Free Tier) ===" -ForegroundColor Cyan
  if (Get-Command supabase -ErrorAction SilentlyContinue) {
    supabase db push
    supabase functions deploy validate-score --no-verify-jwt
    supabase functions deploy matchmaking --no-verify-jwt
    supabase functions deploy update-leaderboards --no-verify-jwt
  } else {
    Write-Warning "Supabase CLI not found. Skipping backend push (install with: npm i -g supabase)."
  }
}

if ($BuildRelease) {
  Write-Host "`n=== 3. Building Free Release Artifacts (Web + Android APK) ===" -ForegroundColor Cyan
  $supabaseUrl = $env:SUPABASE_URL
  $supabaseKey = $env:SUPABASE_PUBLISHABLE_KEY
  $ytKey = $env:YOUTUBE_API_KEY

  $defines = @()
  if ($supabaseUrl) { $defines += "--dart-define=SUPABASE_URL=$supabaseUrl" }
  if ($supabaseKey) { $defines += "--dart-define=SUPABASE_PUBLISHABLE_KEY=$supabaseKey" }
  if ($ytKey) { $defines += "--dart-define=YOUTUBE_API_KEY=$ytKey" }

  flutter build web --release @defines
  flutter build apk --release @defines

  Write-Host "`nDone! Artifacts ready at:" -ForegroundColor Green
  Write-Host "  Web: build/web/"
  Write-Host "  APK: build/app/outputs/flutter-apk/app-release.apk"
}
