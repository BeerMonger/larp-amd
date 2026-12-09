#!/usr/bin/env bash
# Capture the rendered testing desktop without changing focus or sending input.
# The testing Faugus profile is borderless, so this is the game frame when it
# is the foreground application. The caller must inspect the image; file/log
# activity alone is not a liveness result.
set -euo pipefail

profile='/home/generic/Games/Grand Theft Auto VI/larp-amd-fork-testing'
captures="$profile/control-artifacts/window-captures"
mkdir -p "$captures"
shot="$captures/$(date +%Y%m%d-%H%M%S).png"

spectacle --fullscreen --background --nonotify --output "$shot"
printf '%s\n' "$shot"
