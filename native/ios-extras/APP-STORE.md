# BOATS on the App Store: listing, privacy, review notes, compliance check

Prepared Dec 2, 2026 for the first iPhone build. Builds on `STORE-COMPLIANCE.md` (still valid); this file adds what
the native app changes. Everything here can be pasted into App Store Connect once the account is verified.

## 1. Listing text (copy-paste)

| Field | Text | Limit |
|---|---|---|
| Name | BOATS: Workout Tracker | 22/30 |
| Subtitle | Lift with your crew | 19/30 |
| Primary category | Health & Fitness | |
| Secondary category | Social Networking | |
| Keywords | `gym,lifting,weightlifting,strength,log,planner,split,sets,reps,rest timer,friends,streak,progress` | 97/100 |
| Support URL | https://carrytheboats.app/terms#contact | |
| Marketing URL | https://carrytheboats.app | |
| Privacy Policy URL | https://carrytheboats.app/privacy | |
| Copyright | © 2026 Josue Concepcion | |
| Price | Free | |
| Availability | All countries **except the 27 EU countries** (owner, Dec 4: BOATS has paid options planned, so no EU "trader" listing for now). Add the EU later together with trader details. | |

Keyword rules followed: no words already in the name ("BOATS", "workout", "tracker" are indexed from it), no
competitor names, commas without spaces.

**Promotional text** (can change any time without review, 170 max):
> Plan your week, log every set, and see your crew's workouts. Rest timer on your Lock Screen, Apple Health steps, and widgets that log a set with one tap.

**Description** (4000 max):
> BOATS is a lifting tracker you use with your friends. Because who else is going to carry them.
>
> PLAN YOUR WEEK
> Pick a split (push, pull, legs, full body or your own), add exercises once, and BOATS has today's workout ready every time you open it.
>
> LOG FAST
> Every exercise shows your last weight and reps. Tap a set when it's done and the rest timer starts on its own. Weights go up when you hit the top of your rep range.
>
> REST TIMER ON YOUR LOCK SCREEN
> Your rest countdown shows on the Lock Screen and in the Dynamic Island, with buttons to add time or skip. When rest is over you get an alert, even with the app closed, and BOATS sounds never pause your music.
>
> WIDGETS
> Put your workout on the Home Screen: a rest timer, the set you're on with a Log set button, and your exercise list with next and previous.
>
> APPLE HEALTH STEPS
> Connect Apple Health to see today's steps next to your workout and set a daily step goal. BOATS only reads your step count, and it is never used for advertising.
>
> YOUR CREW
> Follow friends, see their workouts in your feed, hype them up, comment and message. Keep your streak alive and climb the leaderboards in your town and state.
>
> PROGRESS
> Charts for every lift, personal records, body weight over time and a full history of every workout.
>
> PRIVATE WHEN YOU WANT
> Choose what's public. Hide any workout. Block or report anyone. Delete your account any time in Settings.
>
> BOATS is free.

Rules checked: no "beta", no mention of other phone platforms, no prices, HealthKit named as "Apple Health" (Apple 2.5.1
wants the Health integration stated in the marketing text), no claims of medical benefit.

