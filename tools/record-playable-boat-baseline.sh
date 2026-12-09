#!/usr/bin/env bash
# Record the fixed local frame-pacing trace used for fork A/B tests. Start it
# only after successive rendered captures show the runner-native route has
# handed off to playable boat movement. It does not launch, focus, move, or
# inject desktop input. It ends the exact testing-profile larp.exe that it
# verified at start once the trace completes.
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
run="$profile/control-artifacts/playable-boat/$stamp-$label"
mkdir -p "$run/captures"

exe="$profile/bin/larp.exe"
[ -f "$exe" ] || { echo "missing testing artifact: $exe" >&2; exit 66; }

# The Wine program itself has this exact Windows command path. Do not select
# the Proton wrapper: it also mentions the executable but owns other children.
mapfile -t larp_pids < <(
  for proc in /proc/[0-9]*; do
    pid=${proc##*/}
    cmd=$(tr '\0' ' ' < "$proc/cmdline" 2>/dev/null || true)
    case "$cmd" in
      "X:\\Games\\Grand Theft Auto VI\\larp-amd-fork-testing\\bin\\larp.exe"*)
        printf '%s\n' "$pid"
        ;;
    esac
  done
)
case "${#larp_pids[@]}" in
  1) larp_pid=${larp_pids[0]} ;;
  0) echo 'no running testing-profile larp.exe; start the trace only after boat-scene entry' >&2; exit 75 ;;
  *) printf 'ambiguous testing-profile larp.exe processes: %s\n' "${larp_pids[*]}" >&2; exit 75 ;;
esac

metadata="$run/metadata.txt"
{
  echo 'scope=local, fixed 60-second playable-boat route; not a PortWatch benchmark'
  echo 'input=runner-native persistent RT plus a gentle left-stick turn'
  echo 'settings=FG off, FSR Quality, F9 overlay enabled'
  echo 'samples=0,15,30,45,60 seconds from confirmed playable-boat movement'
  printf 'started_at=%s\n' "$(date --iso-8601=seconds)"
  printf 'artifact_sha256=%s\n' "$(sha256sum "$exe" | awk '{print $1}')"
  printf 'source_commit=%s\n' "$(git -C "$repo" rev-parse HEAD)"
  printf 'source_branch=%s\n' "$(git -C "$repo" branch --show-current)"
  printf 'runner_pid=%s\n' "$larp_pid"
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
for elapsed in 15 30 45 60; do
  sleep 15
  capture "$elapsed"
done

if kill -0 "$larp_pid" 2>/dev/null; then
  kill -TERM "$larp_pid"
  printf 'terminated_runner_pid=%s\n' "$larp_pid" >> "$metadata"
fi
printf 'completed_at=%s\n' "$(date --iso-8601=seconds)" >> "$metadata"
printf 'baseline evidence: %s\n' "$run"
