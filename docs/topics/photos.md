# Exercise photos

## Rules (owner)
- Exact, accurate photo of that move, on that equipment (Smith bench = a Smith machine photo). No generic sport/style photos.
- Two-frame demos (start + end) preferred. Faces fine. Never replace the original gym demos.
- Free sources only: CC0 / public domain / CC BY / CC BY-SA (BY and BY-SA need a credit line).
- Check every candidate by eye (contact sheet) before adding.

## How it's wired (index.html, around line 3899)
- `EXEQ`: `exerciseId@Equipment` → image stem. `EXIMG`: set of stems that have images.
- `DEMO_ALIAS`: suite / cardio moves that reuse another stem. `ONE_IMG`: stems with only one frame (no flip).
- `IMG_CREDIT`: stem → credit line for BY / BY-SA images.
- Files: `web/public/ex/<stem>-0.jpg` (and `-1.jpg` for the second frame), ~640px, JPEG q82.
- Coverage list: `EXERCISE_DEMOS.md`.

## Tools
- `tools/photos/openverse_search.py <outdir>`: Openverse search (edit the `Q` dict for the moves you want). Runs
  anonymously unless `OPENVERSE_CREDS` points to a credentials JSON (never commit it).
- `tools/photos/wikimedia_fetch.py <outdir> "File:A.jpg|..."`: pulls named Commons files with license + author.
- Both back off on HTTP 429. Go slowly. Network allows commons/upload/thumb.wikimedia.org, api.openverse.org,
  live.staticflickr.com.
- Older bulk tools: `tools/fetch_free_photos.py`, `tools/photo_queries.py` (Free Exercise DB `fx-` images).

## Status (Dec 2, 2026, v259)
- Lifts: every exercise + equipment combo shows a photo (own or closest match).
- Pilates done: Hundred, Single Leg Stretch, Side Plank, Swan. Reformer done: Arms, Straps.
- Cardio done: SkiErg, Burpee, Jumping Jacks.

## Next
- Still missing, Pilates: Roll Up, Leg Circles, Rolling Like a Ball, Double Leg Stretch, Spine Stretch, Saw, Side Kicks,
  Swimming, Mermaid, Leg Pull.
- Still missing, Reformer: Footwork, Hundred, Long Stretch, Elephant, Knee Stretches, Rowing, Standing Lunge, Scooter,
  Side Splits, Jumpboard, Teaser.
- Cardio machines: VersaClimber, Jacob's Ladder, arc trainer.
- Free sources look mostly exhausted for these. Try alternate wording ("matwork", "reformer class", other languages).
  If still nothing: owner films the moves, line illustrations, or paid stock (ask first).
