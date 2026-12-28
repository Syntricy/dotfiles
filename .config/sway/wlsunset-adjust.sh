#!/usr/bin/env bash
# Adjust the wlsunset night-light tint from Sway keybindings.
#
#   wlsunset-adjust.sh warmer  -> 250 K warmer (lower colour temperature)
#   wlsunset-adjust.sh cooler  -> 250 K cooler (higher colour temperature)
#   wlsunset-adjust.sh toggle  -> start at saved temp / stop
#   wlsunset-adjust.sh start   -> start if not running (login autostart)
#
# wlsunset has no runtime temperature control, so changing the temperature
# means restarting it. The high temperature is set 1 K above the low one
# (wlsunset requires high > low, minimum 1 K apart), so the tint stays
# effectively constant regardless of the time of day.
#
# Bound in ~/.config/sway/config to $mod+minus, $mod+equal and $mod+Shift+n.
set -euo pipefail

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/wlsunset"
STATE_FILE="$STATE_DIR/temp"
DEFAULT_TEMP=4000
MIN_TEMP=2500
MAX_TEMP=6500
STEP=250
ACTION="${1:-toggle}"

notify() {
    command -v notify-send >/dev/null 2>&1 && notify-send -a wlsunset "Night light" "$*" || true
}

read_temp() {
    local temp="$DEFAULT_TEMP"
    if [[ -r "$STATE_FILE" ]]; then
        local saved
        saved="$(<"$STATE_FILE")"
        if [[ "$saved" =~ ^[0-9]+$ ]]; then
            temp="$saved"
        fi
    fi
    # Clamp in case the state file was hand-edited.
    if (( temp < MIN_TEMP )); then temp=$MIN_TEMP; fi
    if (( temp > MAX_TEMP )); then temp=$MAX_TEMP; fi
    printf '%s\n' "$temp"
}

save_temp() {
    mkdir -p "$STATE_DIR"
    printf '%s\n' "$1" >"$STATE_FILE"
}

is_running() {
    pgrep -x wlsunset >/dev/null 2>&1
}

start_sunset() {
    local temp="$1"
    is_running && return 0
    # setsid detaches wlsunset from the keybind's process group so it keeps
    # running independently and its exit is reaped by init.
    setsid wlsunset -t "$temp" -T "$(( temp + 1 ))" >/dev/null 2>&1 </dev/null &
}

stop_sunset() {
    if is_running; then
        pkill -x wlsunset
        # Wait for the old instance to exit before restarting.
        local i
        for i in $(seq 1 20); do
            is_running || return 0
            sleep 0.05
        done
        pkill -9 -x wlsunset 2>/dev/null || true
    fi
}

apply_temp() {
    local temp="$1"
    save_temp "$temp"
    stop_sunset
    start_sunset "$temp"
}

case "$ACTION" in
    start)
        start_sunset "$(read_temp)"
        ;;
    warmer|cooler)
        temp="$(read_temp)"
        if [[ "$ACTION" == warmer ]]; then
            temp=$(( temp - STEP ))
            if (( temp < MIN_TEMP )); then temp=$MIN_TEMP; fi
        else
            temp=$(( temp + STEP ))
            if (( temp > MAX_TEMP )); then temp=$MAX_TEMP; fi
        fi
        apply_temp "$temp"
        notify "${temp} K ($ACTION)"
        ;;
    toggle)
        if is_running; then
            stop_sunset
            notify "off"
        else
            temp="$(read_temp)"
            apply_temp "$temp"
            notify "on - ${temp} K"
        fi
        ;;
    *)
        echo "usage: $0 [warmer|cooler|toggle|start]" >&2
        exit 2
        ;;
esac
