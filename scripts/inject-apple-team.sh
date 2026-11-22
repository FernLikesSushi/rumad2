#!/usr/bin/env bash
# Writes the Apple Developer team ID into the generated Xcode project at
# build time, so it never has to live in a committed file. Reads it from
# APPLE_DEVELOPMENT_TEAM (the name the Tauri CLI uses) or DEVELOPMENT_TEAM.
# Idempotent: strips any existing DEVELOPMENT_TEAM lines first, then adds
# one per app-target build configuration (the ones with VALID_ARCHS).
#
# Locally, don't commit the result -- `git checkout` the pbxproj after, or
# just keep APPLE_DEVELOPMENT_TEAM exported and let CI run this.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

team="${APPLE_DEVELOPMENT_TEAM:-${DEVELOPMENT_TEAM:-}}"
if [[ -z "$team" ]]; then
  echo "inject-apple-team: no APPLE_DEVELOPMENT_TEAM/DEVELOPMENT_TEAM set -- leaving project unsigned-team." >&2
  exit 0
fi

pbxproj="src-tauri/gen/apple/rumad-2.xcodeproj/project.pbxproj"
sed -i.bak '/DEVELOPMENT_TEAM = /d' "$pbxproj"
sed -i.bak "s/^\([[:space:]]*\)VALID_ARCHS = arm64;/&\\
\1DEVELOPMENT_TEAM = \"$team\";/" "$pbxproj"
rm -f "$pbxproj.bak"
echo "inject-apple-team: set DEVELOPMENT_TEAM in $(grep -c 'DEVELOPMENT_TEAM = ' "$pbxproj") build configurations."
