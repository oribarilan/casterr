## Context

Casterr has no server, so it can only post local notifications. iOS runs Casterr's background refresh when it chooses: `CasterrApp` registers `.backgroundTask(.appRefresh(AppModel.refreshTaskID))`, which calls `AppModel.backgroundRefresh()`, and that runs the same `refresh(announce: false)` as a pull to refresh. `FeedService.refreshAll` refreshes each feed and calls `Library.triage(_:)`, which places the episodes published after the subscription's `triageAfter` that were never placed, and returns a `RefreshSummary` of counts only. A new subscription sets `triageAfter` on its first triage, so a show's older episodes are never "new". Starring is `Library.setStarred(_:_:)`, called from `ShowView`, `DiscoverView` and `ShowsView`; the Import list keeps its stars locally until Import. Tips are `CassyTip`: one-time bubbles with text and a close button, hosted per screen by `.cassyTips($tip)` and pointed at a `.cassyTipTarget(_:)`.

## Goals / Non-Goals

**Goals:** name exactly the episodes that triage placed, so a notification never guesses; notify only from the background path; keep the permission state on the device.

**Non-Goals:** show art in the notification (iOS shows Casterr's icon); downloading the episode before notifying; telling the listener when the last background refresh ran.

## Decisions

- **Triage reports the keys it placed.** `RefreshSummary` gains `placed: [EpisodeKey]` (each episode knows its show) for the episodes it put in the Queue or the Inbox (not Skip), merged by `+`. The counts stay as they are. Alternative: compare the Queue before and after the refresh. Rejected because it misses Inbox placements, and a sync from another device can change the Queue at the same time.
- **Only `backgroundRefresh()` notifies.** `refresh(announce:)` returns the summary, and `backgroundRefresh()` passes it to `Notifications.post(for:)`. A pull to refresh, the refresh on opening the app, and a refresh that joins one already running post nothing. iOS runs the background task only while Casterr is in the background, so "nothing while Casterr is open" needs no extra check.
- **A small `Notifications` type owns everything else** (`Casterr/Notifications.swift`): the device-local switch (`UserDefaults`, key `notifyStarred`), reading iOS's authorization, asking for it, posting, and handling a tap. `post(for:)` returns at once unless the switch is on and iOS allows alerts. It keeps the placed episodes of starred shows (one `subscriptions()` read), reads each episode's title and its show's name from the library off the main thread, and adds one request each: title "New from <show>", body the episode title, `threadIdentifier` the show key, `userInfo` the show key, identifier the episode key (so posting twice replaces rather than duplicates), and `badge` left nil. Alternative: put this in `AppModel`. Rejected because permission, posting and taps are one job of their own, and `AppModel` is already 541 lines.
- **The tap opens the show page.** `Notifications` is the `UNUserNotificationCenter` delegate, set when the app starts so a tap that launches Casterr still arrives. The conformance is main-actor isolated, because UIKit requires the tap's completion on the main thread. On a tap it closes Now Playing, switches to the Shows tab and sets `showsPath = [.show(key)]`. Alternative: open the Queue. Rejected because Auto-queue adds to the end of the Queue, so the episode may be far down; the show page lists it first.
- **`CassyTip` can carry a title and two buttons.** It gains an optional `title` and optional `buttons` (Notify Me, filled tangerine; Not Now, plain). Without buttons it looks as today. With buttons, a tap outside the bubble counts as Not Now. A tap on the tip's own target now reaches the control and closes the tip; before, the tip layer swallowed it, so a star tapped under the starring tip didn't star. The tip's id is `notifyStarred`, so `CassyTip.once` shows it once per install. Existing listeners have never seen it, so it shows on their first star after updating.
- **Each star control asks the same helper.** `Notifications.tip(starring: Bool, show: String, target: String) -> CassyTip?` returns the tip only for a star (not an unstar), only once, and only while the switch is off and iOS hasn't asked yet. The star buttons in `ShowView`, `DiscoverView` (Find Shows, search, onboarding) and `ImportListView` become tip targets; a Shows tile becomes its own target for the long-press menu. `ImportListView` hosts its own `.cassyTips`, since it's in a sheet. In onboarding, the star tap closes the starring tip, and the new tip replaces it in the same binding.
- **Notify Me asks iOS, then sets the switch from the answer.** It calls `requestAuthorization(options: [.alert, .sound])` (no `.badge`) and turns the switch on only if iOS allows. The Settings switch does the same when iOS hasn't asked. When iOS says denied, the switch shows off and the footer links to `UIApplication.openSettingsURLString`. Settings reads the authorization each time it appears and when the app becomes active.

## Risks / Trade-offs

- [iOS runs background refresh rarely or never, for example after the listener swipes Casterr away] → The tip's text promises "when Casterr finds", not "when it's out". The behavior is iOS's, so nothing in the app can fix it.
- [A refresh that times out in the background posts nothing for the shows it didn't reach] → They are placed on the next refresh. If that one is in the foreground, those episodes don't notify, which matches "nothing while Casterr is open".
- [Two devices both notify] → Accepted for simplicity, as in the proposal.
- [The tip in the Import list covers part of the list] → It closes on any tap, and shows once.

## Migration Plan

No data migration. `RefreshSummary.placed` is new and in memory only. Existing listeners start with the switch off and see the tip on their next star. Rollback is removing the code; the `notifyStarred` default left behind is harmless.

## Open Questions

- How often iOS runs Casterr's background refresh in daily use. Check on the listener's iPhone after release; it doesn't change the design.
