# Store launch (Apple + Google)

Full compliance details: `STORE-COMPLIANCE.md`. Native-only features: `NATIVE-APP-TODO.md`.

## Rules (owner)
- Publishing as an **individual**: legal name Josue Concepcion, Tennessee. No LLC.
- **Don't start the native app until the owner says "go".**
- Legal pages (live): carrytheboats.app/terms, /privacy, /delete-account. Operator: Josue Concepcion. Updated Dec 1, 2026.

## Status (Dec 2, 2026)
- Apple Developer Program: owner enrolled and paid (Individual, $99/yr).
- Google Play Console (corrected Dec 2): owner has **not paid the $25 / no developer account yet**; Google blocks the BOATS Gmail with a "make sure it's really you" security check. Owner filed the Play support form (new developer → creating a developer account). Fix plan: BOATS Gmail in its own browser profile, recovery phone + 2-Step Verification, retry daily. (Superseded Dec 3: another established Gmail is OK, see below.) Old note: ("can't verify it's you"), retrying Dec 3.
  Likely fixes: payments profile name/address must match the ID exactly (middle name, accents); clear photo; proof of
  address if asked; never open a second account; Play Console Help → Contact support if it fails again.
- **Dec 3, Gmail question (owner):** the BOATS Gmail still fails Google's "make sure it's you" check. Since no Play developer
  account exists yet (nothing paid), using another Gmail is fine: pick an **established** Gmail with a phone number and
  2-Step Verification (a brand-new Gmail tends to hit the same check), make the Play developer account there once, then
  add the BOATS Gmail as an Admin user. Developer name / contact email on the listing are separate and changeable. Apple:
  "can't upload files" = documents already submitted; wait for Apple's email, don't re-enroll.
- Compliance pack written: privacy label + data safety answers, age rating 13+/Teen, review notes, checklist.

## iPhone app (branch `native-ios`, started Dec 2, 2026)
- Owner said **go** (Dec 2). Android session builds the shared Capacitor base in `native/` on `native-android`; iPhone
  work starts from it once pushed (not pushed yet on Dec 2).
