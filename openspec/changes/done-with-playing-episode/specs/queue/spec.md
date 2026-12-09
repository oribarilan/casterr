## ADDED Requirements

### Requirement: Taking the loaded episode out of the Queue
When the listener takes the loaded episode out of the Queue, the system SHALL treat it as done, the same as at its end. If it was playing, the next Queue episode MUST start at once. If it was paused, the player MUST unload it and start nothing, and the bottom bar MUST show the next Queue episode as after a launch. The episode MUST keep the place the action gave it.

#### Scenario: Played while playing
- **WHEN** the first Queue episode is playing, a second episode is queued, and the listener taps Played on the first one
- **THEN** the first episode is played, and the second one is first in the Queue and starts playing

#### Scenario: Remove while playing
- **WHEN** the first Queue episode is playing, a second episode is queued, and the listener swipes the first one left and taps Remove
- **THEN** the first episode reads "Removed" on its show page and keeps its progress, and the second one starts playing

#### Scenario: Remove the last episode while playing
- **WHEN** the only Queue episode is playing and the listener removes it
- **THEN** playback stops, nothing is loaded, and Cassy offers to check for new episodes

#### Scenario: Played while paused
- **WHEN** the first Queue episode is paused, the second one was never started, and the listener taps Played on the first one
- **THEN** nothing plays, and the bottom bar shows the second episode as "Up next"

#### Scenario: Remove while paused, next one started
- **WHEN** the first Queue episode is paused, the second one has progress, and the listener removes the first one
- **THEN** nothing plays, and the mini player shows the second episode paused at its saved position

#### Scenario: Played on the show page
- **WHEN** an episode is playing and the listener taps Played on its row on the show page
- **THEN** the episode is played and the next Queue episode starts playing

#### Scenario: Unfollow removes the loaded episode
- **WHEN** an episode is playing and the listener unfollows its show and chooses to remove its queued episodes
- **THEN** the episode leaves the Queue and the next Queue episode starts playing

#### Scenario: End-of-episode sleep timer
- **WHEN** the sleep timer is set to the end of the episode and the listener taps Played on the playing episode
- **THEN** playback stops, the sleep timer is off, and nothing else starts, as when the episode reaches its end

#### Scenario: Another episode's row
- **WHEN** an episode is playing and the listener removes a different Queue episode
- **THEN** the playing episode keeps playing
