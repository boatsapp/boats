# BOATS backlog

Things the owner asked to come back to. Check this list at the start of a new working session.

## Launch scope (owner, Nov 30 2026)
Must be in the store launch: **Stories**, **Widget** (rest timer, tap current set, next/previous exercise; plus Lock Screen /
Dynamic Island rest timer), **Exercise how-to pages** (tap an exercise for a full page: moving demo, steps, cues, muscles).
How-to plan: ~210 exercises. Use public-domain exercise photos (start + end position, animated as a loop) where available,
written steps/cues for every exercise, and swap in the owner's own filmed clips over time. Confirm image licenses before use.
After launch: **HYROX suite** and **Pilates suite** (picking one adds quick-add options during the session).

## In progress (not live)
- **Stories** — built on the `stories-preview` branch (try it in the Preview copy). Still being refined before it ships:
  stories row with in-gym friends first, full-screen viewer with likes and viewers list, mid-workout "Your story"
  composer with overlay swipe, end-workout Story / Feed toggles, "What's new" popup.
  Next: add the 8 new story overlay designs from the design canvas, then polish and ship when approved.

## Brand (owner's picks)
- **Wordmark:** keep the current "BOATS" (heavy, tight Inter Tight). Alternates to keep: lowercase rounded "boats",
  current in outline, current with a boat as one of the letters, and a heavy italic version.
- **Icon:** the one-piece sailboat (option 1) is used everywhere now. Other favorites for later: canoe (bold canoe with a wave),
  paper boat one-piece, paper boat leaning. Options page: https://claude.ai/artifact/6t9Co2d6eTnoLAn49Bbu79
- **Saved logo files:** `brand-kit/logos/icons/boat-original-mast.svg` (the original boat with the mast bar) and
  `boat-one-piece-sailboat.svg` (the one-piece sailboat live since v181). **Current icon (v182): 8C** — original hull with slightly rounded corners, a little space, pole, curved main sail and small front sail
  (`boat-8c.svg` solid, `boat-8c-outline.svg` for in-app line icons).
- **Dec 2, 2026:** previewed going back to a solid one-piece 8C boat everywhere (plus boat app icons). Owner declined:
  **keep the paper boat in the app and the BOATS word as the app icon.** The preview is saved on branch `logo-8c-preview`.
- **App icon:** the "BOATS" word, bigger (locked Dec 2, 2026; files in `brand-kit/app-icon/`). Paper-boat app icon options: https://claude.ai/artifact/VfnDxmF9oGJ4yryZNtfCcg.
- **Next:** streetwear / Depop-style look for the whole app (mockups first).

## Idea: Doubloons (in-app currency) — proposed, not built
Earn doubloons for real training (workouts that count, streak rings with a multiplier, PRs, weekly ring bonus, first story
of the day, inviting a friend who works out). Spend them on cosmetics only: overlay packs (pirate / treasure themes),
profile ring colors, bio flair and badges, app themes. No buying doubloons with money (that would require Apple/Google
in-app purchase), no trading or cash-out, no random paid boxes. Feed posts and messages earn nothing, so nobody spams.
Balances verified on the server before cosmetics matter. Can ship as a live update after launch.

## Overlay shop (future, with doubloons)
Free at launch: feed = I carried the boats, I lifted, In the gym for, Streak, Stack. Stories = Streak, Workout streak, Rank,
Rank badge, Top 5 crest, New PR (card + clean), Scoreboard, Boarding pass, I carried the boats.
Saved for the shop (already drawn in the code as GAL_POST / GAL_STORY): feed rope frame, boats carried, treasure hauled,
lifted corner, minutes at sea, captain's log, anchored, orange flame streak, stack right, ship manifest, gym baddie, gym rat;
stories I lifted, simple corner / line / outline, receipt, treasure map, wanted poster, bottle, captain's log, ship's wheel,
gold coin, treasure chest, compass, pirate flag, lighthouse, sea chart, color chips, ocean gradient, ticket, ahoy, gym baddie
script / era, gym rat stamp / caution tape. Overlay gallery: https://claude.ai/artifact/BjfDAgsHUpKLpAaUuH9d3v

## Reminders
- **REMIND BEFORE LAUNCH: Profile trading card.** Tapping a profile picture pops up the person's card, like a
  collectible trading card, with a cool entrance animation and a finish (flat, shiny/holo, or glowing). It shows their
  profile picture big, plus stats: workouts, longest streak, highest leaderboard position (more to flesh out later).
- **Sport, Pilates and Hyrox photos for the "?" demos** — Wikimedia Commons (public-domain / CC0 only) was rate-limiting
  our cloud fetch on Dec 1 2026; retry from the `boats` cloud environment, which allows commons/upload.wikimedia.org.
- **Redo the whole sound suite** (set done, rest timer, PRs, likes, etc.). Sound files update live after launch; only the
  "mix with the user's music" setting has to be in the first store build.
- **Pick the post overlays** — choose favorites from the 24 post-overlay mockups on the design canvas (Strava-style,
  white / black / none) so they can replace or join the current Weight / Time / Carried / Rowboats styles.
- **Exercise how-to library** — a "?" next to each exercise during a workout that opens how to do it (photos or a short
  video, cues, muscles worked). Goal: as many library exercises as possible have pictures and instructions.
- **"Artists on BOATS" tab** — a section for artists who have given explicit permission for specific songs
  to be used as background music on posts and stories. Only songs with written permission from the artist.
- **Redesign the posting experience** — the current posting UI feels too "CapCut", elementary and not intuitive.
  Make it cleaner, more Apple-like and more intuitive (new post, end-workout share, overlays, stories composer).

## Voyages (stories)
- Built and saved in Preview (VOY flag). Off in the live app.
- Bring back at ~300–500 weekly active lifters (Data center shows the count) and steady feed posting. Test with the Founding Crew for a week first.
- Explore a look that is less like Instagram stories.

## Overlay ideas
- Crew leaderboard overlays: Top 3 podium, Top 5 list, "#1 in my crew · Beat that" (concepts made Nov 30).
- End workout full-page redesign: options A (summary first), B (photo first), C (Apple Fitness style).

## New post photo filters (future)
- Add an overlay/filter button on the New post photo that swipes through Instagram-style photo filters (looks, not gym stat overlays). Same swipe + dots feel as the end-workout overlays.
