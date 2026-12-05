# BOATS: notes for Claude

BOATS is a workout + social web app (PWA) at https://carrytheboats.app. Owner: Josue Concepcion (username **swaizy**),
publishing as an individual (no LLC), Tennessee. Talk to the owner in plain, non-technical language.

## Topic notes: read the matching one first
The owner jumps between topics. When a message is about one of these, **read that file before doing anything**, and
**update its "Status" and "Next" sections before you finish** so the next session starts fast.

| Topic | File | Covers |
|---|---|---|
| Exercise photos | `docs/topics/photos.md` | demo photos per exercise/equipment, the daily photo search |
| Trading card | `docs/topics/trading-card.md` | the paper/shiny profile card, reveal, tear animation, story video |
| Store launch | `docs/topics/store-launch.md` | Apple + Google accounts, compliance, listings, native app (Capacitor) |
| Social | `docs/topics/social.md` | feed, posts, hypes, DMs, activity, stories, follows |
| Workout screens | `docs/topics/workout.md` | session screen, suites, timers, streak rings, workouts list, profile |
| Creators | `docs/topics/creators.md` | influencer codes/links, revenue share, Noah Stefferson |
| Brand & design | `BACKLOG.md` (Brand section) | logos, icons, boot radar, design canvases |

Other references: `BACKLOG.md` (owner's wishlist), `NATIVE-APP-TODO.md`, `STORE-COMPLIANCE.md`, `EXERCISE_DEMOS.md`.
If a topic isn't listed and grows past one message, add a new file in `docs/topics/` and a row here.

## Standing rules from the owner
- **Pushing to `main` deploys live.** Only push when the change is wanted live; hold if the owner says to.
- **Native app: GO.** The owner said go on Dec 2, 2026 ("start creating the Android version ... and the Apple version").
  Build on branches `native-android` / `native-ios` only, never push native work to main.
- Exercise photos: **exact, accurate photos of the move only**, matching the equipment. No generic gym/sport photos.
  Never replace the original gym demos. Two-frame demos preferred; faces are fine.
- Trading card, treasure chests, overlay packs and gold are **app-only, never on the website** (`tcAllowed()`, v287).
  In the apps only the owner sees them until launch; on launch day set `PERKS_LAUNCH = true` (owner, Dec 3).
- Peptide / GLP-1 tracker (Progress) is **owner-only until `PEP_LAUNCH = true`** and must stay hidden during App Review
  (owner, Dec 4). Lists FDA-approved medicines plus popular unapproved peptides (labeled "Not FDA-approved"). On launch day, first update the privacy policy + App Store / Play privacy
  answers for medication/health data (checklist in `docs/topics/workout.md`).
- Workouts are **hidden, never deleted** (Settings → Hidden workouts). Photo-less workouts never go on the feed.
- Never commit secrets (Openverse credentials, service accounts). Keep the owner's email out of external requests.
- Destructive actions (deleting data, accounts, branches) need the owner's OK first.

## How the code works
- `index.html` is the entire app (~1.2 MB, one file). `preview.html` is an identical copy; **edit both the same way.**
- `build-web.py` turns `index.html` into `web/public/index.html` (adds Google sign-in, boot screen, charset).
- Version: `BUILD = 'vNNN'` (around line 1764). Bump it on every shipped change.
- UI: global state `S`, profile/prefs `Pf`, data `Store`, social `Social`. Actions live in the map `A['name']`, wired by
  `data-a="name" data-v="value"` attributes. `render()` redraws; `renderSheet()` for bottom sheets.
- New CSS goes right after the comment `/* v223: end workout matches the New post style */` under a `/* vNNN */` header.
- The file is huge: use grep to find the spot, read only that part.

## Ship flow (what "ship it" means)
1. Write a small Python script (in the scratchpad, via the Write tool) that does exact `replace(a, b, 1)` edits on
   **both** `index.html` and `preview.html`, asserting each `a` exists, and bumps `BUILD`.
2. Syntax check the main script block with `node` (`new Function(code)`).
3. `python3 build-web.py`
4. Optional: screenshot with Playwright against `python3 -m http.server 8765` in the repo root (`/preview.html`).
5. Commit `vNNN: short description`, push `main`, then merge `main` into `stories-preview` and push it.
6. `gh run list --limit 3` to confirm the deploy started.
