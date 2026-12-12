#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
swift build -c release
bin_path="$(swift build -c release --show-bin-path)"
app_path="$PWD/build/CommutePeek.app"
mkdir -p "$app_path/Contents/MacOS"
cp "$bin_path/CommutePeek" "$app_path/Contents/MacOS/CommutePeek"
cp App/Info.plist "$app_path/Contents/Info.plist"
codesign --force --sign - "$app_path"
echo "$app_path"
