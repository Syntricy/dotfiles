#!/usr/bin/env python3
"""Waybar custom module: 1-minute load average with a detailed tooltip."""

import json

with open("/proc/loadavg", encoding="utf-8") as f:
    parts = f.read().split()

load1, load5, load15 = parts[0], parts[1], parts[2]
running, total = parts[3].split("/")

with open("/proc/uptime", encoding="utf-8") as f:
    uptime = int(float(f.read().split()[0]))

days, rest = divmod(uptime, 86400)
hours, rest = divmod(rest, 3600)
minutes = rest // 60

print(
    json.dumps(
        {
            "text": f"{load1} |",
            "tooltip": (
                f"Load average: {load1}  {load5}  {load15}\n"
                f"Processes: {running} running / {total} total\n"
                f"Uptime: {days}d {hours}h {minutes}m"
            ),
        }
    )
)
