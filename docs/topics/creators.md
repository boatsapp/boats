# Creators / influencer program

Goal: get fitness influencers (first: **Noah Stefferson**, ~200K followers) to push BOATS with their own code or link,
and have them bring in other creators.

## The deal (draft, owner deciding)
**Founding Creator** (first ~10 creators):
- **50% of net revenue** (after Apple/Google's cut) from every person who joins with their code or link:
  gold purchases + BOATS Gold memberships, for **12 months** from that person's sign-up. Monthly payout.
- **Lifetime BOATS Gold** for the creator.
- **Their own item in the store**: a named overlay pack or card finish (e.g. "Stefferson" pack); their share covers sales of it too.
- **Creator badge** next to their name on the feed + a "Creator" spot in Explore.
- **Recruit bonus**: 10% of the net revenue from creators they bring in (paid by BOATS, not taken from the other creator), 12 months.
- **Perk for their followers**: joining with the code gives 500 bonus gold + 14-day Gold trial instead of 7.

Why net, not gross: Apple/Google keep 15% (small business program, under $1M/yr) to 30%. 50% of gross would leave BOATS
with ~20-35%, and almost nothing after refunds. 50% of net is still one of the best deals out there (typical: 10-30%).

## How it works
- Each creator gets a code (`NOAH`) and a link: `carrytheboats.app/?ref=noah` (store links can't carry codes, so the
  code is also typed during sign-up / in Settings > Enter a code).
- The app already records who invited someone (`ref` on the profile card, used by "Invite a friend, get 500 gold").
  Creator codes extend that: a code maps to a creator, and every purchase by that user is tagged with the creator.
- Creator dashboard (in the app, only for creators): sign-ups, paying members, gold sales, money earned this month.
- Payout: manual at first (monthly report from the purchase records, pay by PayPal / Zelle / Stripe), later Stripe Connect.

## Rules to cover
- FTC: creators must disclose (#ad / "paid partnership" / "I earn from my code").
- Tax: anyone paid $600+ in a year needs a W-9 from them and a 1099-NEC from the owner.
- A one-page creator agreement: share %, 12-month window, monthly payout with a $25 minimum, no self-referrals,
  refunds and chargebacks deducted, either side can end it with 30 days' notice (earned money still paid).
- Real purchases need StoreKit / Play Billing first (not built), so payouts start after billing is live.

## Status (Dec 5, 2026)
- Plan drafted, nothing built. Reminder set for the owner to invite Noah (Dec 5, 5:07 PM Central).

## Next
- Owner picks the deal terms (share %, window, recruit bonus, follower perk).
- Build: creator codes + `?ref=` links on sign-up, tag purchases with the creator, creator dashboard, monthly payout report.
- Draft the DM / pitch to Noah and the one-page creator agreement.
