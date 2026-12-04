#!/usr/bin/env python3
"""Build the hosted site (web/public) from index.html, the single app source."""
import os, shutil
root=os.path.dirname(os.path.abspath(__file__)); web=os.path.join(root,'web'); pub=os.path.join(web,'public')
s=open(os.path.join(root,'index.html'),encoding='utf-8').read()
def rep(a,b):
    global s
    assert a in s, a[:80]; s=s.replace(a,b)
rep("const ARTIFACT_URL = 'https://claude.ai/artifact/XT3jUXgKFiYGwmpihToXXv';","const ARTIFACT_URL = location.origin;")
rep("'Connected to your Claude account'","'Synced to your account'")
rep('<title>Boats</title>','<title>BOATS</title>')
rep("'Synced to your Claude account'","'Synced to your account'")
rep("Friends need your Claude account. Open Boats from its link while signed in.","Couldn’t connect. Check your internet and reopen Boats.")
rep("The feed needs your Claude account. Open Boats from its link while signed in.","Couldn’t connect. Check your internet and reopen Boats.")
rep("'Claude storage did not answer':'Could not reach Claude storage'","'Server did not answer':'Could not reach the server'")
rep("'Claude storage unavailable here'","'Storage unavailable'")
rep("'Not signed in to Claude'","'Not signed in'")
rep("if(S.route==='splash'){ const w=S.waiting; S.waiting=null; if(w) A.login(); else render(); }","if(S.route==='splash'){ S.waiting=null; if(Store.mode==='cloud') A.login(); else render(); }")
rep('<meta name="claude:viewport-fit-sides" content="cover">\n','')
rep("<script>\n",'<script type="text/plain" id="appsrc">\n')
rep("""<button class="btn soonbtn" data-a="soon" data-v="Google">Continue with Google<span class="soontag">Coming soon</span></button>
        <button class="btn primary" data-a="login">${S.waiting?'Connecting…':'Continue as guest'}</button>
        <p class="fine">Free to use. Apple and Google sign-in arrive with the phone app. Until then you continue as a guest.</p>""",
 """${Store.mode==='cloud'?`<button class="btn primary" data-a="login">Continue</button>`:`${IS_IOS_APP?`<button class="btn abtn" data-a="a-in" ${S.signing||!S.ready?'disabled':''}>ALOGO Continue with Apple</button>`:''}<button class="btn gbtn" data-a="g-in" ${S.signing||!S.ready?'disabled':''}>GLOGO${S.signing?'Signing in…':'Continue with Google'}</button><button class="link emailin" data-a="email-in">Sign in with email</button>`}
        <p class="fine">Free to use. ${IS_IOS_APP?'Sign in':'Sign in with Google'} to save your workouts and see your friends.</p>""".replace('ALOGO','<svg width="18" height="18" viewBox="0 0 24 24" aria-hidden="true"><path fill="currentColor" d="M16.37 12.6c-.02-2.2 1.8-3.26 1.88-3.31-1.03-1.5-2.62-1.7-3.18-1.73-1.35-.14-2.64.8-3.33.8-.69 0-1.74-.78-2.86-.76-1.47.02-2.83.86-3.59 2.18-1.53 2.66-.39 6.6 1.1 8.76.73 1.06 1.6 2.24 2.73 2.2 1.1-.04 1.51-.71 2.84-.71 1.32 0 1.7.71 2.86.69 1.18-.02 1.93-1.07 2.65-2.13.84-1.22 1.18-2.41 1.2-2.47-.03-.01-2.3-.88-2.3-3.52zM14.2 6.13c.6-.73 1.01-1.75.9-2.76-.87.04-1.92.58-2.54 1.31-.56.65-1.05 1.68-.92 2.68.97.07 1.96-.49 2.56-1.23z"/></svg>').replace('GLOGO','<svg width="18" height="18" viewBox="0 0 48 48" aria-hidden="true"><path fill="#FFC107" d="M43.6 20.5H42V20H24v8h11.3C33.7 32.7 29.2 36 24 36c-6.6 0-12-5.4-12-12s5.4-12 12-12c3.1 0 5.8 1.2 7.9 3l5.7-5.7C34 6.1 29.3 4 24 4 12.9 4 4 12.9 4 24s8.9 20 20 20 20-8.9 20-20c0-1.3-.1-2.4-.4-3.5z"/><path fill="#FF3D00" d="M6.3 14.7l6.6 4.8C14.7 15.1 19 12 24 12c3.1 0 5.8 1.2 7.9 3l5.7-5.7C34 6.1 29.3 4 24 4 16.3 4 9.7 8.3 6.3 14.7z"/><path fill="#4CAF50" d="M24 44c5.2 0 9.9-2 13.4-5.2l-6.2-5.2C29.2 35.1 26.7 36 24 36c-5.2 0-9.6-3.3-11.3-7.9l-6.5 5C9.5 39.6 16.2 44 24 44z"/><path fill="#1976D2" d="M43.6 20.5H42V20H24v8h11.3c-.8 2.2-2.2 4.2-4.1 5.6l6.2 5.2C37 39.2 44 34 44 24c0-1.3-.1-2.4-.4-3.5z"/></svg>'))
