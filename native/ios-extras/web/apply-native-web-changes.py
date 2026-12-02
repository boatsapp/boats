#!/usr/bin/env python3
"""Website changes the iPhone app needs before App Review. Safe on the website: everything is behind IS_NATIVE / IS_IOS_APP.

Run from the repo root ON MAIN, only when the owner says to ship (pushing main deploys live):
    python3 native/ios-extras/web/apply-native-web-changes.py vNNN
then the normal ship flow (node syntax check, python3 build-web.py, commit, push main, merge into stories-preview).

What it does (index.html AND preview.html, plus web/shim.js and build-web.py):
  1. IS_NATIVE / IS_IOS_APP flags + `native` class on <html>.
  2. No "Beta" anywhere inside the app (Apple 2.2: no beta/test versions in the store):
     hides the BETA tags and boot footer, "Beta feedback" -> "Feedback".
  3. No "Download App to Phone" (Add to Home Screen) inside the app; it is already an app.
  4. Settings → Connections: inside the app one working row (Apple Health / Health Connect); no Android mention on iPhone (Apple 2.3.10).
  5. Today tab: step card (Apple Health on iPhone, Health Connect on Android, via @capgo/capacitor-health) (connect, steps vs goal, +/- goal, celebration). HealthKit must be visible in the
     app UI (Apple 2.5.1). Step counts stay on the phone (not uploaded), only the goal + on/off are saved.
  6. Native bridge (widgets, Live Activity, haptics, boats:// links) appended to the main script.
  7. Sign-in screen in the iPhone app: "Continue with Apple" above Google, same size (Apple 4.8 + HIG).
  8. web/shim.js: native Apple / Google sign-in (website pop-ups don't work inside app web views).
"""
import os, re, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
HERE = os.path.dirname(os.path.abspath(__file__))
build = sys.argv[1] if len(sys.argv) > 1 else None

def edit(path, pairs):
    p = os.path.join(ROOT, path); s = open(p, encoding='utf-8').read()
    for a, b in pairs:
        assert a in s, f'{path}: not found: {a[:90]!r}'
        s = s.replace(a, b, 1)
    open(p, 'w', encoding='utf-8').write(s)

bridge = open(os.path.join(HERE, 'native-bridge.js'), encoding='utf-8').read()

APPLE_SVG = ('<svg width="18" height="18" viewBox="0 0 24 24" aria-hidden="true"><path fill="currentColor" d="M16.37 12.6c-.02-2.2 1.8-3.26 '
             '1.88-3.31-1.03-1.5-2.62-1.7-3.18-1.73-1.35-.14-2.64.8-3.33.8-.69 0-1.74-.78-2.86-.76-1.47.02-2.83.86-3.59 2.18-1.53 2.66-.39 '
             '6.6 1.1 8.76.73 1.06 1.6 2.24 2.73 2.2 1.1-.04 1.51-.71 2.84-.71 1.32 0 1.7.71 2.86.69 1.18-.02 1.93-1.07 2.65-2.13.84-1.22 '
             '1.18-2.41 1.2-2.47-.03-.01-2.3-.88-2.3-3.52zM14.2 6.13c.6-.73 1.01-1.75.9-2.76-.87.04-1.92.58-2.54 1.31-.56.65-1.05 1.68-.92 '
             '2.68.97.07 1.96-.49 2.56-1.23z"/></svg>')

