## MODIFIED Requirements

### Requirement: Easy Resume
When the listener plays again after pausing, the system SHALL resume inside a silence that starts before the pause point: never inside a word, and never at or after the pause point. The time away sets how far back that silence may be (Easy Resume window). Silence MUST be judged against the stretch's louder parts; with none, the quietest moment counts. With no audio, it MUST resume at the pause point. It SHALL NOT apply after a seek or skip while paused, a second pause, or a new episode.

#### Scenario: Resume at a gap
- **WHEN** the listener pauses at 23:10, plays again 10 minutes later, and the audio is quiet from 23:06.9 to 23:07.1
- **THEN** pressing play resumes at that gap, about 23:07

#### Scenario: Longest gap wins
- **WHEN** the listener pauses at 23:10, plays again 10 minutes later, and the stretch from 23:04 to 23:08 has a 0.6 s gap at 23:05 and a 0.2 s gap at 23:07.4
- **THEN** pressing play resumes at the 23:05 gap

#### Scenario: Latest gap wins
- **WHEN** the listener pauses at 23:10, plays again 10 minutes later, and the stretch from 23:04 to 23:08 has two 0.3 s gaps, at 23:05.5 and 23:07.4
- **THEN** pressing play resumes at the 23:07.4 gap, the later of two equal gaps

#### Scenario: No quiet gap
- **WHEN** music plays under the voices, nothing in the audio before 23:10 is quiet enough, and the listener plays again 10 minutes later
- **THEN** pressing play resumes at the quietest moment from 23:04 to 23:08

#### Scenario: No gap in the window
- **WHEN** the listener pauses at 23:10, plays again 10 minutes later, nothing from 23:04 to 23:08 is quiet, and the nearest gaps are at 23:09.2 and 23:01
- **THEN** pressing play resumes at the 23:09.2 gap, the one closest to the window

#### Scenario: Interruption
- **WHEN** a 10-minute phone call pauses playback and the system resumes it afterward
- **THEN** playback resumes at the longest quiet gap 2 to 6 s before the pause point

#### Scenario: Seek while paused
- **WHEN** the listener pauses, moves the position to 30:00, and presses play
- **THEN** playback resumes at 30:00

#### Scenario: Near the start
- **WHEN** the listener pauses 1 second into an episode
- **THEN** playback resumes between 0:00 and the pause point, never before 0:00

#### Scenario: Pause inside a gap
- **WHEN** the speaker stops at 23:07.4, the listener pauses at 23:10 during the silence, plays again 10 minutes later, and the audio is quiet from 23:03.9 to 23:04.1
- **THEN** pressing play resumes at that earlier gap, about 23:04, not in the silence they paused in

#### Scenario: Gap across the window edge
- **WHEN** the listener pauses at 23:10, plays again 10 minutes later, and the only quiet gap is from 23:07.9 to 23:08.1
- **THEN** pressing play resumes at that gap, because its middle is 2 s before the pause

#### Scenario: Slow speaker
- **WHEN** pauses between words fill most of the stretch before the pause point
- **THEN** pressing play resumes at the longest of those gaps in the window

#### Scenario: Second pause after a seek
- **WHEN** the listener pauses, moves the position to 30:00, unplugs the headphones, and presses play
- **THEN** playback resumes at 30:00

#### Scenario: No audio
- **WHEN** a streamed episode's audio before the pause is no longer in memory
- **THEN** pressing play resumes at the pause point, the only case that can land inside a word

### Requirement: Easy Resume window
The time away SHALL set how far back Easy Resume goes. Under 5 minutes, or always with the switch off, it MUST resume in the latest silence before the pause point, the one the pause fell in if it did. From 5 minutes it MUST resume in the longest silence reaching into a window before where speech stopped, or the closest to it: 2 to 6 s under 1 hour, 5 to 12 s under 8 hours, then 8 to 20 s. With no silence: the quietest moment in the window, or in the last 2 s.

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
- **THEN** playback resumes in the latest silence before 23:10

#### Scenario: Short call
- **WHEN** Easy Resume is on, the listener pauses mid-word at 23:10 for a 1-minute call, and the audio is silent from 23:09.5 to 23:09.7
- **THEN** pressing play resumes in that silence, about 23:09.6, so only the cut word plays again

#### Scenario: Latest silence wins
- **WHEN** Easy Resume is on, the listener plays again 2 minutes after pausing mid-word at 23:10, and there are silences of 0.3 s at 23:09.3 and 0.15 s at 23:09.7
- **THEN** pressing play resumes in the 23:09.7 silence, the later one, even though the other is longer

#### Scenario: Words run together
- **WHEN** Easy Resume is on, the listener plays again 1 minute after pausing mid-word at 23:10, nothing from 23:08.1 to 23:10 is silent, and the audio is silent from 23:07.9 to 23:08.1
- **THEN** pressing play resumes in that silence, about 23:08, and never inside a word at 23:10

#### Scenario: Paused in a silence
- **WHEN** the speaker stops at 23:07.4, the listener pauses at 23:10 during the silence, and plays again 1 minute later
- **THEN** pressing play resumes in that same silence, before 23:10, so no words play again

#### Scenario: Short pause with music under the voices
- **WHEN** Easy Resume is on, music plays under the voices so nothing is silent, and the listener plays again 1 minute after pausing at 23:10
- **THEN** pressing play resumes at the quietest moment from 23:08 to 23:10

#### Scenario: Five minutes
- **WHEN** Easy Resume is on and the listener plays again exactly 5 minutes after pausing
- **THEN** the 2 to 6 s window applies
