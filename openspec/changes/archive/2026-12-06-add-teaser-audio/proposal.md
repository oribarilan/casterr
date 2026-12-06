# Proposal

## Why

The teaser is silent. A short video on social media gets more attention with music. The add-teaser proposal left music for later. The listener wants upbeat music now, with a click as the only sound effect, on Back a Beat's pause and play. They chose a free track from Mixkit after hearing four drafts: "Turn This Up a Little Louder!" by Michael Ramir C.

This is a launch step, next to `app-store-release`, `add-website` and `add-teaser`. It isn't a roadmap milestone, and it changes nothing in the app.

## What Changes

- **Music from a free library.** The track is used under the Mixkit Stock Music Free License, which allows commercial use, social media and ads, with no credit. The setup script downloads it into `teaser/assets/`, which git ignores, so the file is never published on its own.
- **Cut to the music.** The track is 120 BPM. Its 4-beat intro plays under the hook, and the band comes in on the pop. Each scene change and each key action (the card swipes, the taps, Back a Beat's pause and play, the end card) is moved onto a beat, by playing parts of the story a little faster or slower. The music stops on a downbeat when Now Playing pauses, with a click, and on play it clicks and picks up two beats before where it stopped. The teaser runs 34 seconds, so the music fades out on a bar line.
- **Clearer taps.** Every tap shows a ring that spreads from the finger. On the pause and the play, the finger comes in early and the play button presses in.
- **Export with sound.** The page renders the music offline into a WAV. The export script gives it to ffmpeg with the frames, so the MP4 gets an audio track. Partial renders get the matching part of the sound.
- **Music in the preview.** Pressing play in the preview plays the music in step with the picture.
- **The website copy keeps the music.** The page's video still starts muted. A visitor can turn the sound on with the video controls.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `teaser`: a new Music requirement, and Export makes an MP4 with sound instead of a silent one.
- `website`: the Teaser video requirement says the copy carries the sound, which plays only when the visitor turns it on.

## Out of scope

- Other sound effects. Only the pause and the play click.
- Music made in code. A draft was made and the listener preferred a library track.
- Other cuts, or a voice-over.
- App Store app previews, and any change to the app or its version.

## Impact

- `teaser/music.js` (new): loads the track, cuts it to the sync points, adds the two clicks, renders it offline, and encodes the WAV.
- `teaser/index.html`: a table that maps the story's key moments onto the track's beats, the music's cut points, `teaser.renderAudio`, and music in the preview's play and pause. The privacy lines arrive one beat apart.
- `teaser/assets.swift`: also downloads the track.
- `teaser/export.py`: renders the WAV first, then gives ffmpeg the frames and the WAV in one run.
- `CONTRIBUTING.md`: the web-copy command keeps the sound instead of dropping it (`-an`), and a line that names the track and its license.
- `docs/videos/casterr-teaser.mp4` and `docs/images/teaser-poster.jpg`: rendered again.
- No new tools. Chrome has Web Audio, and ffmpeg is already used.