**Screenshots** (6.9" iPhone, 1320×2868, up to 10): 1 Today (plan + steps card), 2 Workout screen logging a set,
3 Lock Screen Live Activity rest timer, 4 Home Screen widgets, 5 Friends feed, 6 Progress charts, 7 Profile + streak.
Shots 3 and 4 have to be taken on the owner's iPhone (real Lock Screen / Home Screen); the rest can be generated.
No beta tags, no placeholder text, no owner-only features (Treasure Chest) visible.

## 2. App Privacy answers (changes vs STORE-COMPLIANCE.md section 4)
Everything in STORE-COMPLIANCE.md §4 stays, plus:

| Data type | Collected | Linked | Tracking | Purpose | Why |
|---|---|---|---|---|---|
| Identifiers → Device ID | Yes | Yes | No | App Functionality | Push notification token (Firebase Cloud Messaging) |
| Contact Info → Email | (already listed) | | | add **Developer's Advertising or Marketing** | Opt-in BOATS emails. Apple's label has no "developer communications" option; this is the matching one |

Not collected: **steps from Apple Health stay on the phone** (only the goal number and on/off are saved to the
account), so no extra Health row is needed for them. Widget data never leaves the phone. No crash reporting SDK in
build 1 (if Crashlytics is added later: Diagnostics → Crash Data, not linked, App Functionality).

The two `config/PrivacyInfo.*.xcprivacy` files declare the same thing in the build (Apple checks they match).

## 3. Age rating questionnaire
User-generated content: Yes. Messaging and chat: Yes. Moderation / reporting / blocking: Yes. Everything else
(violence, sexual content, profanity, gambling, drugs, horror, medical treatment info, contests, unrestricted web
access): None. Expected rating **13+**.

## 4. App Review notes (paste into App Store Connect → App Review Information → Notes)
What these are: a short message to the Apple employee who tests BOATS before approving it. Fill in the demo login
(App Review Information → Sign-in required → username + password) and paste this into Notes:

> BOATS is a free lifting tracker with a friends feed. Sign in with Apple, or use the demo account provided in the sign-in fields.
>
> Where to find the iPhone features:
> • Workouts: Today → Start workout. Log a set (tap the check) and the rest timer starts. Lock the phone or switch apps: the rest timer shows on the Lock Screen and in the Dynamic Island (+15s, Skip), and a "Rest over" notification with sound plays when it ends.
> • Home Screen widgets: long-press the Home Screen → Edit → Add Widget → BOATS: "Current set" (small, medium) and "Workout" (large, change reps and Log). They show the workout in progress.
> • Cardio: add a cardio exercise; its stopwatch with Start/Pause appears in the widgets and on the Lock Screen.
> • Apple Health: Today tab → Daily steps → Connect, or Settings → Connections → Apple Health. BOATS reads steps and body weight and saves finished workouts with active calories. Health data is never used for advertising and is not stored in iCloud.
> • Notifications: workout reminders (Settings → Workout reminders) and rest-over alerts are scheduled on the phone; push notifications (followers, likes, comments, messages) are asked for during the first workout.
> • Camera / photo library: add a photo when finishing a workout or on your profile. The microphone is reserved for short workout videos and is not requested in this version.
>
> Safety (user-generated content): posts, comments and direct messages. Users agree to the Terms (zero tolerance for abuse) at sign-up, abusive text is filtered, and any post, comment, profile or chat can be reported and any user blocked from the ••• menus. Reports reach the developer, who acts on them within 24 hours.
> Account deletion: Profile → Settings → Walk the plank → Delete. It deletes all data and disconnects Sign in with Apple.

Demo account (created Dec 4): **review@carrytheboats.app**, password given to the owner in chat (not stored in git;
keep it in the password manager). Signs in with the "Sign in with email" link on the sign-in screen (v305). Before
submitting, sign in once on the phone and give it a few workouts and one post. Never use the owner's account (it
shows owner-only previews).

## 5. Compliance check of the app itself (Dec 2)

### Fixed and ready (in `web/apply-native-web-changes.py`, ships to the website with owner OK)
| Apple rule | Problem found | Fix |
|---|---|---|
| 2.2 Beta testing | "BETA" tag on the logo, feed wordmark and loading screen; "Beta feedback" | Removed from the whole site (v270, live Dec 2) |
| 4.8 Login services | Sign-in screen only had Google (and an Apple "Coming soon" placeholder) | Real **Continue with Apple** on top, same size as Google; placeholder removed in the app |
| 2.3.10 Other platforms | Settings → Connections listed "Android Health" | iPhone app shows Apple Health only |
| 2.5.1 HealthKit | Health permission with no visible feature gets rejected | Today tab step card + working Settings toggle |
| 4.2 / 2.3 | "Download App to Phone" (Add to Home Screen) showed inside the app | Hidden inside the app |
| 2.1 Completeness | No internet = blank screen | `offline.html` + service worker enabled through App-Bound Domains |
| 5.1.1 Sign-in inside app web views | Google blocks its pop-up inside apps | Native Apple / Google sheets → Firebase |

Checked and already fine: account deletion in app (5.1.1(v)); report/block/filter/terms (1.2); privacy policy
link in app and listing (5.1.1(i)); health data never for ads (5.1.3); no background audio, sounds mix with music;
icon 1024×1024 with no transparency; export compliance (`ITSAppUsesNonExemptEncryption = NO`); Treasure Chest and
the $7.77 Gold price are owner-only (`tcAllowed()`), invisible to everyone else.

