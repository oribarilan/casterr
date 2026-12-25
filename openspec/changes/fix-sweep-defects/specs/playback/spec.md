## MODIFIED Requirements

### Requirement: Background audio and interruptions
Playback SHALL continue when the app is in the background or the device is locked. The system MUST pause for interruptions such as phone calls and resume when the interruption ends, if the system allows it and audio was playing when the interruption began.

#### Scenario: Lock the phone
- **WHEN** the listener locks the device during playback
- **THEN** audio keeps playing

#### Scenario: Phone call
- **WHEN** a phone call interrupts playback and then ends
- **THEN** playback pauses during the call and resumes afterward when the system indicates that it should resume

#### Scenario: Headphones unplugged
- **WHEN** the audio route changes because headphones are disconnected
- **THEN** playback pauses

#### Scenario: Call while paused
- **WHEN** the listener pauses an episode, takes a phone call, and the call ends
- **THEN** the episode stays paused

### Requirement: Speed default and per-show override
Speed SHALL have a global default of 1.0x, which the listener sets in Settings. The system SHALL let the listener override speed for each show from Now Playing. A show without an override MUST follow the global default, including after the global default changes. Now Playing MUST NOT change the global default. A show the listener doesn't follow, Shared with Casterr included, SHALL keep its own speed too, on this device only, and it MUST come along when the listener follows or unfollows the show.

#### Scenario: Show without an override
- **WHEN** the global speed is 1.3x and a show has no override
- **THEN** that show's episodes play at 1.3x

#### Scenario: Show with an override
- **WHEN** a show overrides speed to 1.0x and the global speed is 1.3x
- **THEN** that show's episodes play at 1.0x

#### Scenario: Global default changes
- **WHEN** the listener changes the global speed from 1.3x to 1.5x
- **THEN** every show without an override plays at 1.5x and shows with an override are unchanged

#### Scenario: Reset an override
- **WHEN** the listener resets a show's speed override
- **THEN** that show follows the global speed again

#### Scenario: Own speed from Now Playing
- **WHEN** the listener opens speed in Now Playing and drags the slider to 1.3x
- **THEN** the episode plays at 1.3x right away, with no Done button, "Use my default" turns off by itself, and other shows keep the default

#### Scenario: Follow the default again
- **WHEN** the listener turns "Use my default" back on
- **THEN** the show's override is reset, the slider moves to the default speed, and the episode plays at it

#### Scenario: Default speed on purpose
- **WHEN** the show plays at the default 1.0x and the listener turns "Use my default" off
- **THEN** the show keeps 1.0x as its own speed, and a later change of the default doesn't move it

#### Scenario: Own speed for a shared file
- **WHEN** the listener plays a file in Shared with Casterr and drags the speed in Now Playing to 2.0x
- **THEN** the file plays at 2.0x, the button reads 2.0x, and the next file in Shared with Casterr plays at 2.0x too

#### Scenario: Unfollow a show with its own speed
- **WHEN** the listener unfollows a show that plays at its own 1.5x and keeps its queued episodes
- **THEN** those episodes still play at 1.5x

#### Scenario: Reset on the show page while it plays
- **WHEN** an episode of a show plays at the show's own 2.0x and the listener taps Reset next to "Speed (this show)" on the show's page
- **THEN** the episode plays at the default speed right away

### Requirement: Voice boost default and per-show override
Voice boost SHALL have a global default, off until the listener turns it on in Settings. The listener SHALL be able to turn it on or off for each show from Now Playing. A show without its own choice MUST follow the global default, including after the default changes. Now Playing MUST NOT change the global default. A show the listener doesn't follow, Shared with Casterr included, SHALL keep its own choice too, on this device only, also after the listener unfollows the show.

#### Scenario: Show follows the default
- **WHEN** the global default is on and a show has no choice of its own
- **THEN** that show's episodes play with voice boost

#### Scenario: Show with its own choice
- **WHEN** a show is set to off and the global default is on
- **THEN** that show's episodes play without voice boost

#### Scenario: Global default changes
- **WHEN** the listener turns the global default on
- **THEN** every show without its own choice plays with voice boost, and shows with their own choice are unchanged

#### Scenario: Own choice for a shared file
- **WHEN** the global default is off and the listener turns voice boost on in Now Playing for a file in Shared with Casterr
- **THEN** the file plays with voice boost, and so does the next file in Shared with Casterr

## ADDED Requirements

### Requirement: A length of 0 is unknown
When a feed gives an episode a length of 0, the system SHALL treat the length as unknown until the audio tells it. It MUST NOT use that 0 to drop chapters from the show notes or to count the episode as played.

#### Scenario: Chapters in the show notes
- **WHEN** an episode's feed length is 0 and its show notes list chapters at 0:00 and 10:00
- **THEN** Now Playing shows both chapters

#### Scenario: Not played by its length
- **WHEN** an episode's feed length is 0, the listener is 25 minutes into it, and they start another episode
- **THEN** the first episode stays in the Queue with its progress

### Requirement: Each episode keeps its own position
When the listener starts another episode while one plays, the new episode SHALL start at its own saved position. A time report from the episode that was playing MUST NOT move it. Easy Resume MUST NOT move an episode other than the one that was paused. Loading the first Queue episode paused, for the bar under the tabs, MUST NOT replace an episode that started meanwhile.

#### Scenario: Switch while playing
- **WHEN** episode A plays at 23:10 and the listener starts episode B, which they never played
- **THEN** B starts at 0:00 and its saved progress is 0

#### Scenario: Switch while Easy Resume reads the file
- **WHEN** the listener presses play on a paused downloaded episode and, before it starts, starts another episode
- **THEN** the other episode starts at its own saved position

#### Scenario: The next episode starts while the bar loads
- **WHEN** an episode ends, the next one starts, and a refresh makes the bar under the tabs load the first Queue episode at that moment
- **THEN** the next episode plays, and the bar shows it playing
