#!/usr/bin/env bash
# Arm Kerosene's existing lab runner after a new testing-profile launch.
# Default mode only proves a live, visible player; --nature then starts
# Kerosene's built-in 140-location streaming pass. It never injects desktop
# input or changes the save directly.
set -euo pipefail

case "${1:-}" in
  "") mode=state ;;
  --nature) mode=nature ;;
  *) echo "usage: $0 [--nature]" >&2; exit 64 ;;
esac

profile='/home/generic/Games/Grand Theft Auto VI/larp-amd-fork-testing'
lab_dir="$profile/mods/Kerosene"
log="$profile/mods/ViceHook.log"
lab_run="$lab_dir/lab.run"
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

for path in "$lab_dir" "$log" "$root/kerosene-lab-state-a.run" "$root/kerosene-lab-state-b.run"; do
  [ -e "$path" ] || { echo "missing required path: $path" >&2; exit 66; }
done
if [ -e "$lab_run" ]; then
  archive="$lab_dir/lab.run.previous.$(date +%Y%m%d-%H%M%S)"
  mv "$lab_run" "$archive"
  echo "archived prior lab payload at $archive"
fi

initial_sum=$(sha256sum "$log" | awk '{print $1}')
deadline=$((SECONDS + 1800))
while (( SECONDS < deadline )); do
  current_sum=$(sha256sum "$log" | awk '{print $1}')
  if [ "$current_sum" != "$initial_sum" ] && rg -q '\[Kerosene\].*ready' "$log"; then
    break
  fi
  sleep 1
done
(( SECONDS < deadline )) || { echo 'timed out waiting for a new Kerosene launch' >&2; exit 75; }

last_line=$(wc -l < "$log")
ready=0
probe=0
while (( SECONDS < deadline )); do
  if (( probe % 2 == 0 )); then
    cp "$root/kerosene-lab-state-a.run" "$lab_run"
  else
    cp "$root/kerosene-lab-state-b.run" "$lab_run"
  fi
  probe=$((probe + 1))
  sleep 6

  now_line=$(wc -l < "$log")
  if (( now_line < last_line )); then last_line=0; fi
  if sed -n "$((last_line + 1)),\$p" "$log" | rg -q 'lab: readiness-[ab] .*visible 1 alive 1'; then
    ready=1
    break
  fi
  last_line=$now_line
done
(( ready == 1 )) || { echo 'no visible, alive player before timeout; lab stress was not started' >&2; exit 75; }

if [ "$mode" = nature ]; then
  cp "$root/kerosene-lab-nature-stress.run" "$lab_run"
  echo 'Kerosene nature stress armed; watch ViceHook.log for tpcheck lines and summary.'
else
  echo 'Kerosene state probe passed; no teleport or gameplay action was performed.'
fi
