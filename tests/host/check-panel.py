#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""Checks a play.py run for the Q2's black screens:

    python3 tests/host/check-panel.py FB_FINAL_FILE FRAMES_DIR

- every pixel of every dumped page was opaque (the panel's top byte is alpha: 0 shows black), from
  fbshim.c's "nonopaque" count;
- the player flipped pages (FBIOPAN_DISPLAY), more than a few;
- the last page shows the game: the bands beside the picture are black and the picture itself is
  not (bright enough, many colours), so a running game drew to the panel.
"""
import glob, sys
from PIL import Image, ImageStat

final, frames = sys.argv[1:3]
fields = open(final).read().split()
stats = dict(zip(fields[0::2], (int(v) for v in fields[1::2])))
print('panel:', stats)
assert stats['nonopaque'] == 0, 'pixels with alpha other than 0xff: %d' % stats['nonopaque']
assert stats['pans'] > 20, 'too few page flips: %d' % stats['pans']
last = sorted(glob.glob(frames + '/fb*.png'))[-1]
im = Image.open(last).convert('RGB')
band = im.crop((0, 0, 15, 320)).getextrema()
picture = im.crop((30, 10, 345, 310))
colours = len(picture.getcolors(1 << 20) or [])
mean = sum(ImageStat.Stat(picture).mean) / 3
print('last page %s: band %s, picture mean %.1f, %d colours' % (last, band, mean, colours))
assert all(hi < 16 for lo, hi in band), 'not the game picture (no black band at the left)'
assert mean > 30 and colours >= 16, 'the game picture is black or blank'
print('PASS: panel opaque, the game drawn')
