## Why

Casterr shows an episode's notes nowhere while it plays, and Now Playing doesn't say when the episode came out. The buttons sit in the middle of the screen with empty space under them, so on a large iPhone they are further from the thumb than they need to be. The listener asked for the release date, the show notes, AirPlay in the button row and lower controls, and chose this layout from mockups on 2026-12-28 (D2, with Share kept at the top right). It is not a roadmap milestone.

## What Changes

- Now Playing shows the release date next to the show name, and the first two lines of the show notes under them.
- A tap anywhere on those lines opens the full notes in place of the art, with paragraphs and links. The controls stay where they are. A tap anywhere on the open notes closes them, except on a link, and so does "Close notes" right above the controls.
- In the Inbox, the Queue, a show's page and Now Playing, the release date reads "Today", "Yesterday" or "2 days ago" in the first week, and is a full date after it.
- The controls move to the bottom of the screen in a new order: the small buttons, then the scrubber, then play and the skips lowest.
- AirPlay moves from the top left corner to the end of the button row, with the look of the other buttons. Share stays at the top right.
- The chapter pill grows from about 28 to 44 points tall and is never narrower than 200 points. Every button in Now Playing takes taps on at least 44 by 44 points, the default size in Apple's guidelines.
- On a short iPhone, or with large text, the art shrinks so that every control stays on the screen.

Out of scope: show notes on other screens, tapping a time in the notes to jump there (chapters already do that), pictures in notes, and searching notes.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `episode-rows`: new requirement for the release date in words, in every place that shows it.
- `playback`: new requirements for the layout of Now Playing, the size of its buttons, the release date and first lines of the notes, and reading the notes. AirPlay in Now Playing and Current chapter in Now Playing change to match.

## Impact

- `CasterrCore`: new `ShowNotesText.swift` (notes with paragraphs and links) and `ReleaseDateText.swift`, and a few more entities in `HTMLText.swift`. No change to what is fetched or saved: the notes and the date are already stored for each episode.
- `Casterr`: `NowPlayingView.swift`, `AirPlayButton.swift`, and a new file for the notes.
- Tests: `HTMLText` package tests and `NowPlayingTests`.
- `podcast_app_concept.md` (Player), version 1.6 and `CHANGELOG.md`.
- The App Store screenshot and the teaser show the old Now Playing. They stay as they are until the listener asks for new ones.
