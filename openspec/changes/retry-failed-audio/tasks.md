## 1. Player

- [x] 1.1 `Player` remembers a failure and reloads on the next play from the saved position, through `prepare`. Core tests with the fake engine: play after a failed start loads again and plays, play after a failure in the middle resumes at its position, a pause and resume without a failure does not load again, and a second failure sets the message again.
- [x] 1.2 The failure message comes from the error and its underlying errors: offline, dropped connection, or the old message. Core tests for each group, bare and wrapped in an AVFoundation error.

## 2. Check

- [x] 2.1 Run the local flaky-server probe in the simulator: fail, recover, press play, and the episode plays and the server gets a new request. Remove the probe afterwards.

## 3. Release

- [x] 3.1 A CHANGELOG line in the 1.0.5 section. Format, lint, core tests, and the full UI suite.
- [ ] 3.2 Device check on cellular: play a streamed episode, turn on Airplane Mode until Cassy's toast shows, turn it off, press play, and the episode plays.
