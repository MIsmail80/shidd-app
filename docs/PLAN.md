# Plan and decisions

Last updated: 2026-12-26

## Status

| Phase | State |
|---|---|
| 1. Environment, project, bilingual shell, USB install | Done; owner still to confirm the UI on the phone |
| 2. Alarm | Next; waiting for the owner's go-ahead |
| 3. Workout session | |
| 4. Commitment tracking (completes the first personal version) | |
| 5. Research competitors and pick features | |
| 6. Publishing | |

Repository: `MIsmail80/shidd-app` (public). Work goes on `develop`; `main` stays
empty until the first release. Never commit private details: anyone can read this.

## Decisions

- **Name:** شد حيلك / Shidd, package `app.shidd.workout`. No app with this name
  appeared in a Google Play search; trademarks were not checked. The Dart
  package is still called `workouts` (internal only).
- **Stack:** Flutter, one codebase. Planned: Riverpod for state, Drift (SQLite)
  for data, all on the device with no server or account. Neither is added yet;
  the only setting so far, the language, uses `shared_preferences`.
- **Platforms:** Android now. iOS is postponed, but code must stay compatible.
  Later: Google Play, App Store, Huawei, then TVs (Google TV, LG webOS).
- **Alarms are for phones only.** TVs and any device with alarm problems get the
  app without alarms.
- **Everything is customisable:** days, times, sounds, exercises, counts, rest.
- **Languages:** Arabic and English are always built together. The app follows
  the phone's language, falls back to English, and can be switched in the app.
- **`references/` is local only:** never tracked by Git, on the owner's request.
- **Test phone:** OnePlus 10 Pro (NE2213), Android 16, OxygenOS 16, arm64.

## Base workout

From `references/workouts.jpg` (local only, not in Git), about 20 minutes without equipment: 40 push-ups,
40 squats, 50 jumping jacks, 50 mountain climbers, 20 crunches, 20 leg raises,
1 minute plank. The character in that picture resembles Spider-Man, so original
artwork is needed before publishing.

## Phase 2: alarm

First, create a permanent signing key, kept out of Git and backed up by the
owner. Changing the key requires uninstalling the app once.

Planned package: [`alarm`](https://pub.dev/packages/alarm) 5.15, wrapped in our
own interface so it can be replaced. It has no repeating alarms, so each
upcoming occurrence must be scheduled separately.

- Continuous sound on the alarm channel with vibration, even on silent.
- Full screen over the lock screen: start workout, or snooze.
- Settings: days, several times per day, sound, volume and fade-in, vibration,
  snooze length and limit, follow-up alarm if the workout is not started, and
  how to stop it (for example after 5 squats).
- A check screen for permissions and OnePlus battery settings, with a
  "test in one minute" button.

Done when, on the phone, it rings while locked, on silent and after a restart.

Known limits: it cannot ring while the phone is off or after a force stop. On
iPhone, strong alarms need iOS 26 AlarmKit and use Apple's own screen. Google
Play may not grant the full-screen permission automatically.

## Later phases

- **3. Workout session:** the seven exercises, counter, plank and rest timers,
  voice guidance, editable counts, order, rounds and rest.
- **4. Commitment:** history, streaks, statistics, backup.
- **5. Ideas:** progressive overload, plans, more exercises, watch support.
- **6. Publishing notes:** iOS builds need macOS (GitHub Actions is an option)
  and a paid Apple account. HarmonyOS 5+ cannot run APKs and needs a community
  Flutter fork. LG's Flutter SDK supports webOS 26 TVs only.

## To do at some point

- Replace the default Flutter icon.
