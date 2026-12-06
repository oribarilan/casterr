# Tasks

## 1. Setup

- [x] 1.1 Add `teaser/assets.swift`, which fills `teaser/assets/` with the shows' art from Apple's podcast search, a copy of the rounded system font, and the SF Symbols as PNGs. Add `teaser/assets/` and `teaser/out/` to `.gitignore`. Verify: the script writes every file, and `git status` doesn't list them.
- [x] 1.2 Add `teaser/index.html` with the 1080x1920 stage, the timeline (`window.teaser.duration`, `seek(t)`), the preview controls, `?t=` and `?export`, and an empty block for each beat. Verify: the scrubber moves through 33 seconds, the rounded font renders in Chrome, and `?t=` opens paused there.
- [x] 1.3 Add `teaser/export.py` as the design describes. Verify: a 2-second render at 30 fps writes an MP4 that plays, and two screenshots of the same time are the same.

## 2. Twin screens

- [x] 2.1 The phone outline, the status bar, and the shared row and tab bar styles, from the app's look. Verify: a still next to a store screenshot from `~/Downloads/casterr-screenshots/` reads as the same app.
- [x] 2.2 The Inbox with its rows, its footer and the rule card. Verify: a still next to `3-inbox.png`.
- [x] 2.3 The Queue with the mini player. Verify: a still next to `1-queue.png`.
- [x] 2.4 Now Playing, tinted by The Daily's art, with the waveform strip and the bookmark button. Verify: a still next to `4-now-playing.png`.
- [x] 2.5 The "Bookmarked at" toast, the Bookmarks tab row with its note, and Cassy with her cheer, drawn after `CassyView.swift`. Verify: stills shown to the listener.

## 3. The teaser

- [x] 3.1 Beats 1 and 2: the hook and the split, with their captions. Verify: preview at `?t=1` and `?t=5`, shown to the listener.
- [x] 3.2 Beats 3 to 5: the Inbox, the rule card and the cheer, with the touch marks. Verify: a partial render of 7 to 16 seconds, shown to the listener.
- [x] 3.3 Beats 6 to 8: the Queue, Now Playing with Back a Beat, and the bookmark. Verify: a partial render of 16 to 28 seconds, shown to the listener.
- [x] 3.4 Beats 9 and 10: the privacy line and the end card. Verify: a partial render of 28 to 33 seconds.
- [x] 3.5 The camera: perspective moves and background blur across the beats, as the design describes. Verify: a partial render of 0 to 14 seconds, shown to the listener.
- [x] 3.6 The full render at 60 fps. Verify: a 1080x1920 MP4 of about 33 seconds that plays in QuickTime and Chrome, sent to the listener.

## 4. Docs

- [x] 4.1 `CONTRIBUTING.md`: one line in "How the project is laid out" on `teaser/` and how to export. Verify: it reads correctly and has no em dashes.

## Workflow follow-up

- After the teaser works, write a personal skill in `~/.config/dotfiles/agents/skills/` from what worked: the twin, the pixel diff, the timeline, the export and the gotchas.
