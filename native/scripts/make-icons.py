#!/usr/bin/env python3
"""Make every Android icon / splash / notification image from the locked brand-kit masters.

Run from anywhere:  python3 native/scripts/make-icons.py
Masters: brand-kit/app-icon/app-icon-1024.png (square) and app-icon-maskable-1024.png (round-safe).
"""
import os, shutil
from PIL import Image, ImageDraw

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
KIT = os.path.join(ROOT, 'brand-kit', 'app-icon')
RES = os.path.join(ROOT, 'native', 'android', 'app', 'src', 'main', 'res')
STORE = os.path.join(ROOT, 'native', 'store', 'google-play', 'graphics')

square = Image.open(os.path.join(KIT, 'app-icon-1024.png')).convert('RGB')
mask = Image.open(os.path.join(KIT, 'app-icon-maskable-1024.png')).convert('RGB')
BG = mask.getpixel((5, 5))            # near-black background of the master
FG = (244, 243, 239)                   # off-white wordmark of the master
BG_HEX = '#%02X%02X%02X' % BG

def wordmark_alpha(img):
    """White wordmark as an alpha mask (keeps the anti-aliased edges)."""
    g = img.convert('L')
    lo, hi = sum(BG) / 3, sum(FG) / 3
    return g.point(lambda v: max(0, min(255, int((v - lo) * 255 / (hi - lo)))))

def wordmark_layer(img, color=FG):
    a = wordmark_alpha(img)
    layer = Image.new('RGBA', img.size, color + (0,))
    layer.putalpha(a)
    return layer

DENS = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}

def save(img, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path, optimize=True)

# 1) Adaptive icon foreground (108dp). The wordmark's corners must sit inside the 66dp safe circle,
#    so the maskable master is drawn at 80% of the layer (wordmark diagonal ~= 55% < 61%, with breathing room).
fg_master = wordmark_layer(mask)
for d, k in DENS.items():
    n = int(108 * k)
    layer = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    s = int(n * 0.80)
    layer.alpha_composite(fg_master.resize((s, s), Image.LANCZOS), ((n - s) // 2, (n - s) // 2))
    save(layer, f'{RES}/mipmap-{d}/ic_launcher_foreground.png')
    # 2) Legacy square + round icons (48dp) for old launchers.
    m = int(48 * k)
    save(square.resize((m, m), Image.LANCZOS), f'{RES}/mipmap-{d}/ic_launcher.png')
    r = mask.resize((m, m), Image.LANCZOS).convert('RGBA')
    circ = Image.new('L', (m * 4, m * 4), 0); ImageDraw.Draw(circ).ellipse((0, 0, m * 4 - 1, m * 4 - 1), fill=255)
    r.putalpha(circ.resize((m, m), Image.LANCZOS))
    save(r, f'{RES}/mipmap-{d}/ic_launcher_round.png')
    # 3) Notification (status bar) icon: white wordmark on transparent, 24dp, trimmed tight.
    a = wordmark_alpha(square); box = a.getbbox()
    wm = Image.new('RGBA', square.size, (255, 255, 255, 0)); wm.putalpha(a); wm = wm.crop(box)
    t = int(24 * k); w = t; h = max(1, int(wm.height * w / wm.width))
    icon = Image.new('RGBA', (t, t), (255, 255, 255, 0))
    icon.alpha_composite(wm.resize((w, h), Image.LANCZOS), (0, (t - h) // 2))
    save(icon, f'{RES}/drawable-{d}/ic_stat_boats.png')
    # 4) Pre-Android-12 splash logo (wordmark only; background colour comes from splash.xml).
    sw = int(200 * k); sh = max(1, int(wm.height * sw / wm.width))
    logo = Image.new('RGBA', (sw, sh), FG + (0,))
    a2 = wordmark_alpha(square).crop(box).resize((sw, sh), Image.LANCZOS)
    logo.putalpha(a2)
    save(logo, f'{RES}/drawable-{d}/splash_logo.png')

# Remove the Capacitor template's placeholder art.
for p in ['drawable-v24/ic_launcher_foreground.xml', 'drawable/ic_launcher_background.xml', 'drawable/splash.png']:
    fp = os.path.join(RES, p)
    if os.path.exists(fp): os.remove(fp)
for d in os.listdir(RES):
    if d.startswith(('drawable-land-', 'drawable-port-')):
        shutil.rmtree(os.path.join(RES, d))

with open(f'{RES}/values/ic_launcher_background.xml', 'w') as f:
    f.write(f'<?xml version="1.0" encoding="utf-8"?>\n<resources>\n    <color name="ic_launcher_background">{BG_HEX}</color>\n    <color name="boats_black">{BG_HEX}</color>\n</resources>\n')
with open(f'{RES}/drawable/splash.xml', 'w') as f:
    f.write('<?xml version="1.0" encoding="utf-8"?>\n<layer-list xmlns:android="http://schemas.android.com/apk/res/android">\n'
            '    <item android:drawable="@color/boats_black" />\n'
            '    <item><bitmap android:gravity="center" android:src="@drawable/splash_logo" /></item>\n</layer-list>\n')
mono = '''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
    <monochrome android:drawable="@mipmap/ic_launcher_foreground"/>
</adaptive-icon>
'''
for n in ['ic_launcher', 'ic_launcher_round']:
    with open(f'{RES}/mipmap-anydpi-v26/{n}.xml', 'w') as f: f.write(mono)

# 5) Google Play listing graphics.
os.makedirs(STORE, exist_ok=True)
square.resize((512, 512), Image.LANCZOS).save(f'{STORE}/play-icon-512.png', optimize=True)
fgx = Image.new('RGB', (1024, 500), BG)
wm_big = wordmark_layer(square).crop(box)
W = 560; H = int(wm_big.height * W / wm_big.width)
fgx.paste(wm_big.resize((W, H), Image.LANCZOS), ((1024 - W) // 2, (500 - H) // 2), wm_big.resize((W, H), Image.LANCZOS))
fgx.save(f'{STORE}/feature-graphic-1024x500.png', optimize=True)
print('icons done; background', BG_HEX)
