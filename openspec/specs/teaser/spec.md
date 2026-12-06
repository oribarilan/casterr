# teaser Specification

## Purpose
Casterr's teaser: a short video for the website and social media, played by an HTML twin of the app and rendered to a file.

## Requirements

### Requirement: Storyboard
The teaser SHALL run about 24 seconds and show, in order: the homework hook, whose badge pops into a calm Inbox; the Inbox clearing itself, with one episode queued and the rest leaving on their own; Now Playing with Back a Beat; a bookmark whose note writes itself; the privacy lines; and the end card. Cassy SHALL react in each beat and wink on the end card. The camera SHALL look at the phone from a little above. Episodes SHALL be sorted only in the Inbox. Each beat SHALL have one short caption.

#### Scenario: Queue and Inbox first
- **WHEN** a viewer watches the first 9 seconds
- **THEN** they have seen the homework badge pop into the Inbox, one episode go to the Queue, and the rest of the Inbox leave by itself

#### Scenario: End card
- **WHEN** the teaser ends
- **THEN** it shows the icon, "Casterr", "Podcasts, not homework." and "Coming soon to the App Store"

#### Scenario: Captions
- **WHEN** the beats play
- **THEN** the captions read, in order, "Your podcast app feels like homework.", "Ignore it. It leaves.", "Missed it? Back a beat.", "Tap once. Casterr takes the note." and "No account. No ads. No tracking."

#### Scenario: Cassy in every beat
- **WHEN** any beat before the end card plays
- **THEN** Cassy is on screen and reacts to what happens in it

#### Scenario: Cassy winks at the end
- **WHEN** the end card has come in
- **THEN** Cassy in the app icon winks once, on the last bar line at 22 seconds, a strong beat in the music

#### Scenario: Seen from a little above
- **WHEN** the phone tilts
- **THEN** its top edge comes nearer and its bottom edge goes away, so the viewer looks down on it, never up

### Requirement: The twin
The twin SHALL copy the app's light look: its colors, the system rounded font, its rows, its words from the "Words" section of `podcast_app_concept.md`, and the app's own text for the Inbox footer. It SHALL use real shows. Their art, the rounded font and the SF Symbols SHALL come from a setup script and MUST NOT be committed. It only plays the script and MUST NOT need taps.

#### Scenario: Same words as the app
- **WHEN** the Inbox footer appears
- **THEN** it reads "Unplayed episodes are removed after 14 days", as in the app

#### Scenario: Art missing
- **WHEN** the setup script hasn't run
- **THEN** the page still renders, with plain squares in place of the art

### Requirement: Timeline
All motion SHALL be a function of time on one timeline, so that the page can show any moment. Opened in a browser, it SHALL play with a scrubber, and `?t=<seconds>` SHALL open paused at that moment. Each beat SHALL be one block in the file with its start time.

#### Scenario: Jump to a beat
- **WHEN** the page opens with `?t=12`
- **THEN** it shows the Back a Beat moment, paused

#### Scenario: Same frame twice
- **WHEN** the same time is shown twice
- **THEN** both screenshots are the same

### Requirement: Export
A script SHALL render the teaser frame by frame into a 1080x1920 H.264 MP4 at 60 frames per second, with no dropped frames and the teaser's sound as an AAC track, in an ignored output folder. It SHALL be able to render part of the teaser or a lower frame rate for quick checks, with the sound cut to the same part.

#### Scenario: Full render
- **WHEN** the listener runs the export script
- **THEN** it writes a 1080x1920 MP4 of about 24 seconds, with sound, that plays in QuickTime and in Chrome

#### Scenario: Quick check
- **WHEN** the script runs with a start, an end and 30 frames per second
- **THEN** it renders only that part, at that rate, with the sound of that part

### Requirement: Music
The teaser SHALL play "Turn This Up a Little Louder!" by Michael Ramir C. from Mixkit, under the Mixkit Stock Music Free License. The setup script SHALL download the track, and it MUST NOT be committed. A downbeat SHALL land on the pop. The music SHALL stop when Now Playing pauses, pick up two beats earlier on play, and fade out at the end. The cut points SHALL come from the beats' own times.

#### Scenario: Pop on the downbeat
- **WHEN** the badge pops
- **THEN** a downbeat of the track lands on that frame

#### Scenario: Back a Beat in the music
- **WHEN** Now Playing pauses and then plays again
- **THEN** the music stops with the pause, and on play it picks up two beats before where it stopped

#### Scenario: Same music twice
- **WHEN** the music is rendered twice
- **THEN** both renders are the same

#### Scenario: Music in the preview
- **WHEN** the preview plays from 20 seconds
- **THEN** the music plays in step with the picture, and stops when the preview pauses

#### Scenario: No music file
- **WHEN** the setup script hasn't downloaded the track
- **THEN** the teaser still renders, with silence in place of the music

### Requirement: Cut to the music
Each beat of the storyboard SHALL start on a beat of the track, and its key moments SHALL land on beats too: the pop, the card swipes, the taps, Back a Beat's pause and play, and the end card. The pop, the pause and the end card SHALL land on bar lines. The video MAY play a stretch of the story a little faster or slower to fit, and MAY run up to a second longer.

#### Scenario: Transitions on the beat
- **WHEN** a new beat of the storyboard starts
- **THEN** it starts on a beat of the track

#### Scenario: Actions on the beat
- **WHEN** a card flies off or a tap presses
- **THEN** it happens on a beat of the track

### Requirement: Clear taps
Each tap SHALL show a ring that spreads from the finger as it presses. Back a Beat's pause and play SHALL be the clearest taps: the finger SHALL come in early, the play button SHALL press in, and a click sound SHALL play with each. The click on the pause and the click on the play SHALL be the teaser's only sound effects.

#### Scenario: Pause is obvious
- **WHEN** Now Playing pauses
- **THEN** the viewer sees the finger press the button, hears a click, and the music stops on the same frame
