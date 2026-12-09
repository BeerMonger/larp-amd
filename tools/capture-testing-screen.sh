#!/usr/bin/env bash
# Capture the rendered testing desktop without changing focus or sending input.
# The testing Faugus profile is borderless, so this is the game frame when it
# is the foreground application. The caller must inspect the image; file/log
# activity alone is not a liveness result.
set -euo pipefail

profile='/home/generic/Games/Grand Theft Auto VI/larp-amd-fork-testing'
captures="$profile/control-artifacts/window-captures"

case "${1:-}" in
  "") ;;
  --output-dir)
    [ "${2:-}" ] || { echo "missing directory after --output-dir" >&2; exit 64; }
    captures=$2
    shift 2
    ;;
  *)
    echo "usage: $0 [--output-dir DIRECTORY]" >&2
    exit 64
    ;;
esac
[ "$#" -eq 0 ] || { echo "usage: $0 [--output-dir DIRECTORY]" >&2; exit 64; }

mkdir -p "$captures"
shot="$captures/$(date +%Y%m%d-%H%M%S)-$$-$RANDOM.png"

spectacle --fullscreen --background --nonotify --output "$shot"
for _ in {1..25}; do
  if [ -s "$shot" ]; then
    printf '%s\n' "$shot"
    exit 0
  fi
  sleep 0.2
done

echo "Spectacle did not produce a rendered capture: $shot" >&2
exit 74
