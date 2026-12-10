# Tasks

## 1. Stills

- [x] 1.1 Download three.js 0.187.0 in `teaser/assets.swift` (the npm package, unpacked into `teaser/assets/three/`). Verify: a fresh run downloads it, and a test page imports `three` and the addons through an import map in Chrome.
- [x] 1.2 Add `?export&layer=screen` and `?export&layer=overlay` to `teaser/index.html`, with light colors for the overlay, and `teaser.phone()`. Verify: stills of both layers at 1, 5, 9, 20, 25, 29 and 32 s look right, and 2D frames at 10 times match frames rendered before the change byte for byte.
- [x] 1.3 Write the capture pass of `teaser/export3d.py`: both layers for a range and an fps, and `frames.json`. Skip it when the saved stills match. Verify: `--from 18 --to 22 --fps 30` writes 120 stills of each layer, and a second run skips the capture.

## 2. Stage

- [x] 2.1 Build `teaser/stage.html`: the floor, the screen slab and the floating layer from the stills, a fixed camera, `window.stage`, and the preview with a scrubber, `?t=` and the beat buttons. Verify: `?t=20` shows Now Playing on the slab with the caption above it.
- [x] 2.2 Add the effects: the display-pixel mask, depth of field, bloom, grain and the vignette. Measure the time for each frame and the shuffled-seek check on SwiftShader and on the GPU, and pick one. Verify: a far still and a close still show the effects, and 30 shuffled frames match a straight pass.
- [ ] 2.3 Write the camera table for all beats of the story from `rework-teaser-story`, with the push-in on the pause and the play, always from a little above (never a low angle), as keyed variants for each section. Verify: the listener approves the camera.

## 3. Export

- [x] 3.1 Write the render pass: frames from `stage.html?export` into ffmpeg with the twin's WAV, `--from`, `--to`, `--fps` and `--recapture`, and the stop when three.js is missing. Verify: `ffprobe` shows 1080x1920, 60 fps and AAC on a part, and the cut times land on the same onsets as in the 2D render.
- [ ] 3.2 Render the full 3D teaser and the side-by-side comparison (`--compare`). Add a line on the 3D export to `CONTRIBUTING.md`. Verify: a 42-second MP4 that plays in QuickTime and Chrome, and the listener watches the comparison.

## Workflow follow-up

- After the listener approves, propose a "3D production" section for the `html-twin-video` skill, tested first, as with the music section.
- If the listener prefers the 3D teaser for the website, that is a new change.
