// ===== BOATS phone-app bridge: push token (iPhone + Android); back button + rest-over alert (Android only) =====
// Goes at the very END of the main <script> in index.html AND preview.html (same scope as S, Pf, A, go).
// On the website the first lines return, so this is safe to ship to the web any time.
(function androidBridge(){
  const C = window.Capacitor;
  if(!C || !C.isNativePlatform || !C.isNativePlatform()) return;
  const P = C.Plugins || {}, PLATFORM = C.getPlatform(), ANDROID = PLATFORM === 'android';

  // --- 1. Android back button / back gesture: close what's on top, then step back, never exit by surprise ---
  if(ANDROID && P.App) P.App.addListener('backButton', () => {
    try{
      if(askEl && askEl.innerHTML){ const x = askEl.querySelector('[data-a="ask-no"]'); if(x) x.click(); else askEl.innerHTML = ''; return; }
      if(S.sheet){ A['close-sheet'](); return; }
      const backs = [...document.querySelectorAll('#app button[aria-label="Back"], button[aria-label="Back"]')]
        .filter(b => b.offsetParent !== null && !b.disabled);
      if(backs.length){ backs[0].click(); return; }
      if(S.route === 'app' && S.tab && S.tab !== 'today'){ go('app', { tab: 'today' }); return; }
      if(S.route === 'session'){ go('app', { tab: 'today' }); return; }
      P.App.minimizeApp();                       // like pressing Home: the workout keeps running
    }catch(e){ try{ P.App.minimizeApp(); }catch(_){} }
  });

  // --- 2. Notifications (both phones): permission asked once, in context (first workout, so after sign-in),
  //        never at launch. The token is an FCM token on both phones; saved per platform in devices/{uid}. ---
  const LN = P.LocalNotifications, PN = P.PushNotifications;
  let asked = false; try{ asked = localStorage.getItem('boatsNotifAsked') === '1'; }catch(e){}
  async function registerPush(){
    if(!PN) return;
    try{ const p = await PN.checkPermissions(); if(p.receive === 'granted') await PN.register(); }catch(e){}
  }
  async function askNotifications(){
    if(asked) return; asked = true; try{ localStorage.setItem('boatsNotifAsked', '1'); }catch(e){}
    try{ if(PN){ const r = await PN.requestPermissions(); if(r.receive === 'granted') await PN.register(); } else if(LN) await LN.requestPermissions(); }catch(e){}
  }
  if(PN){
    PN.addListener('registration', t => { try{ window.boatsSavePushToken && window.boatsSavePushToken(t.value, PLATFORM); }catch(e){} });
    PN.addListener('pushNotificationActionPerformed', ev => {
      try{ const d = (ev.notification && ev.notification.data) || {}; if(d.url && String(d.url).startsWith('https://carrytheboats.app/')) location.href = d.url; }catch(e){}
    });
    setTimeout(registerPush, 4000);              // refresh the token if permission was already given
  }
  setInterval(() => { if(!asked && S.route === 'session' && Pf && Pf.onboarded) askNotifications(); }, 3000);

  // --- 3. Android: rest over while BOATS is in the background -> a local notification (no background audio) ---
  if(!ANDROID) return;
  const REST_ID = 7001;
  function cancelRest(){ if(LN) LN.cancel({ notifications: [{ id: REST_ID }] }).catch(() => {}); }
  function scheduleRest(){
    if(!LN || !S.rest || !S.rest.until || S.rest.until <= Date.now() + 1500) return;
    LN.schedule({ notifications: [{
      id: REST_ID, title: 'Rest over', body: 'Time for your next set.',
      schedule: { at: new Date(S.rest.until), allowWhileIdle: true },
      channelId: 'boats_rest', smallIcon: 'ic_stat_boats', autoCancel: true
    }] }).catch(() => {});
  }
  document.addEventListener('visibilitychange', () => { if(document.visibilityState === 'hidden') scheduleRest(); else cancelRest(); });
  if(P.App) P.App.addListener('appStateChange', s => { if(s && s.isActive) cancelRest(); else scheduleRest(); });
  if(LN) LN.addListener('localNotificationActionPerformed', () => { try{ if(Pf && Pf.active) go('session'); }catch(e){} });
})();
