# Workout screens, suites, streaks, profile

## Rules (owner)
- One timer only: the one at the top of the session (no per-card workout timer).
- A single suite or stopwatch item is "solo" (`isSolo()`): full page, no workout timer, suite timer in green.
- Suites are blocks (not pills), text centered. Suite groups: `SUITE_GROUPS` / `suiteGroups()` (~4021).
- Active card: title at top, grey info circle next to the Band-Aid, swap uses the `cycle` icon, "7 of 8" at the bottom.
- Mid-workout overview: "Resume" + "Change" (same 52px height since v277, `.rcrow`); changing day asks "are you sure" (deletes the current workout).
  Swipe down on the session screen opens the overview (`SDN` handler).
- Profile streak ring: filled glowing flame, lowercase "streak" wordmark, "Ring 1 / Ring 2" under it. Glow only, no dots.
- Workouts are hidden, never deleted: `Pf.hiddenW`, `visW()`; Settings → Hidden workouts (Unhide / Delete for good).
- Owner's streak was restored once (`fixOwnerStreak()`, one-time `Pf.streakKeep` add).

## Code pointers (index.html)
`streak()` (~2402), `ringCelebrate(ring, days)` (~3641), `isSolo()` (~3960).

## Status
Shipped through v277 (Resume/Change same height).

## Next
- **Test workouts (waiting on owner OK, not built):** proposed rule: a workout is a "test" only if it has **zero
  finished sets** (no set checked off, no cardio minutes logged) **and** lasted **under 5 minutes**. Anything with even
  one finished set, or 5+ minutes, is real. Test workouts: the finish screen leads with "Delete" (Save still there), and
  in history their menu shows "Delete" instead of "Hide". Real workouts keep hide-not-delete. Note: the finish screen
  already has a "Delete workout" link for any unsaved workout (`discard-ask`).
- Optional: reps stepper widget mockup (for the future native widget).
