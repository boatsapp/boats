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
- Compliance pack written: privacy label + data safety answers, age rating 13+/Teen, review notes, checklist.

## Open questions for the owner
- Is it "go" on the native app? Do they have a Mac (else build iOS via GitHub macOS runners + TestFlight)?
- Stories: still required at launch, or OK after (it's a web feature, can go live anytime)?
- Final app icon (currently the BOATS word) and store name ("BOATS" alone may be taken; e.g. "BOATS: Workout Crew").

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
