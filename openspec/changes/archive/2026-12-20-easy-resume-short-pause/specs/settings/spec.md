## MODIFIED Requirements

### Requirement: Easy Resume setting
Settings SHALL have an Easy Resume switch in the Playback section, after Voice boost, on by default. The footer MUST say that Casterr always resumes between words, and that with Easy Resume on it goes back more the longer the listener was away. The switch MUST sync through iCloud like the other settings.

#### Scenario: Default
- **WHEN** the listener opens Settings for the first time
- **THEN** Easy Resume is on

#### Scenario: Turn it off
- **WHEN** the listener turns Easy Resume off, pauses, and plays again 10 hours later
- **THEN** playback resumes in the latest silence before where they paused

#### Scenario: Another device
- **WHEN** the listener turns Easy Resume off on one iPhone signed in to the same iCloud account as another
- **THEN** the other iPhone has it off after it syncs

#### Scenario: In the bug report
- **WHEN** the listener shares a bug report
- **THEN** it lists whether Easy Resume is on with the other settings
