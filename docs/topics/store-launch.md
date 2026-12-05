# Store launch (Apple + Google)

Full compliance details: `STORE-COMPLIANCE.md`. Native-only features: `NATIVE-APP-TODO.md`.

## Rules (owner)
- Publishing as an **individual**: legal name Josue Concepcion, Tennessee. No LLC.
- **Don't start the native app until the owner says "go".**
- Legal pages (live): carrytheboats.app/terms, /privacy, /delete-account. Operator: Josue Concepcion. Updated Dec 1, 2026.

## Status (Dec 2, 2026)
- **Dec 5:** Closed test 1.0.28 in Google review (12h+). Apple enrollment still pending (~3 days). Google sign-in in the
  Play-installed app still fails with **error 10** after all SHA-1 checks matched. Next try: add the Play Console
  **Post-quantum cryptography key** SHA-1/SHA-256 (App integrity → Play app signing) to Firebase, then refresh the
  GOOGLE_SERVICES_JSON secret and rebuild. Android has Google sign-in only (no email login), so testers are blocked until fixed.
  Tester page (claude.ai artifact, private until owner shares): https://claude.ai/artifact/HbHQkNk3XhrNVXmWp3W3Mx
  Owner has 15 testers lined up (Instagram group chat); their Gmails go into the "Crew Testers" list.
- Apple Developer Program: owner enrolled and paid (Individual, $99/yr).
- Google Play Console: owner signed up; **identity verification failed** ("can't verify it's you"), retrying Dec 3.
  Likely fixes: payments profile name/address must match the ID exactly (middle name, accents); clear photo; proof of
  address if asked; never open a second account; Play Console Help → Contact support if it fails again.
- **Dec 3, Gmail question (owner):** the BOATS Gmail still fails Google's "make sure it's you" check. Since no Play developer
  account exists yet (nothing paid), using another Gmail is fine: pick an **established** Gmail with a phone number and
  2-Step Verification (a brand-new Gmail tends to hit the same check), make the Play developer account there once, then
  add the BOATS Gmail as an Admin user. Developer name / contact email on the listing are separate and changeable. Apple:
  "can't upload files" = documents already submitted; wait for Apple's email, don't re-enroll.
- **Dec 3 (later):** owner found an earlier Google developer email on their **personal** Gmail (no info submitted on either).
  Plan: use the personal Gmail for Google Play (finish that account if it exists, else create it there as Personal), stop
  trying the BOATS Gmail, add BOATS Gmail as Admin later. If it was only a g.dev / Google Developer Program profile, it's unrelated.
  Owner had only gotten the welcome email; now at Individual vs Organization. Advice: keep the old personal Gmail
  (trusted, private, apps can be transferred later), choose **Individual/Personal**, developer name BOATS.
- **Google Play setup (Dec 3, owner):** Personal account on the personal Gmail, developer name BOATS, public contact
  email = BOATS Gmail, website carrytheboats.app, money: in-app purchases + subscriptions (no ads, not paid), app types:
  none. Other Play login disclosed (the blocked BOATS Gmail attempt). **ID documents uploaded, waiting on Google.**
  To do: trader status = **Not a trader** for now (switch to Trader before Gold/purchases, ideally with LLC or PO box
  address); Android device check = sign in to the Play Console app on a borrowed Android phone, then remove the account;
  phone number unlocks after ID approval.
- **Final store art (Dec 3, high quality):** Google: `native-android` → `native/store/google-play/` (8 screenshots
  1440x2560 captioned + plain, banner "Lift with your crew / See who's live / Share your stats / Copy your friends'
  splits", icon, listing.md). Apple: `native-ios` → `native/store/app-store/` (10 screenshots 1290x2796 with iPhone
  status bar, captioned + plain, listing.md with subtitle/keywords/promo text). Card shot + chest icon only after PERKS_LAUNCH.
- **Store listing ready (Dec 3):** on branch `native-android`, `native/store/google-play/`: listing.md (name, short + full
  description updated for Train/Explore), play-icon-512, new feature graphic (wordmark + 2 app screens), 7 screenshots
  1080x1920 in `screenshots/plain` (realistic) and `screenshots/captioned`. Owner to pick plain vs captioned.
