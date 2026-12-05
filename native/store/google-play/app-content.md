# Google Play "App content" answers (copy-paste)

Play Console → BOATS → **Policy and programs → App content**. Answer each section below. These match the Android build
on branch `native-android` (permissions checked in the built app on Dec 2, 2026) and `STORE-COMPLIANCE.md`.

## Privacy policy
`https://carrytheboats.app/privacy`

## Ads
**No, my app does not contain ads.**

## App access
**All or some functionality is restricted** (sign-in needed). Add instructions:
- Name: `Reviewer account`
- Username / password: a Google test account you create only for reviewers (Google reviewers sign in with Google).
- Note: `Tap "Continue with Google" and use the account above. The account already has workouts, a post and a follower.`
> Owner: create a fresh Gmail like `boats.review@gmail.com`, sign in to BOATS once, log 2-3 workouts and one post.
> Never use your personal account here.

## Content rating (IARC questionnaire)
- Category: pick **"All other app types"** (BOATS is a fitness app with social features), then answer:
- Violence, fear, sexuality, language, drugs, gambling: **No** to all.
- **Users can interact or exchange content: Yes** (posts, comments, direct messages).
- **Shares user location with other users: No** (town is typed by the user and optional; no GPS).
- **Allows purchases of digital goods: No.**
- Expected result: **Teen / PEGI 12**, with the "Users interact" notice.

## Target audience and content
- Target age groups: **13-15, 16-17, 18 and over** (not under 13).
- Appeals to children? **No.** (Not a Families app, so the Families policy doesn't apply.)

## News app
**No.**

## Data safety
| Question | Answer |
|---|---|
| Does your app collect or share any of the required user data types? | **Yes** |
| Is all of the user data collected by your app encrypted in transit? | **Yes** |
| Do you provide a way for users to request that their data is deleted? | **Yes** (in the app, and at https://carrytheboats.app/delete-account) |

Data types (all **Collected**, **not Shared**, **not processed ephemerally**, **required** unless noted):

| Category → type | Optional? | Purposes |
|---|---|---|
| Personal info → **Name** | Required | App functionality, Account management |
| Personal info → **Email address** | Required | App functionality, Account management, Developer communications (opt-in emails) |
| Personal info → **User IDs** | Required | App functionality, Account management |
| Health and fitness → **Fitness info** (workouts, sets, cardio) | Required | App functionality |
| Health and fitness → **Health info** (body weight, height, injury notes) | Optional | App functionality |
| Photos and videos → **Photos** | Optional | App functionality |
| Messages → **Other in-app messages** (DMs, comments) | Optional | App functionality |
| Audio → **Voice or sound recordings** (voice messages in chats) | Optional | App functionality |
| App activity → **App interactions** | Required | App functionality, Analytics |
| App activity → **Other user-generated content** (posts, captions, bio, town) | Optional | App functionality |
| Device or other IDs → **Device or other IDs** (push notification token) | Optional | App functionality |

**Not collected:** location, contacts, calendar, files, web browsing, financial
info, and **steps from Health Connect** (read and shown on the phone only, never uploaded). If that ever changes,
update this form first.

"Shared" = No for everything: Google Firebase stores the data for BOATS as a service provider, which Google doesn't
count as sharing.

## Health apps declaration
- Does your app have health features? **Yes.**
- Pick: **Fitness and wellness → Activity and fitness tracking** (and **Physical activity / workout logging**).
- Not a medical device, no medical claims.

## Health Connect permissions declaration (UPDATED Dec 5: 3 permissions)
Since commit c2b3f45 (Dec 4) the build also reads **heart rate** and **active calories** (workout summary from a watch/ring:
avg + max heart rate and kcal saved with the workout; samples not stored). Play Console asks for each:
READ_STEPS, READ_ACTIVE_CALORIES_BURNED, READ_HEART_RATE. Owner filled them on Dec 5 with per-permission texts
(steps: shown on phone only; heart rate / calories: totals saved with the user's workout history, never shared/sold/ads).
Data safety: covered by Health info + Fitness info (collected, not shared).

### Original (steps only) section

Play Console asks for this because the app requests `android.permission.health.READ_STEPS` (the **only** Health Connect
permission in the build; the plugin's other ~45 health permissions are stripped on purpose).

| Field | Answer |
|---|---|
| Permission | **Read steps** (`READ_STEPS`) |
| Use case | **Fitness and wellness: Activity tracking / goal setting** |
| Description (paste) | see below |
| Privacy policy link | `https://carrytheboats.app/privacy` (section 3 covers Health Connect) |
| Is the data shared with third parties? | **No** |
| Is the data used for ads or sold? | **No** |

Description to paste:
```
BOATS is a workout tracker. With the user's permission, BOATS reads today's step count from Health Connect to show a daily step goal on the Today screen: steps so far, the user's goal, and a small celebration when the goal is reached. The user turns this on from the Today screen or Settings > Connections and can turn it off at any time. Step data is read only while BOATS is open, is shown only to the user on their own phone, and is not uploaded to our servers, shared with third parties, sold, or used for advertising. BOATS does not write any data to Health Connect and requests no other health data types.
```

Tip: Google often asks for a short **screen recording** of the permission flow. Record: Today screen → Connect →
Health Connect sheet → allow Steps → step card showing the count. (Needs the Android website update live first.)

## Sensitive permissions in the build (nothing else to declare)
| Permission | Why | Play form needed? |
|---|---|---|
| CAMERA | Take photos for posts, profile and DMs | No |
| RECORD_AUDIO | Voice messages in chats (live now) and videos with sound (later) | No |
| POST_NOTIFICATIONS | Likes, comments, messages, rest-over alerts | No |
| SCHEDULE_EXACT_ALARM | Rest-over alert fires exactly when the rest timer ends | No (only USE_EXACT_ALARM needs a form, and it's removed) |
| health.READ_STEPS | Daily step goal | **Yes**, the Health Connect declaration above |
| Photo library | Not requested: BOATS uses Android's Photo Picker, so **no** Photo and Video Permissions form | No |
| Advertising ID | Removed from the build | Answer **No** to "Does your app use advertising ID?" |

## Financial features, government app, COVID-19 apps
**No / No / No.**

## Account deletion (Data safety form asks for the URL)
`https://carrytheboats.app/delete-account`
