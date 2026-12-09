#!/usr/bin/env bash
# Prepare and arm the runner-native playable-boat A/B route. Run this before
# the logged Faugus launch. It waits for Kerosene's non-mutating state probe
# to report real player motion, applies a one-second right turn through the
# existing virtual pad, then starts the bounded 60-second recorder.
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
lab_dir="$profile/mods/Kerosene"
log="$profile/mods/ViceHook.log"
active="$profile/control-artifacts/boat-route.active.input"
mkdir -p "$(dirname -- "$active")"

for path in "$lab_dir" "$log" "$root/boat-route-after-pipeline.input" \
  "$root/boat-route-turn-right.input" "$root/boat-route-straight.input" \
  "$root/kerosene-lab-boat-a.run" "$root/kerosene-lab-boat-b.run" \
  "$root/record-playable-boat-baseline.sh"; do
  [ -e "$path" ] || { echo "missing required path: $path" >&2; exit 66; }
done

install_route() {
  local source=$1 temporary
  temporary=$(mktemp "${active}.XXXXXX")
  cp "$source" "$temporary"
  mv "$temporary" "$active"
}

install_route "$root/boat-route-after-pipeline.input"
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
probe=0
while (( SECONDS < deadline )); do
  if (( probe % 2 == 0 )); then
    cp "$root/kerosene-lab-boat-a.run" "$lab_dir/lab.run"
  else
    cp "$root/kerosene-lab-boat-b.run" "$lab_dir/lab.run"
  fi
  probe=$((probe + 1))
  sleep 3

  now_line=$(wc -l < "$log")
  if (( now_line < last_line )); then last_line=0; fi
  state=$(sed -n "$((last_line + 1)),\$p" "$log" | rg 'lab: boat-gate-[ab] .* speed ' | tail -1 || true)
  last_line=$now_line
  speed=$(sed -n 's/.* speed \([0-9.]*\).*/\1/p' <<<"$state")
  if [ -n "$speed" ] && awk -v speed="$speed" 'BEGIN { exit !(speed >= 5) }'; then
    install_route "$root/boat-route-turn-right.input"
    echo "playable boat confirmed at ${speed} m/s; turning right for one second"
    sleep 1
    install_route "$root/boat-route-straight.input"
    echo 'boat route is straight; starting bounded 60-second capture'
    exec "$root/record-playable-boat-baseline.sh" "$label"
  fi
done

echo 'timed out waiting for playable boat motion; no benchmark was recorded' >&2
exit 75