rep("soon(v){ toast(`${v} sign-in is coming soon. Continue as guest for now.`); },","soon(v){ toast(`${v} sign-in isn't ready yet. Use Google for now.`); },")
rep("Store.mode==='cloud' ? 'Synced to your account' : `Saving on this device only${Store.note?' ('+Store.note+')':''}`","Store.mode==='cloud' ? 'Signed in' : Store.note==='Not signed in' ? 'Not signed in' : `Offline${Store.note?' ('+Store.note+')':''}`")
rep(".btn.soonbtn{",".btn.gbtn{gap:10px}\n.btn.soonbtn{")
head='''<!doctype html>
<html lang="en"><head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, viewport-fit=cover">
<meta name="theme-color" content="#0A0A09">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
<script>try{var C=window.Capacitor;if(C&&C.isNativePlatform&&C.isNativePlatform())document.documentElement.classList.add("native")}catch(e){}</script>
<script>try{if(localStorage.getItem("boatsTheme")==="light"){document.querySelector('meta[name="apple-mobile-web-app-status-bar-style"]').setAttribute("content","default");document.querySelector('meta[name="theme-color"]').setAttribute("content","#F2F2F0");}}catch(e){}</script>
<meta name="apple-mobile-web-app-title" content="BOATS">
<meta name="description" content="Because who else is going to carry them. A simple lifting tracker with friends.">
<meta property="og:type" content="website">
<meta property="og:title" content="BOATS">
<meta property="og:description" content="A workout tracker you can use with your friends. Log your lifts, see your progress, and share workouts with your crew.">
<meta property="og:image" content="https://carrytheboats.app/icon-512.png">
<meta property="og:url" content="https://carrytheboats.app/">
<meta name="twitter:card" content="summary">
<link rel="manifest" href="/manifest.webmanifest">
<link rel="icon" href="/icon-192.png">
<link rel="apple-touch-icon" href="/apple-touch-icon.png">
<style>html,body{margin:0;background:#0E0E0D}</style>
'''
gate='''
<script type="module" src="/shim.js"></script>
</body></html>
'''
# Static footer in the page HTML so Google's verification check (which doesn't run JavaScript) sees what BOATS is and the policy links
foot='<p class="legal" id="sitefoot">BOATS is a workout tracker you use with friends, operated by Josue Concepcion. By continuing you agree to the <a href="/terms">Terms</a> and <a href="/privacy">Privacy Policy</a>.</p>\n'
# Boat animation while the app starts (replaced by the first screen as soon as it renders)
boot=('<div id="boot" class="bootload silver" role="status" aria-label="Loading BOATS"><div class="bt-mid"><div class="bt-wrap" aria-hidden="true"><i class="bt-wv"></i><div class="bt-radar"><i class="bt-ring" style="inset:36px"></i><i class="bt-ring" style="inset:72px"></i><i class="bt-x" style="left:0;right:0;top:109.5px;height:1px"></i><i class="bt-x" style="top:0;bottom:0;left:109.5px;width:1px"></i><i class="bt-beam"></i><i class="bt-blip bt-b1" style="left:150.3px;top:49.3px;animation-delay:0.38s"></i><i class="bt-blip bt-b2" style="left:148.7px;top:123.2px;animation-delay:4.72s"></i><i class="bt-blip bt-b1" style="left:124.7px;top:194.0px;animation-delay:1.68s"></i><i class="bt-blip bt-b2" style="left:57.1px;top:144.2px;animation-delay:5.92s"></i><i class="bt-blip bt-b1" style="left:21.5px;top:64.8px;animation-delay:2.96s"></i><i class="bt-blip bt-b2" style="left:90.1px;top:80.6px;animation-delay:6.88s"></i><i class="bt-blip bt-b2" style="left:201.9px;top:85.6px;animation-delay:0.78s"></i><i class="bt-blip bt-b1" style="left:63.7px;top:196.6px;animation-delay:2.05s"></i><span class="bt-hub"><span class="bootboat"><svg viewBox="0 0 24 24"><path d="M2 12h7.2L12 3.5l2.8 8.5H22l-3.6 6.5H5.6z" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="miter" stroke-miterlimit="8"/></svg></span></span></div></div><div class="bt-cap" id="btcap"></div></div><div class="bootfoot">BOATS</div></div>')
bootjs='<script>(function(){var t0=Date.now(),first=false,k=0,L=["Locating other lifters…","Finding your crew…","Searching for sailors…","Scanning for lifters nearby…","Finding your boat crew…"];\ntry{first=!localStorage.getItem("bootSeen");localStorage.setItem("bootSeen","1");k=(+localStorage.getItem("bootCap")||0)%L.length;localStorage.setItem("bootCap",String(k+1))}catch(e){}\nvar b=document.getElementById("boot"),c=document.getElementById("btcap"),app=document.getElementById("app"),min=first?3500:1000,done=false;if(!b)return;c.textContent=L[k];\nvar iv=setInterval(function(){c.classList.add("bt-hide");setTimeout(function(){k=(k+1)%L.length;c.textContent=L[k];c.classList.remove("bt-hide")},1100)},4500);\nfunction hide(){if(done)return;done=true;setTimeout(function(){b.classList.add("bt-out");setTimeout(function(){clearInterval(iv);b.remove()},400)},Math.max(0,min-(Date.now()-t0)))}\nif(app.children.length)hide();else new MutationObserver(function(m,o){if(app.children.length){o.disconnect();hide()}}).observe(app,{childList:true});\nsetTimeout(hide,15000)})();</script>'
s=s.replace('<div id="app"></div>','<div id="app"></div>'+boot+bootjs+'\n'+foot,1)
s=head+'</head><body>\n'+s+gate
os.makedirs(pub,exist_ok=True)
open(os.path.join(pub,'index.html'),'w',encoding='utf-8').write(s)
import subprocess; subprocess.run(['npm','run','-s','build'],cwd=web,check=True)
open(os.path.join(pub,'manifest.webmanifest'),'w').write('''{
  "name": "BOATS",
  "short_name": "BOATS",
  "description": "Because who else is going to carry them.",
  "id": "/",
  "start_url": "/",
  "scope": "/",
  "orientation": "portrait",
  "display": "standalone",
  "background_color": "#0E0E0D",
  "theme_color": "#F5F4F0",
  "icons": [
    {"src": "/icon-192.png", "sizes": "192x192", "type": "image/png"},
    {"src": "/icon-512.png", "sizes": "512x512", "type": "image/png"},
    {"src": "/icon-512-maskable.png", "sizes": "512x512", "type": "image/png", "purpose": "maskable"}
  ]
}
''')
print('built', os.path.join(pub,'index.html'))
