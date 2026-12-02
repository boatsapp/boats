#!/usr/bin/env python3
"""Website changes the Android app needs. Safe on the website: everything sits behind IS_ANDROID_APP / platform checks.

ORDER: run the iPhone script FIRST (it adds IS_NATIVE, native sign-in, the steps card, beta-label removal), then this:
    python3 native/ios-extras/web/apply-native-web-changes.py vNNN
    python3 native/android-extras/web/apply-android-web-changes.py
Run from the repo root ON MAIN, only when the owner says to ship (pushing main deploys live), then the normal ship flow
(node syntax check, python3 build-web.py, screenshot, commit, push main, merge into stories-preview).

What it does (index.html AND preview.html, plus web/shim.js and web/firestore.rules):
  1. IS_ANDROID_APP flag and a boatsHealth() helper: iPhone uses the BoatsHealth plugin, Android uses Health Connect
     (@capgo/capacitor-health, steps only). The steps card and Settings → Connections toggle then work on both.
     Step counts stay on the phone; only the goal and on/off are saved (same as iPhone).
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


HEALTH_HELPER = r"""
const IS_ANDROID_APP = IS_NATIVE && Capacitor.getPlatform() === 'android';
const HEALTH_NAME = IS_ANDROID_APP ? 'Health Connect' : 'Apple Health';
// One step-count interface for both apps: { requestSteps(), todaySteps() -> {steps} }.
function boatsHealth(){
  const P = (IS_NATIVE && window.Capacitor.Plugins) || {};
  if(IS_IOS_APP) return P.BoatsHealth || null;
  if(!IS_ANDROID_APP || !P.Health) return null;
  const H = P.Health;
  return boatsHealth._a || (boatsHealth._a = {
    requestSteps: async () => {
      const av = await H.isAvailable(); if(!av || !av.available) throw new Error('unavailable');
      const r = await H.requestAuthorization({ read: ['steps'], write: [] });
      if(!((r && r.readAuthorized) || []).includes('steps')) throw new Error('denied');
      return r;
    },
    todaySteps: async () => {
      const d = new Date(); d.setHours(0, 0, 0, 0);
      const r = await H.queryAggregated({ dataType: 'steps', startDate: d.toISOString(), endDate: new Date().toISOString(), bucket: 'day', aggregation: 'sum' });
      return { steps: Math.round(((r && r.samples) || []).reduce((t, s) => t + (+s.value || 0), 0)) };
    },
  });
}"""

IOS_FLAG = "const IS_IOS_APP = IS_NATIVE && Capacitor.getPlatform() === 'ios';"


def app_pairs():
    return [
        (IOS_FLAG, IOS_FLAG + HEALTH_HELPER),
        ("const H=IS_IOS_APP&&window.Capacitor.Plugins.BoatsHealth;", "const H=boatsHealth();"),
        ("if(!IS_IOS_APP||!Pf.onboarded||!window.Capacitor.Plugins.BoatsHealth) return '';", "if(!Pf.onboarded||!boatsHealth()) return '';"),
        ("Connect Apple Health to see your steps and set a goal.", "Connect ${HEALTH_NAME} to see your steps and set a goal."),
        ("toast('Steps off. To remove access: iPhone Settings → Health → Data Access & Devices → BOATS.')",
         "toast(IS_ANDROID_APP?'Steps off. To remove access: Settings → Health Connect → App permissions → BOATS.':'Steps off. To remove access: iPhone Settings → Health → Data Access & Devices → BOATS.')"),
        (".catch(()=>toast('Apple Health isn’t available on this device.'))",
         ".catch(()=>toast(IS_ANDROID_APP?'Couldn’t connect Health Connect. Make sure it’s installed and steps are allowed for BOATS.':'Apple Health isn’t available on this device.'))"),
        ("toast('You can connect Apple Health later in Settings.')", "toast(`You can connect ${HEALTH_NAME} later in Settings.`)"),
        ("if(IS_IOS_APP) return `<div class=\"list\"><button class=\"li\" data-a=\"steps-toggle\"><span class=\"ico\">${ic('heart')}</span><span class=\"grow\"><span class=\"t\">Apple Health</span>",
         "if(IS_IOS_APP||IS_ANDROID_APP) return `<div class=\"list\"><button class=\"li\" data-a=\"steps-toggle\"><span class=\"ico\">${ic('heart')}</span><span class=\"grow\"><span class=\"t\">${HEALTH_NAME}</span>"),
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
        edit(f, app_pairs(), replace_all={"const H=IS_IOS_APP&&window.Capacitor.Plugins.BoatsHealth;"})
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
