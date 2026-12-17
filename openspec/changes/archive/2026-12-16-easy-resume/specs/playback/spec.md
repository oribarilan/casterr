## RENAMED Requirements

- FROM: `### Requirement: Back a Beat`
- TO: `### Requirement: Easy Resume`

## MODIFIED Requirements

### Requirement: Easy Resume
When the listener plays again after pausing, the system SHALL resume in the longest quiet gap reaching into the window before where speech stopped: the pause point, or where the quiet it fell in began. Quiet MUST be judged against the stretch's louder parts. With no gap in the window it MUST resume in the gap closest to the window; with no gap or no audio, at the pause point. It SHALL NOT apply after a seek or skip while paused, a second pause, or a new episode.

#### Scenario: Resume at a gap
- **WHEN** the listener pauses at 23:10, plays again a minute later, and the audio is quiet from 23:06.9 to 23:07.1
- **THEN** pressing play resumes at that gap, about 23:07

#### Scenario: Longest gap wins
- **WHEN** the listener pauses at 23:10, plays again a minute later, and the stretch from 23:04 to 23:08 has a 0.6 s gap at 23:05 and a 0.2 s gap at 23:07.4
- **THEN** pressing play resumes at the 23:05 gap

#### Scenario: Latest gap wins
- **WHEN** the listener pauses at 23:10, plays again a minute later, and the stretch from 23:04 to 23:08 has two 0.3 s gaps, at 23:05.5 and 23:07.4
- **THEN** pressing play resumes at the 23:07.4 gap, the later of two equal gaps

#### Scenario: No quiet gap
- **WHEN** music plays under the voices and nothing in the audio before 23:10 is quiet enough
- **THEN** pressing play resumes at 23:10

#### Scenario: No gap in the window
- **WHEN** the listener pauses at 23:10, plays again a minute later, nothing from 23:04 to 23:08 is quiet, and the nearest gaps are at 23:09.2 and 23:01
- **THEN** pressing play resumes at the 23:09.2 gap, the one closest to the window

#### Scenario: Interruption
- **WHEN** a phone call pauses playback and the system resumes it afterward
- **THEN** playback resumes at the longest quiet gap 2 to 6 s before the pause point

#### Scenario: Seek while paused
- **WHEN** the listener pauses, moves the position to 30:00, and presses play
- **THEN** playback resumes at 30:00

#### Scenario: Near the start
- **WHEN** the listener pauses 1 second into an episode
- **THEN** playback resumes between 0:00 and the pause point, never before 0:00

#### Scenario: Pause inside a gap
- **WHEN** the speaker stops at 23:07.4, the listener pauses at 23:10 during the silence, plays again a minute later, and the audio is quiet from 23:03.9 to 23:04.1
- **THEN** pressing play resumes at that earlier gap, about 23:04, not in the silence they paused in

#### Scenario: Gap across the window edge
- **WHEN** the listener pauses at 23:10, plays again a minute later, and the only quiet gap is from 23:07.9 to 23:08.1
- **THEN** pressing play resumes at that gap, because its middle is 2 s before the pause

#### Scenario: Slow speaker
- **WHEN** pauses between words fill most of the stretch before the pause point
- **THEN** pressing play resumes at the longest of those gaps in the window

#### Scenario: Second pause after a seek
- **WHEN** the listener pauses, moves the position to 30:00, unplugs the headphones, and presses play
- **THEN** playback resumes at 30:00

### Requirement: Saved progress
The system SHALL save each episode's playback position so that playback resumes where the listener stopped, or a few seconds before it when Easy Resume finds a quiet gap. A crash or force quit MUST lose no more than a few seconds of progress. After a drag on the Now Playing slider, playback and saved progress MUST continue from where the thumb stopped.

#### Scenario: Resume after pause
- **WHEN** the listener pauses an episode at 23:10 and plays it again a few minutes later
- **THEN** playback resumes at 23:10, or at a quiet gap between 23:04 and 23:08

#### Scenario: App terminated during playback
- **WHEN** the app is terminated while playing at 41:00
- **THEN** the next time the episode plays, it resumes within a few seconds of 41:00

#### Scenario: Switch episodes
- **WHEN** the listener plays a different episode while one is partly played
- **THEN** the first episode keeps its position for later

#### Scenario: Pause right after dragging the slider
- **WHEN** the listener drags a streamed episode's slider from 0:05 to 48:00 and pauses right away
- **THEN** Now Playing shows 48:00, the saved progress is 48:00, and Share Clip opens around 48:00

### Requirement: Voice boost
While voice boost is on, the system SHALL even out loud and quiet voices: it turns loud passages down and raises the whole level, so quiet voices come up and loud ones come down. Turning it on or off MUST take effect right away while playing, with no pause, skip, or change of position. It SHALL work for downloaded and streamed episodes. Easy Resume MUST judge quiet gaps from the audio before the boost.

