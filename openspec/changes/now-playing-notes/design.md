## Context

`EpisodeInfo` already holds `summary` (the feed's `description`, with HTML) and `publishDate`, and the player holds the playing episode. Nothing in the app shows the notes in full: the Inbox card shows three lines without HTML. Now Playing is one centered `VStack`, with Share and AirPlay as overlays in the top corners.

Twelve feeds were checked on 2026-12-28 (Planet Money, The Daily, ATP, חיות כיס and others, up to 10 episodes each). In every one, `description` was as long as `content:encoded` or longer. All of them had links and paragraphs, and none had pictures.

## Goals / Non-Goals

**Goals:**
- Read the notes without losing the controls.
- Put the controls that are used most nearest to the thumb.

**Non-Goals:**
- A general HTML view. Notes are text with paragraphs and links.

## Decisions

**Keep reading `description`.** The check above shows that it holds the full notes. Reading `content:encoded` too would add a field and a migration for no gain in those feeds.

**Turn the HTML into an `AttributedString` in the package.** A new `ShowNotesText` sits next to `HTMLText`. It breaks lines at `br`, `p`, `li` and `div`, keeps the address of each `a`, finds bare addresses with `NSDataDetector`, and drops every other tag. Alternative: the system's HTML importer. It runs WebKit on the main thread and can load pictures and styles from the publisher's servers, which Casterr must not do without a tap.

**Links from notes are untrusted.** Only http, https and mailto addresses become links. Other schemes stay plain text. A tap opens the link outside Casterr.

**The notes take the place of the art in the same screen.** The controls are one view that doesn't change when the notes open, so nothing under the thumb moves. A sheet would cover them.

**Open notes belong to one episode.** The screen keeps the key of the episode whose notes are open, not a yes or no. When another episode starts, the keys differ and the art shows again. Alternative: swap to the next episode's notes, which changes the text while the listener reads.

**The art takes the height that is left, up to 280 pt.** The controls and the text have fixed sizes and the art fills the rest. No sizes for each iPhone are needed. The background tint still loads the 280 pt art, so it comes from memory.

**The date stands next to the show name (R2).** On 2026-12-29 the listener asked where else the date could go, and saw it at the start of the notes lines (R1), next to the show name (R2) and above the title (R3). R2 keeps the date in the same place when the notes open, and leaves the two lines to the notes. The date takes its full width and a long show name is cut.

**Days for the first week, then the date.** The listener asked for relative time for recent episodes on 2026-12-29. After a week a date says more than "5 weeks ago". It counts calendar days, not hours, so an episode from 23:00 last night is from yesterday. The listener asked for it in the Inbox and the Queue too. All rows are one view, so a show's page gets it as well, and one rule covers the whole app.

**The first lines are one button.** Two lines at most, fading into "more". VoiceOver reads "Show notes", not the cut text.

**A taller pill, not a full-width bar.** The listener chose the pill (P1) over a bar as wide as the scrubber (P2) on 2026-12-28, with a minimum width. 200 points is a little under half of the largest iPhone's width, so a short name still gives an easy target.

**A file in Shared with Casterr shows neither.** Its date is the day it was shared, not a release date, and it has no notes.

## Risks / Trade-offs

- [The order of the controls changes for people who know the old one] → The listener chose it. Every button keeps its icon, and the bookmark button moves up by one row and the scrubber.
- [Five buttons in a row, with a sleep timer counting down, can be too wide on a small iPhone or with large text] → Keep the row on one line, cap its text size, and check it on the smallest iPhone that runs iOS 27.
- [Very long or broken notes could take time to turn into text] → Do it off the main thread, once for each episode, and cut them at 50,000 characters. The longest in the twelve feeds had 27,000.
- [A tap that just misses a link closes the notes] → The listener asked for the large tap area on 2026-12-28. The first lines open them again with one tap.
- [Pulling down at the top of the notes closes Now Playing] → That is how iOS sheets with scrolling text behave. Accepted.
