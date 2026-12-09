## ADDED Requirements

### Requirement: Play again after the audio fails
When the loaded episode's audio failed to load or stopped with an error, the next press of play SHALL load the audio again from the position where the episode stopped, and then play it. This MUST work from every control that plays the loaded episode.

#### Scenario: Play after a failed start
- **WHEN** an episode's audio failed to load, the connection is back, and the listener presses play in the mini player
- **THEN** the app asks for the audio again and the episode plays from where it was

#### Scenario: Play after a drop in the middle
- **WHEN** an episode stopped at 12:30 because the connection dropped, and the listener presses play
- **THEN** the episode plays from 12:30

#### Scenario: Failed while preloaded
- **WHEN** the app preloaded a started Queue episode while it was in the background, the load failed, and the listener later opens the app and presses play
- **THEN** the episode loads again and plays from its saved position

#### Scenario: Audio that didn't fail
- **WHEN** the listener pauses and resumes an episode whose audio did not fail
- **THEN** the app does not load the audio again
