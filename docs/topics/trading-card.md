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

## Stats on the card (v261)
- Top right: **EXP · TOTAL LIFTED**, lifetime weight x reps in thousands with a capital K (e.g. 184K), no unit.
- Special (heaviest lift), Longest streak, Days aboard. Home Port in the strip.
- Numbers convert to the viewer's unit (lb/kg).
- Back says **CREW CARD** (not trading card).

## Status (Dec 2, 2026, v261, live for the owner only)
- Dark-gray ink (no pure black), gray frame on front and back, paper grain on both faces.
- No gyro, no ripples, no "drag to tilt" hint. Share + X at the top right.
- Opening: swipe to tear (lid foil and shine continuous, ragged edge), then the sleeve slides off and the card pulls up.
- Share: makes a 4.5s looping 720x1280 video ("Work out with me" / card floating / "Copy my split on BOATS"), Save video + Copy link.
- Owner liked the tear and split best; wants it to feel like a realistic pack opening.
- Pack-opening options + Treasure Chest store mockup: `docs/mockups/packs-and-store.html` (A tear, B split, C peel, D tear + burst).

- v302: buying a theme when short on gold: after the gold purchase the app re-checks; still short reopens the Not enough gold sheet, enough unlocks the theme and plays the water fill.

## Next
- App launch day: set `PERKS_LAUNCH = true` (index.html + preview.html), ship.
- Owner picks a pack-opening option (A-D) to build into the app.
- Treasure Chest store: gold chest button top right of the Feed; gold packs, card finishes, overlay packs, card backs,
  ring colors, streak shield, themes, badges, daily chest, BOATS Gold subscription. Real-money gold must use in-app purchase.
- Foil finish = flat metal, not lines.

## Treasure Chest decisions (owner, Dec 2, 2026; v262 preview live for the owner only, Settings -> Treasure Chest)
- First open of your own crew card = realistic tear. Every purchased item opens with the tear + burst (option D).
- Card stats: EXP (total lifted, K) top right; Special, Longest streak, Days aboard, Crew. Trophy chip on the photo when top 5 in the state.
- Daily chest: random 25-150 gold every 24h with a countdown. Owner preview has unlimited gold.
- No pay-to-win: no streak shield. Yes: card finishes (Paper, Shiny, Flat metal, Holo, Gold, Black), overlay packs
  (Pirate, Treasure, Deep Sea, Gym Rat, Gym Baddie; 5 overlays each), app themes, profile badges, maybe a membership.
- Gold bundles under discussion: owner suggested $5 / $10 / $20-25; preview shows $4.99 / $9.99 / $19.99.
- Gold cannot be transferred between users or cashed out (keeps it a simple in-app purchase, avoids money-transmitter rules).
- Share video: BOATS / CREW CARD on top, card floating, @name + carrytheboats.app under it. Share button under the card.

## v263 (Dec 2, 2026, owner only)
- Daily chest: 10-50 gold (owner: even a pouch in ~10 days may be too generous). 3D chest you can drag/spin; tap or button opens it.
- 12 finishes: Paper, Chrome, Holo, Gold, Legendary, Black, Monogram, Carbon, Marble, Rose Gold, Deep Sea, Emerald.
- Overlay packs: 5 + 1 bonus, blurred until unlocked, tap for full size. "My loot" row. Plan: chest icon in the overlay picker for owned packs.
- No profile badges. Membership: BOATS Gold $7.77/mo, 777 gold monthly.
- Preview toggle: unlimited vs 0 gold (shows the Not enough gold -> bundles flow).
- Next: wire owned overlay packs into the post/story overlay picker; real app theme switching; owner feedback round.

