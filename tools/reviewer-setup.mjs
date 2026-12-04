// App Review test account (username "applereviewer"). Owner asked (Dec 4, 2026):
//  1) take its Founding Crew number back so the next real person gets it,
//  2) give it two sample workout posts (the app hides this account from everyone else since v307).
// DO=list (default, read-only) or DO=apply.
import { initializeApp, applicationDefault } from "firebase-admin/app";
import { getFirestore } from "firebase-admin/firestore";
import sharp from "sharp";
initializeApp({ credential: applicationDefault(), projectId: "boats-40d0f" });
const db = getFirestore();
const NAME = (process.env.NAME || "applereviewer").toLowerCase(), DO = process.env.DO || "list";
const people = (await db.collection("people").get()).docs;
let uid = null;
for (const d of people) { let x = d.data() || {}; let un = x.username; if (!un && x.j) { try { un = JSON.parse(x.j).username; } catch (e) {} } if (String(un || "").toLowerCase() === NAME) { uid = d.id; break; } }
if (!uid) { console.log("No account named", NAME); process.exit(1); }
const fdoc = await db.collection("founders").doc(uid).get(), meta = await db.collection("meta").doc("founders").get();
const pdoc = await db.collection("posts").doc(uid).get(); let posts = pdoc.exists ? pdoc.data() : {}; if (posts && posts.j) { try { posts = JSON.parse(posts.j); } catch (e) {} }
console.log("Account:", NAME, uid);
console.log("Founding Crew number:", fdoc.exists ? fdoc.data().n : "none", "· next number:", meta.exists ? meta.data().next : "?");
console.log("Posts:", ((posts && posts.items) || []).length, "· raw keys:", pdoc.exists ? Object.keys(pdoc.data()).join(",") : "(no doc)");
if (DO !== "apply") process.exit(0);

// 1) Founding Crew number back
if (fdoc.exists) {
  const n = fdoc.data().n;
  await db.collection("founders").doc(uid).delete();
  const rest = (await db.collection("founders").get()).docs.map(d => d.data().n).filter(Number.isFinite);
  const next = (rest.length ? Math.max(...rest) : 0) + 1;
  await db.collection("meta").doc("founders").set({ next }, { merge: true });
  console.log(`Removed #${String(n).padStart(3, "0")} from ${NAME}. Next person to join gets #${String(next).padStart(3, "0")}.`);
}

// 2) two sample posts (only if it has none)
const items = (posts && posts.items) || [];
if (!items.length) {
  const pic = async (a, b, eb, big, sub) => {
    const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="1080" height="1350"><defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="${a}"/><stop offset="1" stop-color="${b}"/></linearGradient><radialGradient id="l"><stop offset="0" stop-color="#ffe9c4" stop-opacity=".35"/><stop offset="1" stop-color="#ffe9c4" stop-opacity="0"/></radialGradient><linearGradient id="v" x1="0" y1="0" x2="0" y2="1"><stop offset=".45" stop-color="#000" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity=".85"/></linearGradient></defs>
<rect width="1080" height="1350" fill="url(#g)"/>${[[180,160,170],[520,90,130],[860,210,190],[330,420,150],[760,500,160],[120,620,120]].map(([x, y, r]) => `<circle cx="${x}" cy="${y}" r="${r}" fill="url(#l)"/>`).join("")}
<rect x="120" y="380" width="26" height="820" fill="#000" opacity=".55"/><rect x="934" y="380" width="26" height="820" fill="#000" opacity=".55"/><rect x="120" y="560" width="840" height="18" fill="#000" opacity=".55"/>
<rect width="1080" height="1350" fill="url(#v)"/>
<text x="70" y="1010" font-family="Arial, Helvetica, sans-serif" font-weight="800" font-size="40" letter-spacing="8" fill="#F4F3EF">${eb}</text>
<text x="64" y="1160" font-family="Arial, Helvetica, sans-serif" font-weight="900" font-size="150" letter-spacing="-4" fill="#F4F3EF">${big}</text>
<text x="70" y="1235" font-family="Arial, Helvetica, sans-serif" font-weight="600" font-size="40" fill="#F4F3EF" fill-opacity=".8">${sub}</text></svg>`;
    const buf = await sharp(Buffer.from(svg)).resize(720, 900).jpeg({ quality: 74 }).toBuffer();
    return "data:image/jpeg;base64," + buf.toString("base64");
  };
  const now = Date.now();
  const sample = [
    { id: "rv1", photo: await pic("#2b3a44", "#0b0f12", "PUSH DAY", "12,450 lb", "lifted · 52 min · 18 sets"), at: now - 27 * 3600e3, title: "Push Day", caption: "Solid push day. Bench felt strong.", time: "52m", sets: 18, vol: 12450, kcal: 410, type: "push" },
    { id: "rv2", photo: await pic("#5a3a24", "#120a06", "LEG DAY", "PR SQUAT", "315 × 5 · new best"), at: now - 3 * 3600e3, title: "Leg Day", caption: "New squat PR. Stairs are the enemy now.", time: "58m", sets: 16, vol: 21800, kcal: 520, type: "legs" },
  ];
  const doc = { items: sample, stories: (posts && posts.stories) || [] };
  await db.collection("posts").doc(uid).set({ j: JSON.stringify(doc), at: Date.now() });   // same packed format the app writes
  console.log("Added 2 sample posts (only this account can see them).");
} else console.log("Posts already there, left alone.");
