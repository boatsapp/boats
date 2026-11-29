# BOATS social post templates

## Owner's style preferences (follow these for every new post)
- **Favorites:** Gold Poster (gold + black) was the pick for the 100-lifter post; Blue Deep Water is the other favorite; Gray Glass is the original reference. Start new posts from one of these three, not a new style.
- **Look like the app:** same fonts (Inter Tight headlines, Inter body, Bebas Neue only for the poster style), the app's dark grays and glass panels, and the real gold / silver anchor badges from Founding Crew and Early Crew.
- **Color:** gold for the hero number and key words, silver for Early Crew, blue only in Deep Water. No orange or red accents.
- **Wording:** anchors are free. Say "claimed", "join", "grab yours". Never "sold out", "buy" or anything that sounds paid.
- **Format:** 3-slide portrait carousel, 1080×1350, exported at 2× (2160×2700) as PNG for download.
- **Voice:** short, thankful, a little boat humor ("carrying the boats", "all aboard"). Name the milestone in the eyebrow (e.g. "2 days in").

The three primary styles for BOATS Instagram posts. Each file is a 3-slide portrait carousel
(1080×1350, rendered at 2× to 2160×2700 for a crisp upload).

| File | Style | Look |
|---|---|---|
| `gray-glass.html` | **Gray Glass** (original) | Dark gray glass, big gold number, gold and silver anchor badges. Matches the app. |
| `blue-deep-water.html` | **Blue Deep Water** | Deep navy, glowing boat, blue wave lines, gold headline. |
| `gold-poster.html` | **Gold Poster** | Near-black gym poster, condensed uppercase type, gold label bars. |

`examples/` holds the finished "100 lifters in 2 days / Founding Crew full / Silver anchors live" carousel in all three styles.

## Making a new post
1. Copy a template (e.g. `cp gold-poster.html my-post.html`).
2. Edit the text inside each `<div class="s …">` (one div = one slide). Add or remove slide divs as needed.
3. Render: `node render.js my-post` (needs Playwright, already installed in Claude cloud sessions).
4. PNGs land in `out/` (git-ignored).

Brand colors: gold `#F6D58A → #C99A3B`, silver `#F2F4F6 → #A9B0B8`, ink `#0E0E0D`, blue `#5BC0EB`, navy `#071823`.
Fonts: Inter Tight (headlines), Inter (body), Bebas Neue (poster).
