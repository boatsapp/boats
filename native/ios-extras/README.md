# BOATS iPhone app: the iPhone-only pieces

The shared Capacitor project (`native/`, `capacitor.config.*`, `native/ios` once `npx cap add ios` runs) comes from
the Android session on branch `native-android`. This folder holds what only the iPhone needs, ready to drop into
`native/ios/App` in Xcode.

| File | Goes in Xcode target | What it does |
|---|---|---|
| `Shared/BoatsShared.swift` | App **and** BoatsWidgets | Workout snapshot stored in the App Group, queued widget taps, "Rest over" alert |
| `Shared/BoatsLiveActivity.swift` | App **and** BoatsWidgets | Lock Screen / Dynamic Island data + start/update/end |
| `Shared/BoatsIntents.swift` | App **and** BoatsWidgets | Buttons: Log set, Next, Previous, Skip rest, +15s |
| `BoatsWidgets/BoatsWidgets.swift` | BoatsWidgets | 3 widgets (Rest timer, Current set, Exercises) + Live Activity look |
| `App/BoatsWidgetPlugin.swift` | App | JS ↔ native: `BoatsWidget.sync / drainActions / clear`, `widgetAction` event |
| `App/BoatsHealthPlugin.swift` | App | Apple Health steps: `BoatsHealth.requestSteps / todaySteps` |
| `App/BoatsViewController.swift` | App | Registers both plugins; audio mixes with Spotify (ambient, no background audio) |
| `config/Info.plist.additions.xml` | App Info.plist | Permission texts, Live Activities, URL scheme `boats://`, export answer |
| `config/*.entitlements` | reference | What Signing & Capabilities should produce |
| `web/native-bridge.js` | end of main script in `index.html` + `preview.html` | Sends the workout to widgets every second (only on change), applies widget taps, haptics, `boats://session` |
| `web/shim-native-signin.js` | `web/shim.js` | Native Apple / Google sign-in → Firebase |
| `web/apply-native-web-changes.py` | run on main (owner OK) | Applies all website changes the app needs: no beta labels in the app, Apple sign-in button, Apple Health step card, bridge, native sign-in. Tested: applies cleanly, syntax OK, screenshots checked |
| `config/PrivacyInfo.app.xcprivacy` / `PrivacyInfo.widgets.xcprivacy` | App / BoatsWidgets, named `PrivacyInfo.xcprivacy` | Apple privacy manifests (match the App Privacy answers) |
| `offline.html` | shared Capacitor web folder | Friendly "You're offline" screen instead of a blank page |
| `APP-STORE.md` | — | Listing text, privacy answers, age rating, review notes, compliance + HIG check, owner-only steps |

**Capacitor config the iPhone build needs** (in the shared `capacitor.config`, coordinate with the Android session):
`appId: 'app.carrytheboats'`, `appName: 'BOATS'`, `server: { url: 'https://carrytheboats.app', errorPath: 'offline.html' }`,
`ios: { limitsNavigationsToAppBoundDomains: true, contentInset: 'never', backgroundColor: '#0E0E0D' }`,
`plugins: { FirebaseAuthentication: { skipNativeAuth: true, providers: ['apple.com', 'google.com'] },
SplashScreen: { backgroundColor: '#0E0E0D' } }`. npm plugins: `@capacitor/app`, `@capacitor/haptics`, `@capacitor/camera`,
`@capacitor/splash-screen`, `@capacitor-firebase/authentication`, `@capacitor-firebase/messaging`.

Minimum iOS: **17.0** for both targets (interactive widget buttons need it; covers ~95% of iPhones in use).

## How the rest timer / current set works
1. The web app builds a snapshot (`{active, id, title, idx, exercises[{name, sets[{w,r,done}]}], rest{until,total}, restDefault, unit}`)
   and calls `BoatsWidget.sync` whenever it changes (checked once a second, cheap).
2. Native stores it in the App Group (`group.app.carrytheboats`), reloads widgets, updates the Live Activity, and
   schedules a "Rest over" local notification for when the rest ends (so it alerts with the app closed; no background audio).
3. Countdown text on widgets / Lock Screen is drawn by iOS itself (`Text(timerInterval:)`), so nothing runs every second.
4. Tapping **Log set** / **Next** / **Skip** on a widget or the Live Activity runs inside the app's process without
   opening it: the snapshot updates instantly, and the tap is queued with its time. When BOATS opens (or right away if
   it is open) the web app applies the queued taps through the normal actions (`A['s-mark']`), with the rest timer
   counted from the moment of the tap. Taps carry the workout id, so they can never land on a different workout.
5. The Live Activity starts at the first rest of a workout, shows the countdown while resting and the set you're on
   (with Log set) between rests, and ends when the workout ends.

## Sign in with Apple + Google inside the app (Firebase)
- Plugin: `@capacitor-firebase/authentication` with `skipNativeAuth: true`, providers `apple.com`, `google.com`.
  The phone shows Apple's/Google's own sheet, the web page signs in to Firebase with the token
  (`web/shim-native-signin.js`). Same Firebase accounts as the website.
- Firebase console (project `boats-40d0f`): Authentication → Sign-in method → **Apple → Enable** (for the app alone no
  Services ID or key is needed; those are only for Apple sign-in on the website later). Project settings → **Add app →
  iOS**, bundle ID `app.carrytheboats` → download `GoogleService-Info.plist` → drag into Xcode's App folder. Its
  `REVERSED_CLIENT_ID` goes into the URL types (see the Info.plist additions).
- Apple: the App ID needs the **Sign in with Apple** capability (Xcode adds it when you tick it).
- Login screen: inside the iPhone app show **Continue with Apple** above Continue with Google, same size (Apple rule).
  `build-web.py` currently says "Apple sign-in is coming soon"; that text changes when this ships.
- Account deletion: Apple users re-confirm with Apple before deleting (handled in the shim patch). Apple also asks
  apps to revoke the Apple token on deletion; Firebase does this when given the authorization code — add before submit.

## Push notifications
- Plugin `@capacitor-firebase/messaging`. Apple side: one **APNs key (.p8)** uploaded to Firebase (Project settings →
  Cloud Messaging → Apple app configuration). The key never goes in git.
- The app saves each phone's push token on the account in Firestore; something on a server has to send the pushes
  (likes, comments, DMs). Options: a Firebase Cloud Function (needs the pay-as-you-go Blaze plan, pennies at this
  size) or a GitHub Action every few minutes like the existing "Post alerts" job. Decide before building the sender.

## Xcode steps (once `native/ios` exists)
1. `cd native && npm install && npx cap sync ios`, then open `native/ios/App/App.xcworkspace`.
2. App target → Signing & Capabilities → Team: Josue Concepcion. Bundle ID `app.carrytheboats`. Add capabilities:
   Push Notifications, Background Modes (Remote notifications), Sign in with Apple, HealthKit, App Groups
   (`group.app.carrytheboats`). Deployment target iOS 17.0.
3. File → New → Target → **Widget Extension**, name `BoatsWidgets`, tick "Include Live Activity", bundle ID
   `app.carrytheboats.widgets`, deployment target 17.0. Delete the generated Swift files, add
   `BoatsWidgets/BoatsWidgets.swift` and the three `Shared/` files (tick both targets for `Shared/`).
   Add the App Groups capability to the widget target too.
4. Add the three `App/` files to the App target. In `Main.storyboard` set the view controller's class to `BoatsViewController`.
5. Merge `config/Info.plist.additions.xml` into the App's Info.plist. Replace the app icon with `brand-kit/app-icon/app-icon-1024.png`.
6. Plug in the iPhone, pick it at the top, press Run.
