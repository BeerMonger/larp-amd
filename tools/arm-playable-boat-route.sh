#!/usr/bin/env bash
# Prepare the runner-native playable-boat A/B route. Run this before the
# logged Faugus launch. It seeds the profile-local virtual-pad file with the
# established post-pipeline Account Picker input and straight acceleration.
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
mkdir -p "$(dirname -- "$active")"

for path in "$root/boat-route-after-pipeline.input"; do
  [ -e "$path" ] || { echo "missing required path: $path" >&2; exit 66; }
done

install_route() {
  local source=$1 temporary
  temporary=$(mktemp "${active}.XXXXXX")
  cp "$source" "$temporary"
  mv "$temporary" "$active"
}

install_route "$root/boat-route-after-pipeline.input"
echo "prepared $active for $label; launch Faugus and wait for visual playable-boat confirmation"
