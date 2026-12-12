#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcrun swiftc -module-cache-path /tmp/commuter-stage-b-module-cache spikes/commuter-feasibility/native/Shared.swift spikes/commuter-feasibility/native/SelfCheck.swift -o /tmp/commuter-stage-b-self-check
/tmp/commuter-stage-b-self-check
