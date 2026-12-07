#!/usr/bin/env bash
# Precompiles the iOS and macOS app icons for builds on Xcode older than 27.
#
# assets/AppleIcons.xcassets/AppIcon.icon uses Icon Composer features that
# Xcode 26's actool can't read (it crashes with "attempt to insert nil
# object"). CI runners don't have Xcode 27 yet, so run this with Xcode 27+ and
# commit the output in rumad2_ui/{ios,macos}/Runner/PrecompiledIcons/.
# Builds with RUMAD_PRECOMPILED_ICONS=YES copy those files into the app
# instead of compiling the icon and asset catalog themselves.
#
#   assets/compile-apple-icons.sh          # regenerate (needs Xcode 27+)
#   assets/compile-apple-icons.sh --check  # fail if the output is stale
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
icon="assets/AppleIcons.xcassets/AppIcon.icon"

deployment_target() { # platform
  local key
  case "$1" in
    ios) key=IPHONEOS_DEPLOYMENT_TARGET ;;
    macos) key=MACOSX_DEPLOYMENT_TARGET ;;
  esac
  awk -v k="$key" '$1 == k {sub(/;$/, "", $3); print $3; exit}' \
    "$root/rumad2_ui/$1/Runner.xcodeproj/project.pbxproj"
}

# Hash of everything the compiled output depends on.
inputs_hash() { # platform
  (
    cd "$root"
    echo "deployment-target $(deployment_target "$1")"
    find "$icon" "rumad2_ui/$1/Runner/Assets.xcassets" -type f ! -name .DS_Store -print0 |
      LC_ALL=C sort -z | xargs -0 shasum -a 256
  ) | shasum -a 256 | cut -d' ' -f1
}

if [ "${1:-}" = --check ]; then
  stale=0
  for platform in ios macos; do
    stamp="$root/rumad2_ui/$platform/Runner/PrecompiledIcons/inputs.sha256"
    if [ "$(cat "$stamp" 2>/dev/null)" != "$(inputs_hash "$platform")" ]; then
      echo "Precompiled $platform icons are stale: run assets/compile-apple-icons.sh with Xcode 27+." >&2
      stale=1
    fi
  done
  exit "$stale"
fi

major=$(xcodebuild -version | awk '/^Xcode /{split($2, v, "."); print v[1]; exit}')
if [ "$major" -lt 27 ]; then
  echo "Xcode $major can't compile $icon; select Xcode 27 or later." >&2
  exit 1
fi

for platform in ios macos; do
  out="$root/rumad2_ui/$platform/Runner/PrecompiledIcons"
  rm -rf "$out"
  mkdir -p "$out"
  case "$platform" in
    ios) args=(--platform iphoneos --target-device iphone --target-device ipad) ;;
    macos) args=(--platform macosx --target-device mac) ;;
  esac
  xcrun actool \
    "$root/rumad2_ui/$platform/Runner/Assets.xcassets" "$root/$icon" \
    --compile "$out" \
    "${args[@]}" \
    --minimum-deployment-target "$(deployment_target "$platform")" \
    --app-icon AppIcon \
    --compress-pngs \
    --development-region en \
    --output-partial-info-plist "$out/partial.plist" \
    --output-format human-readable-text \
    --errors --warnings
  inputs_hash "$platform" > "$out/inputs.sha256"
  echo "Wrote $out"
done
