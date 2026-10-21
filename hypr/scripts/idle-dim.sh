#!/bin/sh
# Usage: idle-dim.sh dim|restore
# Uses ddcutil when an external monitor is connected, brightnessctl otherwise.

state="${XDG_RUNTIME_DIR:-/tmp}/idle-dim-ddc"

external() {
    hyprctl monitors -j | jq -e 'any(.[]; .name | startswith("eDP") | not)' >/dev/null
}

case "$1" in
    dim)
        if external; then
            ddcutil --brief getvcp 10 | awk '{print $4}' > "$state"
            ddcutil --noverify setvcp 10 10
        else
            brightnessctl -s set 10
        fi
        ;;
    restore)
        if [ -f "$state" ]; then
            ddcutil --noverify setvcp 10 "$(cat "$state")"
            rm -f "$state"
        else
            brightnessctl -r
        fi
        ;;
esac