## v265 (Dec 2, 2026 night, owner only)
- Real 3D chest (three.js self-hosted in web/public/vendor/three, loaded only on the chest page; CSS chest is the fallback). Owner can replay the opening every time.
- Gold balance pill opens "Get gold". My loot is a collapsible at the bottom. Overlay packs = 5 each (3 + 2 centered).
- 17 finishes incl. Black Marble (gold veins), Legendary Prism, Monogram Tilt, Galaxy, Ice, Lava. Finish tiles = card inside one box.
- Chest icon next to overlay controls (story composer + end-workout photo) only once overlay packs are owned; opens My loot.
- Recommendation given: finish previews use the viewer's own card/photo (fallback sample card if no photo).
- Next: real overlay pack designs + wiring into the overlay picker; themes actually recolor the app; owner notes.

## v267 (Dec 2, 2026)
- Chest faces forward with a glow; knock 3 times to open (owner can replay). Lid geometry fixed.
- Original Legendary finish restored (dark + holo shimmer + faint monogram); the gold sunburst one is "Gold Legendary".
- Old coin look + balance pill (no plus). App-wide buttons are iOS style (blue primary, gray secondary).
- Hype tally back as a bubble at the top of the chat; post drag reverted to the v255 behavior.

## v268
- Random 1-5 knocks; open lid framed; aged brass + weathered wood + etched logo. Preview toggle: unlimited vs real balance (purchases count up over ~2.5s with coins flying to the pill).
- Still open: native website patch for the apps (iPhone session) + push decision (recommend Firebase Messaging) waiting on owner OK.
- v269: synthesized SFX (SFX.knock/creak/coins/tick/rip/aah); respects Pf.sound and the iPhone silent switch.
- v272: random-jag 3D tear, physical coin sounds, glass buttons, 20 finishes, 7 card backs (Pf.tcBack), loot icon in header, owned sorted last.

## v274 (Dec 2, 2026, owner only)
- Card text always sits inside the gray frame on every finish and size (photo shrinks to make room, text scales with the card). Checked all 20 finishes + matching backs at 220-300px wide.
- Flip bug fixed: the card now hides the face that should be away from you (iPhone Safari ignored backface hiding on animated layers).
- Tear: same dense perforations; "Swipe to tear" sits lower. After the tear the strip flies off and is gone, the pack is open at the top,
  the card's top peeks up, then slides out slowly (crew card) while the pack drops away. Shared code: `tcSleeveHtml()` + `tcTear()`.
