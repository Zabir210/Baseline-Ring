#!/usr/bin/env bash
# Portfolio screenshots of every iPhone screen, in light and dark mode.
# Builds a Debug simulator copy, loads the built-in example pattern (not real health data),
# opens each screen with --open-screen, and saves PNGs to ./screenshots.
#
# Usage: scripts/portfolio-screenshots.sh ["iPhone 16 Pro"]
set -euo pipefail

DEVICE="${1:-iPhone 16 Pro}"
BUNDLE_ID="com.zabir.baselinering"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/screenshots"
DERIVED="$ROOT/build/screenshots"
APP="$DERIVED/Build/Products/Debug-iphonesimulator/BaselineRing.app"

mkdir -p "$OUT"

echo "Building for $DEVICE…"
xcodebuild \
  -project "$ROOT/BaselineRing.xcodeproj" \
  -scheme BaselineRing \
  -configuration Debug \
  -destination "platform=iOS Simulator,name=$DEVICE" \
  -derivedDataPath "$DERIVED" \
  build | tail -n 3

xcrun simctl boot "$DEVICE" 2>/dev/null || true
xcrun simctl bootstatus "$DEVICE" -b
xcrun simctl status_bar "$DEVICE" override --time "9:41" --batteryState charged --batteryLevel 100 --wifiBars 3 --cellularBars 4
xcrun simctl install "$DEVICE" "$APP"

# name, screen (empty for Today), appearance
shoot() {
  xcrun simctl ui "$DEVICE" appearance "$3"
  xcrun simctl terminate "$DEVICE" "$BUNDLE_ID" 2>/dev/null || true
  if [ -n "$2" ]; then
    xcrun simctl launch "$DEVICE" "$BUNDLE_ID" --load-example-pattern --open-screen "$2" >/dev/null
  else
    xcrun simctl launch "$DEVICE" "$BUNDLE_ID" --load-example-pattern >/dev/null
  fi
  sleep 4
  xcrun simctl io "$DEVICE" screenshot "$OUT/$1-$3.png" >/dev/null
  echo "  $1-$3.png"
}

for mode in light dark; do
  shoot 01-today "" "$mode"
  shoot 02-readiness readiness "$mode"
  shoot 03-sleep sleep "$mode"
  shoot 04-activity activity "$mode"
  shoot 05-hrv hrv "$mode"
  shoot 06-resting-hr resting-hr "$mode"
  shoot 07-alerts alerts "$mode"
  shoot 08-journal journal "$mode"
  shoot 09-settings settings "$mode"
  shoot 10-components gallery "$mode"
done

xcrun simctl status_bar "$DEVICE" clear
echo "Saved to $OUT"
