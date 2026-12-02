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

## Next
- Optional: reps stepper widget mockup (for the future native widget).
