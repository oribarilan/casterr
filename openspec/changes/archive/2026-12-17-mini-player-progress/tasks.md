## 1. The part heard and the minutes left

- [x] 1.1 `Player` gets `fractionHeard` (position over duration, clamped to 0...1) and `minutesLeft` (rounded up, at least 1), both nil while the duration is unknown. Core tests: 16 of 40 minutes gives 0.4 and 24; 20 seconds left gives 1; no duration gives nil for both; a position past the end gives 1.0.
- [x] 1.2 `NowPlayingView`: the sleep timer's "End of episode" uses `player.minutesLeft`, and `episodeMinutesLeft` goes. Checked by the build and the core tests in 1.1: no UI test reads the sleep timer's detail, because its accessibility label is only the title.

## 2. The mini player

- [x] 2.1 `MiniPlayer` draws the 3 pt tangerine line along its bottom edge, clipped to the capsule, hidden from VoiceOver, and nothing while `fractionHeard` is nil. Check in a simulator screenshot, light and dark, that it sits on the capsule's edge and the rounded ends cut it as in mockup A1. iOS 27 insets the content 5.5 pt above the bar's bottom edge, so the line reaches down by that much, and the bar clips its ends round.
- [x] 2.2 The second line reads "<show> · N min left" when `minutesLeft` is known, and only the show otherwise. UI test `testMiniPlayerOpensFromAnywhere`: after play and pause, the mini player's label ends with " min left".

## 3. Words and release

- [x] 3.1 `podcast_app_concept.md`: the mini player in the look line shows how far along you are and the minutes left.
- [x] 3.2 `MARKETING_VERSION` 1.2, and a `## 1.2` section in `CHANGELOG.md`: "The mini player shows how far into the episode you are and how many minutes are left."
- [x] 3.3 Format, lint, the 700-line check, core tests, and the full UI suite. A video of the mini player playing and after a jump, light and dark, for the listener to approve.

## Workflow follow-up

- Archive after the listener approves the result, then run `openspec validate --specs --strict`.
