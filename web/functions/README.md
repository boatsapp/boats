# BOATS push notifications (Firebase Cloud Functions)

Sends pushes to the iPhone + Android apps through Firebase Cloud Messaging (owner's pick, Dec 3 2026).

| Function | Watches | Sends |
|---|---|---|
| `pushReactions` | `reactions/{actor}` | first like in 30 min right away, comments on your post, replies to your comment, @mentions |
| `pushLikeSummary` | every 30 min | "@x and N others liked your posts" for likes held back |
| `pushFollows` | `people/{uid}` | "@x started following you" |
| `pushMessages` | `threads/{from_to}` | DMs (photo / voice / story reply aware) and hypes |

- Tokens and settings: `devices/{uid}` = `{ android:{token,at,tz}, ios:{token,at,tz}, prefs:{likes,comments,mentions,follows,hypes,dms, quiet:{start,end}|false} }`.
  All categories on by default; quiet hours 22:00-07:00 in the person's time zone (DMs still arrive). Blocked people never trigger pushes.
- Dead tokens are removed automatically. Android pushes use the `boats_social` channel, BOATS icon, green #3FD39A.
- `pushq/{uid}` holds held-back likes (no client access; functions only).

## Going live (owner OK needed: pushing main deploys)
**Important:** main already has a 5-minute push job (`.github/workflows/push.yml` + `tools/push-sender.mjs`, v304). Deploy
these Functions OR keep that job, never both: in the same change that deploys the Functions, delete/disable push.yml.

1. Owner: Firebase console → project boats-40d0f → bottom-left **Upgrade** → **Blaze** (pay as you go, add a card). At BOATS's size the
   free monthly allowance covers it (expected $0). Set a budget alert: Google Cloud console → Billing → Budgets & alerts → $5.
2. Owner: Google Cloud console → IAM → the service account used by the `FIREBASE_SERVICE_ACCOUNT` GitHub secret → add roles
   **Cloud Functions Admin**, **Service Account User**, **Cloud Scheduler Admin**, **Artifact Registry Administrator**, **Cloud Build Editor**.
3. Ship: merge `web/functions`, `web/firebase.json` and `.github/workflows/push-functions.yml` to main. The "Push notification functions"
   workflow deploys them (separate from the site deploy).
4. iPhone: upload the APNs key (.p8) in Firebase → Project settings → Cloud Messaging (the iPhone session has the steps).

Test locally: `node -e "process.env.GCLOUD_PROJECT='boats-40d0f'; require('./index.js')"` loads all four functions.
