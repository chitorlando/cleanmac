#!/usr/bin/env bash
# Packages an already-built app with an Applications shortcut; no Apple account.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_DIR="$ROOT/build/RocketMac.app"
DMG_PATH="$ROOT/build/RocketMac.dmg"
PYTHON="${PYTHON:-python3}"
DMG_ENV="$ROOT/build/dmg-tools"
ARTWORK_DIR="$ROOT/build/dmg-artwork"

if [ ! -d "$APP_DIR" ]; then
    echo "Build the app first: ./scripts/build-app.sh release arm64 x86_64" >&2
    exit 1
fi
codesign --verify --deep --strict "$APP_DIR"

swift "$ROOT/scripts/render-dmg-background.swift" \
    "$ROOT/Support/DMG/layout.json" "$ROOT/Support/AppIcon.icns" "$ARTWORK_DIR"

if [ ! -x "$DMG_ENV/bin/dmgbuild" ]; then
    "$PYTHON" -m venv "$DMG_ENV"
    "$DMG_ENV/bin/python" -m pip install \
        --disable-pip-version-check --no-warn-script-location \
        -r "$ROOT/Support/DMG/requirements.txt"
fi

"$DMG_ENV/bin/dmgbuild" -s "$ROOT/Support/DMG/settings.py" \
    -D "root=$ROOT" RocketMac "$DMG_PATH"
hdiutil verify "$DMG_PATH"
echo "$DMG_PATH"
