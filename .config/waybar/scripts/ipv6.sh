#!/usr/bin/env python3
"""Waybar custom module: i3status-style IPv6 indicator with a detailed tooltip."""

import json
import subprocess


def run(*args: str) -> str:
    try:
        return subprocess.run(
            args, capture_output=True, text=True, timeout=2, check=False
        ).stdout
    except Exception:
        return ""


addrs = [
    line.split()[1]
    for line in run("ip", "-6", "addr", "show", "scope", "global").splitlines()
    if "inet6" in line
]
route = run("ip", "-6", "route", "show", "default").strip()

if addrs:
    text = addrs[0].split("/")[0]
    lines = ["IPv6 addresses:"]
    lines.extend(f"  {addr}" for addr in addrs)
else:
    text = "no IPv6"
    lines = ["No global IPv6 address assigned"]

lines.append("")
if route:
    lines.append(f"Default route: {route.splitlines()[0]}")
else:
    lines.append("No IPv6 default route")
lines.append("")
lines.append("IPv4 connectivity is unaffected.")

print(json.dumps({"text": f"{text} |", "tooltip": "\n".join(lines)}))
