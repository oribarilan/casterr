# Casterr: Product Concept

**Platform:** iOS, native SwiftUI, latest major iOS only
**Model:** Free, open source (MPL-2.0), local-first, no accounts, no server

## The pitch

> **A podcast inbox that triages itself.**
>
> Open the app and something good is ready to play. Casterr sorts new episodes for you, explains every move it makes, and lets you change any of them in one tap.

## Who it's for and how we know it works

Casterr is first the app I use every day. The first people outside that are mainstream listeners coming from Apple Podcasts or Spotify. They rarely triage by hand, so the triage has to happen for them and stay out of the way.

The MVP works when I delete my current podcast app and don't go back. After that, 5 to 10 outside listeners try it on TestFlight.

## Design rules

1. **Sensible defaults.** Every capability works without configuration.
2. **Customize in context.** Change behavior where it matters (on a show, in Now Playing), not in a sprawling settings screen. A small Settings screen holds only the global defaults (Inbox expiry, downloads, default speed), and the places that use them link straight to their section. Per-show speed is set in Now Playing, scoped to "This show" or "All shows".
3. **Explainable automation.** Every automatic move has a visible reason, and the episode's actions are one tap away.
4. **Capture never interrupts listening.** Saving a moment is one tap. Notes are optional.

## Look and feel

Casterr is warm and a little funny. The accent is tangerine orange, titles use heavy rounded type (SF Pro Rounded), and show art appears in every list, on a Shows grid, on the show page, and in the mini player, which also shows how far along you are with a thin line on its bottom edge and the minutes left. Now Playing is tinted by the show's artwork. The copy is warm and witty in one voice, with no setting: an empty Queue says "Silence. Lovely, but let's fix that."

The app icon is Cassy, tilted like a sticker, on a tangerine gradient. In dark mode she turns a light orange on a dark ground. It's an Icon Composer file, `Casterr/AppIcon.icon`, so iOS draws the tinted and clear versions from its layers.

