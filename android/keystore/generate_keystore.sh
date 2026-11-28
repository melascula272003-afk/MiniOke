#!/usr/bin/env bash
# android/keystore/generate_keystore.sh
# Run ONCE to generate upload keystore. NEVER commit the keystore or key.properties.
# Usage: chmod +x generate_keystore.sh && ./generate_keystore.sh

set -euo pipefail

KEYSTORE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KEYSTORE_FILE="$KEYSTORE_DIR/minioke-upload.keystore"
KEY_PROPS_FILE="$KEYSTORE_DIR/../key.properties"

echo "🔐 MiniOke Upload Keystore Generator"
echo "===================================="
echo ""

if [[ -f "$KEYSTORE_FILE" ]]; then
  echo "⚠️  Keystore already exists at $KEYSTORE_FILE"
  read -p "Overwrite? This will invalidate any existing Play Console uploads. (y/N) " -n 1 -r
  echo
  [[ ! $REPLY =~ ^[Yy]$ ]] && { echo "Aborted."; exit 1; }
fi

echo ""
echo "📝 Enter keystore passwords (will be saved to key.properties, which is gitignored):"
read -sp "Keystore store password: " STORE_PASS; echo
read -sp "Key password (press Enter to use same as store): " KEY_PASS; echo
KEY_PASS=${KEY_PASS:-$STORE_PASS}

if [[ ${#STORE_PASS} -lt 8 ]]; then
  echo "❌ Password must be at least 8 characters"
  exit 1
fi

echo ""
echo "🔧 Generating keystore (RSA 2048, 10,000 days validity)..."
keytool -genkeypair \
  -alias minioke-upload \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -keystore "$KEYSTORE_FILE" \
  -storepass "$STORE_PASS" \
  -keypass "$KEY_PASS" \
  -dname "CN=MiniOke, OU=Engineering, O=MiniOke, L=Manila, ST=Metro Manila, C=PH" \
  -deststoretype pkcs12

echo "✅ Keystore created: $KEYSTORE_FILE"

# Verify keystore
echo ""
echo "🔍 Verifying keystore..."
keytool -list -v -keystore "$KEYSTORE_FILE" -storepass "$STORE_PASS" -alias minioke-upload | head -20

# Generate key.properties (gitignored via android/.gitignore)
cat > "$KEY_PROPS_FILE" <<EOF
storePassword=$STORE_PASS
keyPassword=$KEY_PASS
keyAlias=minioke-upload
storeFile=../keystore/minioke-upload.keystore
EOF

chmod 600 "$KEY_PROPS_FILE"
echo "✅ key.properties created at $KEY_PROPS_FILE (chmod 600)"

# Output base64 for GitHub Secrets
echo ""
echo "📋 GITHUB SECRETS TO ADD (Settings → Secrets → Actions):"
echo "============================================================"
echo ""
BASE64_KEYSTORE=$(base64 -w 0 "$KEYSTORE_FILE" 2>/dev/null || base64 "$KEYSTORE_FILE")
echo "PLAY_STORE_KEYSTORE_BASE64=$BASE64_KEYSTORE"
echo "PLAY_STORE_KEYSTORE_PASSWORD=$STORE_PASS"
echo "PLAY_STORE_KEY_PASSWORD=$KEY_PASS"
echo "PLAY_STORE_KEY_ALIAS=minioke-upload"
echo ""
echo "🔐 SECURITY CHECKLIST:"
echo "======================"
echo "1. Copy the keystore file to a secure backup (1Password, Bitwarden, encrypted USB)"
echo "   cp $KEYSTORE_FILE /path/to/secure/backup/minioke-upload.keystore"
echo "2. Save the passwords in your password manager"
echo "3. Add the 4 secrets above to GitHub repository secrets"
echo "4. NEVER commit android/key.properties or android/keystore/minioke-upload.keystore"
echo "5. Verify .gitignore contains:"
echo "   android/key.properties"
echo "   android/keystore/*.keystore"
echo ""
echo "✅ Done! Run 'flutter build appbundle --release' to test signing locally."