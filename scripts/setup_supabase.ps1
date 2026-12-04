<#
.SYNOPSIS
    Automates Supabase project setup for MiniOke
.DESCRIPTION
    Run after: supabase login && supabase link --project-ref YOUR_REF
    This script runs migrations, creates buckets, deploys functions, sets up pg_cron.
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$ProjectRef
)

Write-Host "Setting up Supabase project: $ProjectRef" -ForegroundColor Cyan

# Link project (idempotent)
Write-Host "`n1. Linking project..."
supabase link --project-ref $ProjectRef

# Run migrations
Write-Host "`n2. Running migrations (10 files)..."
supabase db push
if ($LASTEXITCODE -ne 0) {
    Write-Error "Migrations failed! Check supabase/migrations/ order."
    exit 1
}

# Create storage buckets
Write-Host "`n3. Creating storage buckets..."
$buckets = @("song-covers", "song-audio", "midi-refs")
foreach ($bucket in $buckets) {
    Write-Host "  Creating bucket: $bucket"
    supabase storage create $bucket --public
}

# Deploy Edge Functions
Write-Host "`n4. Deploying Edge Functions..."
$functions = @("validate-score", "matchmaking", "update-leaderboards")
foreach ($fn in $functions) {
    Write-Host "  Deploying: $fn"
    supabase functions deploy $fn --no-verify-jwt
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Function $fn deploy failed - check Dashboard logs"
    }
}

# SQL for Realtime + pg_cron (must run in Dashboard SQL Editor)
Write-Host "`n5. SQL commands to run in Dashboard → SQL Editor:" -ForegroundColor Yellow
$realtimeSql = @"
-- Enable Realtime for room/match tables
ALTER PUBLICATION supabase_realtime ADD TABLE rooms, matches, room_participants;
"@

$cronSql = @"
-- Enable pg_cron and schedule leaderboard refresh
CREATE EXTENSION IF NOT EXISTS pg_cron;

SELECT cron.schedule(
  'refresh-leaderboards',
  '*/5 * * * *',
  'SELECT refresh_leaderboards();'
);

-- Verify
SELECT * FROM cron.job;
"@

Write-Host "`n--- COPY & RUN IN SUPABASE DASHBOARD → SQL EDITOR ---" -ForegroundColor Cyan
Write-Host $realtimeSql
Write-Host "`n--- THEN RUN THIS ---" -ForegroundColor Cyan
Write-Host $cronSql

# Copy to clipboard
($realtimeSql + "`n`n" + $cronSql) | Set-Clipboard
Write-Host "`n✅ SQL copied to clipboard!" -ForegroundColor Green

Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "SUPABASE SETUP COMPLETE" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "Next steps:"
Write-Host "  1. Paste SQL in Dashboard → SQL Editor (already in clipboard)"
Write-Host "  2. Verify in Dashboard:"
Write-Host "     - Table Editor → 10+ tables exist"
Write-Host "     - Storage → 3 public buckets"
Write-Host "     - Realtime → Replication → rooms, matches, room_participants ON"
Write-Host "     - Edge Functions → 3 functions deployed"
Write-Host "     - Database → Extensions → pg_cron enabled"
Write-Host "  3. Capture credentials for GitHub Secrets:"
Write-Host "     Settings → API → URL, anon key, service_role key"
Write-Host "============================================" -ForegroundColor Cyan