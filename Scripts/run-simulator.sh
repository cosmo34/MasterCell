#!/bin/bash
# Lance Master Cell sur le simulateur iPhone 17 (sans passer par le menu Destination Xcode).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCHEME="MasterCell"
SIM_NAME="${1:-iPhone 17}"
DERIVED="$ROOT/build/DerivedData"

cd "$ROOT"

echo "→ Build pour simulateur « $SIM_NAME »…"
xcodebuild \
  -scheme "$SCHEME" \
  -project MasterCell.xcodeproj \
  -configuration Debug \
  -destination "platform=iOS Simulator,name=$SIM_NAME" \
  -derivedDataPath "$DERIVED" \
  build

APP="$DERIVED/Build/Products/Debug-iphonesimulator/MasterCell.app"
BUNDLE_ID="com.cecilecandau.mastercell"

echo "→ Démarrage du simulateur…"
xcrun simctl boot "$SIM_NAME" 2>/dev/null || true
open -a Simulator

echo "→ Installation et lancement…"
xcrun simctl install booted "$APP"
xcrun simctl launch booted "$BUNDLE_ID"

echo "✓ Master Cell lancé sur $SIM_NAME"
