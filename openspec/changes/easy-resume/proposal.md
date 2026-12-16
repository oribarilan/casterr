## Why

The listener feels Back a Beat goes back too little: after a quick break it resumes only a breath or two back, and after a long break it goes back the same 2 to 5 seconds, which isn't enough to pick up the thread. Listening tests on real episodes (Planet Money, Radiolab, The Daily, 99% Invisible, and the Hebrew show Weekly Sync) settled a new rule. Resume in the longest silence of a window, not the latest one, and go back further the longer the listener was away. On 200 random mid-sentence pauses across 5 English shows, the longest silence 2 to 6 s back covered the whole cut sentence 51% of the time, against 35% for today's rule. It started after a comma or full stop 54% of the time, against 41%, and went back a median 3.7 s, about 4 words more than today's 2.6 s.

This is not a roadmap milestone. It changes a shipped feature after launch, from daily use. It ships as 1.1.

## What Changes

- Back a Beat is renamed **Easy Resume**, in the app, the README, the website, and `podcast_app_concept.md`.
- Easy Resume resumes in the **longest** silence of a window before where speech stopped, not the latest one.
- A new switch, Easy Resume, in Settings > Playback, on by default, with a short footer:
  - **On**: the window depends on how long ago the pause was. Under 1 hour, 2 to 6 s back. From 1 to 8 hours, 5 to 12 s back. From 8 hours on, 8 to 20 s back.
  - **Off**: always 2 to 6 s back.
- The first time it goes back further than the short step, Cassy's toast says so once: "You were away a while, so I went back a few extra words." Tapping it opens the switch in Settings.
- A new App Store screenshot, panel 5 of 8: "Paused yesterday? / Casterr catches you up.", showing Cassy's toast on Now Playing. The README GIF gets it too.
- Every restart lands in a silence. With no silence in the window, it resumes in the silence closest to the window. It resumes at the pause point only when there is no silence at all or no audio to read.
- Easy Resume works after a relaunch for downloaded episodes. The pause point and the pause time are kept on the iPhone. When the player no longer holds the audio before the pause, it reads it again from the downloaded file. A streamed episode after a relaunch resumes at the pause point, as today. A log line records where each long-break resume found its audio, so the listener's trial shows whether streams need the same.
- **Conflict with `podcast_app_concept.md`**: it says Back a Beat "has no setting". The listener decided to add a switch; this change updates that line.

Out of scope:
- A per-show Easy Resume switch.
- A way to resume at the exact pause point or always far back. The listener chose a single switch over a menu of four choices, to keep it simple.
- A volume fade-in on resume.
- Reading a streamed episode's audio again after a relaunch. It waits for the trial's log lines.
- Changing the App Store promotional text. It stays a fixed description; What's New announces the feature.
- Rendering the teaser again. It doesn't show Back a Beat.
- The App Store description's "Back a Beat" wording. It changes with the 1.1 listing, in App Store Connect, only when the listener says so.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `playback`: Back a Beat becomes Easy Resume, with the longest-silence rule, time-based windows, a setting, resume after a relaunch, and a one-time toast. Saved progress and voice boost name Easy Resume.
- `settings`: an Easy Resume switch in the Playback section.
- `sharing`: clip edges snap to gaps "found the way Easy Resume finds them" (wording only).

## Impact

- `CasterrCore` `Player/BackABeat.swift` becomes `EasyResume.swift`: the windows, the longest-silence pick, and the fallback to the silence closest to the window. `QuietGaps` is unchanged.
- `Player`: keeps the pause point and pause time on the iPhone, and asks the engine for audio again when the in-memory readings don't cover the window.
- `AudioTap`: keeps 30 s of readings instead of 15, enough for the 20 s window.
- `AVPlayerEngine`: reads the loudness of a stretch again from the downloaded file, reusing the clip editor's decode (`ClipFetcher.samples`).
- `UserSettings`: one new Bool with a default, so the store migrates without steps and syncs through iCloud like the other settings.
- `SettingsView`: the Easy Resume switch and footer.
- Cassy's toast: one more message, which opens Settings at Playback when tapped.
- `appstore/screenshots/` and `.github/readme/screens.gif`: an eighth panel.
- `CHANGELOG.md` 1.1, `MARKETING_VERSION` 1.1, `README.md`, `docs/index.html`, `podcast_app_concept.md`.
