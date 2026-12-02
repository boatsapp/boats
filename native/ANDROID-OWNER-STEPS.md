# Android app: what only you (the owner) can do

Everything else is already built. Do these in order. Steps A-C work **today**, before Google verifies you.
Never paste a password or key file into a chat, an email, or GitHub's code. Only into GitHub **Secrets** (below) and your
password manager.

---

## A. Install the test app on an Android phone (5 min, optional but recommended)
1. Open https://github.com/boatsapp/boats/actions/workflows/android.yml on a computer.
2. Click the newest green run → scroll to **Artifacts** → download `boats-android-1.0.N` (a .zip).
3. Unzip. Send `boats-debug-1.0.N.apk` to the Android phone (Google Drive, email to yourself, or USB).
4. On the phone, tap the file → allow "Install unknown apps" for that app when asked → Install.
   Until step B is done, Google sign-in won't work in it yet. That's expected.

   To try the widgets: long-press the home screen → **Widgets** → **BOATS** → drag "BOATS workout" or "BOATS rest timer"
   onto the home screen. (They come alive once the native website update is live, see E.)

## B. Connect the Android app to Firebase (10 min, makes Google sign-in + push work)
1. Go to https://console.firebase.google.com → open project **boats-40d0f**.
2. Click the **gear** (top left) → **Project settings** → **General** tab → scroll to **Your apps** → **Add app** →
   the **Android** icon.
3. Fill in:
   - Android package name: `app.carrytheboats` (exactly)
   - App nickname: `BOATS Android`
   - Debug signing certificate SHA-1: `1F:BB:22:29:9B:47:67:F7:96:E0:5E:EA:57:D0:51:24:95:35:6B:8B`
     (this is the shared **test** key; it can't publish anything)
4. **Register app** → **Download google-services.json** → then click **Next**, **Next**, **Continue to console**
   (skip the code steps, they're already done).
5. Back in **Project settings → General → Your apps → BOATS Android**, click **Add fingerprint** and add the test key's
   SHA-256 too: `FF:8E:D7:0F:1F:4C:CB:A0:E0:AB:AE:9A:AF:94:3C:EF:69:83:3A:B1:68:AB:BD:01:17:4D:E6:23:2B:05:19:A5`
6. Download **google-services.json** again (button on the same card), because it now includes the sign-in settings.
7. Put it in GitHub as a secret:
   - https://github.com/boatsapp/boats/settings/secrets/actions → **New repository secret**
   - Name: `GOOGLE_SERVICES_JSON`
   - Secret: open the downloaded file in TextEdit, select all, copy, paste → **Add secret**.
8. Tell Claude "Firebase is connected". Claude starts a new build; the next test APK has working Google sign-in.

## C. Make your upload key on your Mac (15 min, needed before the first Play upload)
The **upload key** proves future updates come from you. Google keeps the real app-signing key; if you ever lose the
upload key, Google support can reset it, but it's slow. Keep it safe.

1. Install Java (needed for the `keytool` program): go to https://adoptium.net → download **Temurin 21 (LTS)** for macOS →
   open the .pkg → Continue → Install.
2. Open **Terminal** (Cmd+Space, type Terminal). Paste this line and press Enter:
   ```
   cd ~/Desktop && keytool -genkeypair -v -storetype PKCS12 -keystore boats-upload.jks -alias boats-upload -keyalg RSA -keysize 2048 -validity 10000
   ```
3. It asks for a **keystore password**: make a strong one in your password manager first, paste it (you won't see it
   typing), Enter, paste again.
4. Questions: first and last name `Josue Concepcion`; organizational unit: Enter; organization `BOATS`;
   city/state/country (`TN`, `US`); type `yes`.
5. Save in your password manager, in a new item called **"BOATS Android upload key"**:
   - the password
   - alias: `boats-upload`
   - attach the file `boats-upload.jks` from your Desktop (most password managers allow attachments; 1Password and
     Bitwarden do). Also keep one copy on a USB drive or encrypted backup.
6. Make a text copy for GitHub. In Terminal:
   ```
   base64 -i ~/Desktop/boats-upload.jks | pbcopy
   ```
   (it's now on your clipboard)
7. Add 4 GitHub secrets at https://github.com/boatsapp/boats/settings/secrets/actions → **New repository secret**:
   | Name | Value |
   |---|---|
   | `BOATS_UPLOAD_KEYSTORE_BASE64` | paste (Cmd+V) the clipboard from step 6 |
   | `BOATS_UPLOAD_STORE_PASSWORD` | the password |
   | `BOATS_UPLOAD_KEY_PASSWORD` | the **same** password |
   | `BOATS_UPLOAD_KEY_ALIAS` | `boats-upload` |
8. Delete `boats-upload.jks` from the Desktop once it's safely in the password manager + backup.
9. Tell Claude "upload key added". The next build makes a **signed** `.aab` and prints the key's SHA-1, which goes into
   Firebase (same "Add fingerprint" button as B5).

## D. Once Google verifies your Play Console account
1. https://play.google.com/console → **Create app**:
   - App name `BOATS: Workout Tracker` · Default language English (US) · **App** · **Free** ·
     tick both declarations → **Create app**.
2. **Policy and programs → App content**: fill every section from `native/store/google-play/app-content.md`.
3. **Grow users → Store presence → Main store listing**: paste from `native/store/google-play/listing.md`, upload the
   icon, feature graphic and screenshots.
4. **Test and release → Testing → Closed testing** → **Create track** (name it `Crew test`) → **Testers** tab →
   create an email list with your **12+ testers'** Gmail addresses (aim for 15-20 so a few dropouts don't reset you) →
   copy the **opt-in link**.
5. **Create new release** → Play App Signing: choose **"Use Google-generated key"** (recommended) → upload the newest
   `boats-release-1.0.N.aab` from GitHub (step A, but the .aab file) → release name e.g. `1.0.N` → notes:
   `First test build of BOATS for Android.` → **Next → Save → Send for review**.
6. Send testers the opt-in link. Each tester must: open the link on their Android phone's Google account → **Become a
   tester** → install from Play. They must **stay opted in for 14 days in a row**.
7. **Test and release → Setup → App signing**: copy the **App signing key certificate** SHA-1 and SHA-256 → add both in
   Firebase (B5's "Add fingerprint") → download google-services.json again → replace the `GOOGLE_SERVICES_JSON` secret.
   Without this, Google sign-in fails in the Play-installed app. Tell Claude so it can also publish the
   `assetlinks.json` file (lets carrytheboats.app links open the app).
8. After 14 days with 12+ testers: **Apply for production** in the Dashboard (Google asks a few questions about the test;
   Claude will draft answers).

## E. Website update (Claude does it, you approve)
The Android app's extras (Health Connect step goal, Android back button, rest-over alert, push token) live in the
website code and turn on only inside the Android app. They go live together with the iPhone ones when you say
"ship the native web changes". Nothing changes on the website for normal visitors.
