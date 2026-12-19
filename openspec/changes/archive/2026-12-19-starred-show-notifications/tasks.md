## 1. Which episodes are new

- [x] 1.1 `CasterrCore`: `RefreshSummary.placed` (the episode keys; each episode knows its show) for the episodes triage puts in the Queue or the Inbox, merged by `+`. Core tests: a queued and an Inbox episode are reported, a skipped one isn't, a first triage and an unchanged feed report none, and `refreshAll` merges two shows.

## 2. Posting and the tap

- [x] 2.1 `Casterr/Notifications.swift`: the device-local switch, reading and asking iOS's authorization (alert and sound, no badge), and `post(for:)` with starred shows only, "New from <show>", the episode title, the show as thread, and the episode key as identifier. `refresh(announce:)` returns its summary, and only `backgroundRefresh()` passes it to `post(for:)`.
- [x] 2.2 The tap: `Notifications` is the notification center's delegate from launch. A tap closes Now Playing, opens the Shows tab and the show's page. A launch argument for UI tests (`-uiTesting` with `NOTIFY_FIXTURE`) runs the background path once against the test feeds and posts, so a test can check what would be posted without iOS.

## 3. The tip before iOS asks

- [x] 3.1 `CassyTip`: an optional title and two buttons; a tap outside a tip with buttons counts as Not Now; a tap on the target reaches the control. Existing tips look and behave the same (check the star tip and the Inbox tip screenshots).
- [x] 3.2 `Notifications.tip(starring:show:target:)`, and the star targets in `ShowView`, `DiscoverView` (Find Shows, search, onboarding), the Shows tile's long-press menu (pointing at the tile) and `ImportListView` (its own `.cassyTips` in the sheet). Notify Me asks iOS and sets the switch from the answer; Not Now only closes.
- [x] 3.3 UI tests: the first star on a show page shows the tip and a second star doesn't; Not Now leaves the switch off; an unstar shows nothing; in onboarding the tip replaces the starring tip. Snapshots of the tip on the show page and in the Import list.

## 4. Settings

- [x] 4.1 `SettingsView`: a Notifications section with "New episodes from starred shows", the denied footer with its link to iOS Settings, authorization read on appear and when the app becomes active. The bug report lists the switch and iOS's authorization.
- [x] 4.2 UI test: the switch starts off; turning it on in a test run shows the iOS prompt (allowed by the test), and the switch stays on.

## 5. Words and release

- [x] 5.1 `podcast_app_concept.md`: a line that starred shows can notify after a background refresh, and that Casterr never shows an icon badge. `project.yml` 1.3 and a `CHANGELOG.md` 1.3 section: "Starred shows can let you know when a new episode is out: star a show, or turn it on in Settings."
- [x] 5.2 Format, lint, the 700-line check, core tests and the full UI suite. A simulator video of the tip, Notify Me, the Settings switch, and a posted notification opening the show page, for the listener to approve.
- [x] 5.3 On the listener's iPhone: install a Debug build, star a show, allow notifications, then start the background refresh from the debugger (`_simulateLaunchForTaskWithIdentifier:`) with a new episode waiting, and see the notification and its tap. Ask before using the phone. Add this check to `openspec/device-checks.md`. (Moved there.)

## Workflow follow-up

- After the listener approves the video, archive the change and run `openspec validate --specs --strict`.
