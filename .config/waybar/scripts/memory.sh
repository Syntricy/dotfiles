#!/usr/bin/env python3
"""Waybar custom module: i3status-style memory usage with a detailed tooltip."""

import json

GIB = 1024 * 1024  # /proc/meminfo is in kB

mem = {}
with open("/proc/meminfo", encoding="utf-8") as f:
    for line in f:
        key, value = line.split(":", 1)
        mem[key] = int(value.split()[0])

total = mem["MemTotal"] / GIB
available = mem["MemAvailable"] / GIB
used = total - available
percent = used / total * 100 if total else 0

swap_total = mem.get("SwapTotal", 0) / GIB
swap_used = swap_total - mem.get("SwapFree", 0) / GIB
swap_percent = swap_used / swap_total * 100 if swap_total else 0

print(
    json.dumps(
        {
            "text": f"{used:.1f} GiB | {available:.1f} GiB |",
            "class": "critical" if percent >= 85 else "ok",
            "tooltip": (
                f"RAM: {used:.1f} / {total:.1f} GiB ({percent:.0f}%)\n"
                f"Available: {available:.1f} GiB\n"
                f"Swap: {swap_used:.1f} / {swap_total:.1f} GiB ({swap_percent:.0f}%)"
            ),
        }
    )
)