### Still to do before submitting
1. **Reviewer demo account** (2.1). The app only has Google and Apple sign-in, and Apple usually wants a login it can
   type. Recommended: turn on Firebase Email/Password for one reviewer account only, with a small "Sign in with email"
   link under the buttons. Alternative: rely on reviewers using Sign in with Apple (risk of a rejection round).
   **Owner decision.**
2. **Revoke the Apple sign-in on account deletion**: built (v304). Owner step after enrollment: in Firebase →
   Authentication → Apple, fill in the Services ID, Team ID, Key ID and the Sign in with Apple private key (.p8),
   which Firebase needs to disconnect Apple sign-ins.
3. **Push permission in context** (HIG, 4.5.4): ask after sign-in with a short "Get notified when friends hype your
   workouts" card, not on first launch. No promotional pushes unless the person opts in separately.
4. **Privacy policy update**: done (v304, live Dec 4): Apple Health specifics, push tokens, notifications, Sign in with Apple.
5. **No tracking prompt yet.** NATIVE-APP-TODO planned the App Tracking Transparency text "for ads readiness", but Apple
   rejects apps that include the tracking text without tracking. Add it in the store update that turns ads on.
6. **Don't ask for the microphone** until the video feature exists (only the Info.plist text ships now).
7. **Website updates and review** (2.5.2 / 4.7): the app loads the live site, so screens, posts, cards and fixes ship
   instantly. Things that still need a store update: new permissions, anything sold (must be Apple In-App Purchase,
   3.1.1, never a link to pay on the web), or turning BOATS into a different kind of app.
8. **Launch screen**: black with the white BOATS mark (Capacitor's default splash is white; set it in Xcode).
9. Never use the owner's account (swaizy) as the demo account: it shows owner-only previews.
10. Keep acting on reports within 24 hours (owner).

### Human Interface Guidelines check (native parts)
- Widgets: dark brand background, large legible numbers, placeholder/preview data in the widget gallery, whole widget
  opens the workout, buttons only for real actions (Log set, next/previous). Lock Screen sizes use system tinting.
- Live Activity: only while a workout is running, ends when it ends, no ads or promos, countdown drawn by the system,
  compact Dynamic Island shows timer only, buttons are the two most useful actions.
- Sign in with Apple button: Apple logo + "Continue with Apple", white on dark, same height and width as Google, on top.
- Permission texts say what and why in one plain sentence each.
- Portrait only, safe areas respected (site already uses `viewport-fit=cover`), haptics only on set done / rest over.

## 6. Owner-only steps (in order, once Apple verifies the account)
1. developer.apple.com → Identifiers → **+ App ID** `app.carrytheboats` (explicit). Tick: Push Notifications, Sign in
   with Apple, HealthKit, App Groups. Also **+ App ID** `app.carrytheboats.widgets` (App Groups only).
2. Identifiers → **+ App Group** `group.app.carrytheboats`; attach it to both App IDs.
3. Keys → **+**, name "BOATS push", tick Apple Push Notifications service → download the `.p8` once → save it in your
   password manager with the Key ID and your Team ID. Never email it or put it in chat or git.
   Make a second key the same way named "BOATS Sign in with Apple" with **Sign in with Apple** ticked (configure →
   app.carrytheboats). Firebase needs it (Authentication → Apple → OAuth code flow) to disconnect Apple sign-ins on account deletion.
4. App Store Connect → Apps → **+ New App**: iOS, name "BOATS: Workout Tracker", language English (U.S.), bundle ID
   `app.carrytheboats`, SKU `boats-ios-001`, full access.
5. Firebase console (project boats-40d0f): Authentication → Sign-in method → **Apple → Enable**. Project settings →
   **Add app → iOS** `app.carrytheboats` → download `GoogleService-Info.plist`. Cloud Messaging → upload the `.p8`
   with its Key ID and Team ID.
6. Decide: reviewer demo account (section 5, item 1) and push sender (Cloud Function on Blaze plan vs GitHub Action).
7. Xcode: follow `README.md` "Xcode steps" with Claude, run on your iPhone, try widgets + Lock Screen timer.
8. For TestFlight builds from GitHub instead of your Mac (optional): App Store Connect → Users and Access →
   Integrations → **App Store Connect API** → generate a key with App Manager access; add it as GitHub secrets
   (`ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8`). Claude then sets up the build workflow.
9. Create the reviewer account, take screenshots 3 and 4 on your iPhone, fill sections 1–4 above, submit.
