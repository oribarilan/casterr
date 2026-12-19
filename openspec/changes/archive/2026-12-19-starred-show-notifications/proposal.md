## Why

A star means "I never miss this show", but today Casterr only queues the new episode and says nothing until the listener opens the app. A notification for starred shows, and only for them, tells the listener that an episode they want is waiting, without turning every new episode into an unplayed badge.

This is not a roadmap milestone. It's an improvement from daily use after launch, for 1.3. The design was chosen in conversation on 2026-12-18 and 2026-12-19: the star is the switch (A) over a separate bell on each show (B), and Cassy's tip on the star (A) over a small sheet (B) and a Cassy banner (C) for the note before iOS asks for permission.

## What Changes

- After a background refresh, Casterr posts one notification for each new episode of a starred show: "New from Planet Money" and the episode's title. iOS groups them by show.
- Only background refreshes notify. Nothing is posted while Casterr is open, and never for a show's older episodes when it is followed, imported or starred.
- Tapping a notification opens the episode's show page, where the new episode is at the top. Casterr has no page for a single episode.
- The first time the listener stars a show after updating, wherever they star it, Cassy's tip on the star asks first: "Want a heads-up for Planet Money? When Casterr finds a new episode of a starred show, it can let you know. Turn it off anytime in Settings." Notify Me brings iOS's permission prompt. Not Now closes the tip, and Casterr never asks again.
- Settings gets a Notifications section with a switch, "New episodes from starred shows". If iOS permission is off, the switch's footer says so and links to iOS Settings.
- Casterr never shows a badge on its app icon.

Out of scope: notifications for shows that aren't starred, a separate notification setting on each show, sounds or actions on the notification (such as Play), notifying when a download finishes, faster background refresh (iOS decides when it runs), a server or push notifications, and keeping two devices from both notifying.

## Capabilities

### New Capabilities

- `notifications`: when Casterr notifies, what a notification says and opens, and the tip that asks before iOS does.

### Modified Capabilities

- `settings`: one new requirement, the Notifications section with its switch.

## Impact

- `CasterrCore/Sources/CasterrCore/Storage/Library+Triage.swift` and `RefreshSummary.swift`: triage reports which new episodes of starred shows it placed, so the app can name them.
- `Casterr/AppModel.swift`: `backgroundRefresh()` posts the notifications after the refresh; a notification tap opens the show page.
- New `Casterr/Notifications.swift`: permission, the switch's state, posting, and the tap.
- `Casterr/Screens/CassyTip.swift`: a tip can carry two buttons.
- The star controls: `ShowView.swift` (show page), `DiscoverView.swift` (Find Shows, search and onboarding), `ShowsView.swift` (the Shows tile's long-press menu, where the tip points at the tile) and `ImportListView.swift` (the Import list).
- `Casterr/Screens/SettingsView.swift`: the Notifications section.
- Tests: core tests for which episodes triage reports; UI tests for the tip, Not Now, and the Settings switch.
- `podcast_app_concept.md`: a line on notifications for starred shows.
- `project.yml` and `CHANGELOG.md`: version 1.3 with one line.
