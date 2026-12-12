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
ditto "$app_path" "$install_path"
codesign --verify --deep --strict "$install_path"
printf '%s\n' "$install_path"
