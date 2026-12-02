// ===== Native sign-in for web/shim.js (Sign in with Apple + Google inside the iPhone/Android app) =====
// Why: inside the app, the website's pop-up sign-in doesn't work (Google blocks sign-in inside app web
// views, and Apple's pop-up can't open). The app shows Apple's / Google's own native sign-in sheet
// instead (plugin @capacitor-firebase/authentication with skipNativeAuth: true), hands the token to this
// page, and the page signs in to Firebase with it. Same Firebase account either way, so a person who
// signed in with Google on the website sees the same data in the app.
//
// How to apply (when the native app is ready to test; this touches the live site so it ships via main):
//   1. In web/shim.js add `reauthenticateWithCredential` to the "firebase/auth" import list.
//   2. Paste the block below right ABOVE the line `// ---- sign-in ----`.
//   3. In window.boatsSignIn, make the first line:   if(nativeAuth()) return nativeSignIn(kind);
//   4. In window.boatsDeleteAccount's catch for "auth/requires-recent-login", use
//        nativeAuth() ? await reauthenticateWithCredential(u, await nativeCredential(appleUser ? "apple" : "google"))
//                     : await reauthenticateWithPopup(u, p);
//   On the website nativeAuth() is null, so nothing changes there.

const nativeAuth = () => {
  const C = window.Capacitor;
  return C && C.isNativePlatform && C.isNativePlatform() && C.Plugins && C.Plugins.FirebaseAuthentication || null;
};
const nativeCredential = async kind => {
  const N = nativeAuth();
  if(kind === "apple"){
    // The plugin creates the nonce for us and returns the raw value Firebase needs to check it.
    const r = await N.signInWithApple({ skipNativeAuth: true });
    return new OAuthProvider("apple.com").credential({ idToken: r.credential.idToken, rawNonce: r.credential.nonce });
  }
  const r = await N.signInWithGoogle({ skipNativeAuth: true });
  return GoogleAuthProvider.credential(r.credential.idToken);
};
const nativeSignIn = async kind => {
  try { await signInWithCredential(auth, await nativeCredential(kind)); location.reload(); }
  catch(e){
    const m = String((e && (e.code || e.message)) || "");
    if(/cancel|1001|12501/i.test(m)) return;          // person closed the sheet (Apple 1001, Google 12501)
    if(e && e.code === "auth/account-exists-with-different-credential")
      return window.toast && window.toast("This email already uses another sign-in. Try the other button.");
    window.toast && window.toast("Sign-in failed. Try again.");
  }
};
