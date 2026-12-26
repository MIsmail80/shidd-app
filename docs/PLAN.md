# Plan and decisions

Last updated: 2026-12-26

## Status

| Phase | State |
|---|---|
| 1. Environment, project, bilingual shell, USB install | Done |
| 2. Identity and motion | Colours, icon and home screen approved |
| 3. Alarm | Waiting for the owner's go-ahead |
| 4. Workout session | Started: one exercise at a time, with counter and voice; owner to test |
| 5. Commitment tracking (completes the first personal version) | |
| 6. Home screen widgets | |
| 7. More exercises | |
| 8. Publishing | |
| Camera rep counting and form check | Postponed with no date |

Repository: `MIsmail80/shidd-app` (public). Work goes on `develop`; `main` stays
empty until the first release. Never commit private details: anyone can read this.

## Decisions

- **Name:** شد / Shidd, package `app.shidd.workout`. Slogan: "شد حيلك" in Arabic,
  "Give it your all" in English. No app called Shidd appeared in a Google Play
  search; trademarks were not checked. The Dart package is still called
  `workouts` (internal only).
- **Stack:** Flutter, one codebase. Planned: Riverpod for state, Drift (SQLite)
  for data, all on the device with no server or account. Neither is added yet;
  the few settings so far use `shared_preferences`.
- **Platforms:** Android now. iOS is postponed, but code must stay compatible.
  Later: Google Play, App Store, Huawei, then TVs (Google TV, LG webOS).
- **Alarms are for phones only.** TVs and any device with alarm problems get the
  app without alarms.
- **Everything is customisable:** days, times, sounds, exercises, counts, rest.
- **Languages:** Arabic and English are always built together. The app follows
  the phone's language until one of the two is picked, and falls back to English.
- **Look:** always dark; black with one strong red, and green only for
  commitment and good form. Very large numbers, and the font Alexandria.
- **Exercise pictures:** our own character, drawn and animated by code. No
  videos for now.
- **`references/` is local only:** never tracked by Git, on the owner's request.
- **Test phone:** OnePlus 10 Pro (NE2213), Android 16, OxygenOS 16, arm64.

## Base workout

From `references/workouts.jpg` (local only, not in Git), about 20 minutes without equipment: 40 push-ups,
40 squats, 50 jumping jacks, 50 mountain climbers, 20 crunches, 20 leg raises,
1 minute plank. The character in that picture resembles Spider-Man, so the app uses its own.

## Phase 2: identity and motion

Ideas taken from the reference videos: huge numbers that count up, one colour
mood per screen, and a wave that fills up rep by rep.

- `app/lib/design/`: colours, font, entrance and count-up motion, rep wave, logo.
  The logo is the shadda of "شدّ", which also reads as a wave of reps.
- `app/lib/figure/`: the character. A new exercise needs one pose function in
  `pose.dart`.
- Screens: home, and an exercise screen with form tips and swiping.
- Motion stops when the phone is set to reduce animations.

Done when the owner is happy with it on the phone in both languages.

## Phase 3: alarm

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

## Phase 4: workout session

Done: on the exercise screen, Start counts from zero to the target in time with
the figure, with pause, start over, three counting speeds, and plank in seconds.
The count follows a rhythm; it does not see the person, as the camera is
postponed. A countdown (3, 5 or 10 seconds) gives time to get into position.

Voice commands: "Start" and "Stop", in English in both app languages, Android 13
or newer, off until turned on. `VoiceCommands.kt` records the microphone and
feeds Android's recogniser, because the `speech_to_text` package stops after a
short silence and beeps. The test phone recognises English offline, but none of
its recognisers supports Arabic.

**Postponed by the owner (2026-12-26):** Arabic voice commands ("ابدأ", "وقف").
They need our own speech model; the sherpa-onnx multilingual one with Arabic is
a 247 MB download, against 17 MB for the whole app. Decide after "Start" and
"Stop" have been tried on the phone.

Still to do: going through all seven exercises in one session, rest timers,
spoken counting, editable counts, order and rounds, a finish screen.

## Later phases

- **5. Commitment:** history, month grid, streaks, statistics, backup.
- **6. Widgets:** today's workout with a start button, and commitment. Planned
  package: `home_widget`; the widgets themselves are native code.
- **7. More exercises:** possible source `namnq/workout-free-videos` on GitHub:
  143 clips with data, CC0, about 59 MB. The clips are AI-generated, so check
  each movement. It has no Arabic, and only push-ups and leg raises match our
  seven. Also: progressive overload, plans, watch support.
- **Camera (postponed):** on-device pose tracking, first `mediapipe_vision`,
  otherwise ML Kit. Start with squats only. It sees joint angles, not back
  rounding or muscle use, and manual counting always stays.
- **8. Publishing notes:** iOS builds need macOS (GitHub Actions is an option)
  and a paid Apple account. HarmonyOS 5+ cannot run APKs and needs a community
  Flutter fork. LG's Flutter SDK supports webOS 26 TVs only.

## To do at some point

- Replace the default Flutter icons for iOS and the web; Android is done.
- Translate the app name on the iPhone home screen; it is English only there.
