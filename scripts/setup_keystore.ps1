<#
.SYNOPSIS
    Generates Android upload keystore and creates key.properties for MiniOke
.DESCRIPTION
    Run this ONCE on your development machine to create the release signing keystore.
    The keystore file is gitignored; only the base64-encoded version goes to GitHub Secrets.
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$KeystorePassword,

    [Parameter(Mandatory=$true)]
    [string]$KeyPassword,

    [string]$Alias = "minioke-upload",

    [string]$Dname = "CN=MiniOke, OU=Engineering, O=MiniOke, L=City, ST=State, C=US",

    [int]$ValidityDays = 10000
)

$projectRoot = "C:\Users\Renan Lumbao\Desktop\MiniOke"
$keystoreDir = Join-Path $projectRoot "android\keystore"
$keystorePath = Join-Path $keystoreDir "minioke-upload.keystore"
$keyPropsPath = Join-Path $projectRoot "android\key.properties"

# Create keystore directory
if (-not (Test-Path $keystoreDir)) {
    New-Item -ItemType Directory -Path $keystoreDir -Force | Out-Null
    Write-Host "Created keystore directory: $keystoreDir"
}

# Generate keystore
Write-Host "Generating keystore at $keystorePath ..."
keytool -genkey -v `
    -keystore $keystorePath `
    -alias $Alias `
    -keyalg RSA `
    -keysize 2048 `
    -validity $ValidityDays `
    -storepass $KeystorePassword `
    -keypass $KeyPassword `
    -dname $Dname

if (-not (Test-Path $keystorePath)) {
    Write-Error "Keystore generation failed!"
    exit 1
}

Write-Host "`nKeystore created successfully!" -ForegroundColor Green

# Verify
Write-Host "`nVerifying keystore..."
keytool -list -v -keystore $keystorePath -alias $Alias -storepass $KeystorePassword

# Create key.properties
$keyPropsContent = @"
storePassword=$KeystorePassword
keyPassword=$KeyPassword
keyAlias=$Alias
storeFile=../keystore/minioke-upload.keystore
"@

Set-Content -Path $keyPropsPath -Value $keyPropsContent -Encoding UTF8
Write-Host "`nCreated key.properties at $keyPropsPath" -ForegroundColor Green

# Base64 encode for GitHub Secret
$bytes = [System.IO.File]::ReadAllBytes($keystorePath)
$base64 = [System.Convert]::ToBase64String($bytes)
$base64 | Set-Clipboard

Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "KEYSTORE BASE64 COPIED TO CLIPBOARD" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "Run this to add to GitHub Secrets:"
Write-Host "  gh secret set PLAY_STORE_KEYSTORE_BASE64 --body \"`$base64\"" -ForegroundColor Yellow
Write-Host ""
Write-Host "Also add these secrets:"
Write-Host "  gh secret set PLAY_STORE_KEYSTORE_PASSWORD --body \"$KeystorePassword\""
Write-Host "  gh secret set PLAY_STORE_KEY_PASSWORD --body \"$KeyPassword\""
Write-Host "  gh secret set PLAY_STORE_KEY_ALIAS --body \"$Alias\""
Write-Host "============================================" -ForegroundColor Cyan

# Security reminder
Write-Host "`n⚠️  SECURITY REMINDER:" -ForegroundColor Red
Write-Host "  - NEVER commit android/key.properties or the .keystore file"
Write-Host "  - Store passwords in a password manager"
Write-Host "  - Backup the keystore file to a secure location (USB, cloud vault)"
Write-Host "  - Losing the keystore = cannot update app on Play Store ever again"