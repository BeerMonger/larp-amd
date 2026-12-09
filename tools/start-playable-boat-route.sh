#!/usr/bin/env bash
# Begin the measured route only after visual inspection confirms that the boat
# is under player control. It uses the existing reloadable virtual-pad input:
# one second of right steer followed by straight acceleration, then the fixed
# 60-second recorder. It never sends desktop input.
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
for path in "$active" "$root/boat-route-turn-right.input" \
  "$root/boat-route-straight.input" "$root/record-playable-boat-baseline.sh"; do
  [ -e "$path" ] || { echo "missing required path: $path" >&2; exit 66; }
done

install_route() {
  local source=$1 temporary
  temporary=$(mktemp "${active}.XXXXXX")
  cp "$source" "$temporary"
  mv "$temporary" "$active"
}

install_route "$root/boat-route-turn-right.input"
echo 'right turn started for one second'
sleep 1
install_route "$root/boat-route-straight.input"
echo 'straight acceleration started; recording 60 seconds'
exec "$root/record-playable-boat-baseline.sh" "$label"
