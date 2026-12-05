#!/usr/bin/env python3
"""Waybar custom module: i3status-style free disk space with a detailed tooltip."""

import json
import os

GIB = 1024**3
PATH = "/"

st = os.statvfs(PATH)
total = st.f_blocks * st.f_frsize
free = st.f_bavail * st.f_frsize  # space available to normal users, like i3status %avail
used = (st.f_blocks - st.f_bfree) * st.f_frsize
percent = used / (used + free) * 100 if (used + free) else 0

print(
    json.dumps(
        {
            "text": f"{free / GIB:.1f} GiB |",
            "class": "critical" if percent >= 85 else "ok",
            "tooltip": (
                f"{PATH} ({total / GIB:.1f} GiB total)\n"
                f"Used: {used / GIB:.1f} GiB ({percent:.0f}%)\n"
                f"Free: {free / GIB:.1f} GiB ({100 - percent:.0f}%)"
            ),
        }
    )
)
