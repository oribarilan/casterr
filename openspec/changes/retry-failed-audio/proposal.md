## Why

On cellular, the listener pressed play on a Queue episode that wasn't downloaded, and it never played. 1.0.2 made the wait visible with "Loading", but did not find why the audio never came. A probe in the simulator found it: once an episode's audio fails to load, every later press of play reuses the failed audio. Apple's player can't use failed audio again, so nothing plays, while the app shows the pause button. The app also never asks the server for the audio again. Only playing another episode or restarting the app recovers.

Cellular makes a failure far more likely: a short drop, a timeout, or a handover is enough, and so is a drop in the middle of an episode. The app can also launch in the background, from an iCloud push or a background refresh, and preload the first started Queue episode there. A failure then shows Cassy's message where the listener can't see it.

This is not a roadmap milestone. It is a bug fix from daily use after launch. It ships in 1.0.5 with `done-with-playing-episode`.

## What Changes

- When the listener presses play on an episode whose audio failed, the player loads the audio again from the same spot, then plays. This works from every play button: the mini player, Now Playing, the episode's row, and headphone and car buttons.
- The failure message clears when the audio loads again, so a second failure shows Cassy's toast again.
- A dropped or timed-out connection gets its own message, "The connection dropped before the audio came. Press play to try again.", instead of "Its audio may have moved."

Out of scope: retrying on its own without a press of play, and stalls where the audio is slow but has not failed.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `playback`: play after a failure loads the audio again.
- `look-and-feel`: Cassy's toast names a dropped connection, and says so again after a second failure.

## Impact

- `CasterrCore` `Player`: remembers that the audio failed, and loads it again on the next play. The message for each kind of failure. Core tests with the fake engine.
- `AVPlayerEngine.swift`: no change expected; the player reloads through the existing `load`.
- `CHANGELOG.md`: one more line in the 1.0.5 section.
