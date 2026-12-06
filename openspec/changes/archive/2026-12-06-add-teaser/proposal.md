# Proposal

## Why

Casterr 1.0 is in App Review, and the new website has screenshots but no video. The listener wants a short teaser for the website and for sending to people on social media. The two ideas people miss most are the Queue and the Inbox, so the teaser explains them first, with the line "Your Queue is what you'll play. Your Inbox is what you might."

The teaser isn't for the App Store page. Apple wants app previews captured from the app itself, so this teaser can be built from an HTML twin of the app.

This is a launch step, next to `app-store-release` and `add-website`. It changes nothing in the app.

## What Changes

- **An HTML twin** of the screens the teaser shows: Inbox (with a rule card), Queue, Now Playing, the bookmark note, and Cassy. It copies the app's light look, words and layout. It isn't a working app.
- **A scripted teaser** of about 33 seconds, played by the twin on a timeline that can jump to any moment, so a beat can be watched and tuned alone. The storyboard:
  1. The problem: "Your podcast app feels like homework." over an unplayed count that swells like a balloon and pops.
  2. The idea: new episodes split. Shows you love go to the Queue ("Ready to play."), the rest to the Inbox ("Waiting for a yes.").
  3. The Inbox: the top card swiped into the Queue, and the untouched episodes leave on their own.
  4. A rule card: "Queue new The Daily episodes for you?"
  5. The empty Inbox, and Cassy cheers.
  6. The Queue, then Now Playing with Back a Beat.
  7. A bookmark, then the Bookmarks tab, where its note writes itself.
  8. "No account. No ads. No tracking." and the end card with the icon, the name, the tagline and "Coming soon to the App Store".
- **An export script** that renders the timeline frame by frame into a silent 1080x1920 MP4.
- **Real shows**, as in the store screenshots. A setup script downloads their art, copies the Mac's rounded system font and renders the SF Symbols the twin needs. None of these are committed.

## Capabilities

### New Capabilities

- `teaser`: the HTML twin, the teaser's storyboard, and how it becomes a video.

### Modified Capabilities

None.

## Out of scope

- Music. It comes later, as one more step in the export.
- Putting the video on the website. That is a later change to the `website` spec.
- A dark-mode version, other lengths, or other shapes (16:9, square).
- App Store app previews.
- Any change to the app, and an app version bump.

## Impact

- New: `teaser/` with the twin page, the assets script and the export script. The assets and the exported frames and videos are ignored by git.
- `CONTRIBUTING.md`: one line on where the teaser lives and how to export it.
- Tools: the Chrome already installed, Playwright for Python (pip, in a virtual environment), ffmpeg, and Swift for the assets script. No new tools in the app or its build.
