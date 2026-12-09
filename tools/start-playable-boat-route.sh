#!/usr/bin/env bash
# Begin the measured route only after visual inspection indicates that the boat
# is under player control. It verifies that conclusion with the existing
# non-mutating Kerosene state probe around a bounded runner-native right turn
# before it starts the fixed 60-second recorder. It stops turning at roughly
# 20 degrees, then never sends desktop input.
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
lab_dir="$profile/mods/Kerosene"
log="$profile/mods/ViceHook.log"
for path in "$active" "$root/boat-route-turn-right.input" \
  "$root/boat-route-straight.input" "$root/record-playable-boat-baseline.sh" \
  "$root/kerosene-lab-boat-probe-before.run" \
  "$root/kerosene-lab-boat-probe-after.run" "$lab_dir" "$log"; do
  [ -e "$path" ] || { echo "missing required path: $path" >&2; exit 66; }
done

install_route() {
  local source=$1 temporary
  temporary=$(mktemp "${active}.XXXXXX")
  cp "$source" "$temporary"
  mv "$temporary" "$active"
}

state_probe() {
  local source=$1 label=$2 last_line line deadline
  last_line=$(wc -l < "$log")
  cp "$source" "$lab_dir/lab.run"
  deadline=$((SECONDS + 10))
  while (( SECONDS < deadline )); do
    line=$(sed -n "$((last_line + 1)),\$p" "$log" | rg "lab: ${label} .* heading .* at \(" | tail -1 || true)
    [ -n "$line" ] && { printf '%s\n' "$line"; return 0; }
    sleep 1
  done
  echo "timed out waiting for Kerosene ${label} state" >&2
  return 75
}

measure_state_change() {
  local before=$1 after=$2
  local bx by bh ax ay ah
  read -r bx by bh <<<"$(sed -n 's/.*heading \([-0-9.]*\) at (\([-0-9.]*\), \([-0-9.]*\),.*/\2 \3 \1/p' <<<"$before")"
  read -r ax ay ah <<<"$(sed -n 's/.*heading \([-0-9.]*\) at (\([-0-9.]*\), \([-0-9.]*\),.*/\2 \3 \1/p' <<<"$after")"
  if [ -z "${bx:-}" ] || [ -z "${by:-}" ] || [ -z "${bh:-}" ] || [ -z "${ax:-}" ] || [ -z "${ay:-}" ] || [ -z "${ah:-}" ]; then
    return 1
  fi
  awk -v bx="$bx" -v by="$by" -v bh="$bh" -v ax="$ax" -v ay="$ay" -v ah="$ah" '
  BEGIN {
    distance = sqrt((ax - bx) ^ 2 + (ay - by) ^ 2)
    turn = ah - bh
    while (turn > 3.14159265) turn -= 6.2831853
    while (turn < -3.14159265) turn += 6.2831853
    if (turn < 0) turn = -turn
    printf "%.6f %.6f", distance, turn
  }
  '
}

before=$(state_probe "$root/kerosene-lab-boat-probe-before.run" boat-probe-before)
install_route "$root/boat-route-turn-right.input"
echo 'measuring right turn toward 0.35 rad (about 20 degrees)'
after=''
for _ in {1..8}; do
  sleep 0.25
  after=$(state_probe "$root/kerosene-lab-boat-probe-after.run" boat-probe-after)
  if ! read -r distance turn <<<"$(measure_state_change "$before" "$after")"; then
    install_route "$root/boat-route-straight.input"
    echo 'Kerosene state was not parseable; no benchmark was recorded' >&2
    exit 75
  fi
  awk -v turn="$turn" 'BEGIN { exit !(turn >= 0.30) }' && break
done
install_route "$root/boat-route-straight.input"

if [ -z "$after" ]; then
  echo 'right-turn measurement did not return state; no benchmark was recorded' >&2
  exit 75
fi
read -r distance turn <<<"$(measure_state_change "$before" "$after")"
if ! result=$(awk -v distance="$distance" -v turn="$turn" '
  BEGIN {
    printf "distance %.2f m, heading %.3f rad", distance, turn
    exit !(distance >= 0.5 && turn >= 0.10 && turn <= 0.80)
  }
'); then
  echo "playable-boat input probe did not respond ($result); no benchmark was recorded" >&2
  exit 75
fi
echo "playable-boat input probe passed ($result); recording 60 seconds"
exec "$root/record-playable-boat-baseline.sh" "$label"
