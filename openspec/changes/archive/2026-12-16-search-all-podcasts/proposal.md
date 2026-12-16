## Why

The Shows tab's search covers only the shows you follow. When you search there for a show you don't follow yet, you get "No Results" and have to know that Find Shows sits in the + menu, then type the search again. A way from the search to Find Shows, with the words carried over, fixes that.

On 2026-11-22, `polish-find-shows` took directory results out of the Shows tab's search, because mixing them with your shows made the tab do two jobs. This change keeps that decision: the Shows tab's search still lists only your shows, on the phone. It only adds a way to Find Shows.

This is not a roadmap milestone. It's an improvement from daily use after launch, and it ships in 1.1 with Easy Resume, which isn't released yet.

## What Changes

- While you search on the Shows tab and some of your shows match, a row "Search podcasts for “<search>”" sits under the matching shows.
- When none of your shows match, the empty screen says "None of your shows match “<search>”" and has a Search Podcasts button, in place of "No Results".
- The row and the button open Find Shows as a sheet, the same one as Find Shows in the + menu, with the search already typed in and its results loading.

Out of scope: directory results on the Shows tab itself, a search of the directory before you open Find Shows, and any change to Find Shows apart from starting with typed words.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `subscriptions`: Search your shows adds the row under the matches and the new empty screen with its button.
- `discovery`: Find Shows can open with a search already typed, from the Shows tab's search.

## Impact

- `Casterr/Screens/ShowsView.swift`: the row under the matching shows, the empty screen with its button, and the sheet that opens Find Shows with the search.
- `Casterr/Screens/DiscoverView.swift`: `FindShowsView` takes the first search.
- `CasterrUITests/ShowsTests.swift`: the search test checks the row, the new empty screen, and Find Shows opening with the words typed.
- `podcast_app_concept.md`: the Shows tab's search line names the way to Find Shows.
- `CHANGELOG.md`: one line in the 1.1 section.
