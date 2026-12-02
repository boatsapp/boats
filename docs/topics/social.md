# Social: feed, hypes, DMs, activity, stories

## Rules (owner)
- Workouts without a photo never go on the main feed. Removing a workout's photo makes it private.
- **Hypes**: only between mutual follows (`mutualFollow(u)`). 💪 emoji. They show only in Activity → Hypes, plus a
  💪 pop-up banner. Chat header shows "💪 Sent x · Received y" next to the name, only if hypes exist between the two.
- Pins on profile: up to 5, "Pinned @username" feedback. Hold a post to pin; hold and drag to reorder (`Pf.postOrder`).
- Feed rings are always white.

## Code pointers (index.html)
- `myActivity` (~3272): likes, comments, follows, hypes (kind `'hype'`).
- `hypeCounts`, `hypeN`, `isHype`, `mutualFollow` (~3420). Action `A['gym-ask']` sends a hype.
- DMs: messages / requests with a pull bar; search bar opens full width only after tapping the magnifying glass.

- Profile: a posted workout shows only on the public grid; the lock tab lists only private (unposted) workouts (v266).
- Hold-and-drag posts follow the finger; pinned posts stay on the top row (popup if you try to drop there) (v266).

## Status
Shipped through v259. **Stories** are built on the `stories-preview` branch but not live yet.

## Next
- Stories wait until ~3,000 active users (owner, Dec 2). Then ship (add the 8 new story overlay designs first, see `BACKLOG.md`).
- Moderation queue for reports (owner must act on reports within 24h for Apple).
