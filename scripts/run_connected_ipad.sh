#!/bin/zsh

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PROJECT_PATH="$ROOT_DIR/AISubtitleStudioSTT.xcodeproj"
SCHEME="AISubtitleStudioSTT"
BUNDLE_ID="com.soseolgayumossi.AISubtitleStudioSTT"
DERIVED_DATA="$ROOT_DIR/.deriveddata-device"

MODE="${1:-run}"

if [[ "$MODE" != "run" && "$MODE" != "--build-only" ]]; then
  echo "Usage: $0 [--build-only]"
  exit 1
fi

DEVICE_LINE="$(xcrun xctrace list devices 2>/dev/null | awk '/iPad/ && $0 !~ /Simulator/ { print; exit }')"

if [[ -z "$DEVICE_LINE" ]]; then
  echo "No connected physical iPad was found."
  exit 1
fi

DEVICE_UDID="$(printf '%s\n' "$DEVICE_LINE" | sed -E 's/.*\(([A-F0-9-]+)\)$/\1/')"
DEVICE_NAME="$(printf '%s\n' "$DEVICE_LINE" | sed -E 's/^(.*) \([0-9.]+\) \([A-F0-9-]+\)$/\1/')"

echo "Using iPad: $DEVICE_NAME ($DEVICE_UDID)"

xcodebuild \
  -project "$PROJECT_PATH" \
  -scheme "$SCHEME" \
  -derivedDataPath "$DERIVED_DATA" \
  -destination "id=$DEVICE_UDID" \
  -allowProvisioningUpdates \
  -allowProvisioningDeviceRegistration \
  build

if [[ "$MODE" == "--build-only" ]]; then
  exit 0
fi

APP_PATH="$DERIVED_DATA/Build/Products/Debug-iphoneos/AISubtitleStudioSTT.app"

if [[ ! -d "$APP_PATH" ]]; then
  echo "Built app bundle was not found at $APP_PATH"
  exit 1
fi

xcrun devicectl device install app --device "$DEVICE_UDID" "$APP_PATH"
xcrun devicectl device process launch --device "$DEVICE_UDID" --terminate-existing "$BUNDLE_ID"
