# Proposal

## Why

The teaser video from `add-teaser` explains the Queue and the Inbox better than still screenshots. The listener wants it on the website, where people from social media land.

This is a launch step, next to `add-website` and `add-teaser`. It changes nothing in the app.

## What Changes

- **The teaser on the page**, right under the App Store button and above the screenshots.
  - It plays muted, loops and plays inline on iPhone, like a moving picture. It has controls, so a visitor can pause it.
  - A poster image shows until it plays.
- **A web copy of the video:** 720x1280 at 30 fps, about 2 MB, made with ffmpeg from the full export. It lives in `docs/videos/`, with the poster in `docs/images/`.
- **Still no JavaScript and nothing from other sites.** The `<video>` element needs neither.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `website`: the page content gains the teaser video, and a new requirement covers how the video plays and where it comes from.

## Out of scope

- Music. The video stays silent until the teaser gets music.
- A dark version of the video.
- Pausing for visitors who ask for reduced motion. That needs JavaScript, which the site doesn't use. The controls let anyone pause.
- Any change to the app, and an app version bump.

## Impact

- New: `docs/videos/casterr-teaser.mp4` and `docs/images/teaser-poster.jpg`. The video shows the same real shows as the store screenshots.
- Changed: `docs/index.html`.
- `CONTRIBUTING.md`: the ffmpeg line that makes the web copy.
- Needs `add-website` archived first, so the `website` spec exists in `openspec/specs/`.
