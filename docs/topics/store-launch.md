# Store launch (Apple + Google)

Full compliance details: `STORE-COMPLIANCE.md`. Native-only features: `NATIVE-APP-TODO.md`.

## Rules (owner)
- Publishing as an **individual**: legal name Josue Concepcion, Tennessee. No LLC.
- **Don't start the native app until the owner says "go".**
- Legal pages (live): carrytheboats.app/terms, /privacy, /delete-account. Operator: Josue Concepcion. Updated Dec 1, 2026.

## Status (Dec 2, 2026)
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
- **App Review account (Dec 4):** username `applereviewer` (email sign-in, v305). Hidden from every other user since v307
  (`HIDE_USERS`), never claims a Founding Crew number. Its #099 was taken back by the `reviewer-setup` job (next real
  person gets #099) and it has 2 sample posts only it can see. Put its email + password in App Store Connect → App Review.
- **Widget radar line (Dec 4):** the line only moves during a rest, and widgets only get live workout data with the
  paid Apple team (App Group). Free Personal Team builds show the widget without rest data, so no line. After Apple
  approves: on the Mac `cd ~/Desktop/boats`, `git checkout -- native/ios/App/App.xcodeproj`, delete the two
  `.dev.entitlements`, `git pull`, `npx cap sync ios`, open `native/ios/App/App.xcodeproj`, pick the paid team on both
  targets, Run; delete the old ".dev" BOATS from the phone and re-add the widget.
  **Update Dec 4:** owner deleted the two .dev.entitlements; the Mac project already points at the real
  `App/App.entitlements` + `BoatsWidgets/BoatsWidgets.entitlements`, so after approval only `git pull`, `npx cap sync ios`,
  pick the paid team, Run. Don't build on the free team now (real entitlements need the paid team); the installed test app
  keeps working (free installs expire ~7 days after Dec 2).
- **Final store art (Dec 3, high quality):** Google: `native-android` → `native/store/google-play/` (8 screenshots
  1440x2560 captioned + plain, banner "Lift with your crew / See who's live / Share your stats / Copy your friends'
  splits", icon, listing.md). Apple: `native-ios` → `native/store/app-store/` (10 screenshots 1290x2796 with iPhone
  status bar, captioned + plain, listing.md with subtitle/keywords/promo text). Card shot + chest icon only after PERKS_LAUNCH.
- **Store listing ready (Dec 3):** on branch `native-android`, `native/store/google-play/`: listing.md (name, short + full
  description updated for Train/Explore), play-icon-512, new feature graphic (wordmark + 2 app screens), 7 screenshots
  1080x1920 in `screenshots/plain` (realistic) and `screenshots/captioned`. Owner to pick plain vs captioned.
- Compliance pack written: privacy label + data safety answers, age rating 13+/Teen, review notes, checklist.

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
- Owner: finish Google verification; collect 15-20 Android testers' Gmail addresses (Google needs 12 testers opted in
  for 14 days in a row before production access).
- On "go": Capacitor wrapper for iOS + Android (Android first so the 14-day test runs during Apple review),
  Sign in with Apple, push, camera/photos/mic/HealthKit/Health Connect permissions, widgets (rest timer, current set,
  next/previous exercise, Lock Screen / Dynamic Island).
- Store listing copy, screenshots (6.7" iPhone, Android phone), 1024×500 Play feature graphic, demo reviewer account.
