// ===== Push token storage for web/shim.js (Android app) =====
// The phone-app bridge calls window.boatsSavePushToken(token, 'android' | 'ios') with an FCM token on both phones, after the person allows notifications.
// Stored at devices/{uid} (only that person and the owner can read it). Sending pushes is done later by a
// server job (Cloud Function or GitHub Action) that reads these tokens.
window.boatsSavePushToken = async (token, platform) => {
  const u = auth.currentUser; if(!u || !token) return;
  try { await setDoc(doc(fs, "devices", u.uid), { [platform || "android"]: { token: String(token).slice(0, 400), at: Date.now(), tz: (Intl.DateTimeFormat().resolvedOptions().timeZone || "") } }, { merge: true }); } catch(e) {}
};
