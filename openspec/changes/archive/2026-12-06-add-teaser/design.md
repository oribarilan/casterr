# Design

## Context

See proposal.md, Why. The twin copies screens that already exist. The reference is the app itself:

- **Screenshots:** the store screenshots (1206x2622, light and dark) in `~/Downloads/casterr-screenshots/` on the developer's Mac (not in the repository), and the README screenshots in `.github/readme/`.
- **Colors and font:** `Casterr/Screens/Theme.swift`. Tangerine is #FF5A1F, tangerineText #C2410C, cream #FFF4EC, and the font is the system rounded font.
- **Inbox and rule card:** `Casterr/Screens/InboxView.swift`. The card asks "Queue new <show> episodes for you?" with the show name in tangerineText, and the reason "You play it the day it drops." The footer reads "Unplayed episodes are removed after 14 days ›".
- **Rows:** `Casterr/Screens/EpisodeRow.swift` and `Casterr/Screens/QueueView.swift`, with gray status words above the title and only what plays next in orange.
- **Now Playing:** `Casterr/Screens/NowPlayingView.swift`, tinted by the show's art.
- **Bookmarks:** `Casterr/Screens/BookmarksView.swift`.
- **Cassy:** `Casterr/Screens/CassyView.swift`, including her cheer.
- **Words:** the "Words" section of `podcast_app_concept.md`. The twin never shows "archive".

Chrome and ffmpeg are on the developer's Mac. Playwright for Python installs with pip in a virtual environment and drives the installed Chrome (`channel="chrome"`), so it downloads no browser.

Headless Chrome ignores `ui-rounded` and falls back to a serif font. A copy of the system rounded font file (`/System/Library/Fonts/SFNSRounded.ttf`), loaded with `@font-face`, renders correctly at every weight. HTML can't use SF Symbols, but a short Swift script renders them to PNG through `NSImage(systemSymbolName:)`. Both were tested on this Mac.

## Goals / Non-Goals

**Goals:**

- A viewer who has never heard of Casterr understands the Queue and the Inbox from the teaser alone.
- The same source always renders the same video, frame for frame.
- Tuning one beat means editing one part of one file and watching that moment in the browser.

**Non-Goals:**

- A twin that responds to taps. It only plays the script.
- Pixel-exact copies of the app. It needs to read as Casterr at phone size in a feed.
- Reusable video tooling for other projects.

## Decisions

### Approaches considered

- **A. Plain HTML with a frame-by-frame export (chosen).** One HTML file holds the twin and the timeline. A Python script opens it in Chrome through Playwright, jumps to each frame's time, screenshots it, and ffmpeg joins the frames. It needs nothing new and matches the website's plain style. The cost is a small timeline helper written by hand.
- **B. Remotion.** A React framework for videos, with a good preview and audio tools. Rejected because it brings a Node and React project into an iOS repository, for one 30-second video.
- **C. Real-time screen recording of the page.** Rejected because frames drop and the result is soft.

### One seekable timeline

All motion is a pure function of time. The page exposes `window.teaser = { duration, seek(t) }`. `seek(t)` puts every element in its state for time `t` in seconds and returns when the page is ready to screenshot. Nothing uses wall-clock timers, `requestAnimationFrame` loops or CSS transitions that run on their own.

The builder chooses the mechanism. Two that work:

- CSS `@keyframes` on each element, all paused, with `seek` setting `currentTime` on every `document.getAnimations()` entry.
- A small table of beats, each with a start, an end and a function that sets styles from its progress.

Each beat is one named block in the file with its start time, so moving or retiming a beat is a local edit.

### Preview controls

Opened plainly, the page plays the teaser in real time with a scrubber, play and pause, and beat names to jump to. The URL `?t=12.5` opens paused at that moment. `?export` hides the controls and leaves only the 1080x1920 stage. Preview playback can use `requestAnimationFrame` to call `seek` with the clock time, because export never uses it.

### Stage and frame

- **The stage:** 1080x1920 CSS pixels on the cream background.
- **The twin:** a simple drawn iPhone outline with the screen inside, about 70% of the stage height. The status bar shows 9:41 with full battery and signal.
- **Captions:** in the system rounded font, bold, dark text on cream, above the phone. They never cover the screen.
- **Full-stage beats:** the opening hook, the split and the end card can fill the stage without the phone.
- **Look:** light mode only.

### Camera

The phone moves like it is filmed, with CSS only:

