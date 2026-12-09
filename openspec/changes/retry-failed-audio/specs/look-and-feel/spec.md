## MODIFIED Requirements

### Requirement: Playback problems in Cassy's toast
When an episode can't stream offline or its audio fails, Cassy SHALL say so in her toast, on any screen, instead of as text in Now Playing. A dropped or timed-out connection MUST get its own message. Each failure MUST show the toast, including a second failure of the same episode.

#### Scenario: Offline
- **WHEN** the listener plays an episode that isn't downloaded while offline
- **THEN** Cassy's toast says "You're offline, and this one isn't downloaded yet."

#### Scenario: Connection dropped
- **WHEN** the connection drops or times out before an episode's audio arrives
- **THEN** Cassy's toast says "The connection dropped before the audio came. Press play to try again."

#### Scenario: Second failure
- **WHEN** an episode's audio fails, the listener presses play, and it fails again
- **THEN** Cassy's toast shows again
