# BOATS iPhone app

The shared Capacitor setup (`native/package.json`, `native/capacitor.config.json`, `native/www/offline.html`) comes from
the Android session (branch `native-android`, merged into `native-ios`). The iPhone project is **`native/ios/App`**,
already wired: nothing to add by hand in Xcode except signing.

## What's in the iPhone project
| File (under `native/ios/App/`) | Target | What it does |
|---|---|---|
| `Shared/BoatsShared.swift` | App + BoatsWidgets | Workout snapshot in the App Group, queued widget taps, "Rest over" alert |
| `Shared/BoatsLiveActivity.swift` | App + BoatsWidgets | Lock Screen / Dynamic Island data + start/update/end |
| `Shared/BoatsIntents.swift` | App + BoatsWidgets | Buttons: Log set, Next, Previous, Skip rest, +15s |
| `BoatsWidgets/BoatsWidgets.swift` | BoatsWidgets | 3 widgets (Rest timer, Current set, Exercises) + Live Activity look |
| `App/BoatsWidgetPlugin.swift` | App | JS ↔ native: `BoatsWidget.sync / drainActions / clear`, `widgetAction` event |
| `App/BoatsViewController.swift` | App | Registers the widget plugin; sounds mix with Spotify (ambient, no background audio) |
| `App/AppDelegate.swift` | App | Starts Firebase; turns Apple's push token into a Firebase token for the push plugin |
| `App/Info.plist` | App | Permission texts, Live Activities, `boats://` links, App-Bound Domains (offline mode), no-encryption answer, portrait |
| `App/App.entitlements`, `BoatsWidgets/BoatsWidgets.entitlements` | | Push, Sign in with Apple, HealthKit, App Group `group.app.carrytheboats` |
| `App/PrivacyInfo.xcprivacy`, `BoatsWidgets/PrivacyInfo.xcprivacy` | | Apple privacy manifests (match the App Privacy answers) |
| `App/Assets.xcassets` | App | App icon (brand-kit 1024, no transparency) and dark launch screen |

Settings: iPhone only (no iPad, so no iPad screenshots or iPad review), iOS 17+ (interactive widgets need it, ~95%
of iPhones), bundle IDs `app.carrytheboats` and `app.carrytheboats.widgets`, version 1.0 (1).

Apple Health steps use the shared plugin `@capgo/capacitor-health` (same as Android). Sign-in plugin is limited to
Google + Apple (`packageTraits` in capacitor.config.json leaves the Facebook SDK out).

## Other files here
| File | What it is |
|---|---|
| `wire-ios.rb` | Re-wires the project if `native/ios` is ever regenerated (`gem install xcodeproj`, `ruby native/ios-extras/wire-ios.rb`) |
| `web/apply-native-web-changes.py` | Website changes the app needs (ships via main, **owner OK only**): no BETA labels in the app, Continue with Apple button, step card (Apple Health / Health Connect), no Android mention or "Download App" in the iPhone app, widget bridge, native sign-in. Tested against the latest main: applies cleanly, syntax OK, screenshots checked |
| `web/native-bridge.js`, `web/shim-native-signin.js` | The pieces the script inserts |
| `config/Info.plist.additions.xml` | Reference copy of what was added to Info.plist, with explanations |
| `APP-STORE.md` | Listing text, privacy answers, age rating, review notes, compliance + design check, owner-only steps |

## How the rest timer / current set works
1. The web app builds a snapshot (`{active, id, title, idx, exercises[{name, sets[{w,r,done}]}], rest{until,total}, restDefault, unit}`)
   and calls `BoatsWidget.sync` whenever it changes (checked once a second, cheap).
2. Native stores it in the App Group, reloads widgets, updates the Live Activity, and schedules a "Rest over" local
   notification for when the rest ends (alerts with the app closed; no background audio).
3. Countdowns on widgets / Lock Screen are drawn by iOS itself (`Text(timerInterval:)`), so nothing runs every second.
4. Tapping **Log set** / **Next** / **Skip** on a widget or the Live Activity runs in the background without opening
   the app: the snapshot updates instantly and the tap is queued with its time. When BOATS opens (or right away if it
   is open) the web app applies the taps through its normal actions, with rest counted from the moment of the tap.
   Taps carry the workout id, so they can never land on a different workout.
5. The Live Activity starts at the first rest of a workout, shows the countdown while resting and the set you're on
   (with Log set) between rests, and ends when the workout ends.

## Sign in with Apple + Google inside the app
- `@capacitor-firebase/authentication` with `skipNativeAuth: true`: the phone shows Apple's / Google's own sheet, and the
  web page signs in to Firebase with the token. Same accounts as the website.
- Needs `GoogleService-Info.plist` (Firebase → add iOS app `app.carrytheboats`) dragged into `native/ios/App/App`, and its
  `REVERSED_CLIENT_ID` added as a second URL scheme in Info.plist (for Google sign-in).
- Firebase → Authentication → Sign-in method → Apple → Enable (no Services ID needed for the app).
- Before submitting: revoke the Apple sign-in when an account is deleted (Apple rule since 2022).

## Push notifications (agreed with the Android session)
- One sender for both phones: **Firebase Cloud Messaging**. On iPhone, `AppDelegate.swift` swaps Apple's token for a
  Firebase token (FirebaseMessaging, added to the App target by `wire-ios.rb`) and hands it to `@capacitor/push-notifications`,
  so the web app gets the same kind of token as on Android. The web app saves it with `boatsSavePushToken(token, 'ios')`
  into `devices/{uid}.ios`.
- Owner: upload the APNs key (.p8) in Firebase → Project settings → Cloud Messaging → Apple app configuration.
- Ask for notification permission after sign-in with a short explanation, never on first launch.

## First run on the owner's Mac
1. `git checkout native-ios && cd native && npm install && npx cap sync ios`
2. Open `native/ios/App/App.xcodeproj` in Xcode (Swift packages download on first open, a few minutes).
3. Click the blue **App** project → target **App** → Signing & Capabilities → Team: *Josue Concepcion*. Do the same for
   target **BoatsWidgets**. Xcode registers the IDs and App Group if they don't exist yet.
4. Drag in `GoogleService-Info.plist` (step above).
5. Plug in the iPhone (trust the Mac; turn on Developer Mode in iPhone Settings → Privacy & Security), pick it at the
   top, press **Run** (▶).
6. Try: sign in, start a workout, log a set, lock the phone (rest timer on the Lock Screen), add the BOATS widgets.
