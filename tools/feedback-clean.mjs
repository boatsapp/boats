// Removes finished feedback items from the in-app feedback list (owner asked Dec 5, 2026: "delete everything I've already done").
// KEYS = comma-separated "uid:at" (the fb:... id in each feedback issue). DO=list (count only) or DO=apply. Prints counts only.
import { initializeApp, applicationDefault } from "firebase-admin/app";
import { getFirestore } from "firebase-admin/firestore";
initializeApp({ credential: applicationDefault(), projectId: "boats-40d0f" });
const db = getFirestore(), DO = process.env.DO || "list";
const keys = String(process.env.KEYS || "").split(/[\s,]+/).filter(Boolean).map(k => k.replace(/^fb:/, ""));
const byUid = {}; for (const k of keys) { const i = k.lastIndexOf(":"); (byUid[k.slice(0, i)] ||= new Set()).add(+k.slice(i + 1)); }
let found = 0, removed = 0;
for (const [uid, ats] of Object.entries(byUid)) {
  const ref = db.collection("feedback").doc(uid), snap = await ref.get(); if (!snap.exists) continue;
  const raw = snap.data(); let x = {}; try { x = JSON.parse(raw.j || "{}"); } catch (e) { continue; }
  const items = x.items || [], keep = items.filter(it => !ats.has(+it.at)); found += items.length - keep.length;
  console.log(`account: ${items.length} items, ${items.length - keep.length} to remove, ${keep.length} stay`);
  if (DO === "apply" && keep.length !== items.length) { x.items = keep; await ref.set({ ...raw, j: JSON.stringify(x), at: Date.now() }); removed += items.length - keep.length; }
}
console.log(`asked ${keys.length} · found ${found} · removed ${removed}`);
