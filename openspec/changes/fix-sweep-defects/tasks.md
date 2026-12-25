## 1. Library and player

- [x] 1.1 `Player.prepare` reads everything, then switches and loads with no await between; `easyResume` checks that the paused episode is still the loaded one. Tests: a time report between the library calls, and another episode started during the file read.
- [x] 1.2 `Library.info` reads a length of 0 as unknown. Tests: show-notes chapters, and not marked played.
- [x] 1.3 `Library.followedShow(at:)` and `FeedService.subscribe`: the moved address counts as followed. Test.
- [x] 1.4 `DownloadStore.localFile` finds the file by its name with any extension, and `save` replaces any older file. Test.
- [x] 1.5 `ShowRecord` keeps the speed and voice boost of a show that isn't followed; Follow moves them to the subscription. Tests.
- [x] 1.6 `mergeDuplicates`: a refresh's placement gives way to a move by the listener or an expiry. Test.
- [x] 1.7 `Library.triage(_:)` for several shows, oldest first across them, and `refreshAll` calls it once after the fetches. Test.
- [x] 1.8 `Library.keeper(of:)`: `state(_:)`, `snapshots(of:)` and `ruleCards()` use the record that the merge keeps. Test.
- [x] 1.9 A shared link or file is the listener's Play Next. Tests.
- [x] 1.10 Unfollow moves the show's speed and voice boost back to the show record. Test.
- [x] 1.11 `importShows` stars the show that `subscribe` reports. Test.
- [x] 1.12 `Player.load` gives way to an episode that was set while it read. Test.

## 2. App

- [x] 2.1 `QueueView`: the loaded row can't be dragged, and a drop above it lands second. UI test.
- [x] 2.2 `ShowView`: Reset reloads the player's speed. UI test.
- [x] 2.3 `EpisodeRow`: the loaded episode's minutes left come from the player. UI test.
- [x] 2.4 `ShowsView` and `DiscoverView`: the Shows tab owns the Find Shows tip and keeps the list while it shows. UI test.
- [x] 2.5 `DiscoverView`: a followed show at its moved address is marked, and Star and Unfollow reach it.
- [x] 2.6 `ShowView`: a failed feed, Follow or Star says why; the placeholders stop; pulling down tries again.
- [x] 2.7 `AppModel` and `RootView`: the refresh summary and See close Now Playing; the refresh summary doesn't replace the What's New message. UI test for See. `-toastSeconds` gives UI tests time.
- [x] 2.8 `SharedInbox`: a share during a pickup starts another pickup after it.
- [x] 2.9 `AppModel`: resume after an interruption only if it was playing.
- [x] 2.10 `AppModel` keeps the names of the downloaded files, so `isDownloaded` reads no folder.

## 3. Checks

- [x] 3.1 `project.yml` 1.5.1 and a `CHANGELOG.md` 1.5.1 section.
- [x] 3.2 Format, lint, the 700-line check, core tests and the full UI suite.
- [x] 3.3 Add the checks that need the iPhone to `openspec/device-checks.md`.

## Workflow follow-up

- After the listener approves, archive the change and run `openspec validate --specs --strict`.