- Compliance pack written: privacy label + data safety answers, age rating 13+/Teen, review notes, checklist.

- **Dec 4 (v304, iPhone session): Android extras script is LIVE on main** (back button, rest-alert settings, push token
  -> devices/{uid}, devices rule). Do not run it again. v304 also added a 5-minute GitHub job (`tools/push-sender.mjs`,
  `.github/workflows/push.yml`) that sends pushes via FCM. My Firebase Cloud Functions (`web/functions`, instant, batching,
  quiet hours, per-category switches) **went LIVE Dec 4** (owner: "instant"; Blaze plan + deploy-account roles done);
  push.yml (5-minute job) removed in the same change. Deploys via `.github/workflows/push-functions.yml` when web/functions changes.
- Play Console: "Create app" is blocked until the owner verifies a phone number (doable now) and access to an Android
  device (needs the phone; Play Console app on it). Waiting for the owner's Android phone + testers.
- **Dec 5 sign-in debugging (Play-installed internal build):** Credential Manager -> "[16] Account reauth failed"; switched
  Android to classic Google sign-in (live in web/shim.js, useCredentialManager:false on Android) -> error **10**.
  Verified: Play signing SHA-1 E6:11...8:93:4F in Firebase + Google Cloud Android OAuth client (app.carrytheboats);
  default_web_client_id in the APK = 355163071345-q7952b8u34... (Web application client, exists); consent screen In production;
  google-services.json has Android clients d844 (upload) + e611 (Play). Likely Google propagation delay. If still 10 on
  Dec 6: owner creates a fresh Android OAuth client by hand; then restore the plain error message in shim.js.
- **Dec 5: everything sent to Google for review**: closed test "Alpha" (release "Crew first Test", 1.0.28, United States,
  tester list "Crew Testers", feedback boatsapplication@gmail.com), store listing (8 phone shots, icon, banner), content
  rating (All other apps; UGC yes; purchases yes, no chance-based), target 13+, data safety (incl. purchase history,
  approximate location = typed town, other info = sex), health apps (activity + weight), Health Connect (steps, heart rate,
  active calories), reviewer Google account in App access. Managed publishing OFF (testers get it as soon as approved).
  Next: owner adds testers to "Crew Testers" (no re-review), sends join link; 12+ must stay 14 days; Play Billing before launch.
- **Dec 5: Play Console app created** (BOATS: Workout Tracker, app.carrytheboats, Free, Play App Signing = Google key).
  Internal testing release 1.0.27 published (owner only). Play app-signing SHA-1/256 added to Firebase,
  GOOGLE_SERVICES_JSON updated; build 1.0.28 (run 47471182651) has the final Firebase file -> upload as next internal release.
  Next: setup forms (app content, listing) -> closed test with 15-20 Android testers (12 must stay 14 days).
- **Dec 3: owner's Google Play account is approved/verified.** Dec 4: Firebase Android app added (test SHA-1/256),
  `GOOGLE_SERVICES_JSON` + 4 upload-key secrets set; first **signed** .aab built (run 47235184850, v1.0.23).
  Upload key SHA-1 `D8:44:D2:65:2B:74:52:B5:22:C1:64:94:87:AD:42:F8:71:EA:AC:99`, SHA-256
  `B7:D9:EC:75:44:DB:01:30:2F:08:2D:BD:CB:3B:D6:14:B6:E9:33:89:D3:9E:AF:E5:39:71:88:68:47:C6:6E:92` (add both in Firebase).
  CI now routes Maven Central through Google's mirror (Central returned 429 to GitHub runners).

## Android app (branch `native-android`, Dec 2, 2026)
- **Built and working in GitHub Actions** (first build green): Capacitor 8 shell loading carrytheboats.app, BOATS icon
  (adaptive/round/monochrome), black launch screen with the wordmark, offline page. Test APK + Play bundle (.aab) come out
  of every build (Actions → "Android app" → Artifacts). Details: `native/README.md`.
- Permissions checked in the built app: camera, microphone (voice messages), notifications, vibration, Health Connect
  **steps only**, exact alarm (rest-over alert). No photo-library permission (Photo Picker), no ad ID.
