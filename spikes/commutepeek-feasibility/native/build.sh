#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcodebuild -project spikes/commutepeek-feasibility/native/CommutePeekSpike.xcodeproj -scheme CommutePeekSpike -configuration Debug -derivedDataPath /tmp/commutepeek-stage-b "$@" build
