## Why

Most people who try Casterr come from Apple Podcasts, and today they have to find each of their shows again by searching. Apple Podcasts has no export and no API for other apps, but its Shortcuts action "Get Podcasts from Library" gives each show's feed address. A shortcut that sends those to Casterr lets a listener bring all their shows over in a minute.

This is not a roadmap milestone. It's an improvement after launch, for the mainstream switchers that `podcast_app_concept.md` names as the first audience after the developer. It ships in 1.2 with the mini player progress.

Researched on 2026-12-17: Spotify's API now allows only 5 hand-added users for a new app, and wider access needs 250,000 monthly users, so Spotify import is out of scope. Importing on a Mac is also out of scope for now.

## What Changes

- A Casterr shortcut, "Send My Shows to Casterr", reads the listener's Apple Podcasts library and sends every show's name, feed address and Apple ID to Casterr. Its source lives in the repository, and Casterr links to it.
- Casterr offers an "Import Shows" action to Shortcuts. The shortcut calls it, so the listener picks nothing on the way.
- "Import from Apple Podcasts" in the Shows tab's + menu, and a row for it in onboarding's Find Shows, open a short sheet: get the shortcut, then run it.
- The shows arrive in a list that looks like Find Shows: art, title and author, with Follow already on for each. The listener can unfollow or star any of them. Shows they already follow and shows that exist only on Apple Podcasts are marked and can't be changed. An Import button at the bottom follows the chosen shows, with their stars.
- A phone check script runs the real shortcut on the paired iPhone and checks what Casterr received, without following anything.

Out of scope: Spotify, Apple Podcasts on the Mac, importing episodes, played state or listening history, and running the import without the listener opening Casterr.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `subscriptions`: new requirements for the shortcut, the Import Shows action, the review list, and the Import button.
- `discovery`: onboarding's Find Shows gets the "Import from Apple Podcasts" row.

## Impact

- New `Casterr/Screens/ApplePodcastsImport.swift`: the sheet with the two steps, and the review list.
- New App Intent in the app target, `ImportShowsIntent`, and an `AppShortcutsProvider` if Shortcuts needs it to list the action.
- `CasterrCore`: parsing the shortcut's payload, and an Apple lookup by ID for art, author and missing feed addresses (the lookup client exists for shared links).
- `Casterr/Screens/ShowsView.swift` and `DiscoverView.swift`: the menu item and the onboarding row.
- New `shortcuts/Send My Shows to Casterr.plist` (the shortcut's source) and `scripts/check-apple-import.sh` (the phone check).
- Tests: core tests for the payload and the lookup; a UI test for the sheet, the list and Import.
- `podcast_app_concept.md`: the line that says Apple Podcasts doesn't export changes to name this way in.
- `CHANGELOG.md`: a line in 1.2.
