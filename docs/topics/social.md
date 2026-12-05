# Social: feed, hypes, DMs, activity, stories

## Rules (owner)
- Workouts without a photo never go on the main feed. Removing a workout's photo makes it private.
- **Hypes**: only between mutual follows (`mutualFollow(u)`). 💪 emoji. They show only in Activity → Hypes, plus a
  💪 pop-up banner. Chat header shows "💪 Sent x · Received y" next to the name, only if hypes exist between the two.
- Pins on profile: up to 5, "Pinned @username" feedback. Hold a post to pin; hold and drag to reorder (`Pf.postOrder`).
- Feed rings are always white.

- **Navigation (v289, owner's layout, Dec 3):** feed header = left: New post (+), Treasure Chest (owner/app only,
  `chestBtn()`, glows gold while today's free chest is waiting, plain after it's opened); middle: the paper boat logo
  (tap = back to top / refresh); right: DMs, notifications (heart). Search left the header.
  Bottom tabs = Feed, **Explore** (compass, `vExplore()`: search people + "Suggested for you"), **Train** (middle),
  Progress, Profile. Explore later: trending splits, popular public posts (not for launch). Leaderboards stay on the
  streak tap. v291: the big "Invite friends" box became a small tilted sticker next to the Explore title; the
  search bar runs full width under it. Chest "gold waiting" look options: `docs/mockups/chest-icon-options.html` (A glow is live; owner to pick).

- **v306 (Dec 4):** one hype per person per workout (`hypedNow`, keyed on their workout start `status.activeSince`;
  not working out = old 30 min gap). Invite reward: invite link `carrytheboats.app/?r=<username>`; new accounts (first
  14 days, <=3 workouts) store `Pf.refBy` from the link or the "Invited by a friend?" box in Explore and publish
  `ref`/`refDone` on their card; the inviter's app (`refCheck` in refreshSocial) adds 500 gold once (`Pf.refGold`) with a
  pop-up when a friend's `refDone` is true. Promo card in Explore + row in the chest store (only where gold shows,
  `tcAllowed()`). Client-side for now (a determined cheater could fake a friend); a Cloud Function can verify later.
  Invite sticker tilted again.
- **v307:** Explore stays simple: no "Invited by" box; where gold shows, the top sticker is a gold "+500 gold · Invite" that
  opens a pop-up (Share my link; "Were you invited? Enter their username" tucked in a fold for new accounts). Store row
  opens the same pop-up. Link tracking works when the friend opens the link and signs up (web or same browser); a
  fresh App Store install loses the link, hence the tucked-away username box. App Review account `applereviewer` is
  hidden from everyone else (`HIDE_USERS`) and never claims a Founding Crew number.

## Code pointers (index.html)
- `myActivity` (~3272): likes, comments, follows, hypes (kind `'hype'`).
- `hypeCounts`, `hypeN`, `isHype`, `mutualFollow` (~3420). Action `A['gym-ask']` sends a hype.
- DMs: messages / requests with a pull bar; search bar opens full width only after tapping the magnifying glass.

- Profile: a posted workout shows only on the public grid; the lock tab lists only private (unposted) workouts (v266).
- Hold-and-drag posts (v277): once held (450ms) the page swipe, swipe-back and pull-to-refresh are switched off for that
  touch; the post follows the finger, the others glide out of the way, pinned posts can't be dropped above/among pins
  ("Pinned posts stay on the top row" note) and pinned ones only reorder among pins (updates `Pf.pinnedPosts` order).
  Buzz on drop into a new spot via `hap()` (Capacitor Haptics in the app, vibrate on Android web). Code: `PDR`, `pdrStep()`.
