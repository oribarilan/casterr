## Why

A listener tapped Remove or Played on the Queue row of the episode that was playing. The row left the Queue, but the episode kept playing, and the mini player and Now Playing still showed it. The next episode moved to the top of the Queue and said "Up next" while the old one played on. That breaks the rule that the first Queue item is the episode the player plays. When the old episode reached its end, it was marked played and the next one started, so a removed episode ended up as played. A paused one that was removed did not come back after a restart, because it was no longer queued.

This is not a roadmap milestone. It is a bug fix from daily use after launch.

## What Changes

- When the loaded episode, playing or paused, leaves the Queue because of the listener, the listener is done with it, the same as when it reaches its end.
- If it was playing, the next Queue episode starts at once, as after an episode ends. When the Queue is empty, Cassy says "That's the lot" as she does today.
- If it was paused, it unloads and nothing starts. The bottom bar shows the next Queue episode as it does after a launch: "Up next", or the mini player paused at its saved spot if the listener started it before.
- Played saves the episode as played. Remove saves it as removed and keeps its progress, as it does today.
- This covers every way the listener takes the loaded episode out of the Queue: Played and Remove in the Queue (the action line, the swipe and the long-press menu), Played and Remove on a show page, and Unfollow when the listener also removes the show's queued episodes.

Out of scope: changes that come in from iCloud from another iPhone, Delete on a shared file (it already stops the episode), and any change to how the end of an episode works.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `queue`: the player lets go of the loaded episode when the listener takes it out of the Queue.

## Impact

- `CasterrCore` `Player`: a method that lets go of the loaded episode when it is no longer queued, which shares the hand-over to the next episode with the end of an episode. Core tests with the fake engine.
- `AppModel.change`: calls that method after each change to episodes or follows.
- `CHANGELOG.md` and `MARKETING_VERSION`: patch version 1.0.5.
