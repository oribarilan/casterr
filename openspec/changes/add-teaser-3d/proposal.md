# Proposal

## Why

The listener wants to compare the 2D teaser with a second production of the same script and music, made the way almonk made the Rex trailer: each frame of the HTML twin is saved as a still, placed in a three.js scene and filmed by a virtual camera with depth of field and lens effects. They chose the look: the phone's screen as a glowing slab on a dark stage, with the captions floating above it.

This is a launch step, next to `add-teaser` and `add-teaser-audio`. It isn't a roadmap milestone, and it changes nothing in the app.

## What Changes

- **Stills from the twin.** The twin page gets two capture modes: the screen alone at 3x, and a clear layer with the captions and the full-frame scenes (hook, split, privacy, end card) in light text. The 2D teaser looks the same as before.
- **A three.js stage.** A new page shows the screen as a glowing slab on a dark floor with a faint grid. The captions and full-frame scenes float above it. A camera moves on the same beats as the 2D teaser and pushes in close enough on the taps to show the display's pixels. Depth of field, bloom, grain and a vignette finish each frame.
- **A 3D export.** A script saves the stills, renders the stage frame by frame, and muxes the same music into a 1080x1920 MP4 at 60 frames per second. It can render a part or a lower frame rate, and it can render again from saved stills when only the stage changed.
- **A comparison.** A side-by-side clip of the 2D and the 3D teaser, for the listener to choose from.
- **The new story.** After three drafts, the listener reworked the story in `rework-teaser-story` (24 seconds, mood first). The 3D camera follows that story after it is done.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `teaser`: new requirements for the 3D production, its preview and its export. The 2D requirements don't change here.

## Out of scope

- A studio app to edit the camera and the shaders live (almonk built one). The camera is a table in the page.
- A modeled iPhone body, or a wall of several screens.
- Changes to the storyboard, the timing or the music. The story changes in `rework-teaser-story`.
- Putting the 3D teaser on the website. The listener decides after the comparison, in a later change.
- App Store app previews, and any change to the app or its version.

## Impact

- `teaser/index.html`: the two capture modes, and the phone's opacity for each frame.
- `teaser/stage.html` (new): the three.js scene, its camera table, its effects and a preview with a scrubber.
- `teaser/export3d.py` (new): the capture pass, the render pass and the mux. It reuses the server from `teaser/export.py`.
- `teaser/assets.swift`: also downloads three.js 0.187.0 (MIT) into the ignored `teaser/assets/`.
- `CONTRIBUTING.md`: a line on the 3D export.
- New dependency: three.js, downloaded by the setup script, never committed. The stills take about 2 GB in the ignored `teaser/out/`.
