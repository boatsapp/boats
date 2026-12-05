# Workout screens, suites, streaks, profile

## Rules (owner)
- One timer only: the one at the top of the session (no per-card workout timer).
- A single suite or stopwatch item is "solo" (`isSolo()`): full page, no workout timer, suite timer in green.
- Suites are blocks (not pills), text centered. Suite groups: `SUITE_GROUPS` / `suiteGroups()` (~4021).
- Active card: title at top, grey info circle next to the Band-Aid, swap uses the `cycle` icon, "7 of 8" at the bottom.
- Mid-workout overview: "Resume" + "Change" (same 52px height since v277, `.rcrow`); changing day asks "are you sure" (deletes the current workout).
  Swipe down on the session screen opens the overview (`SDN` handler).
- Profile streak ring: filled glowing flame, lowercase "streak" wordmark, "Ring 1 / Ring 2" under it. Glow only, no dots.
- Daily step goal (v281): its own sign-up step (Step 4 of 5, before the weekly split), same −/+ 1,000 control in
  Settings (`stepGoalPicker()`, default 10,000, range 1,000-50,000), and on the Lift step card. Steps/Apple Health use
  the footprints icon `ic('steps')` (step card + Settings health rows), not the heart.
- Workouts are hidden, never deleted: `Pf.hiddenW`, `visW()`; Settings → Hidden workouts (Unhide / Delete for good).
- Owner's streak was restored once (`fixOwnerStreak()`, one-time `Pf.streakKeep` add).

- **Train tab (v289):** the old Lift tab, renamed, is the whole training section. Plan is no longer its own tab:
  tapping a day in the week strip opens that day of the split, "Choose a workout" has an "Edit split" button next to
  the X, and the Weekly split page has "‹ Train" at the top. While on the split pages the Train tab stays highlighted.
  Actions: `week-day`, `edit-split`. The split pages themselves are unchanged.

## Code pointers (index.html)
`streak()` (~2402), `ringCelebrate(ring, days)` (~3641), `isSolo()` (~3960).

