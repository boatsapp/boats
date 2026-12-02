// ===== BOATS native bridge (iPhone widgets, Live Activity, haptics, deep links) =====
// Goes at the very END of the main <script> in index.html AND preview.html (same scope as S, Pf, A).
// On the website (no Capacitor) the first line returns, so this is safe to ship to the web any time.
(function nativeBridge(){
  const C = window.Capacitor;
  if(!C || !C.isNativePlatform || !C.isNativePlatform()) return;
  const P = C.Plugins || {}, W = P.BoatsWidget;

  // Haptics instead of navigator.vibrate (iPhone ignores vibrate in web views).
  if(P.Haptics){ buzz = function(){ try{ P.Haptics.notification({ type: 'SUCCESS' }); }catch(e){} }; }

  // Widget / Live Activity tap opens the workout.
  if(P.App) P.App.addListener('appUrlOpen', ev => {
    try{ if(String(ev.url||'').startsWith('boats://session') && Pf && Pf.active) go('session'); }catch(e){}
  });

  if(!W) return;

  // --- 1. Send the workout in progress to the widgets (only when something changed) ---
  let last = '';
  function snapshot(){
    const a = (typeof Pf !== 'undefined' && Pf) ? Pf.active : null;
    const base = { v: 1, restDefault: (Pf && Pf.rest) || 90, unit: (Pf && Pf.unit) || 'lb' };
    if(!a || !(a.items || []).length) return { ...base, active: false, idx: 0, exercises: [] };
    return { ...base, active: true, id: String(a.id), title: TYPES[a.type] || 'Workout', startedAt: a.startedAt || null,
      idx: Math.max(0, Math.min(a.idx || 0, a.items.length - 1)),
      exercises: a.items.map(it => ({ name: exOf(it.exId).n, equip: it.equip || '', cardio: !!it.cardio,
        sets: (it.sets || []).map(s => ({ w: String(s.w ?? ''), r: String(s.r || s.pr || ''), done: !!s.st })) })),
      rest: S.rest ? { until: S.rest.until, total: S.rest.total } : null };
  }
  function nativeSync(){
    try{
      const body = JSON.stringify(snapshot());
      if(body === last) return;
      last = body;
      W.sync({ json: body.replace(/^\{/, `{"updatedAt":${Date.now()},`) });
    }catch(e){}
  }
  setInterval(nativeSync, 1000);

  // --- 2. Apply taps made on widgets / the Live Activity while BOATS was in the background ---
  let draining = false;
  async function drain(){
    if(draining) return; draining = true;
    try{
      const r = await W.drainActions(), list = (r && r.actions) || [];
      const a = Pf && Pf.active; let restFrom = null, changed = false;
      for(const x of list){
        if(!a || (x.wid && x.wid !== String(a.id))) continue;          // tap was for a workout that's over
        if(x.t === 'log'){
          const it = a.items[x.ex], s = it && it.sets[x.set];
          if(s && !s.st){ A['s-mark'](`${x.ex}.${x.set}.ok`); restFrom = x.at; changed = true; }
        } else if(x.t === 'go'){
          a.idx = Math.max(0, Math.min(a.items.length - 1, x.ex)); changed = true;
        } else if(x.t === 'rest-skip'){ S.rest = null; restFrom = null; changed = true; }
        else if(x.t === 'rest-add' && S.rest){ S.rest.until += 15000; S.rest.total += 15; changed = true; }
      }
      // The set was logged at tap time, so the rest timer counts from then (not from now).
      if(restFrom && S.rest){ S.rest.until = restFrom + Pf.rest * 1000; if(S.rest.until <= Date.now()) S.rest = null; }
      if(changed){ Store.save(); render(); if(S.route === 'session'){ const c = document.getElementById('car'); if(c) c.scrollLeft = a.idx * cardW(); } }
    }catch(e){}
    draining = false; nativeSync();
  }
  W.addListener('widgetAction', drain);
  document.addEventListener('visibilitychange', () => { if(document.visibilityState === 'visible') drain(); else nativeSync(); });
  setTimeout(drain, 1500);
})();
