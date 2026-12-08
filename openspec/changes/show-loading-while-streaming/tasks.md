## 1. Player

- [x] 1.1 Add a waiting callback to `AudioEngine` and `isLoading` to `Player`; the fake engine reports waiting. Core tests: waiting shows loading, audio flowing clears it, pause clears it.
- [x] 1.2 `AVPlayerEngine` observes `timeControlStatus` and reports waiting.

## 2. Screens

- [x] 2.1 First Queue row: "Loading" with a spinner while loading.
- [x] 2.2 Mini player and Now Playing: a spinner in place of the pause meter while loading.

## 3. Release

- [x] 3.1 Patch version and CHANGELOG line. Lint, core tests, Queue and Now Playing UI tests.
- [ ] 3.2 Device check on cellular: a streamed episode shows "Loading", then "Playing" when sound starts.
