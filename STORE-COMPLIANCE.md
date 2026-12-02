# BOATS store compliance pack

Prepared Dec 2, 2026. Seller: **Josue Concepcion** (individual), Tennessee, USA. Support: boatsapplication@gmail.com.
Use this when filling in App Store Connect and Google Play Console. Everything marked DONE is live at carrytheboats.app.

## 1. Accounts to open (as an individual)

| Item | Notes |
|---|---|
| Apple Developer Program, **Individual** | $99/year. Enroll with your Apple ID, legal name exactly "Josue Concepcion". No D-U-N-S number needed. Your name shows as the seller on the App Store. |
| Google Play Console, **Personal** account | $25 once. Identity verification with a government ID. **New personal accounts must run a closed test with at least 12 testers for 14 days in a row before applying for production.** Start recruiting testers early (Founding Crew is perfect). |
| Tax and banking | App Store Connect: W-9 as an individual (SSN). Only needed for paid apps or in-app purchases, so it can wait until BOATS Gold. Same for Google payments profile. |
| EU "trader" status (Apple DSA) | If you list in the EU and say you're a trader, your address, phone and email are shown publicly to EU users. Free app with no purchases: you can declare **non-trader** for now, or leave EU storefronts off at launch. Revisit when Gold launches. |

## 2. Required URLs

| Field | URL |
|---|---|
| Privacy Policy | https://carrytheboats.app/privacy (DONE) |
| Terms of Service / EULA | https://carrytheboats.app/terms (DONE; can be used as a custom EULA in App Store Connect) |
| Support URL | https://carrytheboats.app/terms#contact or a simple support page; email boatsapplication@gmail.com |
| Account deletion (Google requires a web link) | https://carrytheboats.app/delete-account (DONE) |
| Marketing URL (optional) | https://carrytheboats.app |

## 3. Policy checklist

| Requirement | Status |
|---|---|
| In-app account deletion (Apple 5.1.1(v), Google) | DONE: Settings → Delete account removes profile, posts, workouts, photos, messages |
| Web account deletion page (Google) | DONE |
| Terms agreement at sign-up with zero tolerance for abuse (Apple 1.2) | DONE |
| Age confirmation at sign-up (13+, 16+ EU/UK) | DONE in v249 |
| Filter for objectionable text: captions, comments, messages, story replies, bios, names | DONE |
| Report content and users, block users (Apple 1.2) | DONE: post menu, profile menu, chats |
| Act on reports within 24 hours (Apple 1.2) | **You**: check reports daily in the Data center; remove content / ban accounts |
| Published contact info for users | DONE: Settings → Help, legal pages |
| Health and fitness data never used for ads (Apple 5.1.3) | DONE in Privacy Policy and in practice |
| "Not medical advice" disclaimer | DONE in Terms |
| Sign in with Apple (required on iPhone if Google sign-in is offered, 4.8) | **Native build** |
| Marketing emails opt-in only, unsubscribe | DONE (off by default) |
| Workouts hidden instead of deleted, permanent delete still available | DONE v248 (Settings → Hidden workouts) |
| Encryption export compliance | Standard HTTPS only → exempt. Set `ITSAppUsesNonExemptEncryption = NO` in the iOS build. |
| Third-party content rights | Exercise images: Free Exercise DB (Unlicense, public domain). Fonts: Inter / Inter Tight (SIL OFL). Music: only songs with written artist permission. Keep the permission emails. |
| Background audio | Not used. Sounds mix with the user's music. |

## 4. Apple App Privacy ("nutrition label") answers

**Do you or your third-party partners collect data?** Yes.
**Is any data used for tracking?** No (no ad SDKs, no data brokers, no cross-app tracking).

| Data type | Collected | Linked to user | Purpose |
|---|---|---|---|
| Contact Info → Name | Yes | Yes | App functionality |
| Contact Info → Email address | Yes | Yes | App functionality, developer communications (opt-in marketing) |
| Health & Fitness → Fitness (workouts, sets, cardio) | Yes | Yes | App functionality |
| Health & Fitness → Health (body weight, height, injury flags) | Yes | Yes | App functionality |
| User Content → Photos or Videos | Yes | Yes | App functionality |
| User Content → Audio Data (voice messages in chats) | Yes | Yes | App functionality |
| User Content → Other User Content (posts, captions, comments, messages, bio, town) | Yes | Yes | App functionality |
| Identifiers → User ID | Yes | Yes | App functionality |
| Usage Data → Product Interaction (feature counts such as downloads/shares) | Yes | Yes | Analytics (first-party only) |
| Diagnostics | No (unless crash reporting is added to the native build; then Crash Data, not linked, App functionality) |
| Location (precise or coarse) | No (town is typed by the user and optional) |
| Contacts, Browsing history, Search history, Purchases, Financial info, Sensitive info | No |

When Apple Health step reading ships: add Health & Fitness → Fitness for steps (already covered) and the HealthKit usage strings.

## 5. Google Play Data safety answers

- Data collected: Personal info (name, email, user IDs), Health and fitness (fitness info, health info), Photos, Messages (in-app messages), **Audio (voice messages in chats)**, Other user-generated content, App activity (app interactions, in-app posts), **Device or other IDs (push token, Android app)**. Health Connect steps are read on the phone only (not collected). Full field-by-field answers: `native/store/google-play/app-content.md`.
- Data shared with third parties: **No** (Google Firebase is a service provider, which Google does not count as sharing).
- Encrypted in transit: **Yes**. Users can request deletion: **Yes** (in app and at /delete-account).
- Purposes: App functionality, Account management, Developer communications (opt-in), Analytics (first-party).
- Ads: **No ads** at launch. If ads are turned on later, update this form, the privacy policy and add the consent/ATT prompts.

## 6. Age rating

- Apple questionnaire: user-generated content and messaging **Yes** (with moderation, report and block); no violence, gambling, mature themes. Expect **13+**. Terms already require 13+ (16+ EU/UK).
- Google IARC questionnaire: social features / user interaction **Yes**, users can share content and communicate. Expect **Teen**. Target audience: 13 and over (not designed for children, so the Families policy does not apply).

## 7. App Review notes (paste into App Store Connect)

> BOATS is a free workout tracker with a friends feed. Sign in with the demo account below or with Apple.
> Demo account: [CREATE A TEST ACCOUNT AND PUT THE LOGIN HERE]
> User-generated content: posts, comments, stories and direct messages. Users agree to the Terms (zero tolerance for abuse)
> at sign-up. Abusive text is filtered. Any post, comment, story, profile or chat can be reported, and any user can be blocked
> from the ••• menus. Reports reach the developer, who reviews them within 24 hours.
> Account deletion: Settings → Delete account. Health data is used only for app features, never for advertising.

## 8. Before you submit

1. Create the reviewer demo account (with a few workouts and a post) and put the login in the notes above.
2. Screenshots: iPhone 6.9" (1320×2868) and 6.5" (1242×2688); Android phone screenshots + 1024×500 feature graphic.
3. App icon 1024×1024 with no transparency (pick the logo first).
4. Description, keywords, category (Health & Fitness), copyright line: "© 2026 Josue Concepcion".
5. Recruit 12+ Android closed testers and start the 14-day clock as soon as the Android build exists.
6. Keep this file updated if ads, BOATS Gold (in-app purchases) or Apple Health are added: each changes the privacy forms.
