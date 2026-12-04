// BOATS push notifications (Firebase Cloud Messaging) for the iPhone + Android apps.
//
// The website saves data as "packed" docs ({ j: JSON string, at }). These functions watch those docs, work out what
// is new, and send a push to the person it concerns:
//   reactions/{actor}   new likes on your post (batched), comments on your post, replies to your comment, @mentions
//   people/{uid}        new followers (people/{uid}.following gained someone)
//   threads/{from_to}   new direct messages and hypes
// Tokens + settings live in devices/{uid} = { android:{token,at,tz}, ios:{token,at,tz}, prefs:{...} } (written by the app).
//
// Not spammy: per-category switches (prefs.likes / comments / mentions / follows / hypes / dms, all on by default),
// quiet hours (default 10pm-7am in the person's own time zone; DMs still come through), likes batched (at most one
// "likes" push per 30 minutes, the rest summed up by the 30-minute job), blocked people never trigger pushes.

const { onDocumentWritten } = require('firebase-functions/v2/firestore');
const { onSchedule } = require('firebase-functions/v2/scheduler');
const { setGlobalOptions } = require('firebase-functions/v2');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');

initializeApp();
setGlobalOptions({ region: 'us-central1', maxInstances: 5 });
const db = getFirestore();

const SITE = 'https://carrytheboats.app/';
const LIKE_WINDOW = 30 * 60 * 1000;
const GREEN = '#3FD39A';
// Same list as the app (index.html HYPES): a DM with one of these texts is a hype.
const HYPES = ['🔥 Let’s go, get after it!', '🚣 Carry those boats, baby!', '🏴‍☠️ Ahoy! Lift like a pirate today', '⚓ Drop anchor and move some weight', '🌊 Full steam ahead, captain!', '💪 Row, row, row that boat!', '🧭 Stay the course, you got this', '🏝️ No days off on this ship'];
const isHype = m => !!(m && (m.hype || (m.text && HYPES.includes(m.text))));

const unpack = d => {
  if (!d) return null;
  if (typeof d.j !== 'string') return d;
  try { return JSON.parse(d.j); } catch (e) { return null; }
};
const snapData = s => (s && s.exists ? unpack(s.data()) : null);

async function personOf(uid) {
  try { return unpack((await db.doc(`people/${uid}`).get()).data()) || {}; } catch (e) { return {}; }
}
const nameOf = p => (p && p.username) ? '@' + p.username : 'Someone';

/** True if either person blocked the other. */
async function blocked(a, b) {
  const [pa, pb] = await Promise.all([personOf(a), personOf(b)]);
  return (Array.isArray(pa.blocked) && pa.blocked.includes(b)) || (Array.isArray(pb.blocked) && pb.blocked.includes(a));
}

function inQuietHours(prefs, tz) {
  const q = prefs.quiet === false ? null : (prefs.quiet || { start: 22, end: 7 });
  if (!q) return false;
  let h;
  try { h = Number(new Intl.DateTimeFormat('en-US', { hour: 'numeric', hour12: false, timeZone: tz || 'America/Chicago' }).format(new Date())) % 24; }
  catch (e) { h = new Date().getUTCHours(); }
  return q.start > q.end ? (h >= q.start || h < q.end) : (h >= q.start && h < q.end);
}

