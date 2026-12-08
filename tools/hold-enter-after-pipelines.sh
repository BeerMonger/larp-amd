#!/usr/bin/env bash
# Wait for larp's startup pipeline screen to clear, then hold Enter once.
# This is a test-only start gate for the issue #51 scene reproduction. It
# deliberately sends no movement or cutscene-skip input.
set -euo pipefail

timeout_s=${1:-900}
interval_s=${INTERVAL_S:-2}
wdotool=${WDTOOL:-"$HOME/.local/opt/wdotool/bin/wdotool"}
started=$SECONDS
saw_loading=0

tmp=$(mktemp --suffix=.png)
trap 'rm -f "$tmp"' EXIT

capture_screen() {
    if command -v grim >/dev/null; then
        grim "$tmp"
    elif command -v spectacle >/dev/null; then
        spectacle -b -n -o "$tmp"
    else
        echo "Need grim or spectacle to observe the pipeline screen." >&2
        exit 1
    fi
}

while (( SECONDS - started < timeout_s )); do
    window_id=$("$wdotool" search --name 'Americas.*larp' --regex --ignore-case 2>/dev/null | head -n1 | cut -f1 || true)
    if [[ -n $window_id ]]; then
        capture_screen
        screen_text=$(tesseract "$tmp" stdout 2>/dev/null || true)
        if grep -Eqi '(compiling|loading)[[:space:]]+pipelines' <<<"$screen_text"; then
            saw_loading=1
        elif (( saw_loading )); then
            "$wdotool" windowactivate "$window_id"
            "$wdotool" keydown Return
            sleep 4
            "$wdotool" keyup Return
            echo "Held Enter after startup pipeline loading cleared."
            exit 0
        fi
    fi
    sleep "$interval_s"
done

echo "Timed out waiting for startup pipeline loading to clear." >&2
exit 1
