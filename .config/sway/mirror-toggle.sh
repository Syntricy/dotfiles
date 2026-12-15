#!/usr/bin/env bash
# Mirror the laptop panel (eDP-1) onto the external monitor (HDMI-A-1)
# using wl-mirror, or switch back to extended mode.
#
#   mirror-toggle.sh start   -> start mirroring (no-op if already running)
#   mirror-toggle.sh stop    -> stop mirroring (back to extended)
#   mirror-toggle.sh toggle  -> toggle (default)
#
# Bound to $mod+Shift+m in ~/.config/sway/config.
set -euo pipefail

LAPTOP=eDP-1
EXT=HDMI-A-1
ACTION="${1:-toggle}"

notify() {
    command -v notify-send >/dev/null 2>&1 && notify-send "Display" "$*" || true
}

mirror_bin() {
    command -v wl-mirror || echo "$HOME/.local/bin/wl-mirror"
}

wait_for_output() {
    # Give the external a chance to show up (e.g. at login after hotplug).
    local i
    for i in $(seq 1 20); do
        if swaymsg -t get_outputs -r 2>/dev/null | grep -q "\"name\": \"$EXT\""; then
            return 0
        fi
        sleep 0.5
    done
    return 1
}

start_mirror() {
    if pgrep -x wl-mirror >/dev/null 2>&1; then
        return 0
    fi
    if ! wait_for_output; then
        notify "$EXT not connected"
        return 0
    fi
    local bin
    bin="$(mirror_bin)"
    if [ ! -x "$bin" ]; then
        notify "wl-mirror not found"
        return 1
    fi
    nohup "$bin" --fullscreen-output "$EXT" --fullscreen "$LAPTOP" \
        >/dev/null 2>&1 &
    notify "Mirrored $LAPTOP -> $EXT"
}

stop_mirror() {
    if pgrep -x wl-mirror >/dev/null 2>&1; then
        pkill -x wl-mirror
        notify "Extended $EXT"
    fi
}

case "$ACTION" in
    start)  start_mirror ;;
    stop)   stop_mirror ;;
    toggle)
        if pgrep -x wl-mirror >/dev/null 2>&1; then
            stop_mirror
        else
            start_mirror
        fi
        ;;
    *)
        echo "usage: $0 [start|stop|toggle]" >&2
        exit 2
        ;;
esac