- Profile grids (yours + other people's) swap the 240px preview for a sharper copy made from the full-quality photo
  (shrunk to ~640px, cached in `GHQ`) as tiles scroll into view: `gridSrc/gridAttr/gridHqScan` (v277).
- Tapping the Feed tab while already on the feed: scrolls to top if scrolled, else refreshes in place (no full redraw,
  so no flash), at most once every 4s. Same tab re-tap on other main pages just scrolls to top (v277).
- Pull to refresh (v277): rubber-band curve, one paint per frame, light buzz at the trigger point, feed refreshes in
  place and slides back up with the boat fading at the same time. Code: `PTR`, `ptrPaint()`.

## Status
- v329: overlays are called **stickers** in the app. DM: double-tap a photo to like it (`PDT`), hype tally moved to the chat header (`.chtally`), chat starts right under the header, tighter keyboard gap. Hype pop-up plays only the chosen hype sound. googlereviewer hidden like applereviewer; both reviewers get the store (`tcAllowed`). Private saved workouts keep the photo with its sticker (`w.ovPic`).
- v327: 20 hype sounds (added powerup, coin8, jackpot, combo, bonus, victory, payday, unlock, xp, gem). v324 hype push sound: app saves `devices/{uid}.prefs.hypeSnd` (`boatsSavePushPref` in shim); Cloud Function sends hypes with sound `hype_<name>.wav` (iOS) / channel `boats_hype_<name>` (Android, channels made by `hypeChannels()`). Sound files are on the native branches (res/raw, iOS Sounds folder); needs a new app build to hear them.
- v323: like inside someone's posts list no longer jumps to the feed (refreshSocial skips postsOf; vPosts reused id="feed"). DMs: box clears after send, send arrow while typing (`.dmsend`), keyboard check (blur without a tap) sends. Hype sounds: 10 choices (`HYPE_SND`, `hypeSound`, Settings > Alerts, `Pf.hypeSnd`), plays when a hype arrives in the app; `pushPrefSync()` writes prefs.hypeSnd for the push (needs shim + functions + native sound files).
- v316: overlay packs redone (`ovPackDraw`, `OVPK_AC` bright colors, `OVPK_LAY`): 5 layouts per pack (A headline, B big number, C board, D tape edge to edge, E stamp), streak font + Helvetica Neue caps, hard shadow, boat icon top + "logged on BOATS" bottom. Download menu: "Photo + sticker" / "Sticker only" (centered, icons).
- v314: quick notes (`savedNote`/`glassNote`) are a centered iOS-style pop-up. Story screen: one Download button → "Photo with BOATS sticker" / "Sticker only", both copy the link (Share button removed). Overlay dots back to 4 + chest (packs) button above them. Full story + sticker: boat icon at the top, "logged on BOATS" at the bottom (`storyBrand`), hard shadow; overlays' own BOATS mark/boat icon skipped there (`OV_NOMARK`); the small mark on overlays is text only. Feed: nobody twice until everyone had a turn (round = your fresh post, each followed person's newest, a few popular). Onboarding: step goal is in step 2, 4 steps.
- v313: story screen has Share (system share sheet, full story) next to Download; Download → "Overlay only" saves the full-size sticker. Overlay packs sheet button removed (owned pack overlays are already in the slider); overlay dots show every overlay and can be dragged to jump fast (`DSC`, `dotsIdx`). Theme header strip in the apps (`body::after`) is see-through blur so it matches the glow. Holo card finish + Holo back = 750 gold.
- v311 sticker sharing (owner: "very important", like Strava): "Share as story" (finish sheet) / "Share to story" (past workout) open `stkOpen()`: see-through sticker of the chosen overlay (`stickerBlob()`, cropped, soft shadow), v312: full-screen 9:16 preview, sticker is a 1080x1920 see-through PNG, one **Download** button (copy removed, owner), **Full story** (old behavior). No photo: "Share sticker". Next: direct Instagram/Snapchat buttons in the native apps (needs a Meta app ID + Snap Kit; owner to sign up).
- v309: invite reward: Explore sticker says "Invite a friend, get gold"; pop-up has an X, "Share link" on one line, and opens in its own layer (`#refl`, `reflEl()`) so it never closes the Chest. Chest invite row sits under the 1-2-3 steps with a big X (`Pf.refHide`) and disappears once they send an invite (`Pf.refShared`, set by text-invite).
- v297: feed header = New post + chest | BOATS wordmark | DMs + inbox (heart icon replaced by inbox). Explore invite button straight.
v291: new header + Explore tab live (invite sticker next to the title).
- v284: post menu "Remove photo" is now **Hide post**: takes it off the feed, workout + photo stay private in history.
Shipped through v277 (feed tab cooldown, sharper grid photos, smoother pull to refresh, post drag fixes). **Stories** are built on the `stories-preview` branch but not live yet.

## Next
- Stories wait until ~3,000 active users (owner, Dec 2). Then ship (add the 8 new story overlay designs first, see `BACKLOG.md`).
- Moderation queue for reports (owner must act on reports within 24h for Apple).
