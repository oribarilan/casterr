## MODIFIED Requirements

### Requirement: Storyboard
The teaser SHALL run about 44 seconds and show, in order: the homework hook, whose badge pops into the Inbox; the Inbox sorted, one episode queued, one removed, the rest leaving on their own; Cassy's cheer at Inbox zero; the Queue; Now Playing features, one at a time; the promises; and the end card. Cassy SHALL react in each beat and wink on the end card. The camera SHALL look at the phone from a little above. Episodes SHALL be sorted only in the Inbox. Words SHALL sit where the viewer looks.

#### Scenario: Queue and Inbox first
- **WHEN** a viewer watches the first 8 seconds
- **THEN** they have seen the homework badge pop into the Inbox, one episode go to the Queue, one removed, and the rest of the Inbox leave by itself

#### Scenario: Queued episode in the Queue
- **WHEN** the Queue shows
- **THEN** the episode swiped to the Queue is at the bottom of the Queue, where the app adds it, and stands out as new

#### Scenario: End card
- **WHEN** the teaser ends
- **THEN** it shows the icon, "Casterr", "Podcasts, not homework." and "Available now on the App Store"

#### Scenario: Chapters
- **WHEN** the chapters beat plays
- **THEN** the chapter pill shows, a tap on it opens the chapter list with the playing chapter marked, and a tap on the next chapter closes the list and moves the scrubber and the pill to that chapter

#### Scenario: Captions
- **WHEN** the beats play
- **THEN** the words read, in order, "Your podcast app feels like homework.", "Swipe it,", "or ignore it.", "Your Queue: only what you picked.", "1x to 2x speed", "Voice boost", "Chapters", "Notes that write themselves" and "And more."

#### Scenario: Words where the viewer looks
- **WHEN** a beat's words name one thing on the screen: a card, the day counter, a Queue row or a control
- **THEN** they show in a short label right next to that thing, and the camera is close enough to read it; only words about the whole stage, like the hook's line under the badge, "And more.", the promises and the end card, show as big text

#### Scenario: Features at a glance
- **WHEN** Now Playing comes up after the Queue
- **THEN** the camera moves in close to each control in turn, and one feature shows on each beat: the speed goes to 1.5x, voice boost turns on, the chapter pill shows, and a bookmark gets a note that Casterr writes on the iPhone; then the camera pulls back and "And more." closes the run

#### Scenario: Promises
- **WHEN** the promises play
- **THEN** "No" stays in place while the word after it reads "account.", "ads." and "tracking." in turn, each on a beat, and then "Just podcasts." shows

#### Scenario: Cassy in every beat
- **WHEN** any beat before the end card plays
- **THEN** Cassy is on screen and reacts to what happens in it

#### Scenario: Cassy winks at the end
- **WHEN** the end card has come in
- **THEN** Cassy in the app icon winks once, on the bar line at 40 seconds

#### Scenario: Seen from a little above
- **WHEN** the phone tilts
- **THEN** its top edge comes nearer and its bottom edge goes away, so the viewer looks down on it, never up
