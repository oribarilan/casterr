# Proposal

## Why

The first 3D drafts showed that the teaser story tries to do too much: it shows sorting twice (made-up shows sorting into lanes, then card swipes in the app) and tours seven ideas in 34 seconds. The listener worked through the story and chose mood over features: a shorter teaser, warm and funny, with Cassy as a guide, and fewer moments, each one clear.

This is a launch step, next to `add-teaser`, `add-teaser-audio` and `add-teaser-3d`. It isn't a roadmap milestone, and it changes nothing in the app.

## What Changes

- **24 seconds, 12 bars** of the same track, every action on a beat:
  - 0 to 3 s, the hook: the unplayed badge inflates and pops on the downbeat at 2 s, and its pieces fall away into a calm Inbox, with no cut. "Your podcast app feels like homework."
  - 3 to 9 s, the Inbox clears itself: one swipe to the Queue at 4 s, the rest leave on their own, and Cassy cheers at Inbox zero. "Ignore it. It leaves."
  - 9 to 14 s, Back a Beat: play at 10 s, pause on the downbeat at 12 s, step back and play at 13 s, with the music cut to match. "Missed it? Back a beat."
  - 14 to 18 s, a bookmark whose note writes itself. "Tap once. Casterr takes the note."
  - 18 to 20 s, the privacy lines, one for each beat.
  - 20 to 24 s, the end card.
- **Cassy in every beat.** She reacts to each moment, not only at Inbox zero.
- **Removed:** the Queue and Inbox lanes, the rule card and the Queue beat.
- **Keyed variants.** For each section that the listener wants to tune (first the hook into the Inbox, then Cassy's reactions), a few variants are rendered with their keys on the video, and the listener picks one.
- **The website copy** and its poster are rendered again from the new story.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `teaser`: Storyboard (the new story, 24 seconds), The twin (no rule card), Timeline (the jump scenario's time) and Export (the length in the full render scenario).

## Out of scope

- The 3D production. `add-teaser-3d` follows this story after it is done.
- Changes to the music, the track or the sound design. The Back a Beat cut keeps its rule: the gap and the step back make one bar.
- App Store app previews, and any change to the app or its version.

## Impact

- `teaser/index.html`: the beats, the captions, the cuts table and the end time. Cassy joins every beat.
- `teaser/twin.js` and `teaser/twin.css`: content that only the removed beats used goes away.
- `docs/videos/casterr-teaser.mp4` and `docs/images/teaser-poster.jpg`: rendered again.
- `openspec/changes/add-teaser-3d`: its storyboard delta moves here, and its scenarios use the new times.
