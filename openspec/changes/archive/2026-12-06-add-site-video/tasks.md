# Tasks

## 1. The video on the page

- [x] 1.1 Make the web copy and the poster with ffmpeg from `teaser/out/casterr-teaser.mp4`: `docs/videos/casterr-teaser.mp4` (720x1280, 30 fps, H.264, `+faststart`) and `docs/images/teaser-poster.jpg` (a frame from the end card). Verify: ffprobe shows 720x1280 and 30 fps, and the file is at most 3 MB.
- [x] 1.2 Add the `<video muted autoplay loop playsinline controls poster>` under the App Store button in `docs/index.html`, sized like a phone and rounded. Verify: no `<script>`, every address is local, nothing scrolls sideways at 375 points, and screenshots at phone and desktop width in light and dark are shown to the listener.
- [x] 1.3 `CONTRIBUTING.md`: the ffmpeg line for the web copy. `AGENTS.md`: in the website rule, a re-rendered teaser updates the web copy and the poster in the same commit. Verify: no em dashes.

## 2. Publish

- [x] 2.1 When the listener asks, commit and push to main. Verify: the live page plays the video.