/** Send one push to every phone of `uid`, respecting their switches and quiet hours. */
async function notify(uid, cat, title, body, link, collapse) {
  const ref = db.doc(`devices/${uid}`);
  const dev = (await ref.get()).data();
  if (!dev) return false;
  const prefs = dev.prefs || {};
  if (prefs[cat] === false) return false;
  const phones = ['android', 'ios'].filter(p => dev[p] && dev[p].token);
  if (!phones.length) return false;
  const tz = (dev.android && dev.android.tz) || (dev.ios && dev.ios.tz);
  if (cat !== 'dms' && inQuietHours(prefs, tz)) return false;

  // Hypes play the person's chosen hype sound (files bundled in the apps: hype_<name>.wav, Android channel boats_hype_<name>).
  const HS = ['chaching','coins','airhorn','levelup','boathorn','sparkle','crowd','gong','arcade','bell','powerup','coin8','jackpot','combo','bonus','victory','payday','unlock','xp','gem'];
  const hs = cat === 'hypes' ? (HS.includes(prefs.hypeSnd) ? prefs.hypeSnd : 'chaching') : '';
  let sent = false;
  for (const p of phones) {
    const msg = {
      token: dev[p].token,
      notification: { title, body: String(body || '').slice(0, 180) },
      data: { url: link || SITE, cat },
      android: {
        priority: cat === 'dms' || hs ? 'high' : 'normal',
        collapseKey: collapse || undefined,
        notification: { channelId: hs ? 'boats_hype_' + hs : 'boats_social', sound: hs ? 'hype_' + hs : undefined, icon: 'ic_stat_boats', color: GREEN, tag: collapse || undefined },
      },
      apns: { payload: { aps: { sound: hs ? 'hype_' + hs + '.wav' : 'default', 'thread-id': cat } } },
    };
    try { await getMessaging().send(msg); sent = true; }
    catch (e) {
      const code = e && e.errorInfo && e.errorInfo.code;
      if (code === 'messaging/registration-token-not-registered' || code === 'messaging/invalid-registration-token') {
        await ref.update({ [p]: FieldValue.delete() }).catch(() => {});
      }
    }
  }
  return sent;
}

const postLink = key => SITE + '?p=' + encodeURIComponent(key);
const profileLink = uid => SITE + '?u=' + encodeURIComponent(uid);

// ---------- likes (batched), comments, replies, mentions ----------
exports.pushReactions = onDocumentWritten('reactions/{actor}', async ev => {
  const actor = ev.params.actor;
  const before = snapData(ev.data.before) || {};
  const after = snapData(ev.data.after) || {};
  const me = await personOf(actor);
  const who = nameOf(me);

  // Likes: new keys "ownerUid:postId" in after.likes.
  const oldLikes = before.likes || {};
  for (const key of Object.keys(after.likes || {})) {
    if (oldLikes[key]) continue;
    const owner = key.split(':')[0];
    if (!owner || owner === actor || await blocked(owner, actor)) continue;
    await queueLike(owner, actor, who, key);
  }

  // Comments: new entries (by time) in after.comments[key].
  const oldC = before.comments || {};
  for (const [key, list] of Object.entries(after.comments || {})) {
    const seen = new Set((oldC[key] || []).map(c => c.at));
    for (const c of (list || [])) {
      if (!c || seen.has(c.at) || Date.now() - (c.at || 0) > 10 * 60 * 1000) continue;
      const owner = key.split(':')[0];
      const text = String(c.text || '');
      const told = new Set([actor]);
      if (c.re) {
        const parent = await commentAuthor(key, c.re);
        if (parent && !told.has(parent) && !await blocked(parent, actor)) {
          told.add(parent);
          await notify(parent, 'comments', `${who} replied to your comment`, text, postLink(key));
        }
      }
      if (owner && !told.has(owner) && !await blocked(owner, actor)) {
        told.add(owner);
        await notify(owner, 'comments', `${who} commented on your post`, text, postLink(key));
      }
      for (const uid of await mentioned(text)) {
        if (told.has(uid) || await blocked(uid, actor)) continue;
        told.add(uid);
        await notify(uid, 'mentions', `${who} mentioned you`, text, postLink(key));
      }
    }
  }
});

/** Who wrote the comment at time `at` on post `key` (scans the reactions docs; fine at BOATS's size). */
async function commentAuthor(key, at) {
  const all = await db.collection('reactions').get();
  for (const d of all.docs) {
    const r = unpack(d.data());
    if (((r && r.comments && r.comments[key]) || []).some(c => c && c.at === at)) return d.id;
  }
  return null;
}

/** uids of @usernames in a text (usernames/{lowercase} -> { uid }). */
async function mentioned(text) {
  const names = [...new Set((String(text).match(/@([A-Za-z0-9_.]{2,30})/g) || []).map(m => m.slice(1).toLowerCase()))].slice(0, 5);
  const out = [];
  for (const n of names) {
    try { const d = (await db.doc(`usernames/${n}`).get()).data(); if (d && d.uid) out.push(d.uid); } catch (e) {}
  }
  return out;
}

