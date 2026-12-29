## ADDED Requirements

### Requirement: Now Playing layout
Now Playing SHALL keep its controls at the bottom of the screen, in this order from top to bottom: the row with speed, voice boost, bookmark, sleep timer and AirPlay; the scrubber; and skip back, play and skip forward. Share SHALL stay at the top right. The art MUST shrink when space is short, so that every control stays on the screen without scrolling.

#### Scenario: Controls at the bottom
- **WHEN** the listener opens Now Playing
- **THEN** play is the lowest control, the scrubber is above it, the five small buttons are above the scrubber, and Share is at the top right

#### Scenario: A short iPhone
- **WHEN** the listener opens Now Playing on the smallest iPhone, for an episode with notes and chapters
- **THEN** the art is smaller, and every control is on the screen and can be tapped

#### Scenario: The sleep timer counts down
- **WHEN** the sleep timer button shows the time left
- **THEN** the five small buttons stay on one line

### Requirement: Release date and first lines of the notes
Now Playing SHALL show the episode's release date next to the show name. A long show name MUST be cut so that the date still shows. Under them it SHALL show the start of the show notes without HTML, on two lines at most, ending in "more". A tap anywhere on those lines, not only on "more", MUST open the notes. An episode without notes MUST show no lines, and one without a date MUST show the show name alone. A file in Shared with Casterr MUST show neither.

#### Scenario: Date and notes
- **WHEN** the listener opens Now Playing in January 2027 for an episode of Small Change released on 24 December 2026 with several paragraphs of notes
- **THEN** "Small Change · 24 Dec 2026" shows under the title, and the start of the notes shows on two lines under it, ending in "more"

#### Scenario: Tap away from "more"
- **WHEN** the listener taps any word in the first lines of the notes
- **THEN** the notes open, as they do from "more"

#### Scenario: No notes
- **WHEN** the playing episode has a release date and no notes
- **THEN** the show name and date show, with no lines and no "more" under them

#### Scenario: A long show name
- **WHEN** the show name and the date don't fit on one line
- **THEN** the show name is cut and the whole date shows

#### Scenario: A shared file
- **WHEN** the playing episode is a file in Shared with Casterr
- **THEN** neither a date nor notes show

### Requirement: Reading the show notes
The full notes SHALL open in place of the art, with their paragraphs, under a small art with the title, show name and release date. The controls MUST NOT move. Long notes SHALL scroll. A tap anywhere on the notes that isn't on a link, on the space under them, or on Close notes right above the controls MUST bring the art back. When another episode loads, the art MUST show again. With Reduce Motion on, the change MUST be a fade.

#### Scenario: Open the notes
- **WHEN** the listener taps the first lines of the notes while the episode plays
- **THEN** the full notes show in place of the art, playback continues, and every control is where it was

#### Scenario: Close the notes
- **WHEN** the notes are open and the listener taps Close notes
- **THEN** the art, the title and the first lines of the notes show again

#### Scenario: Tap the text to close
- **WHEN** the notes are open and the listener taps a word that isn't a link, or the empty space under the notes
- **THEN** the notes close, as they do from Close notes

#### Scenario: The next episode starts
- **WHEN** the notes are open and the next episode in the Queue starts
- **THEN** Now Playing shows the art and the first lines of the new episode's notes

#### Scenario: Notes in Hebrew
- **WHEN** the listener opens notes written in Hebrew
- **THEN** the text reads from right to left and lines up on the right

### Requirement: Easy to tap in Now Playing
Every button in Now Playing SHALL take taps on an area of at least 44 by 44 points. The chapter pill MUST be at least 44 points tall and 200 points wide, so a short chapter name doesn't make it small. It MUST grow with the chapter name up to the width of the scrubber, and a longer name MUST be cut so that its place, such as "3 of 10", still shows.

#### Scenario: A short chapter name
- **WHEN** the current chapter is "Intro"
- **THEN** the pill is 200 points wide and 44 points tall, with the name and place in its middle

#### Scenario: A long chapter name
- **WHEN** the current chapter's name doesn't fit in the width of the scrubber
- **THEN** the pill is as wide as the scrubber, the name is cut, and the place and the arrow still show

