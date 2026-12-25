## Context

Each fix has a test that failed before it, except where noted under Risks. The decisions below are the ones that had a real alternative.

## Decisions

**The loaded episode stays first (4).** The Queue spec says the first item is the episode the player plays. The listener chose the simplest rule over letting a paused episode give way: playing or paused, the loaded row can't be dragged, and a row dropped above it lands second. Pressing Play on another episode still puts that one first.

**A refresh's placement gives way in a merge (6).** A subscription's triage date never moves, so a device that refreshes before the episode states reach it places every episode since the follow. Those records are the latest, so "the latest move wins" let them replace Played on every device. Triage places an episode only when it finds no state, so such a record is never a later decision. In a merge, records with the reason listener or expired are preferred, and the latest of those wins; with none, the latest of all wins as before. Until the next refresh runs the merge, the wrong rows still show.

**One rule picks the record, before the merge too (6).** `Library.keeper(of:)` picks the record that stays, and `state(_:)`, the show page's snapshots and the rule cards use it as the merge does. Otherwise a play between the arrival of the iPhone's record and the next merge reads the iPad's placement (position 0) and writes to a record that the merge deletes.

**What the listener shares is their own move (6).** A shared link or file went to the Queue with the reason "Play next", which the merge now counts as a refresh's placement, so an old Played from another device could replace a share. Shares now use the listener's Play Next, so the row shows no "Play next" label, as the triage spec says for moves that aren't automatic.

**Speed and voice boost of a show that isn't followed live on the show record (1).** The subscription holds them for a followed show and syncs. Shared with Casterr and a show reached by a shared link have no subscription, so the save did nothing. The show record gets two optional fields, read and written only while there is no subscription, and moved to the subscription on Follow and back on Unfollow. They don't sync, like the rest of the feed cache. Alternative: a subscription-like record for every show, which is more than this needs.

**A length of 0 is unknown, at the one place episodes are read (8, 9).** `Library.info` turns a stored 0 into nil, so records saved before the fix and shared files are covered too.

**The player reads first, then switches (7).** `prepare` set the new episode, then awaited the library for its speed and voice boost. A time report from the still-playing episode in between became the new episode's position. Now all reads come first, and the switch and the load run with no await between them.

**A load gives way (7).** The bar under the tabs loads the first Queue episode paused when nothing is loaded. With the reads first, nothing is loaded for longer while the next episode starts after one ends, so such a load could finish after the start and leave the audio playing under a paused player. `load` now does nothing when another episode was set while it read.

**Rows don't read the downloads folder (12).** Finding a file by name needs the folder's list. The app model keeps the names of the downloaded files and reads them again when a download lands or goes. The player asks the store once for each load.

**Triage after all feeds (13).** `refreshAll` fetches and saves the feeds as before, then one `triage` call places the new episodes of all shows, oldest first. If a feed stalls past a background refresh's time, nothing is placed in that run; the saved feeds are placed by the next refresh.

**A moved show (10).** `subscribe` asks the library for a followed show at that address, which also looks at each subscription's current feed address. Find Shows marks the moved address as followed and sends Star and Unfollow to the key the show is saved under. The page of the show opened from Find Shows still treats the new address as another show; its Follow changes nothing.

**Find Shows stays while its tip shows (3).** The Shows tab owns the tip and keeps the Find Shows list until it closes. The same now holds for the star tip after the first follow with +.

**Resume after an interruption (16).** The app notes that audio was playing when the session went inactive, and resumes only then. The note follows the latest time the session went inactive, and clears when playback starts and when iOS sends its recommendation.

## Risks / Trade-offs

- [No test can make a phone call or sync two devices] → 16 and the iCloud timing of 6 are in `openspec/device-checks.md`.
- [The offline show page (15), the refresh summary tapped in Now Playing (14), a second share during a pickup (17) and the What's New message kept (18) have no test of their own] → 14's other half, See in Now Playing, has a UI test that failed before the fix and uses the same close of Now Playing. The rest are checked by reading and are in the device checks.
- [If one show's triage fails, the refresh places nothing and shows no summary] → It can only be a database error. The next refresh places the episodes.
- [Two new optional fields on `ShowRecord`] → SwiftData adds optional fields without a migration, as it did for `appleID` in 1.5.
