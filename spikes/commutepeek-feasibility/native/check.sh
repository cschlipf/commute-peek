#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcrun swiftc -module-cache-path /tmp/commutepeek-stage-b-module-cache spikes/commutepeek-feasibility/native/Shared.swift spikes/commutepeek-feasibility/native/SelfCheck.swift -o /tmp/commutepeek-stage-b-self-check
/tmp/commutepeek-stage-b-self-check
