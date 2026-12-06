# Tasks

## 1. The music

- [x] 1.1 Add the audio pipeline: an offline render of the teaser's music and a WAV encoder, with `teaser.renderAudio()` on the page. Verify: `renderAudio()` called twice in Chrome returns the same bytes.
- [x] 1.2 Make four drafts with free Mixkit tracks, each cut so a downbeat lands on the pop, for the listener to choose from. Verify: the listener chooses one.
- [x] 1.3 Pin the chosen track in `teaser/music.js` with its downbeat, the Back a Beat cut and the fade, and download it in `teaser/assets.swift`. Remove the sound effects and the music made in code. Verify: two renders match byte for byte, the music is silent from 19.55 to 20.75 s, it peaks below 0 dBFS, and the assets script downloads the same file as the draft.

- [x] 1.4 Cut the picture to the track: a table in `teaser/index.html` that moves each scene change and key action onto a beat, the downbeat at 2.005 s on the pop, Back a Beat one bar apart, the privacy lines one beat apart, and a 34-second end. Verify: every cut falls on a strong onset in the rendered music, two renders match, and every frame renders the same in any seek order.

- [x] 1.5 Make Back a Beat clear: the pause on the downbeat at 20.0 s, the music stepping back two beats on play at 21.0 s, a click on each, a ring on every tap, and a longer finger lead and a button press on the pause and the play. Verify: the music is silent between the clicks, every cut still lands on a strong onset, two renders match, and stills show the finger, the press and the ring.

## 2. Preview and export

- [x] 2.1 Play the music in the preview: play starts it from the playhead, and pause, scrubbing and the beat buttons stop it. Verify: play from `?t=20`; the clock follows the music, and pause stops it.
- [x] 2.2 In `teaser/export.py`, write the WAV to `teaser/out/` and give ffmpeg the frames and the WAV in one run, cut to the range, as AAC with `loudnorm`. Update the docstring. Verify: `ffprobe` shows an AAC track on a full render and on `--from 7 --to 16 --fps 30`.

## 3. Ship

- [x] 3.1 Render the full teaser. Change the web-copy command in `CONTRIBUTING.md` to keep the sound (`-c:a aac -b:a 96k` instead of `-an`), and name the track and its license there. Make the web copy and the poster again. Verify: `docs/videos/casterr-teaser.mp4` has an AAC track and is at most 3 MB, and the page plays it muted with sound available from the controls.

## Workflow follow-up

- After this change is archived, change "a short silent video" in the Purpose of `openspec/specs/teaser/spec.md` to "a short video", then run `openspec validate --specs --strict`.