## Status
v329: rest chime only plays during a workout (`restDone` checks `Pf.active`) and the HTML-audio backup is off (it replayed by itself on reopen). Flashlight never inside the app (Android blinks it natively while away; iPhone can't, so the switch is Android-only). Workout screen bubbles/dots classic in every theme. Menu ring keeps going across tabs (`--ringd`). Injury mode: weight 40% lighter, keep reps, stop past pain 3/10 (load-first deload, pain-monitoring model). Line dancing + swing dancing (Easy/Medium/Hard). Checklist add row stays on one line. Copy split: Paste tag pastes.
v326 wearables (step 1): at "End workout" (`healthPull`) the app reads heart rate + active calories for the workout from Apple Health / Health Connect (Apple Watch, Oura, WHOOP, Garmin, Fitbit, Galaxy Watch...). Used only when a wearable recorded heart rate (3+ readings); real calories replace the estimate (`a.hk`, `workoutKcal`), saved as `w.hk` {kcal,avg,max,src}. Finish screen note: "Calories and heart rate from Apple Watch for better accuracy · avg/max bpm". Switch in Settings > Fitness > Connections (`Pf.hkOff`). Needs the new app build (iOS read types + Android permissions on the native branches). Privacy policy updated. **Later (owner: when the app is more established):** Apple Watch app for live heart rate during the workout.
v328: Settings menu = 5 square glass tiles (Fitness, Sharing, Alerts, Visuals, Help) with icons; sign-out icon top right + Sign out at the bottom of every tab; Walk the plank only under Help. v323: Settings in tabs (`S.setTab`). Streak about to end (last 32 h, `streakDying()`): flame flickers (`.dying`), Streak Captains shows "Your streak is about to end. Do a workout to keep it going." Card share video paints the equipped finish (`tcPaintBg`, `TC_PAINT`).
v322: themes only change accents now (page/card colors are the classic dark gray / light; `cthCss` keeps accent + thX). Backup rest chime (`RESTAUD`) can only play right after the app asks (`_want`), paused when the app hides: fixes the rest sound on reopening with no workout. Peptide tracker: phone reminder when the next dose is due (local id 7400, tap opens Progress), date field fixed.
v321: themes = flat page backgrounds (theme base color, no glow behind pages); week strip classic gray; menu ring/flame/ring/links/accents stay themed. Sounds muted for 1.5 s after coming back and while lock-screen/widget set taps are applied (`QUIETT`).
v320: owner changed their mind: unapproved peptides are back in the tracker (retatrutide, BPC-157, TB-500, CJC-1295, ipamorelin,
  sermorelin, GHK-Cu, AOD-9604, MOTS-c, NAD+, "Something else" with a name) under "Not FDA-approved". Retatrutide shows weight change like GLP-1s.
  Still owner-only until launch; App Review may question unapproved peptides, so launch it after approval.
v319: peptide tracker = FDA-approved only (semaglutide incl. Rybelsus, tirzepatide, liraglutide, dulaglutide, exenatide,
  tesamorelin, bremelanotide, setmelanotide, pramlintide; no "other"), and **owner-only** until `PEP_LAUNCH = true`
  (`pepAllowed()`; hidden from the page and from search for everyone else, incl. the App Review account).
  **Peptide tracker launch checklist (do these when the owner says launch, after the app is approved):**
  1. Privacy policy (`web/public/privacy/index.html`): add that users can log medications they take (name, dose,
     schedule, dates), stored with their account, private, never shown on their public card or sold; deleting the account deletes it.
  2. App Store privacy answers: add "Health & Fitness" data (linked to the user, not used for tracking). Google Play Data safety: "Health info".
  3. Keep the "tracking only, not medical advice" notes. Set `PEP_LAUNCH = true`, bump BUILD, ship.
v318 Progress: arrow by each card name folds it (`Pf.pcFold`, peptide closed by default), hold the name 0.6 s to remove (`Pf.pcHide`), search icon at the top finds any chart and brings it back (`PC_META`, `pcSearch`). Peptide tracker card at the bottom (`pepCard`, `Pf.pep` = compound/dose/unit/every/last/log): GLP-1s (semaglutide, tirzepatide, liraglutide, dulaglutide, Rybelsus, retatrutide) + common peptides; next dose due, Log dose, Edit, last 4 doses, GLP-1 weight change since the first dose from weigh-ins. "Tracking only, not medical advice" note. Stays private (not in the public card).
v314 themes middle ground: glow much softer on Feed/Explore/Profile (`--th-a` .09/.06 via `body:has()`), status-bar strip (`body::after`) paints the exact same glow (no band); Train/Progress cards keep classic card colors (`body[data-tab]`); profile ring done = theme color (live stays green). Owner-only BOATS Wrapped pop-up after Nov 1 2027 (`Pf.wrapNote`).
v311: themes skip the workout cards (`.ex-card` keeps classic colors, owner: hard to read); finish screens, DM bubbles, rest flash use the theme; live ring always green; feedback button is a small round button hidden while scrolling.
v310 streak anti-cheat (owner, Dec 4): short workouts still save; to count for the streak cardio-only days need the
  level's minutes too, each set stores `s.at`, sets tapped <20 s after the last counted one don't add (`SET_GAP_MS`), and counted
  sets must span 1/3 of the minimum time. Old workouts keep their saved `w.streak`. Data study: `tools/workout-stats.mjs`
  (Actions "Workout stats", read-only): 25 people, 80 workouts, median 36 min / 11 sets, 10 cardio-only <15 min were counting.
v310 themes: each Chest theme (`TH_X`, `thX()`) also sets glow colors + streak/progress colors; glow behind every screen,
  themed flame/ring/dots/links/progress, slow glowing ring around the menu (`.tabbar nav::after`). Classic BOATS unchanged.
v297: finished-day dots on the Train week strip are red (`.wd .dot.done`).
v289: Train tab combines Lift + Plan.
v293: equipment/reps/setting bar spans the whole card (under all 4 icons); the attachment (`.att`) is hidden by
  `fitEquip()` when it doesn't fit. Save fix: Firestore refuses docs over 1 MB ("invalid-argument"); a mid-workout pump
  photo (1920 px) made every profile save fail. `cloudProfile()` / `cloudWorkout()` send photos over 380 KB as a smaller
  copy (`cloudPic`), the phone keeps the full one, and on reload the phone's full photo wins for the same workout.
v290: solo suite / stopwatch (`isSolo()`): top right shows only the camera, the big End at the bottom is the only End.
  Train overview day (week strip, `week-day`) → Back says "Train" and returns to the overview (`S.dayBack`); days opened
  from Edit split still go back to the week.
Shipped through v285 (Dec 3):
- v285: Settings → "Flashlight when rest ends" (apps only, `Pf.torch`, `torchBlink()`); BOATS pop-up asks first when turned on.
  iPhone: blinks only while BOATS is open. Android: also outside the app (BoatsRestAlert).
- Active card = **Roomy** (owner pick): "Last N" small inside the weight and reps bubbles (`.bub`), no "Last workout" line,
  "Note – ..." label, equipment/reps/setting bar on one line from the weight column to the right edge, more spacing.
  Icons stay in the ORIGINAL order (gray Band-Aid, gray (i), title, swap, X): owner changed their mind on the swap.
- Menu = **liquid lens** (owner pick C): frosted glass bar, shiny glass bubble `.tblob` slides to the current tab
  (`tabbar()` + `tabSlide()`, `--ti` = tab index), squish on move, no overshoot on Feed/Profile. White mid pill removed.
- Rest end: chime / buzz / radar flash only when BOATS is open and on time. If rest ended while away (hidden, or >2.5 s
  late) it ends silently (the phone alert already rang). Same for timed cardio auto-finish.
- X on cardio with 5+ min asks "Delete this cardio?" (Keep it / Delete).
- Widgets: stopwatch cardio sends no goal (`goalMin` only for timed cardio).
- Mockups: `docs/mockups/ui-live.html` (branch `ui-round-mockups`).

## Next
- v306 sounds: the web sound engine is closed when the app goes to the background/pause (no late replays) and sounds are
  skipped for 0.7 s after coming back; rest chime plays once per 4 s, a bit quieter (1.3x), with an audio-file backup
  (`RESTAUD`) when the engine is stuck. Pump pic taken in the full-screen mid-workout camera: "Share as story" now saves
  the full 9:16 story (photo + overlay), story download keeps a copy on the workout; both copy a BOATS link
  (`shareLinkOf`: post if shared, else profile). iPhone can't play app sounds during a phone call or with the silent switch on.
- v307: saved stories are full 9:16 like a Snapchat filter (`storyComposite(...,big)` + `storyFrame` + `ovBox`: the
  overlay is measured and blown up to fill the space, BOATS on top, CARRYTHEBOATS.APP at the bottom); finish-screen
  "Share as story" uses it too (no more small post on a blurred background). Bigger + on the Add an exercise card.
- **Workout complete (v296, owner):** all 7 picked at random each time (`sh.v`): A Radar lock, B Sets ring, C Stamp,
  D Sonar ping, E Water fill, F Boat comes home, G Scoreboard; all with
  Time / Sets hit / Lifted boxes + End workout / Keep going. Check locks in with sound + `hap()` buzz (`finAnim`,
  `finLock`); a redraw after it finishes shows the settled state (`sh.fin`). Workout cards: keep current for now;
  owner wants more clean "big rows" options that keep ✓/✕, last reps in the boxes and all functions.
  Round 2 page: `docs/mockups/workout-options-2.html` (cards R1-R4; complete screens D Sonar ping, E Water fill,
  F Boat comes home, G Scoreboard). D-G joined the random mix (v296). Owner still to pick a card (R1-R4) or keep the current one.
- **Test workouts (waiting on owner OK, not built):** proposed rule: a workout is a "test" only if it has **zero
  finished sets** (no set checked off, no cardio minutes logged) **and** lasted **under 5 minutes**. Anything with even
  one finished set, or 5+ minutes, is real. Test workouts: the finish screen leads with "Delete" (Save still there), and
  in history their menu shows "Delete" instead of "Hide". Real workouts keep hide-not-delete. Note: the finish screen
  already has a "Delete workout" link for any unsaved workout (`discard-ask`).
- Optional: reps stepper widget mockup (for the future native widget).
