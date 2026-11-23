#!/usr/bin/env bash
# AI-GENERATED FILE: written by Claude (Anthropic), not by a human.
# Review it with that in mind before changing or relying on it.
#
# Prepares a macOS build signed with iCloud key-value storage, which is
# what profile sync (src-tauri/src/icloud.rs) needs. Writes the following
# into the gitignored src-tauri/macos-icloud/ folder:
#   embedded.provisionprofile  the Developer ID profile, embedded in the .app
#   Entitlements.plist         the iCloud key-value store entitlements
#   tauri.conf.json            a config overlay pointing the bundler at both
# It then prints the overlay's path, which goes to `tauri build --config <path>`.
#
# It's opt-in instead of living in tauri.conf.json because iCloud is a
# restricted entitlement: macOS refuses to launch an app that claims it
# without a matching embedded provisioning profile. Plain builds stay as
# they were and just don't sync.
#
# Env:
#   APPLE_TEAM_ID             team ID (only kept in secrets, never in git)
#   MACOS_PROVISION_PROFILE   base64 of a "Developer ID" provisioning profile
#                             for App ID me.fern.rumad2 with iCloud enabled
#                             (the same App ID as iOS: tauri.conf.json)
#     or MACOS_PROVISION_PROFILE_PATH  the same profile as a file (local use)
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

die() { echo "macos-icloud: $*" >&2; exit 1; }

team="${APPLE_TEAM_ID:-}"
[[ -n "$team" ]] || die "APPLE_TEAM_ID not set"

out="$PWD/src-tauri/macos-icloud"
mkdir -p "$out"
profile="$out/embedded.provisionprofile"
if [[ -n "${MACOS_PROVISION_PROFILE:-}" ]]; then
  printf '%s' "$MACOS_PROVISION_PROFILE" | base64 --decode > "$profile"
elif [[ -n "${MACOS_PROVISION_PROFILE_PATH:-}" ]]; then
  cp "$MACOS_PROVISION_PROFILE_PATH" "$profile"
else
  die "set MACOS_PROVISION_PROFILE or MACOS_PROVISION_PROFILE_PATH"
fi

# Fail the build here, not at launch: a profile without iCloud or for the
# wrong team produces an app macOS won't open.
decoded="$(security cms -D -i "$profile")" || die "not a valid provisioning profile"
kv="$(plutil -extract Entitlements.com\\.apple\\.developer\\.ubiquity-kvstore-identifier raw -o - - <<<"$decoded" 2>/dev/null)" ||
  die "profile has no iCloud key-value storage entitlement -- enable iCloud on the App ID and regenerate it"
[[ "$kv" == "$team".* ]] || die "profile's key-value store identifier ($kv) isn't for team $team"

# Same bundle ID as iOS (tauri.conf.json), so both platforms resolve
# to one store.
bundle_id="me.fern.rumad2"
cat > "$out/Entitlements.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>com.apple.application-identifier</key>
	<string>$team.$bundle_id</string>
	<key>com.apple.developer.team-identifier</key>
	<string>$team</string>
	<key>com.apple.developer.ubiquity-kvstore-identifier</key>
	<string>$team.$bundle_id</string>
</dict>
</plist>
EOF

cat > "$out/tauri.conf.json" <<EOF
{
  "bundle": {
    "macOS": {
      "entitlements": "$out/Entitlements.plist",
      "files": { "embedded.provisionprofile": "$profile" }
    }
  }
}
EOF

echo "$out/tauri.conf.json"
