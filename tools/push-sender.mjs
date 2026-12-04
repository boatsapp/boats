// BOATS push notifications for the phone apps (Firebase Cloud Messaging, iPhone + Android).
// Runs every 5 minutes from .github/workflows/push.yml. Finds what happened since the last run and notifies the person:
//   new follower · like on your post · comment on your post · direct message / hype
// Phone push addresses live in devices/{uid} = { ios: {token}, android: {token} } (saved by the apps after you allow
// notifications). iPhone delivery also needs the APNs key uploaded in Firebase (Project settings > Cloud Messaging).
// Blocked people never trigger notifications. Logs print counts only (the repo is public).
import { initializeApp, applicationDefault } from "firebase-admin/app";
import { getFirestore, FieldValue } from "firebase-admin/firestore";
import { getMessaging } from "firebase-admin/messaging";
import { createHash } from "node:crypto";
initializeApp({ credential: applicationDefault(), projectId: "boats-40d0f" });
const db = getFirestore(), fcm = getMessaging();

const unpack = d => { const x = d && d.data && d.data(); if(!x) return null; if(typeof x.j !== "string") return x; try { return JSON.parse(x.j); } catch(e) { return null; } };
const all = async c => Object.fromEntries((await db.collection(c).get()).docs.map(d => [d.id, unpack(d) || {}]));
const clip = (t, n = 90) => String(t || "").replace(/\s+/g, " ").trim().slice(0, n);
const HYPES_TEXT = /^(lfg|let'?s go|hype|🔥|💪)/i;

const metaRef = db.collection("meta").doc("push"), meta = (await metaRef.get()).data() || {};
const [people, posts, reacts, dms, devices] = await Promise.all(["people", "posts", "reactions", "dms", "devices"].map(all));
const now = Date.now();

// Likes carry no time, so remember which likes were already notified, as short fingerprints (keeps the record small).
const fp = s => createHash("sha1").update(s).digest("base64").slice(0, 10);
const likeIds = [];
for(const [u, r] of Object.entries(reacts)) for(const key of Object.keys((r && r.likes) || {})) if(r.likes[key]) likeIds.push(fp(u + "|" + key));

if(!meta.since){   // first run: start from now, notify nothing old
  await metaRef.set({ since: now, likes: likeIds, sent: 0 });
  console.log("Push sender started. Nothing old will be sent.");
  process.exit(0);
}
const since = meta.since, seenLikes = new Set(meta.likes || []);
const name = u => (people[u] || {}).username || "Someone";
const blocked = (a, b) => [[a, b], [b, a]].some(([x, y]) => Array.isArray((people[x] || {}).blocked) && people[x].blocked.includes(y));
const owns = {}; for(const [u, p] of Object.entries(posts)) for(const it of ((p && p.items) || [])) owns[u + ":" + it.id] = u;

const events = [];   // { to, from, title, body, url }
for(const [u, c] of Object.entries(people)) for(const [to, at] of Object.entries((c && c.followedAt) || {}))
  if(at > since && to !== u && Array.isArray(c.following) && c.following.includes(to))
    events.push({ to, from: u, title: "New follower", body: `@${name(u)} started following you`, url: "https://carrytheboats.app/" });
for(const [u, r] of Object.entries(reacts)){
  if(!r) continue;
  for(const key of Object.keys(r.likes || {})){ const to = owns[key];
    if(r.likes[key] && to && to !== u && !seenLikes.has(fp(u + "|" + key)))
      events.push({ to, from: u, title: "New like", body: `@${name(u)} liked your workout`, url: `https://carrytheboats.app/?p=${encodeURIComponent(key)}` }); }
  for(const [key, list] of Object.entries(r.comments || {})){ const to = owns[key]; if(!to || to === u) continue;
    for(const c of (list || [])) if(c && c.at > since)
      events.push({ to, from: u, title: `@${name(u)} commented`, body: clip(c.text) || "New comment on your workout", url: `https://carrytheboats.app/?p=${encodeURIComponent(key)}` }); }
}
for(const [u, d] of Object.entries(dms)) for(const [to, list] of Object.entries((d && d.out) || {})){ if(to === u) continue;
  for(const m of (list || [])) if(m && m.at > since){
    const hype = m.hype || HYPES_TEXT.test(String(m.text || ""));
    events.push({ to, from: u, title: hype ? `@${name(u)} hyped you` : `@${name(u)}`, body: clip(m.text) || "Sent you a message", url: "https://carrytheboats.app/" }); } }

// Group per person, skip blocks and people with no phone address; max 3 per person per run (then a summary).
const byTo = {};
for(const e of events){ if(blocked(e.to, e.from) || !devices[e.to]) continue; (byTo[e.to] = byTo[e.to] || []).push(e); }
let sent = 0, failed = 0, dropped = 0;
for(const [to, list] of Object.entries(byTo)){
  const dev = devices[to] || {}, tokens = ["ios", "android"].map(p => dev[p] && dev[p].token && [p, dev[p].token]).filter(Boolean);
  if(!tokens.length) continue;
  const msgs = list.length > 3 ? [...list.slice(0, 2), { title: "BOATS", body: `You have ${list.length - 2} more new notifications`, url: "https://carrytheboats.app/" }] : list;
  for(const e of msgs) for(const [plat, token] of tokens){
    try {
      await fcm.send({ token, notification: { title: e.title, body: e.body }, data: { url: e.url },
        apns: { payload: { aps: { sound: "default" } } }, android: { priority: "high", notification: { sound: "default" } } });
      sent++;
    } catch(err){
      failed++;
      if(/registration-token-not-registered|invalid-registration-token|invalid-argument/.test(String(err && err.code))){
        try { await db.collection("devices").doc(to).update({ [plat]: FieldValue.delete() }); dropped++; } catch(e) {}
      }
    }
  }
}
await metaRef.set({ since: now, likes: likeIds, sent: (meta.sent || 0) + sent }, { merge: true });
console.log(`Events: ${events.length}. People notified: ${Object.keys(byTo).length}. Sent: ${sent}. Failed: ${failed}. Old phone addresses removed: ${dropped}.`);
