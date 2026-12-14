#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
app_path="$PWD/build/CommutePeek.app"
install_path="$HOME/Applications/CommutePeek.app"
# Preserve the development signature. Never replace it with an ad-hoc signature.
codesign --verify --deep --strict "$app_path"
if ! codesign -dvv "$app_path" 2>&1 | rg '^Authority=Apple Development:' >/dev/null; then
  echo 'Install requires the signed Personal Team product build. Run scripts/build-app.sh first.' >&2
  exit 1
fi
mkdir -p "$HOME/Applications"
# Replace the bundle, rather than merging files: a static widget must not inherit
# the previous build's obsolete App Intent metadata. User data lives outside it.
install_stage="$(mktemp -d "$HOME/Applications/.CommutePeek-install.XXXXXX")"
cleanup() {
  install_status=$?
  if [ "$install_status" -ne 0 ] && [ -e "$install_stage/previous.app" ]; then
    rm -rf "$install_path"
    mv "$install_stage/previous.app" "$install_path"
    /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$install_path" || true
  fi
  rm -rf "$install_stage"
  return "$install_status"
}
trap cleanup EXIT
ditto "$app_path" "$install_stage/CommutePeek.app"
codesign --verify --deep --strict "$install_stage/CommutePeek.app"
# Stop only our two development products. Replacing a live bundle leaves its old
# host/helper running; two producers can then compete for the shared session.
python3 - "$app_path" "$install_path" <<'PY'
import os
import signal
import subprocess
import sys
import time

executables = {
    root + suffix
    for root in sys.argv[1:]
    for suffix in (
        '/Contents/MacOS/CommutePeek',
        '/Contents/PlugIns/CommutePeekWidget.appex/Contents/MacOS/CommutePeekWidget',
    )
}
def matching():
    processes = subprocess.check_output(['ps', '-axo', 'pid=,comm='], text=True)
    return [int(pid) for line in processes.splitlines()
            for pid, command in [line.strip().split(None, 1)]
            if command in executables]

for pid in matching():
    try:
        os.kill(pid, signal.SIGTERM)
    except ProcessLookupError:
        pass
deadline = time.monotonic() + 5
while matching():
    if time.monotonic() >= deadline:
        sys.exit('CommutePeek is still running; installation stopped before replacement.')
    time.sleep(0.1)
PY
if [ -e "$install_path" ]; then
  mv "$install_path" "$install_stage/previous.app"
fi
mv "$install_stage/CommutePeek.app" "$install_path"
codesign --verify --deep --strict "$install_path"
# An in-place development update can otherwise leave old widget gallery metadata.
# Refresh only this signed app; never reset the user's registration database.
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$install_path"
/usr/bin/pluginkit -a "$install_path/Contents/PlugIns/CommutePeekWidget.appex"
printf '%s\n' "$install_path"
