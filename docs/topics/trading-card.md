# Trading card

Tap a profile photo → a paper trading card of that lifter, with a tilt/flip, radar texture on the back.

## Rules (owner)
- **Private to the owner for now**: `tcAllowed()` = username `swaizy` or the official account.
- The reveal (sleeve tear) animation plays **every time** on the owner's own card.
- Thin edge, no clipped corners, no thickness strips. Paper texture/grain across front and back.
- Page behind the card is locked while it's open; ripples come off the card on touch/flip (`tcRipple()`).

## Code (index.html, around line 2660)
`tcStats()` (stats from workouts), `tcFront(uid)`, `tcBack()`, `openTradingCard(uid)`, `tcWire(uid, reveal)` (drag,
tilt, flip, scroll lock), `tcTier()` (Paper / Shiny / Legendary / Foil), `fmtKx()` (60000 → "60k").

## Stats on the card (v259)
- Streak: top right, lowercase "streak" wordmark (same as the workout overview).
- Special: heaviest lift.
- EXP: lifetime volume (weight × reps, non-failed sets) in thousands, e.g. "60k lb".
- Days aboard.

## Status
Shipped through v259. Owner did **not** like the current tear animation. A design canvas with tear options exists.

## Next
- Better tear animation: show options, ask which is closest.
- Downloadable looping story video of the card tilting, with "Save video" and "Copy link".
- Foil should look like flat metal, not lines.
- Later: Gold store tiers, "Copy my split on BOATS" share.
