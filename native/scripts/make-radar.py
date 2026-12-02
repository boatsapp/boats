#!/usr/bin/env python3
"""Radar decoration for the Android widgets (rings, sweep, green blips), like the BOATS boot screen / card back."""
import math, os
from PIL import Image, ImageDraw
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
S = 4; W = 300 * S; c = W // 2; G = (63, 211, 154)
sweep = Image.new('RGBA', (W, W), (0, 0, 0, 0)); ds = ImageDraw.Draw(sweep)
for k in range(72):
    ds.pieslice((2 * S, 2 * S, W - 2 * S, W - 2 * S), -90 + k, -90 + k + 1.5, fill=G + (int(70 * (1 - k / 72)),))
rings = Image.new('RGBA', (W, W), (0, 0, 0, 0)); dr = ImageDraw.Draw(rings)
for i in range(1, 5):
    r = int(c * i / 4) - 2 * S
    dr.ellipse((c - r, c - r, c + r, c + r), outline=G + (60,), width=2 * S)
dr.line((c, 0, c, W), fill=G + (30,), width=S); dr.line((0, c, W, c), fill=G + (30,), width=S)
dr.line((c, c, c, 2 * S), fill=G + (150,), width=2 * S)   # sweep leading edge
for ang, rad, sz in [(-70, 0.62, 9), (-30, 0.38, 7), (40, 0.78, 6), (150, 0.5, 5)]:
    x = c + rad * c * math.cos(math.radians(ang)); y = c + rad * c * math.sin(math.radians(ang))
    s = sz * S; dr.ellipse((x - s, y - s, x + s, y + s), fill=G + (235,))
    s2 = s * 2.2; dr.ellipse((x - s2, y - s2, x + s2, y + s2), outline=G + (80,), width=S)
out = Image.alpha_composite(sweep, rings).resize((300, 300), Image.LANCZOS)
dst = os.path.join(ROOT, 'native/android/app/src/main/res/drawable-nodpi/widget_radar.png')
os.makedirs(os.path.dirname(dst), exist_ok=True); out.save(dst, optimize=True)
print('saved', dst)
