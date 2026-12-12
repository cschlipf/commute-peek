#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
# Override the Personal Team with DEVELOPMENT_TEAM=... as an xcodebuild argument.
# Unsigned assembly is for compile checks only; it is never installed automatically.
xcodebuild -project CommutePeek.xcodeproj -scheme CommutePeek -configuration Debug \
  -destination 'platform=macOS' -derivedDataPath "$PWD/build/DerivedData" \
  CONFIGURATION_BUILD_DIR="$PWD/build" "$@" build
printf '%s\n' "$PWD/build/CommutePeek.app"
