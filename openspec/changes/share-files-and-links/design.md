## Context

The share extension turns an Apple Podcasts link into a `DirectoryEpisode` (title, feed address, GUID, audio address) and drops it in the App Group. The app picks it up and calls `FeedService.playNext`, which reuses an episode with the same GUID or reads the feed. `ShareText` already writes Podlink links in the "feed address and GUID, both base64" form. See proposal.md for the reason for the change.

## Goals / Non-Goals

**Goals:**
- Reuse the drop and the app side of a shared link unchanged. Only the extension learns a new kind of link.
- Make it impossible for a sent link to hold a feed address, instead of guessing which addresses are private.
- Reuse the clip video code for whole files.

**Non-Goals:**
- Support for other link services, or a general link format.

## Decisions

**The extension reads the feed.** A Podlink link has no episode title, and an MD5 can only be matched against the feed's GUIDs. The extension fetches and parses the feed with `FeedFetcher` and `FeedParser`, then drops a normal `DirectoryEpisode`. The card can then show the title or say that the episode wasn't found. Alternative: drop the bare link and let the app find the episode. That needs a new kind of note, and the card would say "Up next" for an episode that may not exist.

**The app reads the feed again.** `playNext` fetches the feed a second time for a show the listener doesn't have. Passing the parsed feed through the App Group would save one download but add a file format. Keep the second fetch.

**Telling the forms apart.** A show part that is only digits is an Apple ID; anything else must decode to an http or https address. An episode part of 32 hex digits is an MD5; anything else must decode to text. A base64 GUID could in theory also be 32 hex digits, so compare each feed GUID both ways when the part looks like an MD5. The decoder takes both base64 alphabets, with or without padding.

**Feed addresses from links are untrusted.** Accept only http and https with a host, and go through `FeedFetcher` like any other feed.

**MD5 from CryptoKit** (`Insecure.MD5`). It only matches identifiers, so its weakness doesn't matter.

**Card messages.** `wrongKind` becomes "Casterr takes audio files and podcast episode links." Podlink links get "Casterr couldn't find that episode in the show's feed." and "Casterr couldn't reach the show. Check your connection and share again." The Apple Podcasts messages stay.

**Links use the Apple Podcasts ID.** Keys sit in the query, the path or the user name of an address, and some public feeds have a query too (ATP's does), so a rule that spots private addresses would miss some. An ID can't leak a key. Casterr takes the ID only when Apple's directory gives the same `ShowKey` for its feed.

**Find the ID after a feed is saved.** When a show has no ID, search Apple's directory by its title and keep the match. With no match, try again after a week. With an error, stop and try at the next refresh. One show at a time, 6 seconds apart: Apple takes about 20 searches a minute, and the listener's own searches need room. A tap on Share then has nothing to wait for. Alternative: look it up on the tap, which makes the listener wait and fails offline.

**No fallback address.** Today `ShareText` falls back to the episode's page or its audio. Both come from the feed and could hold a key, so without an ID there is only text.

**Share as Video reuses `ClipVideo`** with the file's full range. The first build wrote 1 frame a second with the whole file's waveform filling slowly. On the iPhone that read as a blurry still: the fill moves under 1 px a second for 20 minutes, and with no bit rate set the encoder gave the picture about 10 kbps. The listener asked for a sharp picture first and a live wave second, and chose the scrolling wave (A) over a pulse from the middle (B).

**The wave scrolls.** `ClipVideo` reads the cut audio's loudness 8 times a second, and each frame draws the bars around the current time over a copy of the still picture: bars 20 px apart, so the wave moves 160 px a second. Clips use the same video, so both look the same. The clip editor's preview keeps its still bars. The bars are scaled so that ordinary speech fills the height (`LoudnessBars.wave`). Scaled against the loudest moment, a real clip with one loud laugh showed a row of dots for 8 seconds.

**Frame rate, bit rate and audio are set for a small video that is still fun to watch.** The listener asked for that balance. Measured on an M6 Mac with a real 30-second clip (detailed show art) and 5 to 20 minutes of talk (Cassy's art), each compared with an 8 Mbit/s render:

- 30 frames a second, not 15. The wave moves 5 px a frame instead of 11, and at the same bit rate the picture looks the same. A file over 10 minutes gets 15 frames a second, because the time to make the video follows the number of frames.
- Video: 500 kbit/s for up to 3 minutes, then 90 Mbit divided by the length, and never under 100 kbit/s. At 30 frames a second show art is clean at 300 kbit/s and breaks up at 200; Cassy's art is clean at 100 and breaks up at 60.
- Audio: the writer encodes AAC again at 48 kbit/s for each channel. The cut was 250 kbit/s, which was half of a video's size.

Results: a 30-second clip is 2.3 MB (3.8 MB at 15 frames a second with the old rates), 5 minutes are 15 MB, 10 minutes 19 MB, and 20 minutes 30 MB in 42 s (78 MB before). The first build made 39 MB for 20 minutes with a blurry picture. The iPhone isn't measured yet.

**The file's art is drawn, not loaded.** The Shared with Casterr art is a 600 px picture, which is soft at 1080 px. The video's picture draws the same Cassy at full size.

## Risks / Trade-offs

- [A public show that Apple lists with another feed address loses its link] → Accepted. The text still names the episode and the show.
- [Importing many shows sends many searches, and Apple limits them] → Run them one at a time, 6 seconds apart, so 60 shows take about 6 minutes. A failed search ends the run until the next refresh. UI tests skip the lookups.
- [iOS stops video encoding when Casterr leaves the screen] → Say so and offer Try Again.
- [A chat app refuses or shrinks a long video] → Check Messages and WhatsApp with a 20-minute video on the iPhone.

- [A very large feed could exceed the extension's memory limit] → Measured on 2026-12-25: one lookup in a 9 MB feed of 2,024 episodes peaks at 62 MB more than before it, about seven times the feed's size. iOS stops an extension at about 120 MB. So the extension doesn't read a feed over 8 MB (`PodlinkLink.extensionFeedLimit`): it stops the download at the limit, so the rest never reaches memory. It drops the GUID from the link with no title, and the app finds the episode. A link with only an MD5 can't work that way and counts as not found.
- [A large feed on a slow connection keeps the card on its spinner] → The system's 60-second request timeout ends a stalled fetch with the "couldn't reach" message.
- [Apple lists some shows in a few countries only] → A link's Apple ID is looked up in the US store, then in the listener's own store. Casterr's links hold the ID that the sender's store gave, so a friend in the same country finds the show.
- [A row can leave its list while its video is made, and take a sheet with it] → The root view presents the file share sheet for rows. Now Playing presents its own, because it is a sheet itself.
