## Why

A listener reported that after a short interruption, such as a one-minute call, Easy Resume goes back two to four words, which is annoying. After a minute away you still have the sentence in mind, so hearing it again sounds like a stutter. Today any pause under an hour gets the same 2 to 6 s step back as a 50-minute break.

This is not a roadmap milestone. It's a fix from listener feedback after 1.3, shipped as 1.3.1. The listener decided on 2026-12-20: under 5 minutes goes back as little as possible, and so does the Easy Resume switch off. They also set the rule for every step: Casterr always resumes inside a silence that starts before the pause point, never inside a word. Only how far back it goes depends on the time away.

## What Changes

- Every resume lands inside a silence that starts before the pause point. It never lands inside a word, and never at or after the pause point. With no silence in the audio (for example music under the voices), it lands at the quietest moment it may use. Today such a resume stays at the pause point. Only a resume with no audio at all (a streamed episode after the app was closed) stays at the pause point.
- A pause under 5 minutes resumes in the latest silence before the pause point: the one the pause fell in, or else the pause between words before the cut word. Usually at most one word plays again.
- With Easy Resume on, 5 minutes to under 1 hour keeps the 2 to 6 s window; 1 to 8 hours and 8 hours or more stay as they are.
- With Easy Resume off, every pause resumes in the latest silence before the pause point, however long the listener was away.
- The Settings footer and the website line say the new behavior.

Out of scope: changing the longer windows, a setting for the 5-minute line, a shorter silence than 0.15 s, finding words by speech recognition, and Cassy's toast (it still shows the first time Easy Resume goes back further than 2 to 6 s).

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `playback`: Easy Resume (always in a silence before the pause point; its scenarios that play again a minute later now play again 10 minutes later, Interruption names a 10-minute call, and No quiet gap resumes at the quietest moment) and Easy Resume window (the short step under 5 minutes and with the switch off).
- `settings`: Easy Resume setting (the footer, and what off does).

## Impact

- `CasterrCore/Sources/CasterrCore/Player/EasyResume.swift`: the short step, its 5-minute line, and the quietest-moment fallback.
- `CasterrCore/Tests/CasterrCoreTests/EasyResumeTests.swift` and `EasyResumePlayerTests.swift`: tests for the new step and the switch off.
- `Casterr/Screens/SettingsView.swift`: the Playback footer.
- `podcast_app_concept.md`, `docs/index.html`, `project.yml` (1.3.1) and `CHANGELOG.md`.
