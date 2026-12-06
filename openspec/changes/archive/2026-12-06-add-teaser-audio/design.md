# Design

## Context

The teaser is an HTML twin on one timeline (`teaser/index.html`). Each beat is a `beat(name, start, end, draw)` block, and its key moments are named constants: `popAt` (2.05 s) in Hook, and `pauseAt` (19.55 s) and `resumeAt` (20.75 s) in Back a Beat.

`teaser/export.py` seeks each frame in Chrome and pipes the screenshots into one ffmpeg process. The website copy comes from that file with the command in `CONTRIBUTING.md`, which drops the sound today (`-an`).

The listener wants upbeat music only. A track made in code was tried first. Then four free Mixkit tracks were cut to the picture as drafts, and the listener chose "Turn This Up a Little Louder!" by Michael Ramir C. (Mixkit track 1048, about 120 BPM).

## Goals / Non-Goals

**Goals:**

- Every scene change and key action lands on a beat of the track, the pop on the downbeat where the band comes in, and the music stops and restarts with Back a Beat.
- The preview and the export play the same sound.
- The same files always give the same sound, byte for byte.

**Non-Goals:**

- Sound effects beyond the two clicks, music made in code, stems or an editor.

## Decisions

### Approaches considered

- **A. A free library track, cut in the page with `OfflineAudioContext` (chosen).** The page decodes the track and plays two segments of it into one buffer: one up to the pause, one from the resume. The export saves it as a WAV and ffmpeg muxes it, and the preview plays the same buffer.
- **B. Music made in code.** Tried and dropped: the listener wanted something more upbeat than a short synthesized track.
- **C. Cut the track with ffmpeg filters.** Rejected: the preview couldn't play it, and the cut points would live in the export script instead of next to the beats.

### License

The Mixkit Stock Music Free License (https://mixkit.co/license/) says: "Items under the Mixkit Stock Music Free License can be used in your commercial and non-commercial projects for free. You're permitted to download, copy, modify, distribute and publicly perform the Music Items on any web or social media platform". It needs no credit, and it doesn't allow remixing the track into a music-only track or registering it with a rights service. `teaser/assets.swift` downloads the file from `https://assets.mixkit.co/music/1048/1048.mp3` into the ignored `teaser/assets/`, so only the rendered video is published.

### Cutting the picture to the track

The listener wants the track's beats to match the video's transitions, even if the video changes.

- **The grid:** the track is 120.0 BPM, measured from its onsets. Its first beat is at 0.005 s, and after a 4-beat intro the band comes in at 2.005 s, a downbeat. The track starts 0.005 s in, so in the video every whole second is a beat and every even second starts a bar.
- **One table, beats untouched:** `cuts` in `teaser/index.html` pairs a story time (the beats' own times) with a video time on the grid, for each scene change and key action: the pop (2.05 to 2.0), the card swipes (8.15 to 8.0, 8.95 to 9.0), the taps on the rule card, play and the bookmark, Back a Beat's pause and play (19.55 to 20.0, 20.75 to 21.0), the end card (30.05 to 30.0), and the end (33 to 34). `seek(t)` draws the story at `storyAt(t)`, straight between rows, so the story plays a little faster or slower between key moments (between 0.74 and 1.2 times). The beat buttons and `teaser.beats` use video times.
- **The privacy lines** arrive 0.5 s apart instead of 0.42 s, so each lands on a beat.
- **Measured:** in the rendered music, 16 of the 18 cuts fall within 10 ms of a strong onset, and the other two are within 30 ms.

### Cutting the track to the picture

- **Downbeat on the pop:** `downbeat` is the time in the file (2.005 s) where the band comes in. The track starts at `downbeat` minus the pop's video time, so that beat lands on the pop.
- **Back a Beat:** the first segment ends at the pause, on the downbeat at 20.0 s, where the viewer expects a hit and hears silence. The second starts at play (21.0 s), from two beats (1 s) before where the first stopped, so the viewer hears the last half bar again. The gap plus the step back is exactly one bar, so the music stays on the grid. Each cut has a 20 to 30 ms fade so it doesn't pop.
- **Clicks:** a 30 ms click made from two decaying sines (3.2 kHz and 1.1 kHz) plays at the pause and at the play, so the taps are heard as well as seen. The music and the two clicks are added in pairs, so a render stays byte-identical.
- **Clear taps:** `touch()` draws a ring that spreads from the finger over 0.5 s after it presses. On the pause and the play, the finger fades in over 0.4 s instead of 0.15 s, and the play button presses in by 14%.
- **End:** the music fades out over the last 2 seconds.
- **Cut points from the page:** `music({ pop, stop, resume })`, the video times of `popAt`, `pauseAt` and `resumeAt` from the cuts table.
- **No file:** the render is silent, and the page logs that the setup script should run.

### Same sound every time

Decoding and resampling the file give the same samples each time. Chrome adds three or more inputs of one node in no fixed order, and floating-point addition depends on the order, but two inputs add the same either way. So no node has more than two inputs: the two segments meet in the fade, and the clicks join it one at a time. Two renders are byte-identical.

### Export

1. After the page is ready, `export.py` calls `teaser.renderAudio()`. The page renders the whole teaser's music (48 kHz, stereo) and returns it as a 16-bit WAV in base64.
2. The script writes it to `teaser/out/casterr-teaser.wav`.
3. ffmpeg gets the piped frames and the WAV, cut to the render's range with `-ss` and `-t`. The audio goes to AAC at 192 kbit/s with ffmpeg's `loudnorm` filter at about -16 LUFS, a common level for social video.

### Preview

When the page loads, it renders the same music into a buffer. Play starts the buffer from the playhead, and the music's clock moves the picture so the two stay in step. Pause, scrubbing and the beat buttons stop it. Browsers allow sound only after a click, which play is.

### Website copy

The `CONTRIBUTING.md` command keeps the sound at 96 kbit/s AAC instead of `-an`. That adds about 400 KB, so the copy stays under 3 MB. The page's `<video>` already has `muted` and `controls`, so it needs no change.

## Risks / Trade-offs

- **Copyright claims on social media.** A library track can still get an automatic claim. → Mixkit bans registering its tracks with rights services and asks for claims to be sent to team@mixkit.co. Keep the track's page and download date as proof.
- **The file changes or goes away at Mixkit.** → The rendered videos keep the music. A missing file only makes new renders silent, and the page says why.
- **Muted viewing.** Most viewers start muted. → The teaser already works without sound.
