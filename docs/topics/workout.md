# Workout screens, suites, streaks, profile

## Rules (owner)
- One timer only: the one at the top of the session (no per-card workout timer).
- A single suite or stopwatch item is "solo" (`isSolo()`): full page, no workout timer, suite timer in green.
- Suites are blocks (not pills), text centered. Suite groups: `SUITE_GROUPS` / `suiteGroups()` (~4021).
- Active card: title at top, grey info circle next to the Band-Aid, swap uses the `cycle` icon, "7 of 8" at the bottom.
- Mid-workout overview: "Resume" + "Change"; changing day asks "are you sure" (deletes the current workout).
  Swipe down on the session screen opens the overview (`SDN` handler).
- Profile streak ring: filled glowing flame, lowercase "streak" wordmark, "Ring 1 / Ring 2" under it. Glow only, no dots.
- Workouts are hidden, never deleted: `Pf.hiddenW`, `visW()`; Settings → Hidden workouts (Unhide / Delete for good).
- Owner's streak was restored once (`fixOwnerStreak()`, one-time `Pf.streakKeep` add).

## Code pointers (index.html)
`streak()` (~2402), `ringCelebrate(ring, days)` (~3641), `isSolo()` (~3960).

## Status
Shipped through v259.
Dec 2: UI round mockups sent to owner (`docs/mockups/ui-options.html`, branch `ui-round-mockups`), NOT shipped:
- Bottom menu: A Clear glass / B Pill with name / C Liquid lens / D BOATS wake. All: more see-through, stronger blur,
  gray bubble behind the current tab that slides on tap (the dumbbell loses its white raised circle).
- Active card: 1 Roomy / 2 Set strips / 3 Big bubbles. All: "Last workout" line removed, "Last N" small inside the
  weight and reps bubbles, equipment/reps/setting bar one line from weight column to right edge, "Note – ..." label,
  icons moved (swap → Band-Aid's spot, Band-Aid → (i)'s spot, (i) → swap's spot), more spacing.

## Next
- Dec 3: owner asked for a hybrid menu (C's glass bubble + glossier, warping, lightly frosted bar) = option E, and a
  live/interactive page for everything: `docs/mockups/ui-live.html` (menus A-E, live workout cards Now/1/2/3).
  The warp uses an SVG `backdrop-filter:url()` that only Chrome/Android shows; iPhone Safari gets the glossy frosted version.
- Dec 3 (later): added menu F = today's live bar, but the white pill glows and slides to the current tab
  (icon on it turns dark). Fixed mockup glitch: glass bubble overshot ~64px past the bar on Profile; first/last tab
  now use no-overshoot easing + a smaller squish (`.blob.edge`). Use the same rule when building it for real.
- Waiting on owner's pick (menu letter + card number). Then build in `tabbar()` (~3487) and `vSession()` (~4858),
  Playwright screenshots, ship with the normal flow. Mockup CSS/DOM tweaks live in the mockup page as reference.
- Optional: reps stepper widget mockup (for the future native widget).
