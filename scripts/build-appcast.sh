#!/usr/bin/env bash
# Packages the final DMG and localized notes, then signs it with Sparkle.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TAG="${1:?Usage: build-appcast.sh vMAJOR.MINOR.PATCH}"
# shellcheck source=lib/sparkle.sh
source "$ROOT/scripts/lib/sparkle.sh"
TOOLS="${SPARKLE_TOOLS_DIR:-$(sparkle_artifacts_dir "$ROOT")/bin}"
OUTPUT="$ROOT/build/release"
# The first build number after CleanMac, the app's name until 1.0.0 (build 1002).
# Sparkle in CleanMac finds the new app in an update by its name or its bundle
# identifier, and RocketMac changed both, so it can't install RocketMac. Builds
# below this one get every update as informational instead: Sparkle shows it
# with a button that opens its release page, where RocketMac is downloaded by
# hand. Keep it as it is, whatever the version being released.
RENAME_BUILD_NUMBER=1003
PLIST="$ROOT/build/RocketMac.app/Contents/Info.plist"
VERSION="$(plutil -extract CFBundleShortVersionString raw -o - "$PLIST")"
if [ "$TAG" != "v$VERSION" ]; then
    echo "Tag $TAG does not match the built app's version $VERSION." >&2
    exit 1
fi
if [ -e "$OUTPUT" ]; then
    echo "$OUTPUT already exists. Move it aside before generating a new release." >&2
    exit 1
fi

mkdir -p "$OUTPUT"
cp "$ROOT/build/RocketMac.dmg" "$OUTPUT/RocketMac.dmg"
cp "$ROOT/releases/$TAG.en.html" "$OUTPUT/RocketMac.html"
cp "$ROOT/releases/$TAG.es.html" "$OUTPUT/RocketMac.es.html"
DOWNLOAD_URL="https://github.com/chitorlando/rocketmac/releases/download/$TAG/"
RELEASE_PAGE="https://github.com/chitorlando/rocketmac/releases/tag/$TAG"
ARGS=(--download-url-prefix "$DOWNLOAD_URL" --release-notes-url-prefix "$DOWNLOAD_URL"
      --link "$RELEASE_PAGE" --informational-update-versions "<$RENAME_BUILD_NUMBER"
      --maximum-deltas 0)

if [ -n "${SPARKLE_PRIVATE_KEY:-}" ]; then
    # Standard input keeps the secret out of process arguments and log output.
    printf '%s' "$SPARKLE_PRIVATE_KEY" | "$TOOLS/generate_appcast" \
        --ed-key-file - "${ARGS[@]}" "$OUTPUT"
else
    "$TOOLS/generate_appcast" --account "$SPARKLE_KEY_ACCOUNT" "${ARGS[@]}" "$OUTPUT"
fi

# Verify against the public key actually shipped in the app, not just the
# signing key supplied by CI. A mismatched secret must never reach a release.
swift "$ROOT/scripts/verify-update.swift" "$PLIST" "$OUTPUT" "$TAG" "$RENAME_BUILD_NUMBER"
(cd "$OUTPUT" && shasum -a 256 RocketMac.dmg > SHA256SUMS.txt)
