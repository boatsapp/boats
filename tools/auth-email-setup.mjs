// One-time setup: turn on Firebase Email/Password sign-in (used only by the Apple App Review demo account).
// Run from .github/workflows/auth-email-setup.yml. Logs show status only.
import { initializeApp, applicationDefault } from "firebase-admin/app";
const app = initializeApp({ credential: applicationDefault(), projectId: "boats-40d0f" });
const { access_token } = await app.options.credential.getAccessToken();
const url = "https://identitytoolkit.googleapis.com/admin/v2/projects/boats-40d0f/config?updateMask=signIn.email.enabled,signIn.email.passwordRequired";
const r = await fetch(url, { method: "PATCH", headers: { Authorization: "Bearer " + access_token, "Content-Type": "application/json", "x-goog-user-project": "boats-40d0f" },
  body: JSON.stringify({ signIn: { email: { enabled: true, passwordRequired: true } } }) });
const j = await r.json().catch(() => ({}));
console.log("Email/Password sign-in:", r.ok ? "ON" : "FAILED " + r.status + " " + ((j.error && j.error.message) || ""));
if(!r.ok) process.exit(1);
