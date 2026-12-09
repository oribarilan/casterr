## 1. Player

- [x] 1.1 Move the hand-over in `episodeEnded` (sleep timer, next episode, queue ran out) into one private method. Add `letGoIfUnqueued()`: no change while the loaded episode is queued; otherwise save progress, then hand over if playing or unload if paused. Core tests with the fake engine for each scenario in the spec delta: played and removed while playing, the last one removed, removed while paused, the end-of-episode timer, and another episode removed.

## 2. App

- [x] 2.1 `AppModel.change` calls `letGoIfUnqueued()` after the work when the areas include episodes or follows, before the bump. UI test: Remove on the playing first Queue row starts the next episode, and the first row reads "Playing" for it.

## 3. Release

- [x] 3.1 Patch version 1.0.5 and a CHANGELOG line. Format, lint, core tests and the Queue UI tests.
- [ ] 3.2 Device check: Played and Remove on the playing and the paused episode, in the Queue and on a show page.
