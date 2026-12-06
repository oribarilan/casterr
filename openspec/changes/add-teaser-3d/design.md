# Design

## Context

The 2D teaser is one page, `teaser/index.html`, on a 1080x1920 stage. `seek(t)` draws any video time: it maps the time through the `cuts` table to a story time and replays the beats. The phone is a CSS box with a 3D tilt (`camera()`). The captions and the full-frame scenes (`#hook`, `#split`, `#privacy`, `#endcard`) sit on the cream stage around it. A `bare` mode already shows the screen alone at 402x874.

`teaser/export.py` seeks each frame in Chrome (`--disable-gpu`, for repeatable frames), pipes the screenshots into ffmpeg, and muxes the WAV from `teaser.renderAudio()`.

almonk's method (from the post): a still of every 2D frame goes into a three.js scene as a texture on a flat "window". A film camera with lens settings films it. Passes for depth of field, bloom, a display-pixel and subpixel mask, and grain finish the frame, and the frames are rendered against a virtual clock.

Checked on this Mac (Chrome 158): WebGL2 runs on the GPU (ANGLE Metal) by default, and on SwiftShader (software) with `--disable-gpu`.

## Goals / Non-Goals

**Goals:**

- The same video times, cuts and music as the 2D teaser, so the two compare one to one.
- Camera and effect changes render again without saving the stills again.
- Repeatable frames, as in the 2D export.

**Non-Goals:**

- Editing the camera live, real 3D models, or text drawn by three.js.

## Decisions

### Approaches considered

- **A. Two passes, stills on disk (chosen).** The capture pass saves the screen and the floating layer for each frame. The render pass loads them as textures. The camera and the shaders can change and render again quickly, and each pass can be checked on its own.
- **B. One pass, two pages.** Each frame is shot in the twin page and sent straight to the stage page, with no files. Rejected: every camera change would draw the 2D twin again.
- **C. HTML drawn into a canvas (html2canvas or SVG `foreignObject`).** Rejected: fonts, masks and blurs come out wrong.

### Two capture modes in the twin

- `?export&layer=screen`: the stage is the screen alone at 402x874, as in `bare`. The phone's transform and opacity are ignored, so the screen is always drawn flat and whole. The finger and the ring are on the screen, so they come along. Saved at `device_scale_factor` 3 (1206x2622), so close-ups stay sharp.
- `?export&layer=overlay`: the phone is hidden and the stage is clear. The captions and the full-frame scenes are drawn in light colors, through the CSS color variables. Saved at 1080x1920 with a clear background.
- `teaser.phone()` returns the phone's opacity after the last seek. The capture pass writes it for each frame to `frames.json`, so the slab fades when the 2D phone fades.
- Without `layer`, the page behaves as before. The 2D export is checked against frames rendered before the change.

### The stage

- `teaser/stage.html`, one page with an inline module and an import map that points `three` at `assets/three/`.
- **Floor:** a dark plane with a faint grid, and a soft pool of the screen's light around the slab.
- **Screen:** a plane in the phone's proportions lying on the floor, with rounded corners. Its color is the still, emitted, not lit. A display-pixel mask (RGB stripes on the 3x pixel grid) fades in only when a pixel is several output pixels wide, so far shots show no moiré.
- **Floating layer:** a plane above the far edge of the screen that faces the camera, textured with the overlay still.
- **Effects:** `EffectComposer` with `RenderPass`, `BokehPass` (focus at the camera's target), `UnrealBloomPass`, then one shader pass for the vignette and the grain, and `OutputPass`. The grain is seeded with the frame number, so a frame always gets the same grain.
- **Camera table:** rows of `[video time, { target, distance, azimuth, elevation, focus }]`, eased between rows, the same way as `cuts`. The rows sit on the same video times as the cuts, so moves land on the beats. The table gets the listener's taste rounds on drafts.
- `window.stage = { duration, ready, seek(t) }`, as in the twin. `seek(t)` loads the stills of the nearest frame and resolves after the frame is drawn. The preview has a scrubber, `?t=` and the beat buttons, and no sound.

### Export

- `teaser/export3d.py` imports `serve` from `teaser/export.py`.
- **Capture:** it opens the twin twice, one page for each layer, seeks each frame, and saves `teaser/out/stills/screen/NNNNN.png`, `overlay/NNNNN.png` and `frames.json` (fps, start, phone opacity for each frame). It skips the capture when `frames.json` matches the range and the fps and `--recapture` isn't set.
- **Render:** it opens `stage.html?export`, seeks each frame, and pipes the screenshots into the same ffmpeg command as `export.py`, with the WAV from the twin's `teaser.renderAudio()`. The output is `teaser/out/casterr-teaser-3d.mp4`, or a name with the range.
- **Comparison:** `--compare` stacks the 2D and the 3D MP4 side by side with ffmpeg `hstack`, at half size each.
- If `teaser/assets/three/` is missing, it stops and names `swift teaser/assets.swift`.

### three.js

`teaser/assets.swift` downloads the npm package `three-0.187.0.tgz` from the npm registry and unpacks `build/` and `examples/jsm/` into `teaser/assets/three/`. A pinned version keeps renders the same. One file gives all the addons, with their relative imports intact.

### GPU or software

The stills are captured in software (`--disable-gpu`), as the 2D export is. The stage renders on the GPU: in task 2.2, 30 frames in shuffled order matched a straight pass byte for byte on both, and the GPU took 0.31 s a frame against 0.97 s for SwiftShader. The 2D twin needs software because Chrome reuses rasterized text between frames; the stage is one WebGL canvas that draws every frame from scratch.

## Risks / Trade-offs

- [SwiftShader is slow with depth of field at 1080x1920, possibly a few seconds a frame] → Measure it in 2.2. Drafts use parts at 30 fps. If the full render takes more than about an hour, lower the bokeh quality, or use the GPU if it passes the repeatability check.
- [About 2 GB of stills for a full capture] → They are in the ignored `teaser/out/`, and a new capture replaces them.
- [The light text on the floating layer looks wrong for the full-frame scenes, which were made for cream] → Check stills of each scene in 1.2. Change only colors, through the variables, never the layout.
- [The pixel mask flickers as the camera moves] → Fade it in by on-screen pixel size, and check a slow push-in at 60 fps.
- [Taste: the camera moves need rounds] → The camera table is the only thing to change. Show drafts of single beats early.

## Migration Plan

None. New files, two capture modes that are off by default, and a download in the setup script.
