## Why

A sweep of the app after 1.5 found 20 suspected defects. The listener asked on 2026-12-25 to check each one and fix the real ones. This change fixes 17 of them as 1.5.1. It is not a roadmap milestone.

The listener decided four of them that day: the loaded episode stays first in the Queue when another is dragged (4); a refresh's placement of an episode never wins a merge over a move the listener made (6); playback resumes after an interruption only if it was playing when the interruption began (16); and two Play next shows that release between two refreshes are ordered by release (13), which the triage spec already says.

## What Changes

- Queue: nothing can be dragged above the episode the player holds, and it can't be dragged itself.
- Sync: when two records exist for an episode, a move by the listener or an Inbox expiry beats a refresh's placement, even a later one.
- Playback: a show the listener doesn't follow, Shared with Casterr included, keeps its own speed and voice boost on this device. Reset on the show page reaches the playing episode. A feed length of 0 counts as unknown. Starting another episode can't move it to the old one's position, and Easy Resume can't move another episode. After an interruption, only audio that was playing resumes.
- Episode rows: the loaded episode's row shows the same minutes left as the mini player.
- Notifications: Cassy's question on the first star stays until it is answered, also on an empty Shows tab, where the follow used to replace Find Shows and take the question with it.
- Subscriptions: following a show at the address its feed moved to counts as already following it.
- Downloads: a downloaded episode whose feed later lists another file type is still found.
- Refresh: the feeds are all fetched, then their new episodes are placed in release order across shows.
- Show page: a feed that can't load, or a Follow or Star that fails, says why.
- Toasts: the refresh summary and See open their screens from Now Playing too, and the refresh summary doesn't replace the What's New message.
- Sharing: a share that arrives while another is picked up is picked up right after it.

Out of scope, by the listener's choice: row actions that wait for the save (19), and the bottom bar and the show page that draw in two steps (20). They need a measurement on the iPhone first.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `queue`: Manage Queue order (drag under the loaded episode), and the loaded episode stays first.
- `sync`: Duplicates merge, and a refresh's placement gives way.
- `playback`: interruptions, speed and voice boost for a show that isn't followed, a length of 0, and each episode keeps its own position.
- `episode-rows`: Minutes left on a started episode.
- `notifications`: Ask before iOS asks.
- `subscriptions`: Stable show identity.
- `downloads`: a download survives a new file type.
- `show-page`: the page when the feed can't load.
- `look-and-feel`: Refresh summary.
- `whats-new`: What's New after an update.

## Impact

- `CasterrCore`: `Player.swift`, `Library+Feeds.swift`, `Library+Subscriptions.swift`, `Library+Triage.swift`, `Library.swift`, `Models.swift` (two optional fields on the show record), `Triage.swift`, `FeedService.swift`, `DownloadStore.swift`, `RefreshSummary.swift`.
- `Casterr`: `AppModel.swift`, `SharedInbox.swift`, and the screens `QueueView`, `ShowView`, `ShowsView`, `DiscoverView`, `EpisodeRow`, `RootView`, `CassyToast`.
- Tests: `SweepTests.swift` in the core tests and in the UI tests.
- `project.yml` (1.5.1) and `CHANGELOG.md`.