- Website side for Android (`native/android-extras/web/`): Android back
  button (closes pop-ups/sheets, steps back, never quits by surprise), rest-over notification when backgrounded,
  notification permission asked once at the first workout, push token saved to `devices/{uid}` (+ Firestore rule,
  + removed on account deletion). The Health Connect step card + Settings toggle come from the iPhone web script (shared plugin, works on both).
  Runs after the iPhone web script; both tested together on a copy of main (syntax OK,
  Android mode smoke test OK). **Not live**: ships with the iPhone web changes when the owner says so.
- Widgets + lock-screen rest timer (Android), owner's final picks (Dec 2): **Radar look everywhere** (not Compass).
  Small (current set + Rest), medium (big Log, ‹ ›), large (reps − / +, Log), compact rest timer; green Rest countdown +
  progress line on all (owner, Dec 3: green on both apps); lock-screen "Rest" countdown with the BOATS icon, +15s / Skip. Same JS interface as iPhone (incl. reps).
  iPhone switched to Radar too (native-ios 95a8517).
- Notifications (owner, Dec 3, both apps): **rest-over alert outside the app** is native on Android (BoatsRestAlert:
  exact alarm → notification "Rest over" + sound if Sound on + strong vibration if Vibrate on + flashlight blinks twice if
  "Flash when rest ends" on; skipped while BOATS is on screen; no foreground service). Build green. Workout reminders =
  local notifications (iPhone patch v278, works on Android). Still to do: weigh-in reminder (shared web code) and social
  pushes (likes batched, comments/replies, mentions, hypes, follows, DMs; per-category toggles, quiet hours) which need a
  sender. **Owner picked Firebase (Dec 3).** Built on native-android: `web/functions` (4 functions: likes batched 30 min,
  comments/replies/mentions, follows, DMs + hypes; per-category switches + quiet hours in devices/{uid}.prefs; tested with
  fake data) + `.github/workflows/push-functions.yml` (deploys on main, separate from the site). Owner steps in
  `web/functions/README.md` (Blaze plan, service-account roles, APNs key). Settings screen for the switches: still to add.
- **v271 live (Dec 2):** the shared native website patch (native Google sign-in, step card for Health Connect, widget
  bridge, haptics, no Download App) is on main. Still waiting for the owner's OK: the Android extras script
  (`native/android-extras/web/apply-android-web-changes.py`: back button, rest-over alert, push token + `devices` rule).
  Tested: it applies cleanly on v271 and v278. v278 (iPhone session) adds workout reminders as local notifications
  (ids 7101-7107, fine on Android; inexact on Android 14+ unless exact alarms are allowed). Health Connect stays steps-only
  (weight/workout writes are iPhone-only for now; adding them on Android needs new permissions + Play form update).
- Store paperwork ready: `native/store/google-play/listing.md`, `app-content.md` (Data safety, Health Connect declaration,
  content rating, target audience, permissions), `screenshots-plan.md`, graphics (512 icon, 1024×500 feature graphic).
- Owner's click-by-click list: `native/ANDROID-OWNER-STEPS.md` (Firebase Android app + SHA-1, upload key on the Mac,
  GitHub secrets, Play Console, closed test).
- Privacy policy: needs one line for push tokens (draft in Next). Data safety now also lists voice recordings (DM voice
  messages exist on the website already) and device IDs (push token).

## Open questions for the owner
- **GO for the native apps on Dec 3, 2026** (owner): finish Google + Apple verifications in the morning, then build
  Android first, then iPhone. Owner **has a Mac** (build/test iOS locally with Xcode).
- Stories: **not at launch**; ship once BOATS has ~3,000 active users (owner, Dec 2).
- App icon: **LOCKED** (owner, Dec 2): bigger white BOATS wordmark on black. Master files in `brand-kit/app-icon/`
  (`app-icon-1024.png` for both stores, `app-icon-maskable-1024.png` for Android round masks). Live on the web app too. Name under the icon: **BOATS**. Store name on both stores:
  **BOATS: Workout Tracker** (owner, Dec 2), subtitle suggestion "Lift with your crew".

