#!/usr/bin/env bash
# Record the fixed, no-input local frame-pacing trace used for fork A/B tests.
# Start it only after the rendered boat cutscene is visibly on screen. It does
# not launch, focus, move, or inject input into the game.
set -euo pipefail

label=${1:-control}
case "$label" in
  *[!A-Za-z0-9._-]* | '')
    echo 'label must use only letters, numbers, dot, underscore, or hyphen' >&2
    exit 64
    ;;
esac

root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
repo=$(CDPATH= cd -- "$root/.." && pwd)
profile='/home/generic/Games/Grand Theft Auto VI/larp-amd-fork-testing'
stamp=$(date +%Y%m%d-%H%M%S)
run="$profile/control-artifacts/boat-cutscene/$stamp-$label"
mkdir -p "$run/captures"

exe="$profile/bin/larp.exe"
[ -f "$exe" ] || { echo "missing testing artifact: $exe" >&2; exit 66; }

metadata="$run/metadata.txt"
{
  echo 'scope=local, fixed 140-second boat-cutscene trace; not a PortWatch benchmark'
  echo 'input=none; runner-native bootstrap has already completed'
  echo 'settings=FG off, FSR Quality, F9 overlay enabled'
  echo 'samples=0,35,70,105,140 seconds from visible boat-scene entry'
  printf 'started_at=%s\n' "$(date --iso-8601=seconds)"
  printf 'artifact_sha256=%s\n' "$(sha256sum "$exe" | awk '{print $1}')"
  printf 'source_commit=%s\n' "$(git -C "$repo" rev-parse HEAD)"
  printf 'source_branch=%s\n' "$(git -C "$repo" branch --show-current)"
} > "$metadata"

capture() {
  local elapsed=$1 shot ocr
  shot=$(
    "$root/capture-testing-screen.sh" --output-dir "$run/captures"
  )
  ocr="$run/sample-${elapsed}s.ocr.txt"
  tesseract "$shot" "${ocr%.txt}" --psm 6 2>/dev/null || true
  {
    printf 'sample_%ss=%s\n' "$elapsed" "$shot"
    printf 'sample_%ss_at=%s\n' "$elapsed" "$(date --iso-8601=seconds)"
    printf 'sample_%ss_ocr=%s\n' "$elapsed" "$ocr"
  } >> "$metadata"
  printf 'captured %ss: %s\n' "$elapsed" "$shot"
}

capture 0
for elapsed in 35 70 105 140; do
  sleep 35
  capture "$elapsed"
done

printf 'completed_at=%s\n' "$(date --iso-8601=seconds)" >> "$metadata"
printf 'baseline evidence: %s\n' "$run"
