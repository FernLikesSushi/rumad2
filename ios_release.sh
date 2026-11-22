#!/usr/bin/env bash
# Builds an App Store Connect (TestFlight/App Store) IPA and, if API key env
# vars are set, uploads it. Unlike ios_deploy.sh (dev devices, `debugging`
# export method) this needs an Apple Distribution cert in the keychain.
#   APPLE_DEVELOPMENT_TEAM          team ID (required)
#   APP_STORE_CONNECT_KEY_ID        } optional: upload with altool; the matching
#   APP_STORE_CONNECT_ISSUER_ID     } AuthKey_<KEY_ID>.p8 must be in
#                                   } ~/.private_keys
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

: "${APPLE_DEVELOPMENT_TEAM:?set APPLE_DEVELOPMENT_TEAM to your Apple team ID}"

pnpm tauri ios build --export-method app-store-connect

ipa=$(find src-tauri/gen/apple/build -name '*.ipa' -print -quit)
if [[ -z "$ipa" ]]; then
    echo "error: no .ipa found under src-tauri/gen/apple/build" >&2
    exit 1
fi
echo "Built: $ipa"

if [[ -n "${APP_STORE_CONNECT_KEY_ID:-}" && -n "${APP_STORE_CONNECT_ISSUER_ID:-}" ]]; then
    xcrun altool --upload-app --type ios -f "$ipa" \
        --apiKey "$APP_STORE_CONNECT_KEY_ID" --apiIssuer "$APP_STORE_CONNECT_ISSUER_ID"
else
    echo "Skipping upload (APP_STORE_CONNECT_KEY_ID/ISSUER_ID not set)."
fi