- Done (Dec 2), in `native/ios-extras/` (see its README): widgets (Rest timer, Current set with Log set button,
  Exercises with next/previous), Lock Screen + Dynamic Island Live Activity (countdown, +15s, Skip, Log set),
  web↔app bridge (tested in a browser with a fake phone shell: widget taps log the right set and time the rest
  from the tap), Apple Health steps plugin, permission texts, entitlements, native Apple/Google sign-in plan + shim patch.
  Minimum iOS 17. Swift not compiled yet (needs the owner's Mac).
- Sign-in inside the app: native Apple/Google sheets via `@capacitor-firebase/authentication` (skipNativeAuth) →
  Firebase `signInWithCredential`. Website pop-ups don't work inside app web views.
- Push sender needs a decision: Firebase Cloud Function (Blaze plan) or a GitHub Action every few minutes.
- Done (Dec 2, part 2, owner: "do everything you can without verification, make sure it's compliant"):
  full compliance + HIG check and App Store pack in `native/ios-extras/APP-STORE.md` (listing text, keywords, privacy
  answers incl. push token = Device ID, age rating 13+, review notes, owner-only steps). Privacy manifests for app +
  widgets, offline screen, App-Bound Domains so offline workout logging works in the app. Website patch script
  `native/ios-extras/web/apply-native-web-changes.py` (tested in a copy, not shipped): removes BETA labels in the app
  (Apple 2.2), real Continue with Apple button on top (4.8), Apple Health step card (2.5.1), hides Android mention and
  "Download App to Phone" in the app. Ships to the website only with owner OK.
- Done (Dec 2, part 3): merged the Android base (Capacitor 8) into `native-ios`, generated the real iPhone project
  `native/ios/App` and wired everything in (widget extension target, Live Activity, permissions, entitlements, privacy
  manifests, icon, dark launch screen, iPhone-only, iOS 17+). Health uses the shared @capgo/capacitor-health plugin; step
  card works on Android too. Sign-in plugin trimmed to Google + Apple (no Facebook SDK). Project checked for structure on
  Linux; it has not been compiled yet (needs Xcode).
- Push (agreed with Android, Dec 2): one sender through Firebase Cloud Messaging for both phones. iPhone gets a Firebase
  token via FirebaseMessaging in AppDelegate; tokens saved in `devices/{uid}` = {android, ios}. Still open: where the
  sender runs (Cloud Function on Blaze vs GitHub Action).
- **Shipped Dec 2:** v270 (no "beta" anywhere on the site, owner asked) and v271 (iPhone web patch: Apple sign-in in the
  app, native Google sign-in, step card, widget bridge, haptics; inactive on the website). Android's web script is next.
- iPhone build check on GitHub's Macs: `.github/workflows/ios.yml` (simulator, unsigned) on every native-ios push.
  **First successful build Dec 2** (Xcode 26.3): app + widgets compile, BoatsWidgets.appex is embedded, one harmless
  Firebase deprecation warning. GitHub's arm Macs were out of capacity; the Intel runner did the build.
- **v305 (Dec 4):** "Sign in with email" link (test accounts) + Firebase Email/Password turned on (one-time job
  `.github/workflows/auth-email-setup.yml`). Apple reviewer account review@carrytheboats.app created (password with the
  owner only). Owner decision: **leave the EU off at launch** (paid options planned; no DSA trader listing yet).
- **v304 (Dec 4):** push notifications live end to end on the server side: apps save FCM tokens to devices/{uid}
  (Android session's script, shipped together), `tools/push-sender.mjs` + `.github/workflows/push.yml` (every 5 min)
  sends follower / like / comment / message pushes, skips blocks, max 3 per person per run, removes dead tokens. iPhone
  pushes need the paid team + APNs key in Firebase. Sign in with Apple is confirmed then revoked on account deletion
  (needs the Sign in with Apple key in Firebase after enrollment). Privacy policy updated (Health specifics, push,
  Sign in with Apple). Reviewer notes rewritten in native/ios-extras/APP-STORE.md §4.
- **Dec 3 (owner list):** rest-over alert now only fires while BOATS is in the background, with a loud BOATS ding
  (`boats-rest.wav`), the exercise you last logged and rotating lines ("Stop scrolling, start lifting."); no pop-ups in
  the app. Cardio stopwatch + Start/Pause in all widgets and the Live Activity; radar sweep steps every 5 s. v282: rest
  remembers the logged exercise, auto-slide to the next exercise after its last set, audio wakes on tap/return, radar-ping
  flash, 3 hard buzzes. v283: Save / Share to story = full 9:16 story again; share post story "I just carried the boats
  today". Not possible on iPhone: flashlight or custom vibration while in the background, detecting the app in use,
  sound with the ringer switch on silent. Open: card "jolt" on swipe (need a screen recording), last-workout numbers spot.
- **Widgets round 2 built (Dec 2, owner picks):** Current set (small + medium: ‹ › arrows, big Log), Workout (large:
  −/+ reps + Log, Next/Then), Rest timer on every widget, "Log" buttons, Lock Screen Live Activity with the BOATS logo,
  Dynamic Island boat + timer (compact) / ring (minimal). Dropped: Rest-only small, Exercises medium, Lock Screen
  accessory widgets. Style: **Radar** (green #3FD39A, radar rings + sweep; owner switched from Compass); all six styles (classic, night, waves, boatLine, radar, compass)
  stay in code; switch with `BoatsStyle.current` in BoatsWidgets.swift. v279 applies widget reps. Widgets still need the
  paid team (App Group) to show live data.
- **v278 (Dec 2, owner's native checklist), apps only:** Apple Health one sheet (read steps + body weight, write
  workouts + active calories; Swift BoatsHealth plugin), weight syncs into weigh-ins, finished workouts saved to Health;
  heavier rest-end vibration; workout reminders = weekly local notifications (ids 7101-7107) with Turn off; iPhone asks
  notification permission at the first rest. Widget picker page for the owner: claude.ai/artifact/EXN446tfnATnhtHFVvbbTa
  (12 pieces; owner picks later). Widgets + push need the paid team (App Group / aps).
- **Google sign-in works in the iPhone test app (Dec 2).** Firebase iOS apps registered by the "iPhone Firebase config"
  GitHub job: app.carrytheboats (plist committed) and app.carrytheboats.dev (Mac test copy only). Also fixed: the
  Capacitor 8 SceneDelegate ignored the storyboard, so BoatsViewController (widget plugin, audio, full screen) never
  loaded; and v275 removed the solid strip under the clock on the sign-in screen.
- **First run on the owner's iPhone 15 Pro Max (Dec 2)** with the free Personal Team (paid team not verified yet):
  the Mac copy only (~/Desktop/boats, NOT committed) uses test IDs `app.carrytheboats.dev` / `.dev.widgets`, team
  X57XS2RAVG, and `App.dev.entitlements` / `BoatsWidgets.dev.entitlements` (HealthKit only; no push, Sign in with Apple,
  App Groups). Backup: native/ios/App/project.pbxproj.before-personal-team. The real ID `app.carrytheboats` was never
  used on the free team. **When Apple verifies the account:** on the Mac run `git checkout -- native/ios/App/App.xcodeproj`
  and delete the two .dev.entitlements files, pick the paid team in Xcode, run again, delete the old ".dev" BOATS from the
  phone (free-team installs expire after 7 days anyway).
- Owner's Mac (Dec 2): MacBook Pro M2 Pro on macOS 13.5 → updating to macOS 27.2.1, then Xcode. Claude put the project in
  ~/Desktop/boats (native-ios), Node 22 in ~/.boats-tools, ran npm ci + cap sync. Next: build + run on the iPhone.
- Website changes for the apps ship in this order (owner OK needed, it's main): first
  `native/ios-extras/web/apply-native-web-changes.py`, then `native/android-extras/web/apply-android-web-changes.py`
  (Android bridge, push token saving for both phones, devices/{uid} rule). Push permission is asked at the first
  workout, never at launch.
- Owner decisions open: reviewer demo account (recommend one email/password account just for Apple), push sender,
  confirm no tracking-prompt text until ads exist.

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
- **Dec 3, flashlight (v285, needs the same rebuild):** `torchAvailable` / `torchBlink` added to BoatsWidgetPlugin.swift
  (AVFoundation torch, no iPhone permission; BOATS asks with its own pop-up when "Flashlight when rest ends" is turned on).
  Only works while BOATS is open; outside the app = iPhone's LED Flash for Alerts.
- **Dec 3 (latest), radar v3 (needs a rebuild):** owner didn't like v2 (layered rings) and wants the plain green line
  from the widget picker page (rings + line with a 70° fading glow). Smooth spinning isn't possible in widgets, so
  the line steps once per second during rest (timeline entries every 1 s, one turn per 12 s, like a second hand).
  Live Activity shows the line still (no timeline there). v2 code removed. Earlier note kept below for history.
- **Dec 3 (later), radar sweep v2 (needs a rebuild):** owner: the timer ring "fills in like an Activity ring", wants the
  sweeping arm from the example page. New `RadarSweep`: concentric timer rings = a wedge; each turn is a bright wedge
  plus 3 later-starting copies in the background colour that wipe it out just behind the edge = arm + fading tail.
  Home Screen: one turn every 4 s (next turns drawn from each 5 s timeline entry); Live Activity: one slow turn per
  rest. Not compiled here (no Swift on Linux). If it fails to build or looks wrong, the old ring is commit 6b054c2.
- **Dec 3, iPhone widgets (needs a rebuild on the Mac: pull native-ios, Run in Xcode):** radar sweep is a timer ring that
  travels once around the radar during each rest, moving by itself (Home Screen + Live Activity). `_clockHandRotationEffect`
  is private and FAILED the build (don't retry it). Owner to confirm the look from a screenshot; "Rest over" alert is scheduled 3.5 s early (was 2.5 s; owner still heard it 3-4 s late, Dec 3) to cancel out iPhone's delivery delay (owner heard
  3-4 s late). If it now rings early, lower the 3.5 in `BoatsAlerts.syncRest`. Website v284 stopped the in-app
  double chime/flash on return and the stopwatch "Goal" line (no rebuild needed for those).
- **iPhone, owner (Dec 3):** install Xcode; register App ID `app.carrytheboats` with capabilities Push Notifications,
  Sign in with Apple, HealthKit, App Groups; register App Group `group.app.carrytheboats`; create the App Store Connect
  record (name BOATS: Workout Tracker, SKU boats-ios-001); create an **APNs key (.p8)** (Keys → +, tick Apple Push
  Notifications service) and save it in the password manager, never in git; Firebase console: enable Apple sign-in,
  add an iOS app `app.carrytheboats`, download GoogleService-Info.plist.
- **iPhone, Claude:** walk the owner through the first run on their iPhone (`native/ios-extras/README.md`, "First run"),
  fix any compile errors. Then: ship the bridge +
  native sign-in to the website (needs owner OK, it touches main), push token saving + sender, Apple token revoke on
  account deletion, TestFlight (owner's Mac, or a GitHub macOS workflow with an App Store Connect API key).
- Owner: finish Google verification; collect 15-20 Android testers' Gmail addresses (Google needs 12 testers opted in
  for 14 days in a row before production access).
- On "go": Capacitor wrapper for iOS + Android (Android first so the 14-day test runs during Apple review),
  Sign in with Apple, push, camera/photos/mic/HealthKit/Health Connect permissions, widgets (rest timer, current set,
  next/previous exercise, Lock Screen / Dynamic Island).
- Store listing copy, screenshots (6.7" iPhone, Android phone), 1024×500 Play feature graphic, demo reviewer account.