#### Scenario: Quiet caller
- **WHEN** voice boost is on and a caller is much quieter than the host
- **THEN** the caller and the host play at closer loudness than with boost off

#### Scenario: Switch while playing
- **WHEN** the listener turns voice boost on at 12:30 while an episode plays
- **THEN** the boost is heard right away and playback continues from 12:30 without a pause

#### Scenario: Streamed episode
- **WHEN** voice boost is on and the listener streams an episode that isn't downloaded
- **THEN** the episode plays with the boost

#### Scenario: Back a Beat with boost on
- **WHEN** voice boost is on and the listener pauses and plays again
- **THEN** playback resumes at the same gap it would with boost off

#### Scenario: Boost can't start
- **WHEN** voice boost is on but the system can't process an episode's audio
- **THEN** the episode plays without the boost

## ADDED Requirements

### Requirement: Easy Resume window
The window SHALL follow the Easy Resume switch. When it is on, the default, the window MUST be 2 to 6 s before where speech stopped when the pause began under 1 hour ago, 5 to 12 s from 1 hour to under 8 hours, and 8 to 20 s from 8 hours on. When it is off, the window MUST always be 2 to 6 s.

#### Scenario: Quick break
- **WHEN** Easy Resume is on and the listener plays again 10 minutes after pausing at 23:10
- **THEN** playback resumes at the longest quiet gap reaching into 23:04 to 23:08

#### Scenario: Afternoon break
- **WHEN** Easy Resume is on and the listener plays again 3 hours after pausing at 23:10
- **THEN** playback resumes at the longest quiet gap reaching into 22:58 to 23:05

#### Scenario: Next day
- **WHEN** Easy Resume is on and the listener plays again 10 hours after pausing at 23:10
- **THEN** playback resumes at the longest quiet gap reaching into 22:50 to 23:02

#### Scenario: On the hour
- **WHEN** Easy Resume is on and the listener plays again exactly 1 hour after pausing
- **THEN** the 5 to 12 s window applies

#### Scenario: Off after a long break
- **WHEN** Easy Resume is off and the listener plays again 10 hours after pausing at 23:10
- **THEN** playback resumes at the longest quiet gap reaching into 23:04 to 23:08

### Requirement: Easy Resume after a relaunch
Easy Resume SHALL also apply after the app was closed or the iPhone restarted while paused: the pause point and the time of the pause MUST be kept on the iPhone. When the audio before the pause point is no longer in memory, the system SHALL read it again from the downloaded file. A streamed episode whose audio is no longer in memory MUST resume at the pause point.

#### Scenario: Downloaded episode the next morning
- **WHEN** the listener pauses a downloaded episode at 23:10, the app is closed overnight, and they press play 10 hours later
- **THEN** playback resumes at the longest quiet gap reaching into 22:50 to 23:02

#### Scenario: Streamed episode after a relaunch
- **WHEN** the listener pauses a streamed episode, closes the app, and presses play the next day
- **THEN** playback resumes at the pause point

#### Scenario: Streamed episode with the app still open
- **WHEN** the listener pauses a streamed episode, leaves the app open in the background, and presses play 3 hours later
- **THEN** playback resumes at the longest quiet gap reaching into the 5 to 12 s window

#### Scenario: Paused on another episode
- **WHEN** the listener paused episode A, then played and paused episode B
- **THEN** only B's pause counts, and A plays from its saved position when started later

### Requirement: Easy Resume toast
The first time Easy Resume goes back further than 2 to 6 s while the app is on screen, Cassy SHALL show her toast once: "You were away a while, so I went back a few extra words." Tapping it MUST open Settings at Playback, briefly highlighted. A resume while the app isn't on screen MUST NOT use it up.

#### Scenario: Back in Now Playing
- **WHEN** the listener presses play in Now Playing 3 hours after pausing, for the first time since installing
- **THEN** Cassy's toast shows the line

#### Scenario: Back from the mini player
- **WHEN** the listener presses play in the mini player 3 hours after pausing, for the first time since installing
- **THEN** Cassy's toast shows the line, and tapping it opens Settings at Playback with the section highlighted

#### Scenario: Back from the lock screen
- **WHEN** the listener resumes from the lock screen 3 hours after pausing, and later resumes in the app after another long break
- **THEN** the first resume shows nothing, and the second shows the toast

#### Scenario: Only once
- **WHEN** the toast has shown and the listener comes back after another long break
- **THEN** it doesn't show again

#### Scenario: Quick break
- **WHEN** the listener resumes 10 minutes after pausing
- **THEN** no toast shows

#### Scenario: Switch off
- **WHEN** Easy Resume is off and the listener resumes 10 hours after pausing
- **THEN** no toast shows, because it went back only 2 to 6 s
