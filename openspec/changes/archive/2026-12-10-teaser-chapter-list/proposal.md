# Proposal

## Why

The teaser's Chapters beat only showed the chapter pill. It said the episode has chapters, not what you can do with them.

## What Changes

- **Chapters beat:** a tap on the pill opens the chapter list, drawn as the app draws it. A tap on the next chapter closes the list, and the scrubber and the pill jump to that chapter. The pill now reads as in the app: the title, "· 4 of 6" and a chevron.
- **Length:** the beat takes one more bar, so the teaser runs about 44 seconds. Every beat after it moves by 2 seconds, which keeps them on the music's bar lines.
- **Polish in the same render:** the zoomed phone is laid out at 3x with CSS zoom, so its text is sharp, and Cassy arcs into and out of the app and blinks through face changes.

This change assumes `teaser-available-now` is archived first: its end card line is kept here.

## Capabilities

### Modified Capabilities

- `teaser`: the storyboard's length and the Chapters scenario.

## Impact

`teaser/index.html`, `teaser/twin.js`, `teaser/twin.css`, `docs/videos/casterr-teaser.mp4`, `docs/images/teaser-poster.jpg`, `docs/index.html` (the video's description says 44 seconds). The 3D teaser (`stage.html`) keeps its own timing and is not updated.
