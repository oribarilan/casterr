## 1. Always in a silence

- [x] 1.1 `EasyResume`: `window(isOn:away:)` returns a step, `.nearest` under 5 minutes and always with the switch off, else `.window` with today's three windows. `resumePoint` with `.nearest` takes the latest silence that starts before the pause point (the one the pause fell in, at the middle of its part before the pause). Core tests: the steps by time away (4:59 and 5:00 included), off at any time, the latest silence over a longer earlier one, words run together go back to the silence before them, a pause in a silence plays nothing again, and never at or after the pause point.
- [x] 1.2 `EasyResume`: with no silence in the readings, the middle of the quietest 0.15 s in the window, or in the last 2 s for `.nearest`; with no readings, the pause point. Replace `noQuietGapResumesAtThePausePoint` with tests for both steps; keep `noReadingsResumesAtThePausePoint`.
- [x] 1.3 `EasyResumePlayerTests`: tests that expect the 2 to 6 s window move the clock 10 minutes before resuming; add a 1-minute break that goes back to the latest silence, and update the switch-off test to the latest silence with no toast. Run all core tests.

## 2. Words

- [x] 2.1 `SettingsView` Playback footer: "Casterr always resumes between words. With Easy Resume on, it goes back more the longer you were away." Check the Settings UI tests that read it.
- [x] 2.2 `podcast_app_concept.md` Easy Resume line, and the website line in `docs/index.html`: "Easy Resume picks up at a pause between words: right where you left off after a quick pause, a few words back after a break." The README line stays as it is.
- [x] 2.3 `project.yml` 1.3.1 and a `CHANGELOG.md` 1.3.1 section: "Easy Resume is adjusted based on listener feedback."

## 3. Checks

- [x] 3.1 Format, lint, the 700-line check, core tests and the full UI suite.
- [x] 3.2 Add to `openspec/device-checks.md`: on the iPhone, pause mid-word for 1 minute and play: playback starts at the pause between words before the cut word, and no word starts cut; pause for 10 minutes: a few words play again.

## Workflow follow-up

- After the listener approves, archive the change and run `openspec validate --specs --strict`.