STEPS_JS = r"""
// ---- Apple Health steps (iPhone app only). Counts stay on the phone; only the goal and on/off are saved. ----
const HEALTH_NAME = IS_IOS_APP ? 'Apple Health' : 'Health Connect';
function healthAPI(){ const H=IS_NATIVE&&window.Capacitor.Plugins.Health; if(!H) return null;
  return { request:()=>H.requestAuthorization({read:['steps']}),
    today:()=>{ const s=new Date(); s.setHours(0,0,0,0); return H.queryAggregated({dataType:'steps',startDate:s.toISOString(),endDate:new Date().toISOString(),bucket:'day',aggregation:'sum'}).then(r=>Math.round(((r&&r.samples)||[]).reduce((t,x)=>t+(+x.value||0),0))); } }; }
function healthRows(){
  if(IS_NATIVE&&healthAPI()) return `<div class="list"><button class="li" data-a="steps-toggle"><span class="ico">${ic('heart')}</span><span class="grow"><span class="t">${HEALTH_NAME}</span><br><span class="s">Reads your steps for your daily step goal</span></span><span class="toggle ${Pf.stepsOn?'on':''}"></span></button></div>`;
  return `<div class="list">${[['heart','Apple Health','Body weight, workouts, steps, calories'],['heart','Android Health','Health Connect, including Samsung Health']].filter(r=>!IS_NATIVE||r[1]!=='Apple Health').map(([i,n,d])=>`<div class="li"><span class="ico">${ic(i)}</span><span class="grow"><span class="t">${n}</span><br><span class="s">${d}</span></span><span class="tag">Soon</span></div>`).join('')}</div>`;
}
function stepsRefresh(force){
  const H=healthAPI(); if(!H||!Pf.stepsOn) return;
  if(!force&&S.steps&&Date.now()-S.steps.at<60000) return;
  S.steps={n:(S.steps&&S.steps.n)||0,at:Date.now()};
  H.today().then(v=>{ const n=v|0, was=S.steps.n, g=Pf.stepGoal||10000; S.steps={n,at:Date.now()};
    if(n>=g){ const k=dayKey(new Date()); let seen=''; try{ seen=localStorage.getItem('boatsStepsHit')||''; }catch(e){}
      if(seen!==k){ try{ localStorage.setItem('boatsStepsHit',k); }catch(e){} if(was<g&&was>0){ toast('Step goal hit. Nice.'); if(Pf.vibrate) buzz(); } } }
    if(n!==was&&S.route==='app'&&S.tab==='today'&&!S.sheet) render(); }).catch(()=>{});
}
function stepsCard(){
  if(!Pf.onboarded||!healthAPI()) return '';
  if(!Pf.stepsOn) return Pf.stepsAskOff?'':`<section class="card rowx stepcard" style="gap:10px;padding:12px 14px"><span class="ico">${ic('heart','sm')}</span><div style="flex:1;min-width:0"><b>Daily steps</b><div class="muted small">Connect ${HEALTH_NAME} to see your steps and set a goal.</div></div><button class="btn sm primary" style="width:auto;flex:none" data-a="steps-toggle">Connect</button><button class="iconbtn" data-a="steps-later" aria-label="Hide the steps card">${ic('x','sm')}</button></section>`;
  stepsRefresh();
  const n=(S.steps&&S.steps.n)||0, g=Pf.stepGoal||10000, pct=Math.min(100,Math.round(100*n/g));
  return `<section class="card stack stepcard" style="gap:8px;padding:12px 14px"><div class="rowx" style="gap:10px"><span class="ico">${ic('heart','sm')}</span><div style="flex:1;min-width:0"><b class="num">${n.toLocaleString()}</b> <span class="muted small">of ${g.toLocaleString()} steps</span></div><button class="iconbtn stepadj" data-a="steps-goal" data-v="-1000" aria-label="Lower step goal">&minus;</button><button class="iconbtn stepadj" data-a="steps-goal" data-v="1000" aria-label="Raise step goal">+</button></div><div class="stepbar ${n>=g?'hit':''}" role="progressbar" aria-valuemin="0" aria-valuemax="${g}" aria-valuenow="${n}"><i style="width:${pct}%"></i></div><span class="muted small">${n>=g?'Goal hit today.':'Steps from '+HEALTH_NAME}</span></section>`;
}
"""

STEPS_ACTIONS = r"""
  'steps-toggle'(){ const H=healthAPI(); if(!H) return;
    if(Pf.stepsOn){ Pf.stepsOn=false; Store.save(); render(); toast(IS_IOS_APP?'Steps off. To remove access: iPhone Settings → Health → Data Access & Devices → BOATS.':'Steps off. To remove access, open Health Connect → App permissions → BOATS.'); return; }
    H.request().then(r=>{ if(r&&(r.readDenied||[]).includes('steps')) throw 0; Pf.stepsOn=true; Pf.stepsAskOff=false; Pf.stepGoal=Pf.stepGoal||10000; Store.save(); stepsRefresh(true); render(); }).catch(()=>toast(IS_IOS_APP?'Apple Health isn’t available on this device.':'Allow steps in Health Connect, or install Health Connect from Google Play.')); },
  'steps-later'(){ Pf.stepsAskOff=true; Store.save(); render(); toast('You can connect '+HEALTH_NAME+' later in Settings.'); },
  'steps-goal'(v){ Pf.stepGoal=Math.max(1000,Math.min(50000,(Pf.stepGoal||10000)+(+v||0))); Store.save(); render(); },
  'a-in'(el){ if(!window.boatsSignIn) return; S.signing=true; render(); window.boatsSignIn('apple').finally(()=>{ S.signing=false; render(); }); },"""

