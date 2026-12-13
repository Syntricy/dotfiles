#!/usr/bin/env python3
"""Waybar custom module: i3status-style battery indicator with a detailed tooltip."""

import glob
import json
import os


def find_battery():
    """Return the first battery with a capacity file (BAT0, BAT1, ...)."""
    for path in sorted(glob.glob("/sys/class/power_supply/BAT*")):
        if os.path.exists(os.path.join(path, "capacity")):
            return path
    return "/sys/class/power_supply/BAT0"


BASE = find_battery()


def read(name: str, default=None):
    try:
        with open(os.path.join(BASE, name), encoding="utf-8") as f:
            return f.read().strip()
    except OSError:
        return default


def ival(name: str, default: int = 0) -> int:
    value = read(name)
    try:
        return int(float(value))
    except (TypeError, ValueError):
        return default


capacity = read("capacity", "?")
status = read("status", "Unknown")
cycles = read("cycle_count", "?")

voltage_uv = ival("voltage_now")
voltage_design_uv = ival("voltage_min_design") or voltage_uv

# Most batteries expose power_now/energy_*, but some only expose
# current_now/charge_now (e.g. this machine's BAT1). Convert as needed.
power_uw = ival("power_now")
if not power_uw:
    power_uw = int(ival("current_now") * voltage_uv / 1_000_000)

energy_now = ival("energy_now")
energy_full = ival("energy_full")
energy_design = ival("energy_full_design")

if not energy_now and ival("charge_now"):
    energy_now = int(ival("charge_now") * voltage_uv / 1_000_000)
if not energy_full and ival("charge_full"):
    energy_full = int(ival("charge_full") * voltage_uv / 1_000_000)
if not energy_design and ival("charge_full_design"):
    energy_design = int(ival("charge_full_design") * voltage_design_uv / 1_000_000)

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
    # Prefer the raw charge ratio when available; it is voltage-independent.
    charge_full = ival("charge_full")
    charge_design = ival("charge_full_design")
    if charge_full and charge_design:
        lines.append(f"Health: {100.0 * charge_full / charge_design:.1f}%")
    else:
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