#### Scenario: Skip buttons
- **WHEN** the listener taps just beside the skip back icon, inside its 44 by 44 points
- **THEN** playback skips back 15 seconds

### Requirement: Links in the show notes
Links and web addresses in the open notes SHALL be underlined and open outside Casterr when tapped. Only http, https and mail addresses MUST be links; any other kind MUST stay plain text. Showing the notes MUST NOT load anything from the network.

#### Scenario: Tap a link
- **WHEN** the listener taps a link to a web page in the open notes
- **THEN** the page opens in the browser, and playback continues

#### Scenario: An address without a link
- **WHEN** the notes hold "https://example.com/study" as plain text
- **THEN** it is a link to that address

#### Scenario: Another kind of link
- **WHEN** the notes hold a link that starts with "javascript:"
- **THEN** its words show as plain text and a tap does nothing

#### Scenario: A picture in the notes
- **WHEN** the notes hold a picture from the publisher's site
- **THEN** the notes show without it, and Casterr sends no request for it

## MODIFIED Requirements

### Requirement: AirPlay in Now Playing

Now Playing SHALL show an AirPlay button at the end of the row of small buttons, after the sleep timer, with the same look as the others. Tapping it MUST open the system list of audio devices, where the listener picks the iPhone, a speaker or headphones. While audio plays on another device, the icon MUST be tangerine; while it plays on the iPhone, it MUST be white. The button's spoken name MUST be "AirPlay".

#### Scenario: The button in Now Playing
- **WHEN** the listener opens Now Playing
- **THEN** an AirPlay button shows at the end of the row of small buttons, with the same look as the sleep timer button

#### Scenario: Pick a device
- **WHEN** the listener taps the AirPlay button
- **THEN** the system list of audio devices opens, and the device the listener picks plays the episode

#### Scenario: Playing on another device
- **WHEN** audio plays on a speaker or headphones other than the iPhone's own
- **THEN** the AirPlay icon is tangerine

#### Scenario: Back on the iPhone
- **WHEN** the listener picks the iPhone again
- **THEN** the episode plays on, and the AirPlay icon is white

### Requirement: Current chapter in Now Playing
When the episode has chapters, Now Playing SHALL show a pill under the show name, release date and notes with the current chapter's title and its place, such as "ג׳נסן שובב · 3 of 10". The pill MUST fill from the left in proportion to how far playback is into the chapter, and MUST follow playback as chapters change. Now Playing MUST NOT show the pill before the first chapter starts, for an episode without chapters, or while the show notes are open.

#### Scenario: Playing inside a chapter
- **WHEN** the episode has 10 chapters and playback is at 10:12, inside the third chapter that starts at 5:51
- **THEN** the pill reads "ג׳נסן שובב · 3 of 10"

#### Scenario: Pill fills with the chapter
- **WHEN** the third chapter runs from 5:51 to 20:25 and playback is at 10:12
- **THEN** about 30% of the pill is filled

#### Scenario: Next chapter starts
- **WHEN** playback reaches 20:25, where the fourth chapter starts
- **THEN** the pill shows the fourth chapter's title and "4 of 10", and its fill starts again from empty

#### Scenario: No chapters
- **WHEN** the episode has no chapters
- **THEN** Now Playing shows no pill

#### Scenario: Notes open
- **WHEN** the listener opens the show notes of an episode with chapters
- **THEN** the pill doesn't show until the notes close

### Requirement: Sleep timer sheet
The sleep timer sheet SHALL offer 15, 30, 45 and 60 minutes, "This chapter" with the minutes left in the chapter, and "End of episode" with the minutes left in the episode. "This chapter" MUST show only when the episode has chapters. While a timer runs, its choice MUST be marked, the value on top MUST show the time left, and a Turn Off button MUST show. Picking a choice MUST start it, replacing any running timer, and close the sheet.

#### Scenario: No chapters
- **WHEN** the listener opens the sleep timer sheet on an episode without chapters
- **THEN** it offers the four durations and "End of episode", without "This chapter"

#### Scenario: Turn off
- **WHEN** a 30-minute timer runs and the listener taps Turn Off
- **THEN** the timer stops and the sleep timer button in the row of small buttons loses its time
