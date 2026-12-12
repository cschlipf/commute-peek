#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcodebuild -project spikes/commuter-feasibility/native/CommuterSpike.xcodeproj -scheme CommuterSpike -configuration Debug -derivedDataPath /tmp/commuter-stage-b "$@" build
