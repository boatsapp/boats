// Read-only study of how people actually log workouts (owner, Dec 4 2026: streak anti-cheat).
// Prints only totals and percentages: no names, no ids, nothing written.
import { initializeApp, applicationDefault } from "firebase-admin/app";
import { getFirestore } from "firebase-admin/firestore";
initializeApp({ credential: applicationDefault(), projectId: "boats-40d0f" });
const db = getFirestore();
const unpack = d => { const x = d.data(); if (!x) return null; if (typeof x.j !== "string") return x; try { return JSON.parse(x.j); } catch (e) { return null; } };
const RULE = { beginner: { min: 15, sets: 4 }, intermediate: { min: 20, sets: 6 }, advanced: { min: 25, sets: 8 } };
const snap = await db.collectionGroup("data").get();
const W = [], levels = {};
for (const d of snap.docs) { const v = unpack(d); if (!v) continue; const uid = d.ref.parent.parent ? d.ref.parent.parent.id : "?";
  if (v.kind === "workout" || (v.items && v.startedAt)) W.push({ uid, w: v });
  if (v.level) levels[uid] = v.level; }
const pct = (a, b) => b ? (100 * a / b).toFixed(0) + "%" : "-";
const q = (arr, p) => { if (!arr.length) return "-"; const s = [...arr].sort((a, b) => a - b); return s[Math.min(s.length - 1, Math.floor(p * s.length))]; };
const mins = [], sets = [], users = new Set(); let cardioOnly = 0, cardioOnlyShort = 0, under10 = 0, under5 = 0, pass = 0, fastSets = 0, withAt = 0, quickTick = 0, zeroW = 0;
for (const { uid, w } of W) { users.add(uid);
  const ms = w.activeMs != null ? w.activeMs : (w.endedAt - w.startedAt); const m = Math.max(0, ms / 60000); mins.push(Math.round(m));
  const lifts = (w.items || []).filter(it => !it.cardio), cardio = (w.items || []).filter(it => it.cardio);
  const done = lifts.flatMap(it => (it.sets || []).filter(s => s.st === "ok" || s.st === "fail")); sets.push(done.length);
  if (!done.length && cardio.some(it => (it.sets || []).some(s => s.st === "ok"))) { cardioOnly++; if (m < 15) cardioOnlyShort++; }
  if (m < 10) under10++; if (m < 5) under5++;
  if (done.length && done.every(s => !Number(s.w))) zeroW++;
  if (w.streak) pass++;
  if (done.length >= 4 && m > 0 && m / done.length < 1) fastSets++;   // under a minute per set on average
  const at = done.map(s => s.at).filter(Boolean).sort((a, b) => a - b); if (at.length) { withAt++; if (at.length >= 4 && at[at.length - 1] - at[0] < 120000) quickTick++; }
}
console.log(`People: ${users.size} · workouts: ${W.length}`);
console.log(`Minutes  p10 ${q(mins, .1)} · p25 ${q(mins, .25)} · median ${q(mins, .5)} · p75 ${q(mins, .75)} · p90 ${q(mins, .9)}`);
console.log(`Sets     p10 ${q(sets, .1)} · p25 ${q(sets, .25)} · median ${q(sets, .5)} · p75 ${q(sets, .75)} · p90 ${q(sets, .9)}`);
console.log(`Under 5 min: ${under5} (${pct(under5, W.length)}) · under 10 min: ${under10} (${pct(under10, W.length)})`);
console.log(`Cardio only: ${cardioOnly} · of those under 15 min: ${cardioOnlyShort}`);
console.log(`Under 1 min per set on average (4+ sets): ${fastSets} (${pct(fastSets, W.length)})`);
console.log(`Lifting sets all at 0 weight: ${zeroW}`);
console.log(`Saved as counting for the streak: ${pass} (${pct(pass, W.length)})`);
console.log(`Sets with tap times: ${withAt} workouts · 4+ sets all tapped within 2 min: ${quickTick}`);
console.log(`Levels: ${JSON.stringify(Object.values(levels).reduce((a, l) => (a[l] = (a[l] || 0) + 1, a), {}))}`);
