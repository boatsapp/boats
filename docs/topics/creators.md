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

## v334 (Dec 5, 2026): creator codes built
- Link `https://carrytheboats.app/?c=noah` saves the code in the browser; the first time the person is signed in (first 14 days only)
  it goes on their profile (`Pf.creator`, published on their card as `creator`). Or they type the code in Settings > Invite (first 14 days).
- Codes live in `CREATORS` (index.html): `noah` = Noah Stefferson. Add a creator by adding a line there.
- Joining with a code gives 500 gold (owner-only preview until launch). One code per person, can't change it later.
- Native app installs from the App Store lose the link, so creators should also say the code out loud / in captions.
- Not built yet: crediting purchases (needs real billing), creator earnings screen, monthly payout report.

## Deal change (owner, Dec 5): revenue only
- No per-user payments. Creators earn only from real revenue: 50% of net revenue from their people for as long as each person
  keeps paying (no 12-month limit). Recruit bonus 10% of net from creators they bring in, also lifetime, paid from BOATS' share.
- Pages: `docs/mockups/creator-program.html` (general, for any creator) and `docs/mockups/creator-noah.html` (Noah's pitch).

## Status (Dec 5, 2026)
- Creator codes live (v334). Noah's link: https://carrytheboats.app/?c=noah, code NOAH.
- Pages published privately: general https://claude.ai/artifact/PnSMdwgpMVxrRT3aHuoaNu, Noah https://claude.ai/artifact/FospHi45aQy8BV53Bzw1vM (owner shares them from the page's Share menu).
- Reminder set for the owner to invite Noah (Dec 5, 5:07 PM Central).

## Next
- Build when billing exists: credit purchases to `creator`, creator earnings screen, monthly payout report.
- Build before launch: Noah's Split as a featured program, Stefferson pack, launch challenge (owner said go on the ideas).
- Draft the DM / pitch to Noah and the one-page creator agreement.
