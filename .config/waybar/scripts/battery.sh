#!/usr/bin/env python3
"""Waybar custom module: i3status-style battery indicator with a detailed tooltip."""

import json
import os

BASE = "/sys/class/power_supply/BAT0"


def read(name: str, default=None):
    try:
        with open(os.path.join(BASE, name), encoding="utf-8") as f:
            return f.read().strip()
    except OSError:
        return default


capacity = read("capacity", "?")
status = read("status", "Unknown")
power_uw = int(read("power_now", "0") or 0)
energy_now = int(read("energy_now", "0") or 0)
energy_full = int(read("energy_full", "0") or 0)
energy_design = int(read("energy_full_design", "0") or 0)
cycles = read("cycle_count", "?")

lower = status.lower()
try:
    cap_int = int(capacity)
except ValueError:
    cap_int = None

# Match i3status' short status labels.
if lower == "full" or (lower == "not charging" and cap_int is not None and cap_int >= 99):
    label = "FULL"
elif lower == "charging":
    label = "CHR"
elif lower == "discharging":
    label = "DIS"
else:
    label = status.upper()

lines = [
    f"Status: {status}",
    f"Capacity: {capacity}%",
    f"Power: {power_uw / 1_000_000:.1f} W",
]
if energy_full and energy_design:
    lines.append(f"Health: {100.0 * energy_full / energy_design:.1f}%")
lines.append(f"Cycles: {cycles}")

if lower == "discharging" and power_uw > 0:
    hours = energy_now / power_uw
    lines.append(f"Time left: {int(hours)}h {int((hours % 1) * 60):02d}m")
elif lower == "charging":
    lines.append("Time: charging")
else:
    lines.append("Time: full")

if cap_int is None:
    cls = "unknown"
elif cap_int <= 20:
    cls = "critical"
elif cap_int >= 90:
    cls = "high"
else:
    cls = "medium"

print(
    json.dumps(
        {
            "text": f"{label} {capacity}% |",
            "class": cls,
            "tooltip": "\n".join(lines),
        }
    )
)
