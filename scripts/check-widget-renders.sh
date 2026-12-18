#!/bin/bash
# Standard SwiftUI content checks, not a WidgetKit hosting or VoiceOver test.
# Only synthetic data; never opens the app or reads its shared container.
set -euo pipefail
cd "$(dirname "$0")/.."
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
render_output="${1:-/tmp/commutepeek-widget-renders}"
render_work="$(mktemp -d)"
trap 'rm -rf "$render_work"' EXIT
mkdir -p "$render_output"
xcrun swiftc -emit-library -emit-module -module-name CommutePeekModel Sources/CommutePeekModel/*.swift -o "$render_work/libCommutePeekModel.dylib" -emit-module-path "$render_work/CommutePeekModel.swiftmodule"
xcrun swiftc -parse-as-library -D WIDGET_RENDER_CHECK -I "$render_work" -L "$render_work" -lCommutePeekModel -Xlinker -rpath -Xlinker "$render_work" Sources/CommutePeekApp/WidgetMenuIntent.swift Sources/CommutePeekWidget/CommutePeekWidget.swift scripts/widget-render-check.swift -o "$render_work/render"
"$render_work/render" "$render_output"