- Buying a finish or a back: sealed pack, you tear it yourself, card comes out, flips to show the new front/back, glows, then Equip / Done (`chPackFx(kind,k)`).
- Previews (finishes, backs, overlay packs, single overlays, themes) swipe left/right with the next one sliding in (`chPager`). Arrows + keys on desktop.
- My loot: Cards / Backs / Overlays / Themes, each a horizontal slider; loot icon always in the store header.
- Mockup of the store inside the app: `docs/mockups/store-in-app.html` (published privately: https://claude.ai/artifact/XRCtjhKKCzk8wiUkW2QRhy).
  Daily chest = chest icon with gold dot in the Feed top bar -> small sheet. Overlay picker = small white circle chest icon next to the overlay name on the photo/story screens (no floating chest).

## v276 (Dec 2, 2026, owner only)
- Chest: stationary (no float), rougher grain, red boat logo moved from the front onto the lid.
- One "Card backs" section (28, all purchasable; Matching backs merged in). New **Live Radar** back (green sweep + blips that light as the sweep passes).
- Animated: Compass (needle swings opposite to how you tilt the card, sways when idle), Treasure Map (dotted path draws itself to the X),
  Waves (boat bobs on moving waves), Chrome / Gold / Rose Gold wheel turns with tilt. Constellation glows more. Paper and Flame kept as is.
- No stars outside the Constellation back: Holo, Legendary, Orig Legendary, Prism, Galaxy, Starlight matching backs now use the boat logo.
- Tilt drives `--tilt` on `.tcard` (set in `tcWire` paint); store tiles stay still, previews and the real card animate.

## v280 (Dec 3, 2026, owner only)
- Chest lid logo: gold inlaid BOATS boat (carved groove, gold gradient, sparkle flecks) replaces the red ink boat.
- Daily chest explained under the chest: "Free every day. No purchase needed." plus 3 steps (Knock to open / Get 10-50 free gold / A new chest every 24 hours). While waiting: "Your next free chest opens in" + countdown, step 3 highlighted.

## v286 (Dec 3, 2026, owner only)
- Feed top bar (owner): chest icon next to the plus (gold dot when the daily chest is ready) -> Treasure Chest. Search moved to the right group for now; owner deciding where search goes.
- Treasure Chest: title centered, "My loot | Store" tabs under it. My loot is a page to the LEFT: swipe right (or tap the tab) to see it; pages slide with a motion blur. Previews (`chPager`) blur while swiping too.
- Faint gold sparkles fall down the Treasure Chest (`chSparkle`, canvas). More grain on the chest wood and its glow (+ noise over the hero). 1-2-3 explainer moved up.
- Store order: Gold, Card finishes, Card backs, Overlay packs, App themes, Membership.
- Pump pic: simple white chest above the overlay name (floating gold chest removed). End-workout photo: chest left, dots middle, change photo right.
  Tapping it opens only overlay packs (`ovPacksOpen`); tapping an overlay puts it on the photo. Pack overlays are real overlays now (`packOvs()` appended to the swipe lists, `drawPackOv()` draws them with this workout's numbers inside the 4:5 feed area).
- Cardio bug fixed: the X on a cardio card skipped the "are you sure" (the click passed the button as the 2nd argument). Now 5+ min asks "End this cardio? ... this cardio log will be lost".

## v288 (Dec 3, 2026, owner only)
- Falling gold sparkles removed (owner prefers the plain gold tint at the top). Boxy grain overlay and glow grain removed; chest shadow is a soft round fade.
- Store is on the LEFT, My loot on the RIGHT (swipe left for loot). Tabs "Store | My loot". Plain smooth slide, no blur.
- Previews swipe without blur; panes are reused so the floating card never restarts mid-swipe (that was the choppiness).
- Card corners: `.tcf,.tcb{clip-path:inset(0 round 16px)}` so animated shine layers can't show square corners on iPhone.
- Daily chest gold: opens on knock 1-5 (20% each). Gold range by knock it opened on: 1st 0-50, 2nd 20-50, 3rd 25-50, 4th 30-50, 5th 35-50. Explainer says "Get up to 50 free gold".

## v292 (Dec 3, 2026, owner only, apps)
- Swipe between Store and My loot works anywhere: on gold, the chest, empty space and short rows. Only rows that actually scroll sideways keep the swipe for themselves. Page text can't be selected (it was turning swipes into drags).
- My loot ends with the BOATS Gold membership card (no "Go to the store" button).
- Knock odds: each knock is 50/50 to open (guaranteed by the 5th). Gold by knock it opened on: 1st 0-50, 2nd 10-50, 3rd 20-50, 4th 25-50, 5th 30-50.

## v315 (Dec 4, 2026)
- Someone else's card: no pack. It pops up with one spin (`.tcard.popin`, faces swapped at 53/217ms), then floats and can be tilted/flipped. The pack tear stays only for your own card and store purchases.
- Card numbers (`fmtKK`): under 1,000 as is; 1K-999K (whole K); then 1M, 1.1M ... 99.9M; 100M-999M. Never more than 3 digits.
- Longest streak shows just the number (no "days").
- Membership badge mockup: `docs/mockups/membership-badges.html` (https://claude.ai/artifact/A2JFcKfxs6wLZVpdk6Gvf1). 10 names (pick: BOATS Captain), 7 icons (pick: gold wheel), extras (glow, gold photo ring, hype shimmer, story hat). Page renamed BOATS Membership (Dec 4): perks = priority help, direct feedback line, members-only theme/card front/card back (overlay pack later, locked when not subscribed), early access to new store items and beta features, the badge. Not gold-focused. Idea noted: BOATS member events in Nashville. Waiting on the owner's name/icon pick before building.

## v325 (Dec 4, 2026)
- Every store row (finishes, backs, overlay packs, themes) and its swipe preview: new items first, cheapest to priciest (Price TBD last), then the one in use, then owned (`chOrd(list,pre,priceIdx,inUse)`).
- Live Radar back = 2,500 (most expensive back).
- Overlay packs: store tile fans all 5 blurred until owned; preview stays blurred until bought. Buying opens a sticker pack (`chStickerFx`): pack tinted in its colors with a STICKERS stamp, tear it, the stack peeks out, then the 5 overlays open in the swipe viewer.
- Theme sounds: 4 even squares (Set, Rest, PR, Save).

## v331 (Dec 5, 2026) prices locked (owner said go)
- Gold: Pouch 500 $4.99, Chest 1,200 $9.99, Vault 2,500 $14.99 (one Legendary).
- BOATS Gold: yearly first $59.99/yr (crossed $89.99, "Save 37%") or $7.99/mo (crossed $12.99), 7-day free trial, "Early member price. Lock in this price for as long as you stay a member." (`goldOpen`, `gold-plan`).
- Members list (v332): 1,000 gold every month, double daily chest gold, early access to beta features, early access to new items, priority feedback, verified checkmark, the gold set (card front and back, theme, sticker pack). GLP-1 tracker left off the list until its post-launch update.
- GLP-1 / peptide tracker is a members feature: non-members see a locked card with "Unlock with BOATS Gold"; pep-setup / pep-log gated. Still hidden until PEP_LAUNCH (planned ~1 week after app launch).
- Owner must really raise the price for new members later, or the crossed-out price is misleading. Advice given: early-member price for launch + ~90 days, then $9.99/mo / $69.99/yr, later $12.99 / $89.99.
- Not built: "Strength insights" (owner hasn't answered). Real billing (StoreKit / Play Billing) not built.

## v333 (Dec 5, 2026) Strength Insights (BOATS Gold)
- New Progress card `ins` (`insCard`, `insData`), shown only where `tcAllowed()` (owner in the app until launch). Free cards (Strength chart per lift + overall score, weekly volume, Rep PRs, calendar, weigh-ins) stay free.
- Gold card: This week (lifted vs last 4 weeks, best week), Muscle balance (sets per Chest/Back/Legs/Shoulders/Arms/Core in the last 7 days with a flag), 1-rep max trends for the top 3 lifts (weekly estimated max line, "at this pace you hit X in ~N weeks", strongest day, best set), Plateau alerts (no gain in 3 weeks).
- Non-members: the card is blurred with "Unlock with BOATS Gold". Added "Strength Insights" to the BOATS Gold list.
- Overview page of all membership/price changes: `docs/mockups/gold-and-insights.html`.

## Status
- v329: BOATS Gold pop-up (`goldOpen`): ~~$19.99~~ $13.99/mo, new members $9.99 first month; priority feedback, exclusive items, early access, verified check, beta features; Gold set members-only (`GOLD_ONLY`, `goldLock`, v330): Gold Legendary finish + Gold Legendary back (f:legendary), All Gold theme, Treasure sticker pack (`Pf.member`; owner can toggle the preview). Header chest icon is now a gold loot bag. Owner store reset to brand-new once (`Pf.storeReset1`). Chest-ready notification rescheduled on every app open. Invite row hidden -> store moves up.
- v322: Chest background solid again (`#ask .scrim.chduo`). Card viewer (finishes/backs): name above the card, tier under it (tiers renamed Basic / Rare / Epic / Legendary in `TC_TIER`), unlock, then "x of y"; no hint text, no descriptions. "Missed set" sound + tap at either end of a deck/pager. Smoother: one redraw per frame while dragging, side cards pause animations.
- v321 Chest: one glow behind both pages (on `.chduo`), tab says "Loot", swipe right on Store closes the Chest, invite row X softer with no divider. Speed: 3D chest only redraws when visible and something moves (idle ~20 fps, none when scrolled away or on Loot), pixel ratio max 1.75, store mini cards don't animate.
- v317 Chest: space under the chest fixed (`.chcta` min-height, 1-2-3 + invite row kept while open), lid slams shut + shake then the timer fades in (`chSlamShut`, `st.slam`), knocking before it's ready just shakes (timer hides while knocking). Phone notification when the free chest resets (`chestNotify`, local id 7300, pirate lines, tap opens the Chest). Store/My loot swipe: rAF, sliding pill (`--chp`), soft fade. Ice card: drops slide down and run off (`b.drip`), haze; Fire card: flicker + embers/ash rising (`tcEmbers`).
- v308 (Dec 4): overlay packs = owner's 5 picks each (`CH_OV_PICKS`, indexes 0-4 original designs, 5-24 = concepts):
  Gym Rat: Rack Hog, Gym Rat, Reps, Pump Meter, Rat Report. Gym Baddie: Glute Day, Pump Report, Baddie Monthly, Hot Girl
  Walk, Baddie Board. Pirate: Captain's Log, Ship's Log, Loot, Crew Board, Cannon Power. Treasure: Gold Streak, Treasure
  Hauled, Loot Count, Gold, Dig Deep. Deep Sea: Depth Board, Dive Log, Sonar, Pressure Gauge, Into The Deep.
  Owner may change picks later: just edit `CH_OV_PICKS`. Every pack overlay now draws inside a centered 4:5 box on any
  canvas (`drawPackOv` self-centers), and all previews are 4:5. Sheet: docs/mockups/overlay-picks-v308.png.
  Owner asked to also see the ORIGINAL 5 designs per pack as options (not shown on the concepts page) - offer next.
- v300-v301 (Dec 3, same branch, NOT on main yet):
  - 20 overlay concepts PER PACK (100): `OV_LAYOUTS` (ring, corner, stack, badge, ticket, receipt, stamp, sticker, split, outline, tape,
    scoreboard, arc, frame, marquee, gauge, bars, polaroid, headline, emblem) x `CH_OV_CONCEPTS[pack].w` words + `.ic` icons (`OV_ICON`).
    Ids k-<pack>-5..24, drawn by `drawOvConcept`. Owner picks 5 per pack in the overlays preview (Copy picks), then they go into the packs.
  - Theme sounds (`TH_SFX`): All Gold coins, Midnight soft synths, Jungle wood knock + marimba, Sunset warm bells. `thSfx(kind)` hooks
    ding (set), restDone (rest), prCue, startCue, saveCue, tickCue; normal sounds when no theme. Hear-it buttons in the theme preview.
  - `thSwitch(k)`: water fills the screen bottom to top in the new theme's colors ("Changing to Jungle"), theme applies while covered,
    "Jungle is on", drains. My loot themes row: Classic BOATS + owned themes, tap = switch the whole app. Buying a theme also uses it.
- v299 (Dec 3, branch `claude/jolly-curie-urpgmx`, NOT on main yet): cosmetics round.
  - Three previews built from the app's own code: `docs/mockups/crew-card-cosmetics.html`, `overlay-packs.html`, `app-themes.html`.
    Published privately: crew card https://claude.ai/artifact/4XpPGrMemBVkzZq7VZyNAp · overlays https://claude.ai/artifact/C12MvazytW6tgHeg7GritL · themes https://claude.ai/artifact/DpLBYtjv2GRkrLsqGovF3H
    Rebuild after any cosmetics change: `python3 tools/build-cosmetics-previews.py` (templates in `tools/cosmetics-previews/`).
  - Finishes (`TC_FIN`, tier in field 6): Paper free; Medium 1,000 (Chrome, Carbon, Rose Gold, Deep Sea Blue, Black, Starlight);
    Medium-high 1,500 (Emerald, Fire, Gold, Monogram Tilt, Legendary Prism); Very high 2,500 (Legendary, Gold Legendary); Holo + Ice price open (null).
    Removed: upright Monogram, Black Marble, Lava, Galaxy.
  - Backs (`CH_BK` is now the one list; `chMatchBacks()` returns []): Radar free; Low 400; Medium 700; Medium-high 1,000; High 1,500-2,000
    (Gold V2 = `f:gold` steering wheel 1,800 > Gold 1,500; Legendary Monochrome = `f:origleg`). Holo back price open. Removed Paper back, `f:monogram`, Marble, Lava, Galaxy.
    Removed/unknown equipped keys fall back to Radar / Paper.
  - Tilt: `tcTiltVars(el,rx,ry)` sets --rx/--ry/--mx/--my/--ang; `.tcard.tilty` materials follow the angle (deck + real card).
    Deck (`chDeck`) auto-tilts the top card on arrival; vertical drag = tilt, horizontal = swipe. Holo = obvious rainbow foil; Ice = frost + drops (`tcDrops()`);
    Prism = white lettering, logo in a dark pill / disc.
  - Overlay packs: order Gym Rat, Gym Baddie, Pirate, Treasure, Deep Sea. Pack detail = original 3 + 2 grid again (`chOvPreview` on `chPager`), deck
    pack cover and the 4-up back removed (`chOvOpen`/`chPackCover` deleted). `drawPackOv` = ONE renderer for store art (`chOvArt` -> `ovPkImg` image)
    and the real photo; layouts 0-4 copy the original preview CSS; 5-8 = 20 new concepts (`CH_OV_CONCEPTS`), not in packs until the owner picks five.
  - Themes (`CH_TH`): All Gold, Midnight, Jungle, Sunset, 800 each, light + dark palettes; `cthApply()` (called in render) sets `data-cth` on the root
    (owner only via `tcAllowed`). Later list `CH_TH_LATER`: Ivory, Deep Sea. Idea for later: theme packs that also change app sounds.
  - Verified: all 16 finishes, 23 backs and 25 pack overlays show the same thing in the preview and when equipped.
- v298: feed header chest icon = option B (banded chest), white with gold glow.
- v297: deck opens on the tapped card (no card peeking on the left); lag fix = no CSS filter while moving (dark
  `.chdk-shade` layer instead), hologram animations paused on cards that aren't on top, only 4 cards built. Feed header chest
  icon white with a gold glow; 6 chest icon options at docs/mockups/chest-icon-options-2.html (owner picked B, v298).
- v294: chest previews are a card deck (`chDeck`, inspired by owner's Wrapped-style videos): drag the top card, it
  tilts and glides off, next ones stacked behind on the right, previous peeks left, tap flips. Used by card finishes,
  card backs and overlay packs (`chPackCover`). Opening a pack (`chOvOpen`) deals its overlays face down; each one spins in
  and fades up with a glow when it becomes the top card. Old `chPager` still used for themes / big overlay view.
- v293: chest Card finishes / Card backs show the whole card (no rounded box trimming the corners). Chest glow forced on
  for the owner to preview: `CHEST_GLOW_PREVIEW = true` in `chestBtn()`; set false to glow only when free gold waits.
- v287 (Dec 3): card, chests, overlay packs and gold are app-only. `tcAllowed()` = false on the website for everyone
  (owner too); in the iPhone/Android apps owner-only until `PERKS_LAUNCH = true` (flip on app launch day).
- v315 live (card perks app-only, owner-only until PERKS_LAUNCH). Store-in-app mockup waiting on the owner's OK.

## Next
- Owner reviews the three v299 previews: picks 5 of the 20 overlay concepts, sees Holo + Ice and sets their prices, OKs the gold numbers per tier,
  confirms "Legendary Monochrome" = the original Legendary back. Then merge the branch to main (owner-only in the apps).
- Owner reviews the mockup. If OK: move the overlay chest icon next to the overlay name (story composer `scname` + end-workout `fgovrow`), remove the floating `.ovchest.sc`,
  pack overlays become real overlays in the swipe list, and the Feed top-bar daily chest icon + sheet.
- Gold Legendary / Chrome / Rose Gold rows are low contrast (not changed this round).
