## 1. The pick

- [x] 1.1 Rename `BackABeat` to `EasyResume` and move `shortestGap` and `quietShare` to `QuietGaps`. Existing core and clip tests pass unchanged apart from the names.
- [x] 1.2 `EasyResume.window(isOn:away:)`: when on, by time since the pause (under 1 h, 1 to under 8 h, 8 h on); when off, always 2 to 6 s. Core tests at 10 min, 59:59, 1:00:00, 3 h, 7:59:59, 8 h and 10 h, on and off.
- [x] 1.3 `EasyResume.resumePoint(pausedAt:readings:window:)`: the longest gap in the window, the later one on a tie, its middle clamped into the window; the gap closest to the window when none is in it; the pause point with no gap. Core tests for every scenario of "Easy Resume" and "Easy Resume window" in the playback spec, with synthetic readings.

## 2. The setting

- [x] 2.1 `UserSettings.easyResume`, on by default, `Library` read and write like voice boost, and the switch in the bug report. Core tests for the default, a change, and the report line.
- [x] 2.2 The Easy Resume switch in Settings > Playback, after Voice boost, with its footer. A UI test that it starts on and stays off when Settings opens again (UI tests keep the store in memory, so a relaunch would reset it).

## 3. The player

- [x] 3.1 `Player` reads the switch in `resume()`, keeps the pause (episode key, position, time) in `UserDefaults` instead of memory, and clears it on a seek, a skip, a new episode, and play. Core tests with the fake engine and a fake clock: the time since the pause picks the window, off always uses 2 to 6 s, a seek or second pause still resumes at the new position, and a stored pause for another episode is ignored.
- [x] 3.2 After a launch, `load(_:)` keeps a stored pause that matches the loaded episode and position. Core test: a new `Player` with the same defaults resumes with the 8 to 20 s window 10 hours later.
- [x] 3.3 `AudioTap` keeps 30 s of readings.
- [x] 3.4 Engine `loudness(ofFile:from:to:)` decodes a stretch of the downloaded file with `ClipFetcher.samples`; `resume()` uses it when the ring doesn't reach 24 s back and the episode is downloaded, and sets `isPlaying` before it waits. A log line for each resume after an hour or more says where the readings came from. Core tests with the fake engine for: ring readings used, file readings used, a streamed episode after a relaunch resuming at the pause point.

## 4. The toast

- [x] 4.1 `Player` reports when Easy Resume went back further than 2 to 6 s. With the app in the foreground, Cassy's toast shows the line once, and tapping it opens Settings at Playback; in the background it neither shows nor is used up. Core test for the report; UI test for the toast, its tap, and that it shows once, with a 30 s fixture and `-fastClock` (one second passes as one day) on the player's clock too.

## 5. Words and release

- [x] 5.1 `podcast_app_concept.md`: the Back a Beat line becomes Easy Resume, with the switch and the windows.
- [ ] 5.2 After Apple approves 1.1, in its own commit, because the website goes live when main is pushed: `README.md` "Easy on the ears" names Easy Resume, and the `docs/index.html` table row becomes "Scrub back to find your place." / "Easy Resume picks up a few words back, and further after a long break." The website and README keep the same facts (AGENTS.md, Website).
- [x] 5.3 `openspec/device-checks.md`: the open "Back a Beat" checks become Easy Resume checks, with the old 2x and silence checks kept under the new name.
- [x] 5.4 `MARKETING_VERSION` 1.1 and a 1.1 CHANGELOG section with two lines: "Back a Beat is now Easy Resume, and after a pause it goes back a few words to a real pause between them." and "After a longer break, Easy Resume goes back further, and you can turn that off in Settings."
- [x] 5.5 Format, lint, the 700-line check, core tests, and the full UI suite.
- [x] 5.6 Install on the iPhone. Device checks: a quick pause, a pause of a few hours, a downloaded episode paused overnight with the app closed, a streamed episode paused for a few hours with the app left open, the same overnight pause with the switch off, and the toast from Now Playing and from the mini player. Move any check not done to `openspec/device-checks.md`.
- [ ] 5.7 The eighth screenshot panel, "Paused yesterday? / Casterr catches you up." with Cassy's toast on Now Playing, rendered from the twin like the other seven, as panel 5 in `appstore/screenshots/` (the later panels move up one), and the README GIF rebuilt with it. Commit it with 5.2, after Apple approves 1.1.

## Workflow follow-up

- With the 1.1 listing, in App Store Connect, when the listener says so: the description's EASY ON THE EARS line names Easy Resume, and the eight screenshots go up in order.
- Not affected: the App Store screenshots, the README GIF, the live teaser, and the social image don't show Back a Beat. The parked 3D teaser (`add-teaser-3d`) has a camera move for an older storyboard's Back a Beat moment; if that change resumes, its storyboard follows the current teaser, which has none.
- Archive after the listener approves the result, then run `openspec validate --specs --strict`.
