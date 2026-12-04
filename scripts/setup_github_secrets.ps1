<#
.SYNOPSIS
    Sets all required GitHub Secrets for MiniOke CI/CD pipeline
.DESCRIPTION
    Run after you have:
    1. Created Supabase project and captured credentials
    2. Generated Android keystore (run setup_keystore.ps1 first)
    3. Created Play Console service account JSON
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$SupabaseUrl,

    [Parameter(Mandatory=$true)]
    [string]$SupabaseAnonKey,

    [Parameter(Mandatory=$true)]
    [string]$YoutubeApiKey,

    [Parameter(Mandatory=$true)]
    [string]$KeystoreBase64,

    [Parameter(Mandatory=$true)]
    [string]$KeystorePassword,

    [Parameter(Mandatory=$true)]
    [string]$KeyPassword,

    [Parameter(Mandatory=$true)]
    [string]$KeyAlias,

    [Parameter(Mandatory=$true)]
    [string]$PlayServiceAccountJson
)

$secrets = @{
    "SUPABASE_URL"                    = $SupabaseUrl
    "SUPABASE_PUBLISHABLE_KEY"        = $SupabaseAnonKey
    "YOUTUBE_API_KEY"                 = $YoutubeApiKey
    "PLAY_STORE_KEYSTORE_BASE64"      = $KeystoreBase64
    "PLAY_STORE_KEYSTORE_PASSWORD"    = $KeystorePassword
    "PLAY_STORE_KEY_PASSWORD"         = $KeyPassword
    "PLAY_STORE_KEY_ALIAS"            = $KeyAlias
    "PLAY_SERVICE_ACCOUNT_JSON"       = $PlayServiceAccountJson
}

Write-Host "Setting GitHub Secrets for MiniOke..." -ForegroundColor Cyan

foreach ($kv in $secrets.GetEnumerator()) {
    $name = $kv.Key
    $value = $kv.Value
    Write-Host "  Setting $name ..."
    gh secret set $name --body $value
    if ($LASTEXITCODE -ne 0) {
        Write-Error "Failed to set $name"
        exit 1
    }
}

Write-Host "`nAll secrets set successfully!" -ForegroundColor Green
Write-Host "`nVerifying..."
gh secret list