# teaser Specification

## Purpose
Casterr's teaser: a short silent video for the website and social media, played by an HTML twin of the app and rendered to a file.

## Requirements

### Requirement: Storyboard
The teaser SHALL run about 33 seconds and show, in order: the homework hook, the split of new episodes into the Queue and the Inbox with "Your Queue is what you'll play. Your Inbox is what you might.", the Inbox with one episode queued and the rest leaving on their own, a rule card, Cassy cheering at the empty Inbox, the Queue, Now Playing with Back a Beat, a bookmark whose note writes itself in the Bookmarks tab, the privacy line, and the end card.

#### Scenario: Queue and Inbox first
- **WHEN** a viewer watches the first 11 seconds
- **THEN** they have seen where new episodes go, what the Queue and the Inbox are for, and that untouched Inbox episodes leave by themselves

#### Scenario: End card
- **WHEN** the teaser ends
- **THEN** it shows the icon, "Casterr", "Podcasts, not homework." and "Coming soon to the App Store"

### Requirement: The twin
The twin SHALL copy the app's light look: its colors, the system rounded font, its rows, its words from the "Words" section of `podcast_app_concept.md`, and the app's own text for the rule card and the Inbox footer. It SHALL use real shows. Their art, the rounded font and the SF Symbols SHALL come from a setup script and MUST NOT be committed. It only plays the script and MUST NOT need taps.

#### Scenario: Same words as the app
- **WHEN** the rule card appears
- **THEN** it reads "Queue new The Daily episodes for you?" and "You play it the day it drops.", as in the app

#### Scenario: Art missing
- **WHEN** the setup script hasn't run
- **THEN** the page still renders, with plain squares in place of the art

### Requirement: Timeline
All motion SHALL be a function of time on one timeline, so that the page can show any moment. Opened in a browser, it SHALL play with a scrubber, and `?t=<seconds>` SHALL open paused at that moment. Each beat SHALL be one block in the file with its start time.

#### Scenario: Jump to a beat
- **WHEN** the page opens with `?t=20`
- **THEN** it shows the Back a Beat moment, paused

#### Scenario: Same frame twice
- **WHEN** the same time is shown twice
- **THEN** both screenshots are the same

### Requirement: Export
A script SHALL render the teaser frame by frame into a silent 1080x1920 H.264 MP4 at 60 frames per second, with no dropped frames, in an ignored output folder. It SHALL be able to render part of the teaser or a lower frame rate for quick checks.

#### Scenario: Full render
- **WHEN** the listener runs the export script
- **THEN** it writes a 1080x1920 MP4 of about 33 seconds that plays in QuickTime and in Chrome

#### Scenario: Quick check
- **WHEN** the script runs with a start, an end and 30 frames per second
- **THEN** it renders only that part, at that rate
