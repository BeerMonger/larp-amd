#!/usr/bin/env bash
# Watch actual rendered frames for the English playable-boat handoff, then
# release the initial right correction after a short, repeatable correction.
# It operates only through the runner-native virtual-pad file and does not
# focus, move, or inject desktop input.
set -euo pipefail

label=${1:-control}
case "$label" in
  *[!A-Za-z0-9._-]* | '')
    echo 'label must use only letters, numbers, dot, underscore, or hyphen' >&2
    exit 64
    ;;
esac

root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
profile='/home/generic/Games/Grand Theft Auto VI/larp-amd-fork-testing'
active="$profile/control-artifacts/boat-route.active.input"
evidence="$profile/control-artifacts/playable-boat/handoff-$label-$(date +%Y%m%d-%H%M%S)"
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
mkdir -p "$evidence"

for path in "$active" "$root/boat-route-straight.input" \
  "$root/capture-testing-screen.sh" "$root/record-playable-boat-baseline.sh"; do
  [ -e "$path" ] || { echo "missing required path: $path" >&2; exit 66; }
done

install_straight() {
  local temporary
  temporary=$(mktemp "${active}.XXXXXX")
  cp "$root/boat-route-straight.input" "$temporary"
  mv "$temporary" "$active"
}

is_running() {
  pgrep -f '^X:\\Games\\Grand Theft Auto VI\\larp-amd-fork-testing\\bin\\larp.exe' >/dev/null
}

echo "watching rendered frames for playable-boat handoff ($label)"
deadline=$((SECONDS + 900))
while (( SECONDS < deadline )); do
  is_running || { echo 'testing runner ended before handoff; no trace recorded' >&2; exit 75; }
  if ! shot=$("$root/capture-testing-screen.sh" --output-dir "$scratch"); then
    echo 'rendered capture unavailable; retrying handoff observation' >&2
    sleep 1
    continue
  fi
  ocr="${shot%.png}.txt"
  tesseract "$shot" "${ocr%.txt}" --psm 6 2>/dev/null || true
  if rg -qi 'you[[:space:]]+drive' "$ocr"; then
    cp "$shot" "$evidence/handoff-detected.png"
    cp "$ocr" "$evidence/handoff-detected.ocr.txt"
    printf 'handoff_detected_at=%s\n' "$(date --iso-8601=seconds)" > "$evidence/metadata.txt"
    # 0.60 left-stick for two seconds is a shallow, approximately 20-degree
    # correction on this boat. The runner already held it during the ignored
    # cinematic; this delay begins only after the actual rendered handoff.
    sleep 2
    install_straight
    printf 'straight_route_at=%s\n' "$(date --iso-8601=seconds)" >> "$evidence/metadata.txt"
    echo 'rendered handoff detected; switched to straight acceleration'
    exec "$root/record-playable-boat-baseline.sh" "$label"
  fi
  sleep 1
done

echo 'timed out waiting for rendered playable-boat handoff; no trace recorded' >&2
exit 75
