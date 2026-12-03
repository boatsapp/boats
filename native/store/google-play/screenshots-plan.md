# Google Play screenshots plan

**Made Dec 3, 2026:** `screenshots/plain/` and `screenshots/captioned/`, 1080×1920 (9:16), dark mode, demo data from the
preview (no real users), demo post photos drawn as BOATS workout overlays, clean 9:41 status bar. Order (owner, Dec 3): 1 feed + live bubbles,
2 live now, 3 copy split, 4 streaks, 5 workout + rest timer, 6 workout complete, 7 crew card, 8 chest (7-8 only after
PERKS_LAUNCH). Captioned set has a phone edge so corners don't clip. Spares in `screenshots/spares/`. Remake after big UI
changes (scratch scripts: capture the preview at 412×706 CSS px with a viewport meta, then add the status bar).

Google needs **2 to 8 phone screenshots** (we'll make 6), PNG/JPEG, 16:9 or 9:16, each side 320-3840 px.
Size: **1080×2340** (most Android phones). The same screens get reused for iPhone sizes by the iPhone session.

## Rules (Google Play metadata policy)
- Show the real app. No fake features, no other apps' logos, no "best / #1 / free download" text, no prices.
- A short caption above each screen is allowed and helps conversion. Keep captions to 2-5 words.
- Use the **demo / reviewer account**, never real users' faces, names or photos without their permission.
- No status bar with personal info (carrier, notifications). Clean time like 9:41.

## The 6 screens (in this order)
| # | Screen | Caption | What must be visible |
|---|---|---|---|
| 1 | Workout in progress (session screen, rest timer running) | **Log every set** | exercise demo photo, sets with weight × reps, rest timer |
| 2 | Today tab with streak rings | **Keep your streak** | streak rings filled, today's plan, step card (once Health Connect is live) |
| 3 | Feed with a photo post + hypes | **Lift with your crew** | a workout post with photo, hype count, comments |
| 4 | Profile / progress charts | **See your progress** | PR list or chart for a lift |
| 5 | Direct messages | **Talk training** | a friendly DM thread between demo accounts |
| 6 | Workout complete screen | **Every rep counts** | finished workout summary |

## How they get made
1. Owner creates the demo account(s) and logs a few realistic workouts (or tells Claude to seed them).
2. Claude takes the screenshots automatically (Playwright, phone size 412×892 at 2.625× = 1080×2340) from the live
   site in Android-app mode, adds the caption band in the BOATS style (black, Inter Tight, white text), and saves them to
   `native/store/google-play/screenshots/`.
3. Owner checks them on the phone, then uploads in Play Console → Main store listing → Phone screenshots.

Tablet screenshots: not needed (BOATS is phone-only, portrait). Feature graphic: `graphics/feature-graphic-1024x500.png`.