/** First like in 30 minutes goes out now; the rest wait for the 30-minute summary. */
async function queueLike(owner, actor, who, key) {
  const ref = db.doc(`pushq/${owner}`);
  const now = Date.now();
  const sendNow = await db.runTransaction(async t => {
    const q = (await t.get(ref)).data() || {};
    if (!q.lastSent || now - q.lastSent > LIKE_WINDOW) {
      t.set(ref, { lastSent: now, likes: [] }, { merge: true });
      return true;
    }
    t.set(ref, { likes: FieldValue.arrayUnion({ actor, key, at: now }) }, { merge: true });
    return false;
  });
  if (sendNow) await notify(owner, 'likes', `${who} liked your post`, 'Tap to see it.', postLink(key), 'likes');
}

exports.pushLikeSummary = onSchedule('every 30 minutes', async () => {
  const now = Date.now();
  const qs = await db.collection('pushq').get();
  for (const d of qs.docs) {
    const q = d.data() || {};
    const likes = q.likes || [];
    if (!likes.length || (q.lastSent && now - q.lastSent < LIKE_WINDOW)) continue;
    await d.ref.set({ lastSent: now, likes: [] }, { merge: true });
    const actors = [...new Set(likes.map(l => l.actor))];
    const first = nameOf(await personOf(actors[0]));
    const title = actors.length === 1 ? `${first} liked your post` : `${first} and ${actors.length - 1} other${actors.length > 2 ? 's' : ''} liked your posts`;
    await notify(d.id, 'likes', title, 'Tap to see who.', likes.length === 1 ? postLink(likes[0].key) : SITE, 'likes');
  }
});

// ---------- new followers ----------
exports.pushFollows = onDocumentWritten('people/{uid}', async ev => {
  const actor = ev.params.uid;
  const before = snapData(ev.data.before);
  const after = snapData(ev.data.after);
  if (!before || !after) return;                       // brand-new profile or deleted: no pushes
  const was = new Set(before.following || []);
  const fresh = (after.following || []).filter(u => !was.has(u)).slice(0, 10);
  if (!fresh.length) return;
  const who = nameOf(after);
  for (const target of fresh) {
    if (target === actor || await blocked(target, actor)) continue;
    await notify(target, 'follows', `${who} started following you`, 'Tap to see their profile.', profileLink(actor), 'follow-' + actor);
  }
});

// ---------- direct messages + hypes ----------
exports.pushMessages = onDocumentWritten('threads/{id}', async ev => {
  const afterSnap = ev.data.after;
  if (!afterSnap || !afterSnap.exists) return;
  const raw = afterSnap.data() || {};
  const from = raw.from, to = raw.to;
  if (!from || !to || from === to) return;
  const before = snapData(ev.data.before) || [];
  const after = snapData(afterSnap) || [];
  if (!Array.isArray(after)) return;
  const seen = new Set((Array.isArray(before) ? before : []).map(m => m && m.at));
  const fresh = after.filter(m => m && !seen.has(m.at) && !m.like && !m.seen && Date.now() - (m.at || 0) < 10 * 60 * 1000);
  if (!fresh.length || await blocked(to, from)) return;
  const who = nameOf(await personOf(from));
  const hype = fresh.find(isHype);
  const msgs = fresh.filter(m => !isHype(m));
  if (hype) await notify(to, 'hypes', `${who} hyped you`, String(hype.text || 'Let’s go!'), profileLink(from), 'hype-' + from);
  if (msgs.length) {
    const last = msgs[msgs.length - 1];
    const body = last.audio ? 'Sent a voice message' : (last.photo || last.pimg) ? 'Sent a photo' : last.sr ? 'Replied to your story' + (last.text ? ': ' + last.text : '') : String(last.text || 'New message');
    await notify(to, 'dms', who, msgs.length > 1 ? `${body} (+${msgs.length - 1} more)` : body, SITE, 'dm-' + from);
  }
});
