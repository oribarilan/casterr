# Design

## Context

`teaser/index.html` draws the 24-second story from `rework-teaser-story`: beats on the 120 BPM grid (a beat every 0.5 s, a bar every 2 s), an identity cuts table, Cassy as a stage guide with keyframes, and the music cut at Now Playing's pause and play. See proposal.md for why it gets shorter.

## Goals / Non-Goals

**Goals:** a calmer story with fewer moments; reuse what exists; every frame the same in any seek order, as now.

**Non-Goals:** new twin screens, a new camera style, or changes to the hook, the cheer or the end card beyond their times.

## Decisions

### Times on the grid

| Video time | Beat | Key moments |
|---|---|---|
| 0 to 2 | Hook | pop at 2 (bar line) |
| 2 to 10 | Inbox | right swipe at 5, left swipe at 6.5, the days run from 7.5 to 9.8 and the rows leave |
| 10 to 12 | Cheer | Inbox zero at 10 |
| 12 to 16 | Queue | back tap at 12, the queued row slides in at 13, play in the mini player at 15 |
| 16 to 32 | Features | the mini player opens Now Playing at 16; speed 18, voice boost 20.5, chapters 23, the note 26 (four seconds, typed in two), "And more." 30 |
| 32 to 38 | Promises | "account." 32.5, "ads." 34, "tracking." 35.5, "Open source." 36.5 |
| 38 to 42 | End card | wink at 40 (bar line), fade over the last 2 s |

After the 22-second draft, the listener asked for a slower teaser, and a much slower feature run. Then they asked for the features to go slower still, so each holds three seconds, and the camera moves take 0.6 to 1 second. Then the features before the note went about 10% faster, on the nearest beats, and the note kept its four seconds but types in two.

The music plays straight through, so each new time is checked against the onsets in the track: the pop, the swipes, the taps, the features, the promise words and the wink.

### Reuse

- The left swipe uses the existing `swipeCard` with direction -1 and its Remove stamp. A second Inbox card takes its place with `takeCard`, as after the right swipe.
- The Queue screen exists. The queued Planet Money row moves from its place in the list to the bottom, and slides in with a short tangerine wash that fades, so it reads as new.
- Now Playing comes back from the 24-second story without the waveform. Each feature is a change on its control: the speed pill reads 1.5x and turns white, the voice boost button turns white, a chapter pill under the show name pops in and fills, and the bookmark toast drops in with a one-sentence note that types out. The camera moves in close (about 1.9 times) and follows each control, and a tangerine label with the feature's name sits next to the control, so the viewer reads it where they look. The listener picked this over captions at the top with a wide shot, which were hard to follow. The camera pulls back out for "And more.", which stays a caption.

### Words where the viewer looks

The listener liked the feature labels and asked for the same idea through the whole teaser, with thought. One `label()` helper draws a tangerine pill in the phone, next to an element, in points, so it moves with the camera. Its text size is set for each beat's zoom, so it reads at about the same size on the stage:

- The hook's line sits under the badge, as big text, because the badge is drawn on the stage, not in the phone.
- "Swipe it," sits under the Inbox card during the swipes, and "or ignore it." sits next to the day counter while the days run. The camera moves in to 1.5 times.
- "Your Queue: only what you picked." sits under the queued row, and the camera moves in on the row and the mini player.
- "And more.", the promises and the end card are about the whole stage, so they stay big text.
- The promises reuse `#privacy` as one line: a fixed "No" and a word that swaps on each beat with a short drop-in. "Open source." replaces the whole line.

### Music

`music({ pop })` keeps only the pop. `renderMusic` plays one segment from the downbeat offset to the end with the 2-second fade, and drops the clicks and the back step.

### Cassy

The keyframe plan keeps her moves (into the app on the cheer, back out after), placed again for the Queue and Bookmarks. Her face list and nods follow the new times. Headphones go with Back a Beat.

### Removed content

The waveform strip, the Bookmarks tab beat and the Bookmarks screen, which no beat uses now. The Bookmarks tab stays in the tab bar.

## Risks / Trade-offs

- [The left swipe and the right swipe one second apart can look busy] → Each swipe takes 0.6 s and the finger shows only during the drag.
- [The word swap can read as a glitch] → Each word drops in over 0.15 s, on a beat, and "No" never moves.
- [Shorter beats leave little time to read the Queue] → The Queue holds one bar with the new row as the only motion.

## Open Questions

None.
