# Proposal

## Why

The 24-second teaser still shows too many small features: Back a Beat, a note that writes itself, Now Playing. The listener wants a calmer teaser about the app's main idea, sorting between the Inbox and the Queue, with a short look at bookmarks and the promises at the end.

This is a launch step, next to `add-teaser`, `add-teaser-audio` and `rework-teaser-story`. It isn't a roadmap milestone, and it changes nothing in the app. `add-teaser-3d` waits until this change is done.

## What Changes

- **About 42 seconds, 21 bars** of the same track. The listener asked for a slower pace after a 22-second draft:
  - 0 to 3 s, the hook, as now: the badge pops into the Inbox on the downbeat at 2 s.
  - 2 to 10 s, the Inbox: one card swipes right to the Queue, one swipes left and is removed, and the rest leave on their own. "Swipe it, or ignore it."
  - 10 to 12 s, Cassy cheers at Inbox zero.
  - 12 to 16 s, the Queue: the queued episode arrives at the bottom of the Queue, where the app adds it, and shows that it is new. "Your Queue: only what you picked."
  - 16 to 32 s, features in Now Playing, about two and a half seconds each, with the camera close on each control and its name next to it: the speed goes to 1.5x, voice boost turns on, the chapter pill shows, and a bookmark gets a note that Casterr writes on the iPhone. Then "And more." After the first draft, the listener asked for this run in place of a Bookmarks bar, so the teaser shows what listeners expect from a podcast app.
  - 32 to 38 s, the promises: "No" stays, and the word after it changes on the beats: account, ads, tracking. Then "Open source."
  - 38 to 42 s, the end card. Cassy in the icon winks on the bar line at 40 s.
- **Words where the viewer looks:** a short label next to the card, the counter, the row or the control that the words name, in place of a caption at the top.
- **Cassy** still reacts in every beat and moves to where the action is, placed again for the new beats.
- **The music plays straight through.** It no longer stops and picks up again, and the clicks go.
- **Removed:** Back a Beat and its waveform strip, and the Bookmarks tab beat.
- **The website copy** and its poster are rendered again.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `teaser`: the storyboard, the timeline example, the export length, the music, the cut points and the taps change.

## Out of scope

- The 3D teaser. Its camera follows this story after this change.
- New screens in the twin. The Queue and Now Playing exist; Now Playing gets the chapter pill.
- Other music, or sound effects.
- Changes to the app, its version or `CHANGELOG.md`.

## Impact

- `teaser/index.html`: the beats, the captions, Cassy's places, the end time, and the music cut points.
- `teaser/music.js`: no stop, no resume, no clicks.
- `teaser/twin.js` and `teaser/twin.css`: the waveform goes; Now Playing gets the chapter pill, and the toast a line for the note.
- `docs/videos/casterr-teaser.mp4` and `docs/images/teaser-poster.jpg`: rendered again.
