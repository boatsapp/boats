#!/usr/bin/env python3
"""Website changes the Android app needs. Safe on the website: everything sits behind IS_ANDROID_APP / platform checks.

ORDER: run the iPhone script FIRST (it adds IS_NATIVE, native sign-in, the steps card, beta-label removal), then this:
    python3 native/ios-extras/web/apply-native-web-changes.py vNNN
    python3 native/android-extras/web/apply-android-web-changes.py
Run from the repo root ON MAIN, only when the owner says to ship (pushing main deploys live), then the normal ship flow
(node syntax check, python3 build-web.py, screenshot, commit, push main, merge into stories-preview).

What it does (index.html AND preview.html, plus web/shim.js and web/firestore.rules):
  1. IS_ANDROID_APP flag. (The step card / Health Connect toggle for Android comes from the iPhone script, which uses
     @capgo/capacitor-health on both phones.)
  2. No "Continue with Apple · Coming soon" placeholder inside the Android app (Google sign-in only there).
  3. Android bridge: back button/gesture closes pop-ups and sheets and steps back instead of quitting;
     notification permission asked once at the first workout; rest-over local notification when BOATS is in the
     background; push token saved to devices/{uid}.
  4. web/shim.js: boatsSavePushToken + devices/{uid} removed on account deletion.
  5. web/firestore.rules: devices/{uid} readable/writable only by that person (and the owner).
"""
import os, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
HERE = os.path.dirname(os.path.abspath(__file__))


def edit(path, pairs, replace_all=()):
    p = os.path.join(ROOT, path); s = open(p, encoding='utf-8').read()
    for a, b in pairs:
        assert a in s, f'{path}: not found: {a[:100]!r}'
        s = s.replace(a, b, -1 if a in replace_all else 1)
    open(p, 'w', encoding='utf-8').write(s)


IOS_FLAG = "const IS_IOS_APP = IS_NATIVE && Capacitor.getPlatform() === 'ios';"


def app_pairs():
    return [
        (IOS_FLAG, IOS_FLAG + "\nconst IS_ANDROID_APP = IS_NATIVE && Capacitor.getPlatform() === 'android';"),
        ("${IS_IOS_APP?'':`<button class=\"btn soonbtn\" data-a=\"soon\" data-v=\"Apple\">",
         "${IS_NATIVE?'':`<button class=\"btn soonbtn\" data-a=\"soon\" data-v=\"Apple\">"),
    ]


def ship():
    idx = open(os.path.join(ROOT, 'index.html'), encoding='utf-8').read()
    if IOS_FLAG not in idx:
        sys.exit('Run native/ios-extras/web/apply-native-web-changes.py first (this script builds on it).')
    if 'IS_ANDROID_APP' in idx:
        sys.exit('Already applied.')
    bridge = open(os.path.join(HERE, 'android-bridge.js'), encoding='utf-8').read()
    for f in ('index.html', 'preview.html'):
        edit(f, app_pairs())
        p = os.path.join(ROOT, f); t = open(p, encoding='utf-8').read()
        i = t.rfind('\n</script>'); assert i > 0
        open(p, 'w', encoding='utf-8').write(t[:i] + '\n' + bridge.rstrip() + t[i:])

    push = open(os.path.join(HERE, 'shim-android-push.js'), encoding='utf-8').read()
    edit('web/shim.js', [
        ("// ---- sign-in ----", push.rstrip() + "\n// ---- sign-in ----"),
        ('for(const c of ["people", "posts", "reactions", "feedback", "accounts", "founders"])',
         'for(const c of ["people", "posts", "reactions", "feedback", "accounts", "founders", "devices"])'),
    ])
    edit('web/firestore.rules', [
        ("    // Account list (email, name, join/last-seen dates)",
         "    // Push notification tokens for the phone apps: only that person (and the owner, to send pushes).\n"
         "    match /devices/{uid} { allow get, delete: if isMe(uid) || isAdmin(); allow list: if isAdmin(); allow create, update: if isMe(uid) && small(); }\n"
         "    // Account list (email, name, join/last-seen dates)"),
    ])
    print('Applied Android changes. Next: node syntax check, (cd web && npm run build), python3 build-web.py, screenshot, commit, push (owner OK only).')


if __name__ == '__main__':
    ship()