- **Perspective:** the stage has `perspective`, and the phone tilts with `rotateX`, `rotateY` and `translateZ`. For example, it eases in from a slight angle, pushes in on the control a beat is about, and settles flat while the listener reads a caption.
- **Depth of field:** layers behind the focus (the split's tiles, the cream backdrop shapes) get a small `filter: blur()`.
- **Same timeline:** the camera is part of the timeline like everything else, so export stays frame-exact.
- **Fallback:** if CSS falls short, a later step can film the exported frames in three.js, as in the listener's reference. That isn't part of this change.

### Fidelity check

Each copied screen (Queue, Inbox, Now Playing) has a calibration mode, `?screen=<id>&calibrate`, that shows the exact content of the matching store screenshot. A diff script outside the repository renders it at 3x and scores the pixel difference against the screenshot. The twin is tuned until text, spacing and chrome line up. Art can't match exactly, so it doesn't count.

### Storyboard and timing

About 33 seconds at 60 frames per second. The times are targets, and the builder can tune them.

| Time | Beat | On screen | Caption |
|---|---|---|---|
| 0 to 3 s | Hook | A small "unplayed" badge inflates like a balloon as its count climbs past 200, then pops | "Your podcast app feels like homework." |
| 3 to 7 s | Split | Episode tiles with real show art drop in from the top. Starred shows slide into a Queue lane, the rest into an Inbox lane, each with its app icon (the Queue's list icon, the Inbox's tray) | "Your Queue is what you'll play. Your Inbox is what you might." The lanes are labeled "Ready to play." and "Waiting for a yes." |
| 7 to 11 s | Inbox | The Inbox screen. The top card swipes into the Queue, as in the app's card stack, and the next card takes its place. A 14-day clock runs fast, and the episodes nobody touched leave | "Don't want it? Do nothing. It leaves on its own." |
| 11 to 14 s | Rule card | The rule card slides in at the top of the Inbox, and a tap accepts it | "It notices your habits. You decide." |
| 14 to 16 s | Cheer | The empty Inbox, with Cassy cheering | none, or a short "All caught up." |
| 16 to 18 s | Queue | The Queue full of the right episodes, with the mini player | "Open the app. Press play." |
| 18 to 23 s | Back a Beat | A tap on the mini player opens Now Playing. Pause, then play. A waveform strip under the scrubber shows the playhead stepping back to a quiet gap | "Back a Beat. Hear the end of the thought." |
| 23 to 28 s | Bookmark | As in the app: a tap on the bookmark button shows the "Bookmarked at" toast with Add Note. Then the Bookmarks tab, where the bookmark's note types itself into its row | "Bookmark a moment. Casterr writes the note, on your iPhone." |
| 28 to 30 s | Privacy | Full stage | "No account. No ads. No tracking." |
| 30 to 33 s | End card | Icon, "Casterr", "Podcasts, not homework.", and a "Coming soon to the App Store" pill like the website's | none |

The end card text is fixed. After Apple approves 1.0, a later change swaps in Apple's badge and renders again, at the same time as the README and the website.

Taps show as a soft round touch mark, so viewers see what was pressed. Screen changes use the iOS motions: push, sheet up, and rows sliding.

### Real shows and the local assets

The shows match the store screenshots, for example The Daily, Crime Junkie, Up First, Radiolab and 99% Invisible. The builder picks the full set. The rule card uses The Daily.

`teaser/assets.swift` (run with `swift teaser/assets.swift`) fills `teaser/assets/`, which git ignores, because none of it is the project's to publish:

- **Art:** it looks up each show in Apple's public podcast search and saves its artwork as a 600 px image.
- **Font:** it copies `/System/Library/Fonts/SFNSRounded.ttf`.
- **Icons:** it renders the SF Symbols the twin uses (for example `tray`, `list.bullet`, `square.stack`, `bookmark`, `play.fill`, `pause.fill`, `star.fill`, `waveform`, `gobackward.15`, `goforward.30`) as black PNGs at a large size. The page colors them with CSS `mask-image`.
- **Missing assets:** the page still renders, with plain squares for art, the system font, and no icons.
- **Episode titles and dates:** written into the page as fixed text, so the video doesn't change when feeds do.

### Export

`teaser/export.py`:

1. Starts a local web server for `teaser/`.
2. Opens `?export` in Chrome (Playwright, `channel="chrome"`) at a 1080x1920 viewport, scale 1.
3. Waits for fonts and images.
4. For each frame `n`, calls `seek(n / 60)`, screenshots, and pipes the PNG straight into ffmpeg, so no frame files are kept.
5. ffmpeg writes H.264, yuv420p, 60 fps, CRF about 18, `+faststart`. The result is `teaser/out/casterr-teaser.mp4`.

`teaser/out/` is ignored by git. The script takes `--fps` and `--from`/`--to` for quick partial renders. Music later becomes an `--audio` file muxed in by ffmpeg.

## Risks / Trade-offs

- **The twin drifts from the app as the app changes.** → It's a launch asset. When the app's look changes a lot, re-shoot or retire it.
- **The font and the icons come from macOS.** → Export runs on a Mac. They are used only to depict the iOS app, and they are never committed.
- **Real show art in a shared video.** The listener chose real shows. → The art isn't committed, and the video doesn't suggest that any show endorses Casterr.
- **Thirty-three seconds is too long for some feeds.** → Beats are separate blocks, so a shorter cut is a later edit.
- **Rendering 1,900 screenshots takes a few minutes.** → `--from`/`--to` and `--fps 30` keep tuning renders fast.
