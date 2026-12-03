#!/usr/bin/env python3
"""Build the three cosmetics previews (docs/mockups/*.html) from the app's own code.

The previews must show exactly what the app equips, so instead of copying designs by hand this script pulls
the real CSS and the real card / overlay / theme functions out of index.html and drops them into the page
templates in tools/cosmetics-previews/. Re-run it after changing any finish, back, overlay or theme:

    python3 tools/build-cosmetics-previews.py
"""
import base64, os, re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = open(os.path.join(ROOT, 'index.html'), encoding='utf-8').read()
CSS = '\n'.join(re.findall(r'<style[^>]*>(.*?)</style>', SRC, re.S))
JS = re.findall(r'<script[^>]*>(.*?)</script>', SRC, re.S)[0]
LINES = JS.split('\n')


def decl(name):
    """A top-level declaration (function or const) plus its indented continuation lines."""
    pat = re.compile(r'^(function %s\(|const %s ?=)' % (re.escape(name), re.escape(name)))
    hits = [i for i, l in enumerate(LINES) if pat.match(l)]
    assert hits, 'not found in index.html: ' + name
    a = hits[-1]; b = a + 1
    while b < len(LINES) and LINES[b][:1] in (' ', '\t'):
        b += 1
    return '\n'.join(LINES[a:b])


SHARED = ['esc', 'num', 'fmtN', 'TC_BOAT']
CARD = ['TC_FIN', 'TC_TIER', 'TC_FINK', 'CH_BK', 'chMatchBacks', 'chBkItem', 'BK_EM', 'BK_FOR', 'tcBack', 'tcBackMatch', 'tcFront',
        'tcDrops', 'chDkCard', 'tcTiltVars', 'chDeck', 'fmtKK']
OVER = ['CH_OV', 'CH_OV_ITEMS', 'CH_OV_CONCEPTS', 'OV_LAYOUTS', 'OV_ICON', 'OV_SAMPLE', 'chOvArt', 'ovPkImg', 'ovPkBg', 'ovPkStats', 'drawPackOv',
        'drawOvConcept', 'ovPkName']
THEME = ['CH_TH', 'CH_TH_LATER', 'TH_BASE', 'cthCss', 'thMock', 'thTone', 'thNoise', 'thBus', 'thCoin', 'thMarimba', 'thKnock',
         'thSynth', 'thBell', 'TH_SFX', 'TH_SFX_NAMES', 'thPlay']
BUILD = re.search(r"const BUILD = '(v\d+)'", SRC).group(1)


def photo(name):
    with open(os.path.join(ROOT, 'web/public/ex', name), 'rb') as f:
        return 'data:image/jpeg;base64,' + base64.b64encode(f.read()).decode()


def build(tpl, out, names):
    t = open(os.path.join(ROOT, 'tools/cosmetics-previews', tpl), encoding='utf-8').read()
    code = '// ---- copied from index.html (%s) by tools/build-cosmetics-previews.py ----\n' % BUILD
    code += '\n'.join(decl(n) for n in SHARED + names)
    t = (t.replace('/*@APP_CSS@*/', CSS).replace('/*@APP_JS@*/', code).replace('@BUILD@', BUILD)
          .replace('@PHOTO@', photo('biceps-curl-0.jpg')))
    with open(os.path.join(ROOT, 'docs/mockups', out), 'w', encoding='utf-8') as f:
        f.write(t)
    print('wrote docs/mockups/%s (%d KB)' % (out, len(t) // 1024))


build('crew-card.html', 'crew-card-cosmetics.html', CARD)
build('overlays.html', 'overlay-packs.html', OVER)
build('themes.html', 'app-themes.html', THEME)