The mascot is **Cassy**, a cassette tape whose two reels are her eyes. She is drawn as a sticker: a cream body, a dark outline, and a hard orange shadow, which keeps her visible on orange, dark, and tinted backgrounds. Her reels spin while audio plays, she dozes on an empty Queue, cheers when the Inbox is cleared, and gets dizzy (spiral eyes) when a feed fails. She is never angry. On first launch, one welcome screen has Cassy explain three steps: follow shows, queue the episodes you want from the Inbox, and press play. After that, onboarding teaches with just-in-time tips: a sticker bubble from Cassy that points at a control the first time you need it, shows once, and closes with its ✕ or any tap. The design mockups are in the [Casterr Glow-Up](https://claude.ai/code/artifact/061fffba-976f-4602-964d-47ebcb6d1d04) page.

## How it works

**Home is the Queue.** The top item is always Now Playing. An "Inbox · N new" row links to the Inbox.

**Every show has a triage level.** New episodes follow it:

| Level | New episodes |
|---|---|
| Auto-queue | Go to the bottom of the Queue |
| Play next | Go to the top of the Queue, right after Now Playing |
| Inbox | Wait in the Inbox, then expire |
| Skip | Never go to your Inbox or Queue; they stay on the show page |

New subscriptions start at Inbox. A star marks a favorite: starred shows sit in their own section at the top of the Shows tab, and their episodes carry a small gray star in the Queue and Inbox. Starring a show whose episodes go to the Inbox sets it to Auto-queue, as onboarding suggests for the shows you never miss; after that the star and the level are separate, so a starred show can use any level, and unstarring keeps the level. The Queue has a top, right after Now Playing, and a bottom: Play Next, Play next shows and shared items go to the top, and Add to Queue, the Inbox swipe and Auto-queue shows go to the bottom. Each followed show has a Play in order switch, on by default: an episode added to the Queue never goes ahead of an earlier episode of its show, or behind a later one. Turn it off for news, so the newest comes first. Dragging, and Play Next on an episode already queued, put it exactly where you asked. Starred shows can also notify: after a background refresh finds a new episode of a starred show, Casterr posts "New from" the show with the episode title, and a tap opens the show page. Cassy asks on the first star, and Settings has the switch. Nothing posts while Casterr is open, and Casterr never shows an icon badge.

**Inbox episodes expire.** After 14 days, an untouched episode moves to the show's archive. The choices are 1, 3, 7, 14, or 30 days, or never. You set your default from the Inbox; a show follows it unless you turn off "Use my default" in that show's settings and pick its own value.

**The app suggests rules, you accept them.** Casterr watches what you do with each show: what you play, how soon, and what you let expire. When a pattern shows up, a one-line card appears at the top of the Inbox and counts in the "Inbox · N new" row:

- "You played the last 4 History Show episodes within a day of release. Auto-queue new ones?"
- "Tech Weekly: last 3 expired unplayed. Skip, unsubscribe, or keep?"

These two cards are all of M4. The thresholds are constants, tuned from real use. One tap accepts. "Not now" hides the card for 30 days. "Never for this show" hides it for good. Nothing changes without your tap, except expiry, which is a rule you set. Learning uses behavior only, no language model. There are no filters: cards only change a show's level or unsubscribe. Judging an episode by its length, title, or topic comes later.

**Reasons.** Each episode remembers its latest move: why it happened and when. An automatic move shows its reason on the episode, such as "Auto-queued" or "Removed after 7 days". There is no Undo button: the episode's action line moves it wherever you want.

**Episode rows.** In the Queue, the Inbox, and on show pages, a tap on an episode opens a line of actions under it, with Play first: Play Next, Add to Queue, Played, Share, Show, and Remove, as each screen needs. The swipes stay as shortcuts. Every row shows its status the same way, in gray words above the title (Queued, In Inbox, Played, Downloaded, or minutes left for a started episode), and only what plays next is orange.

## Words

One word per idea, in everything people read in the app:

| Word | Means | Not |
|---|---|---|
| **Remove** | An episode leaves your Inbox or Queue, because you removed it or because it waited too long. It stays on its show page. | dismiss, clear, archive, tidy, delete |
| **Skip** | A show's new episodes never enter your Inbox or Queue. | archive |
| **Dismiss** | Close one of Cassy's cards or tips. Never used for episodes. | remove |
| **Delete** | Bookmarks and shared files only, because they really are deleted. | remove |
| **Follow** | Add a show, so its new episodes come in. Unfollow stops them. As in Apple Podcasts. | subscribe |

"Archive" and "subscribe" are terms inside the code and specs only.

## Player

- Streaming plus downloads. The top 3 Queue episodes download on Wi-Fi, also in the background, and the number is a setting. A file is deleted when its episode leaves that range, for example after you play it.
- Background audio, lock screen and Control Center controls, sleep timer.
- Playback speed from 1x to 2x with natural-sounding pitch. It has a global default, and each show can override it.
- Skip forward is 30 seconds and skip back is 15, the same on every show. They are not configurable for now.
- **Easy Resume:** when you play again after a pause, Casterr always resumes in a silence before where you paused, never inside a word. After a pause under 5 minutes it takes the latest silence, so usually at most one word plays again. The Easy Resume switch in Settings is on by default: then from 5 minutes away it resumes in the longest quiet gap 2 to 6 seconds before where you paused, so you hear the end of the thought, and further the longer you were away, 5 to 12 seconds after an hour and 8 to 20 seconds after 8 hours. With no gap in that stretch it takes the gap closest to it; with no silence at all, the quietest moment. With the switch off, it always takes the latest silence. The pause is kept on the iPhone, so it also works after the app was closed, for downloaded episodes. The first time it goes back further, Cassy's toast says so once.
- **Voice boost:** evens out loud and quiet voices, so a quiet guest is as easy to hear as the host. It is off by default, with a switch in Settings, and each show can override it from a waveform button in Now Playing. Switching applies right away.
- **Chapters:** from the audio file, or else from a timestamp list in the show notes. A pill under the show notes in Now Playing shows the current chapter and fills as it plays; tapping it lists every chapter as its own progress bar, with the time left in the playing one, and a tap jumps there. A chapter's own picture replaces the artwork while it plays. The lock screen keeps skipping 30 and 15 seconds.
- **Headphone and car buttons:** an AirPods double press bookmarks with a chime and a triple press skips back 15. Settings can set each to skip forward 30, skip back 15, or bookmark. Other headphones and cars follow the same choices with their next and previous buttons. Single press stays play and pause.
- **Now Playing layout:** the controls are at the bottom, near the thumb: speed, voice boost, bookmark, sleep timer and AirPlay in one row, then the scrubber, then skip back, play and skip forward. Share is at the top right. The art shrinks on a small iPhone, so every control stays on the screen. Each button takes taps on at least 44 by 44 points.
- **Release date and show notes:** Now Playing shows the release date next to the show name. Everywhere in the app, the date reads "Today", "Yesterday" or "2 days ago" in the first week and is a full date after it. Two lines of the show notes show under it, and a tap anywhere on them opens the full notes in place of the art. A tap on the notes, or on Close notes, brings the art back. Links in the notes open outside Casterr.
- An episode counts as played when fewer than 60 seconds remain, or when you mark it played.

## Capture

One tap in Now Playing bookmarks the current episode and timestamp without pausing. A toast confirms it and offers Add Note. A few seconds later Casterr writes the note itself when the listener hasn't: it transcribes from 45 seconds before to 15 seconds after the bookmark on the device, and Apple's on-device model sums it up in one sentence. English only for now. A chevron on the bookmark shows the transcript, and the export includes it. Notes are optional and editable later, in place in the Bookmarks tab. The Bookmarks tab searches notes, episode titles, and show titles. Each episode's bookmarks share as one Markdown file through the share sheet, ready for Obsidian, Notes, or any notes app. Export All shares every listed bookmark as one file. A bookmark keeps the show title, episode title, and audio URL, so it survives the episode disappearing from the feed.

## Sharing to Casterr

Casterr appears in other apps' share sheets for audio files (MP3, M4A, and WhatsApp and Telegram voice notes), Apple Podcasts episode links and Podlink episode links, which are what Casterr itself sends. A shared item plays next, like Play next, and a small card with Cassy says "Up next in your Queue". A shared file stays on this phone in the built-in show "Shared with Casterr", with Cassy as its art, until you delete it there; it never syncs, and other devices don't show it. An Apple Podcasts link finds the episode through Apple's lookup and queues it without following the show, or reuses the episode you already have; the show's page offers Follow. A Podlink link does the same: Casterr reads the show and the episode from the link itself, never asks Podlink, and finds the episode in the show's feed.

## Sharing from Casterr

Now Playing has a share button with Share Episode and Share Clip; episode rows have Share in their action line and the show page has Share Show. An episode goes out as "Episode – Show" with its Podlink link, which opens it in the reader's own podcast app; a show goes out with its name and its Podlink link. A clip carries the same text and link. The link is built from the show's Apple Podcasts ID, which Casterr finds by searching Apple's directory for the show's title, and never from an address in the feed, because a private feed's addresses can hold the listener's key. A show that Apple doesn't list with the same feed, such as a private one, goes out as text with no link. Share Clip opens a small editor on the two minutes around now, drawn as loudness bars, with a 30-second clip whose edges snap to pauses between words; you drag it to 5 to 60 seconds and can preview it. The clip becomes a square video of the art Now Playing shows, with a "Clipped with Casterr" badge in the top left and the clip's sound wave moving along the bottom as it plays, at normal speed, sent with the episode's text and link. Streamed MP3s fetch only those two minutes; other streams ask you to download the episode first. A file in Shared with Casterr has no link, so it has two actions of its own: Share File sends the audio as it is, for a friend to share into their Casterr, and Share as Video makes a square video of the whole file, with Cassy, the moving sound wave and a "Shared from Casterr" badge, for everyone else.

## Onboarding and subscribing

- The app has three tabs: Queue, Shows, and Bookmarks. The Inbox stays one tap from the Queue.
- Suggestions come from Apple's documented top podcasts chart for the phone's region, with no genres and no personal picks, under the heading "Popular now" with the region's name. Onboarding shows them with search on first launch, after the welcome screen, and you can skip it. The same view fills the Shows tab whenever you follow nothing. Later, Find Shows in the Shows tab's + menu opens the same screen; the Shows tab's own search covers only the shows you follow, and a row under its matches, or a button when none match, opens Find Shows with the same words. The last top 25 of your region and of the United States, and all show art, are kept on the phone, and Settings can clear them. Outside the United States, the heading switches the chart, and search, to the United States and back. There's no worldwide chart, because Apple has none.
- Search uses the iTunes Search API, which needs no key. It sits behind a provider interface so another directory can be added later.
- You can also import an OPML file or paste an RSS URL, and export your subscriptions as OPML. Apple Podcasts and Spotify don't export OPML. Listeners coming from Apple Podcasts bring their shows with a Casterr shortcut, "Send My Shows to Casterr": it reads their library and opens Casterr on a list of those shows, each set to Follow, to unfollow or star before one Import. Spotify has no way out for other apps, so its listeners rely on search and suggestions.
- Subscribing puts the newest episode through the show's level. Older episodes stay on the show page until you pick them.
- Unsubscribing clears the show's Inbox episodes. Anything you queued stays, unless you choose to remove it when you unfollow. Bookmarks and history always stay.

## Ownership and privacy

No accounts, ads, tracking, or paywalls. Audio comes straight from publishers' feeds. There is no server, so feeds refresh in the background on a best-effort basis and every time you open the app. Casterr syncs through iCloud with CloudKit. When two devices change the same episode, the latest move wins, and that includes the Queue order. A move you made always wins over one that a refresh made for a new episode. Changes from another device show when you open the app or pull to refresh.

## Primitives

Data splits into what comes **from the feed**, a cache that can be wiped and re-fetched, and what is **about you**, which syncs.

| Primitive | What it is | Syncs |
|---|---|---|
| Show | A podcast feed. Identified by its normalized feed URL at subscribe time. That key never changes, even when the feed moves. | No |
| Episode | One feed item. Identified by its GUID, otherwise by its audio URL. | No |
| Subscription | You following a Show: level (including Play next), expiry override, speed override, and the show's recent outcomes for learning | Yes |
| Episode state | Exactly one place (Inbox, Queue, Archive with a reason, or none), its Queue position when queued, listening progress, and its latest move (reason and time) for explanations | Yes |
| Proposal | A pending rule card, computed from outcomes. Only your dismissals are stored. | Dismissals |
| Bookmark | Episode, timestamp, optional note (typed or written by Casterr), transcript of the minute around it, plus a snapshot of titles and audio URL | Yes |
| Shared with Casterr | The built-in show of files shared to Casterr, and the files themselves | No |
| Settings | Global defaults: expiry, speed, how many Queue episodes to keep downloaded | Yes |
| Download | The audio file on this device | No |

**Invariants**

- An episode is in exactly one place.
- Playing anything moves it to the top of the Queue.
- Automation never reorders what you queued yourself.
- User choices beat automation, and every automatic move says why it happened.

## Roadmap

Each milestone is one OpenSpec change.

1. **Player core:** subscribe by RSS URL or OPML, stream, background audio, lock screen, speed, skip, sleep timer, progress, manual Queue.
2. **Inbox and triage:** levels, expiry, play next, the Inbox screen, and undo of automatic moves.
3. **Downloads and refresh:** auto-download the Queue on Wi-Fi, best-effort background refresh.
4. **Rule cards:** two learned proposals in the Inbox: auto-queue a show you always play, and skip or unsubscribe a show you ignore.
5. **Onboarding:** tabs, top chart suggestions, iTunes search, starring favorites, and OPML export.
6. **Capture:** bookmarks, notes, search, Markdown export.
7. **OPML export:** folded into M5.
8. **CloudKit sync:** the listener sets up the team and container. Done means one phone plus records visible in the CloudKit dashboard.

Then Casterr becomes my daily driver, and TestFlight follows.

**After the MVP:** listening sessions ("I have 25 minutes"), skip silences, topic-aware learning with Apple's on-device model, transcripts, CarPlay, Apple Watch. Parked work is in `BACKLOG.md`.

## Open questions

- The name still needs a trademark check and an App Store name check before launch.

## References

Castro is the main interaction reference for the Inbox and Queue. Pocket Casts, Overcast, and Apple Podcasts set the bar for playback. Check licenses before reusing any open-source code.
