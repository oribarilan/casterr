## ADDED Requirements

### Requirement: Progress line in the mini player
While an episode is loaded and its length is known, the mini player SHALL show a 3 pt tangerine line along its bottom edge, from the left end, as long as the part of the episode already heard. The line MUST follow the bar's rounded ends and MUST NOT have a track behind it. It MUST follow playback, a jump, and a skip, playing or paused. When the length isn't known, the mini player MUST show no line. VoiceOver MUST NOT read the line.

#### Scenario: Partway through
- **WHEN** an episode of 40 minutes is loaded at 16 minutes
- **THEN** the line covers 40% of the mini player's bottom edge from the left

#### Scenario: A jump in Now Playing
- **WHEN** the listener drags Now Playing's slider from 10 to 30 minutes and closes Now Playing
- **THEN** the mini player's line shows 30 minutes in

#### Scenario: Paused
- **WHEN** the listener pauses
- **THEN** the line stays where it is

#### Scenario: Length unknown
- **WHEN** an episode's feed gives no length and the audio hasn't told it yet
- **THEN** the mini player shows no line

### Requirement: Minutes left in the mini player
While an episode is loaded and its length is known, the mini player's second line SHALL read the show's name and the minutes left, rounded up and at least 1, such as "Planet Money · 23 min left". When the length isn't known, it MUST show only the show's name.

#### Scenario: Partway through
- **WHEN** an episode of 40 minutes is loaded at 16 minutes
- **THEN** the second line reads the show's name and "24 min left"

#### Scenario: Last seconds
- **WHEN** 20 seconds of the episode are left
- **THEN** the second line says "1 min left"

#### Scenario: Length unknown
- **WHEN** an episode's feed gives no length and the audio hasn't told it yet
- **THEN** the second line shows only the show's name