def app_pairs(build_line):
    pairs = [
        ("const PREVIEW = !!window.BOATS_PREVIEW;",
         "const PREVIEW = !!window.BOATS_PREVIEW;\n"
         "const IS_NATIVE = !!(window.Capacitor && Capacitor.isNativePlatform && Capacitor.isNativePlatform());\n"
         "const IS_IOS_APP = IS_NATIVE && Capacitor.getPlatform() === 'ios';\n"
         "if(IS_NATIVE) document.documentElement.classList.add('native');"),
        ("/* v223: end workout matches the New post style */",
         "/* v223: end workout matches the New post style */\n"
         "/* native app: no beta labels, Apple Health steps, Apple sign-in */\n"
         ".native .betatag,.native .bootfoot em{display:none}\n"
         ".stepbar{height:8px;border-radius:99px;background:var(--line);overflow:hidden}.stepbar i{display:block;height:100%;border-radius:inherit;background:var(--ink,currentColor);transition:width .5s ease}.stepbar.hit i{background:var(--good)}\n"
         ".stepadj{font-size:20px;font-weight:600;line-height:1}\n"
         ".btn.abtn{gap:10px;background:#fff;color:#000;border-color:#fff}\n"),
        ("const isStandalone=()=>!!(", "const isStandalone=()=>IS_NATIVE||!!("),
        # the old "Continue with Apple · Coming soon" placeholder: gone in both native apps (iPhone gets the real button)
        ('<button class="btn soonbtn" data-a="soon" data-v="Apple">Continue with Apple<span class="soontag">Coming soon</span></button>',
         '${IS_NATIVE?\'\':`<button class="btn soonbtn" data-a="soon" data-v="Apple">Continue with Apple<span class="soontag">Coming soon</span></button>`}'),
        ('<span class="h2">Beta feedback</span>', '<span class="h2">${IS_NATIVE?\'Feedback\':\'Beta feedback\'}</span>'),
        ('aria-label="Send beta feedback"', 'aria-label="Send feedback"'),
        ("<div class=\"list\">${[['heart','Apple Health','Body weight, workouts, steps, calories'],['heart','Android Health','Health Connect, including Samsung Health']].map(([i,n,d])=>`<div class=\"li\"><span class=\"ico\">${ic(i)}</span><span class=\"grow\"><span class=\"t\">${n}</span><br><span class=\"s\">${d}</span></span><span class=\"tag\">Soon</span></div>`).join('')}</div>",
         "${healthRows()}"),
        ("    ${weighCard()}\n    ${vChecklist()}", "    ${weighCard()}\n    ${stepsCard()}\n    ${vChecklist()}"),
        ("function weighCard(){", STEPS_JS.lstrip() + "function weighCard(){"),
        ("  'rest-skip'(){ S.rest=null; render(); },", "  'rest-skip'(){ S.rest=null; render(); }," + STEPS_ACTIONS),
    ]
    if build_line: pairs.append(build_line)
    return pairs

def ship():
    s = open(os.path.join(ROOT, 'index.html'), encoding='utf-8').read()
    m = re.search(r"const BUILD = '(v\d+)';", s)
    build_line = (m.group(0), f"const BUILD = '{build}';") if build and m else None
    for f in ('index.html', 'preview.html'):
        edit(f, app_pairs(build_line))
        # bridge goes at the very end of the main script
        p = os.path.join(ROOT, f); t = open(p, encoding='utf-8').read()
        i = t.rfind('\n</script>'); assert i > 0
        open(p, 'w', encoding='utf-8').write(t[:i] + '\n' + bridge.rstrip() + t[i:])

    # Sign-in screen: Apple first inside the iPhone app; Google everywhere.
    edit('build-web.py', [
        ("`<button class=\"btn gbtn\" data-a=\"g-in\" ${S.signing||!S.ready?'disabled':''}>GLOGO${S.signing?'Signing in…':'Continue with Google'}</button>`}",
         "`${IS_IOS_APP?`<button class=\"btn abtn\" data-a=\"a-in\" ${S.signing||!S.ready?'disabled':''}>ALOGO Continue with Apple</button>`:''}<button class=\"btn gbtn\" data-a=\"g-in\" ${S.signing||!S.ready?'disabled':''}>GLOGO${S.signing?'Signing in…':'Continue with Google'}</button>`}"),
        ("Sign in with Google to save your workouts and see your friends. Apple sign-in is coming soon.",
         "${IS_IOS_APP?'Sign in':'Sign in with Google'} to save your workouts and see your friends."),
        (".replace('GLOGO',", ".replace('ALOGO','" + APPLE_SVG + "').replace('GLOGO',"),
        # tag <html> as native before the boot screen paints (Capacitor injects window.Capacitor at document start)
        ('<script>try{if(localStorage.getItem("boatsTheme")==="light")',
         '<script>try{var C=window.Capacitor;if(C&&C.isNativePlatform&&C.isNativePlatform())document.documentElement.classList.add("native")}catch(e){}</script>\n'
         '<script>try{if(localStorage.getItem("boatsTheme")==="light")'),
    ])

    # Native sign-in in the Firebase shim.
    sn = open(os.path.join(HERE, 'shim-native-signin.js'), encoding='utf-8').read()
    sn = sn[sn.index('const nativeAuth'):]
    edit('web/shim.js', [
        ("deleteUser, reauthenticateWithPopup }", "deleteUser, reauthenticateWithPopup, reauthenticateWithCredential }"),
        ("// ---- sign-in ----", sn.rstrip() + "\n// ---- sign-in ----"),
        ("window.boatsSignIn = async kind => {\n", "window.boatsSignIn = async kind => {\n  if(nativeAuth()) return nativeSignIn(kind);\n"),
        ("await reauthenticateWithPopup(u, p);",
         "if(nativeAuth()) await reauthenticateWithCredential(u, await nativeCredential((u.providerData[0] || {}).providerId === \"apple.com\" ? \"apple\" : \"google\")); else await reauthenticateWithPopup(u, p);"),
    ])
    print('Applied. Next: node syntax check, python3 build-web.py, screenshot, commit, push (owner OK only).')

if __name__ == '__main__':
    ship()
