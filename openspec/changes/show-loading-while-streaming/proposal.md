## Why

On cellular, the listener pressed play on a Queue episode that wasn't downloaded. The first Queue row said "Playing" and the mini player's pause meter moved, but no sound came out. The app sets "playing" when play is pressed and never asks Apple's player whether audio is flowing. While a stream waits for data, at its start or in a stall, the app says "Playing" anyway. The listener picked the word "Loading" for that wait.

This is not a roadmap milestone. It is a bug fix from daily use after launch.

## What Changes

- The audio engine reports when Apple's player is waiting for data (`timeControlStatus` is `waitingToPlayAtSpecifiedRate`), and `Player` exposes it as `isLoading`.
- While it is loading, the first Queue row says "Loading" with a spinner instead of "Playing" and the waveform. The mini player and Now Playing show a spinner in place of the pause meter. Pause still works.
- When audio flows again, "Playing" and the pause meter come back.

Out of scope: why a stream starts slowly or never starts, and a message when loading takes long.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `queue`: the first Queue row says "Loading" while the player waits for data.

## Impact

- `CasterrCore` `AudioEngine`: a waiting callback. `Player`: `isLoading`. Core tests with the fake engine.
- `AVPlayerEngine.swift`: observes `timeControlStatus`.
- `QueueView.swift` (first row caption), `RootView.swift` (mini player), `NowPlayingView.swift` (play button): the spinner.
- `CHANGELOG.md` and `MARKETING_VERSION`: a new patch version.
