# Drive: AI Driving Coach

**An iOS app that scores every drive and tells new drivers exactly what to work on.**
Live on the App Store since August 2026.

[<img src="https://tools.applemarketingtools.com/api/badges/download-on-the-app-store/black/en-us" alt="Download on the App Store" height="44">](https://apps.apple.com/us/app/drive-ai-driving-coach/id6760790937)

<p>
  <img src="screenshots/home.png" width="16%">
  <img src="screenshots/report.png" width="16%">
  <img src="screenshots/card.png" width="16%">
  <img src="screenshots/achievements.png" width="16%">
  <img src="screenshots/weekly.png" width="16%">
  <img src="screenshots/leaderboard.png" width="16%">
</p>

Mount your phone, start a drive, and go. Drive reads GPS and the phone's motion
sensors twenty times a second, and when you park you get a report: an overall
score, a breakdown across braking, acceleration, cornering and smoothness, your
route on a map with every event pinned where it happened, and coaching notes on
what to fix next.

I designed and built it on my own, from the scoring physics to the App Store
listing. The source is private because Drive is a commercial product. This repo
shows how it works, with a few files from the real codebase.

## What I built

| Area | What it does |
|---|---|
| **Sensor scoring** | A 20 Hz IMU + GPS pipeline turns raw acceleration, rotation and speed into braking, acceleration, cornering and smoothness scores. It detects events with minimum durations and cooldowns, measures smoothness as RMS jerk, and adapts its thresholds for learner drivers. |
| **On-device ML** | A CoreML vision model I trained in PyTorch (separate repo, trained on Kaggle GPUs with the comma2k19 driving dataset) adds road context and event detection. It runs entirely on the phone, so no video leaves the device. |
| **Model export checks** | An audit of the app against the training code found three integration bugs (input normalization, a double sigmoid, a remapped event index) that were squeezing every score into a 50–83 range. After fixing them, I added a parity check: every exported model must match the PyTorch original before it ships. |
| **Coaching** | Turns each drive's events and sub-scores into specific notes, not generic tips. |
| **Live Activity** | Lock Screen and Dynamic Island show the live score and drive time while you drive, with no need to touch the phone. |
| **Social** | Game Center leaderboards, tiered achievement badges, weekly trends, and a shareable driver card. |
| **Backend** | Firebase Auth (Apple and Google sign-in), Firestore, and Cloud Functions, with per-user security rules. The same Firebase project powers **Dash**, a web dashboard where driving schools follow their students' progress. |

## Stack

SwiftUI · Swift Concurrency · CoreML · CoreMotion · CoreLocation · MapKit ·
Swift Charts · ActivityKit and WidgetKit · GameKit · Firebase (Auth, Firestore,
Cloud Functions) · PyTorch → CoreML

About 13,000 lines of Swift across the app, the widgets and the Live Activity.

## Code samples

Three files from the production app, unedited:

- [`code/DriveWidgetLiveActivity.swift`](code/DriveWidgetLiveActivity.swift): the Lock Screen and Dynamic Island UI for a drive in progress
- [`code/DriveActivityAttributes.swift`](code/DriveActivityAttributes.swift): the Live Activity's data model and how the app starts, updates and ends it
- [`code/AchievementEngine.swift`](code/AchievementEngine.swift): tiered badges (bronze, silver, gold) computed from a driver's history

## Links

- App Store: https://apps.apple.com/us/app/drive-ai-driving-coach/id6760790937
- Company site: https://www.velantisco.com
