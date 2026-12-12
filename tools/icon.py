#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""Draws art/icon.png (52 px) and art/icon-40.png (40 px), which Q2 Pod shows for the app where it
shows card apps' icons: an original design in the flat style of q2-n64's and PokeMini's icons, a
tiny silver landscape handheld on the charcoal tile, its dark bezel round a lit colour screen, a
round stick on the left and two buttons on the right, set on a slant. No maker's marks.

    python3 tools/icon.py
"""
from PIL import Image, ImageDraw

SHELL, OUTLINE, BEZEL, STICK, BLUE, RED = (200, 204, 212), (98, 104, 116), (24, 25, 30), (60, 63, 72), (42, 89, 184), (216, 50, 47)
SKY, SUN, GROUND = (64, 140, 222), (250, 204, 64), (46, 160, 90)


def icon(size):
    s = 4 * size  # drawn large, then scaled down for smooth edges
    im = Image.new('RGBA', (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([0, 0, s - 1, s - 1], radius=s // 5, fill=(36, 37, 42, 255))
    # the body: wider than tall, round at the ends
    l, r, t, b = int(s * 0.07), int(s * 0.93), int(s * 0.24), int(s * 0.78)
    d.rounded_rectangle([l, t, r, b], radius=int(s * 0.17), fill=OUTLINE)
    k = max(2, s // 60)
    d.rounded_rectangle([l + k, t + k, r - k, b - k], radius=int(s * 0.16), fill=SHELL)
    # the bezel and the screen, a little scene lit on it
    d.rounded_rectangle([int(s * 0.30), int(s * 0.30), int(s * 0.70), int(s * 0.70)], radius=int(s * 0.04), fill=BEZEL)
    sx0, sy0, sx1, sy1 = int(s * 0.35), int(s * 0.35), int(s * 0.65), int(s * 0.64)
    d.rectangle([sx0, sy0, sx1, sy1], fill=SKY)
    d.rectangle([sx0, int(s * 0.55), sx1, sy1], fill=GROUND)
    rr = int(s * 0.045)
    d.ellipse([int(s * 0.55) - rr, int(s * 0.44) - rr, int(s * 0.55) + rr, int(s * 0.44) + rr], fill=SUN)
    # the stick: a dark ring and its cap
    cx, cy = int(s * 0.18), int(s * 0.49)
    ro, ri = int(s * 0.075), int(s * 0.05)
    d.ellipse([cx - ro, cy - ro, cx + ro, cy + ro], fill=STICK)
    d.ellipse([cx - ri, cy - ri, cx + ri, cy + ri], fill=(150, 154, 162))
    # the two buttons, on a slant
    for (bx, by), colour in (((0.78, 0.56), BLUE), ((0.86, 0.43), RED)):
        rb = int(s * 0.045)
        d.ellipse([int(s * bx) - rb, int(s * by) - rb, int(s * bx) + rb, int(s * by) + rb], fill=colour)
    return im.resize((size, size), Image.LANCZOS)


if __name__ == '__main__':
    icon(52).save('art/icon.png')
    icon(40).save('art/icon-40.png')
