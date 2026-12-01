#!/usr/bin/env python3
# mkicons.py: Generate the Packarch-Update icon set (Packarch pacman logo) in res/icons/
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Usage: python3 scripts/mkicons.py  (from the repository root)

from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "res" / "icons"

# Style name -> fill of the pacman ("url(#g)" = Packarch yellow gradient)
STYLES = {
    "yellow": "url(#g)",
    "blue": "#1793d1",
    "light": "#dfdfdf",
    "dark": "#000000",
}

# Badge colour (updates available): normal / colorblind mode
BADGE = "#f93a30"
BADGE_CB = {"yellow": "#1793d1"}  # amber would not stand out on a yellow pacman
BADGE_CB_DEFAULT = "#ffc107"

GRADIENT = (
    '<linearGradient id="g" x1="0" y1="0" x2="0" y2="1">'
    '<stop offset="0" stop-color="#ffd95a"/><stop offset="1" stop-color="#f0b429"/>'
    "</linearGradient>"
)

# Pacman from Packarch/branding/sources/packarch-logo.svg (centre 50,50, radius 45, mouth to the right)
PACMAN = "M50 50 L86.86 24.19 A45 45 0 1 0 86.86 75.81 Z"

# Badge: circle in the bottom-right corner, with a white down arrow
BX, BY, BR, GAP = 76, 76, 22, 5
ARROW = (
    f"M{BX - 3.5} {BY - 13} h7 v12 h6.5 L{BX} {BY + 13} L{BX - 10} {BY - 1} h6.5 Z"
)


def svg(style: str, badge: str | None) -> str:
    fill = STYLES[style]
    defs = GRADIENT if fill.startswith("url") else ""
    body = f'<path fill="{fill}" d="{PACMAN}"/>'
    if badge:
        defs += (
            '<mask id="m"><rect width="100" height="100" fill="#fff"/>'
            f'<circle cx="{BX}" cy="{BY}" r="{BR + GAP}" fill="#000"/></mask>'
        )
        body = (
            f'<path fill="{fill}" mask="url(#m)" d="{PACMAN}"/>'
            f'<circle cx="{BX}" cy="{BY}" r="{BR}" fill="{badge}"/>'
            f'<path fill="#fff" d="{ARROW}"/>'
        )
    return (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100" viewBox="0 0 100 100">'
        f"<defs>{defs}</defs>{body}</svg>\n"
    )


for style in STYLES:
    (OUT / f"packarch-update-{style}.svg").write_text(svg(style, None))
    (OUT / f"packarch-update_updates-available-{style}.svg").write_text(svg(style, BADGE))
    cb = BADGE_CB.get(style, BADGE_CB_DEFAULT)
    (OUT / f"packarch-update_updates-available-{style}-cb.svg").write_text(svg(style, cb))
