# Waiting on the native (App Store / Play Store) app

Things BOATS can't do as a web app, to build once it ships as a native app.

## Step goal with live steps
- Optional **step goal** in setup (Goal step) and in Settings.
- Read today's steps from **Apple Health** (HealthKit) on iPhone and **Health Connect** on Android, with the user's permission.
- Show a slider/progress bar on the workout (Lift) tab: steps so far → goal, with a small celebration when the goal is hit.
- Why not now: web apps (including Home Screen apps) have no access to Apple Health or Health Connect.

## Other native-only items already discussed
- Photo picker that opens the library directly (no "Choose File" option).
- Push notifications that don't need the Home Screen install.

## Must be in the FIRST store build (owner confirmed, Nov 30 2026)
Adding any of these later means a new App Store / Play Store update, so they go in from day one:
- **Camera** (photos now, videos later) and **photo library** (read, and save images/videos).
- **Microphone** (short videos with sound, coming later).
- **Apple Health (HealthKit)** on iPhone and **Health Connect** on Android: read steps for the future step counter.
- **Push notifications** (likes, comments, DMs, reminders).
- **Ads readiness**: App Tracking Transparency prompt text on iPhone, Google's consent form (UMP) for EU users,
  and the ad network SDK if possible, so ads can be turned on later. Update the privacy policy and store privacy labels to match.
- **Widget foundation**: App Group shared storage so a widget can read the current workout.
- Standard Apple and Google policies: Sign in with Apple (required alongside Google sign-in), in-app account deletion,
  report and block for user content, word filter, terms + zero tolerance at signup, support contact, privacy policy.

## Widget (owner wants it, build after launch or in the first build)
Home Screen / Lock Screen widget that shows the current workout:
- **Rest timer** counting down (best as a Live Activity on the Lock Screen and Dynamic Island).
- **Tap the set you're on** to mark it done.
- **Switch between exercises** with next/previous buttons (iPhone widgets allow taps but not swipes).
Android gets a matching widget. This is native code, so it ships with a store update.

## Can update live (no store review), as long as the permissions above are in the first build
- Stories, overlays, design, new screens, feed changes, bug fixes.
- **Short videos** (record, post, play), since camera and microphone are already allowed.
- **Artists on BOATS music**: the owner sends approved song files and they're added to the library live.
  Only songs with written permission from the artist.
- Turning ads on, if the ad SDK and tracking prompt are already in the build.

## Audio rules (owner confirmed)
- BOATS sounds (set done, rest over, PRs) must **mix with** the user's Spotify / Apple Music and never pause or duck it.
  iPhone: audio session "ambient" (mix with others). Android: play without taking audio focus.
- **No background audio.** Post music clips (Artists on BOATS) play only while the app is open and stop when the phone locks
  or the app closes. Do not enable the background audio capability.
- Rest-over alerts when the app is closed come from **local notifications**, not audio.

## Money
- **No paid features or in-app purchases at launch.** Goal is as many free users as possible. Ads stay switched off but ready.