## Permanent choices (can't change after first upload)
- App ID, same on both stores: **`app.carrytheboats`** (owner confirmed Dec 2, 2026). Final.
- **Free on both stores** (owner confirmed Dec 2, 2026). Paid options (Gold, packs) come later as in-app purchases /
  subscriptions. Google Play can never switch to a paid download once published.
- Android upload key + Play App Signing: keep the keystore + passwords in the owner's password manager, never in git.
- In-app purchase / subscription product IDs (for Gold later): permanent, can't be reused.
- Apple SKU (internal), widget App Group ID (`group.app.carrytheboats`).
- Hard to change: the Google account / Apple ID that owns each developer account; Google Personal account type;
  Apple seller name = legal name; keep carrytheboats.app on auto-renew (Cloudflare Registrar, BOATS Gmail's Cloudflare account,
  bought 2026-11-21, auto-renew was OFF, expires ~2027-11-21; owner turning auto-renew ON Dec 2; reminder still set for Dec 3 to double-check); Firebase project `boats-40d0f`.

## What changes need after launch (owner asked, Dec 2)
- Instant, no review (native shell loads the live site): all screens, features, photos, in-app logo, text, Stories,
  cards, doubloons, overlay shop (earned only).
- Store update (1-2 day review, not locked): home-screen icon, launch screen, name under the icon, new native features
  or permissions (widgets, Health, etc.).
- Listing: Google editable anytime; Apple screenshots/description change with the next version (promo text anytime).
- Keep in sync: privacy label / data safety if new data is collected; anything sold for money must use in-app purchase.

## Decided Dec 2, 2026
- Push notifications: **Firebase Cloud Messaging on both platforms** (owner). Owner uploads the APNs .p8 key to Firebase later.
- Website patch for the native apps (native/ios-extras/web/apply-native-web-changes.py on native-ios): waiting on owner OK.

## Plan agreed
Native shell loads the live site (web features keep shipping without review). Build order: Android shell into closed
test first → haptics, push, camera/photos, Sign in with Apple → Apple Health / Health Connect → widgets → iOS submit.

## Next
- **Dec 5 (top):** fix error 10 (post-quantum key fingerprints), then restore the plain sign-in error text in `web/shim.js`
  (live push, owner OK). Add testers' Gmails, send join link after review passes. Play Billing for gold after launch prep.
- **Owner (Android, can do now):** steps A-C in `native/ANDROID-OWNER-STEPS.md`: install the test APK, add the Firebase
  Android app (test SHA-1 `1F:BB:22:29:9B:47:67:F7:96:E0:5E:EA:57:D0:51:24:95:35:6B:8B`) and the `GOOGLE_SERVICES_JSON`
  secret, create the upload key on the Mac + 4 GitHub secrets. After Google verification: step D (Play Console, closed test).
- Owner: collect 15-20 Android testers' Gmail addresses (12 must stay opted in 14 days in a row).
- Claude (Android): after the Firebase secret, rebuild and confirm Google sign-in in the test APK; after the upload key,
  confirm a signed .aab and add the upload SHA-1 to the owner's list; push sending job (Cloud Function or Action
  reading `devices/{uid}`); `/.well-known/assetlinks.json` once the Play app-signing SHA-256 exists; screenshots.
- Privacy policy line to add (owner OK, ships via main): under "Information collected automatically": "Device
  notification token: if you allow notifications in the BOATS phone app, we store a token from Google/Apple that lets us
  send them to your device. It is deleted when you delete your account." And in section 3: "Steps read from Health
  Connect or Apple Health are shown on your phone and are not uploaded to our servers."
- Owner: finish Google verification; collect 15-20 Android testers' Gmail addresses (Google needs 12 testers opted in
  for 14 days in a row before production access).
- On "go": Capacitor wrapper for iOS + Android (Android first so the 14-day test runs during Apple review),
  Sign in with Apple, push, camera/photos/mic/HealthKit/Health Connect permissions, widgets (rest timer, current set,
  next/previous exercise, Lock Screen / Dynamic Island).
- Store listing copy, screenshots (6.7" iPhone, Android phone), 1024×500 Play feature graphic, demo reviewer account.
