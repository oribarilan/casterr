# Notes for the HTML twin teaser skill

Raw learnings from building the Casterr teaser, kept for the personal skill in `~/.config/dotfiles/agents/skills/`. Add to this file as the work goes on. Reference: almonk's Rex launch video (an HTML/CSS twin of a macOS app, a pixel diff against the native app, and the frames filmed in three.js).

## Plan before building

- Storyboard the video first, and build the twin only for the screens and states the story shows.
- Ask who watches it and where. That decides the length, the shape (9:16 for phones and social) and whether a twin is allowed. Apple's App Store app previews must be captured from the app itself, so a twin is only for websites and social media.
- The hardest idea to explain gets the first seconds. For Casterr, that was the Queue and the Inbox, explained with one picture and one sentence before any screen.
- Get the wording from the app's source code (grep the views), not from memory.
- Don't invent news about real people in made-up episode titles.
- A builder check (a fresh agent reads the plan and lists what it would have to guess) caught the font, icon and bookmark-flow problems before any code.

## Fonts and icons on macOS

- Headless Chrome ignores `ui-rounded` and falls back to a serif font. Copy `/System/Library/Fonts/SFNSRounded.ttf` into a gitignored folder and load it with `@font-face` and `font-weight: 1 1000`, because it is a variable font.
- iOS adds letter spacing (tracking) from a table in the font, and Chrome doesn't. Adding it back per font size was the biggest single fix in the pixel diff.
- HTML can't use SF Symbols. A short Swift script renders them with `NSImage(systemSymbolName:)` and `NSImage.SymbolConfiguration` to black PNGs, and CSS `mask-image` colors them. Don't commit them.
- Podcast art comes from Apple's lookup API (`itunes.apple.com/lookup?id=...&entity=podcast`, `artworkUrl600`). Check the returned names. Don't commit the art.
- One script (`swift teaser/assets.swift`) fetches and renders all the assets, so a fresh clone is one command away.

## Fidelity

- Write the twin in device points (402x874 for this iPhone) inside one scaled container. Render at `device_scale_factor` 3 to line up with 1206x2622 screenshots.
- Build the screens from data, so a calibration mode can show the exact content of a real screenshot while the teaser shows its own.
- The pixel diff gives a mean absolute difference and the share of pixels off by more than 40. Ignore art and photos. Final scores were 1.2 to 3.7% of pixels off.
- A `?screen=<ids>` preview with `&bare` and `&calibrate` makes stills and diffs quick.

## Timeline and export

- All motion is a pure function of time. `seek(t)` resets every element, then replays every beat that has started, with its progress clamped, so a beat's end state carries forward.
- No timers, no CSS transitions, no `requestAnimationFrame` in export. Set class toggles on every seek.
- Check that the same time gives the same screenshot, also after seeking to a later time first.
- Preview: a scrubber, beat buttons, `?t=<seconds>` and `?export`.
- Export: Playwright drives the installed Chrome (`channel="chrome"`, no browser download). It seeks each frame and pipes each PNG screenshot into ffmpeg with `-f image2pipe` and `libx264`, `yuv420p`, `-crf 18`, `+faststart`. `--from`, `--to` and `--fps 30` make partial renders fast.
- Launch Chrome with `--disable-gpu` for export. GPU rasterization reuses text drawn at other scales, which was the real cause of frames that depended on seek order. Try this before any compositing tricks.
- Even in software mode, Chrome keeps a layer's earlier raster between seeks. In export only, hide the stage for one drawn frame (two `requestAnimationFrame` calls) before drawing. Then `seek()` returns a promise, which `page.evaluate` waits for.
- Don't use `backdrop-filter` in frame-exact renders. Its blur varies between runs. An opaque background is close enough.
- Never edit the page while a render runs. The export reads the page once, so the video would be stale.
- Before text types into a list row, grow the row to the full text's height. Otherwise the row jumps at each new line.
- For a card stack, render every card up front, hidden and lower in z-index. The next card fades and scales in, so nothing is rebuilt during a beat.
- Read the app's gesture code, not only its screens. `InboxCard.swift` gave the exact tilt (offset / 20 degrees), the stamp fade distance (90 pt) and the fly-off distance (1.6 times the width).
- Check what the app shows in each state a beat creates. For example, a started episode shows "Paused" and a play button, not "Up next".
- Aim touch marks at a stable parent, not a child that hides after the tap.
- In a frame-to-frame difference pass, flag frames whose difference is more than 2.5 times both neighbours. That finds real jumps.
- Make the end-card icon at least as large as it is shown. A 256 px PNG at 300 px looks soft.
- A full 33 s render at 60 fps takes about 5 minutes. A 16 s render at 30 fps takes under a minute.
- The user's direction changed the look twice after the first render ("balloon that pops, not a melt", "card swipes look nicer than row swipes"). Render a short draft early and expect to iterate.
- Change elements only through helpers (`style()`, `toggle()`, `text()`) that record each element's first style, class and text. Then `reset()` can restore everything in one place. Restoring by hand misses things.
- A beat's draw also runs after the beat ends, with the full time. Every value must come from `span()`, or the beat must return early once its elements are back at their base.
- Chrome screenshots depend on what was drawn before:
  - Put `will-change: opacity` on everything that fades.
  - Never put `will-change: transform` on text that scales. It freezes the text at its first resolution and blurs it.
  - Re-inserting the phone and the scene nodes on each seek makes Chrome draw them fresh.
  - 3D transforms, text in 3D layers and backdrop blur can still differ by a few levels, which can't be seen.
  - Two seeks of the same time in a row, and a straight render from 0, are always identical. That is what export needs.
- To collapse a row, shrink the height and the vertical padding together. With border-box sizing, height 0 can't go below the padding.
- To aim touch marks inside a 3D-transformed phone, add up `offsetLeft` and `offsetTop`. They ignore transforms, but `getBoundingClientRect` doesn't.
- Scale the phone about its center before adding camera moves, and keep its top below the caption's last line in every beat that has a caption.
- Ease counters out (fast, then slow), so the viewer can read the last numbers.
- Check order: a contact sheet every 0.5 s, then a shuffled-seek byte comparison, then the MP4, then a frame-to-frame difference pass on the MP4 to find jumps.
- Give phone-frame classes unique names. A `.body` class in the twin collided with the frame's `.body`.
- Split the twin's CSS and data into `twin.css` and `twin.js` before the page passes about 1,000 lines. Keep the stage, the captions and the beats in `index.html`.
- Camera: CSS `perspective` on the stage with 3D transforms on the phone, plus blur on background layers. Filming the frames in three.js is the fallback.

## Working with agents

- Give one agent the one file it writes. Resume the same agent for the next step, so it keeps what it learned about the file's structure.
- Ask the agent to report the element ids that later steps animate.

## Polish round

- `NSImage` loads SVG directly. A short AppKit script turns an Icon Composer `.icon` file's light-appearance layers (in the order `icon.json` lists them, with the first one on top) and its gradient into a large PNG. It has no Liquid Glass or lighting, but it is sharp.
- Give a counter badge a fixed width for its largest number. An automatic width jumps at each new digit.
- A touch mark needs a light edge and a dark edge to read on every background: a white ring with a soft dark shadow. It is still faint over a white control.
- To slow one part of a beat without moving the other beats, compress the steps before it.
