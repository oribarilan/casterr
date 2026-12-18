## 1. Prove the phone check can work

- [x] 1.1 On the paired iPhone, try the two `devicectl` commands the phone check needs: open `shortcuts://run-shortcut?name=…` for any shortcut, and copy a file out of the Debug Casterr's Documents. Done when both work from the command line, or design.md's fallback is chosen and noted in it.
- [x] 1.2 Write the shortcut (`shortcuts/Send My Shows to Casterr.plist`), sign it with `shortcuts sign`, and send it to the listener to add once. Done when running it on the iPhone produces the JSON payload, seen through a temporary "Show Result" action.

## 2. Casterr's side

- [x] 2.1 `CasterrCore`: parse the payload into rows in list order, and `AppleDirectory.shows(ids:)` pulled out of `topShows`. Core tests with the fixture in design.md.
- [x] 2.2 `CasterrCore`: import the chosen rows, follow in parallel, star, and collect failures in an `OPMLImportReport`. Core tests: unfollowed rows stay unfollowed, stars stick, one bad feed doesn't stop the rest.
- [x] 2.3 `ImportShowsIntent` with one text parameter that opens Casterr on the import list; unreadable text shows the message. In a Debug build it also writes `Documents/last-apple-import.json`. `APPLE_IMPORT_FIXTURE` goes through the same function. Check on the iPhone that Shortcuts lists the action.
- [x] 2.4 The import list (`ApplePodcastsImport.swift`) with Find Shows' row, Follow on, Following and Only on Apple Podcasts at the bottom, and the Import button with its count. Failures use the existing report view.
- [x] 2.5 The sheet with Get the Shortcut and Run the Shortcut, from the + menu and from onboarding's row (only while no show is followed).
- [x] 2.6 UI test from design.md, layer 2: import with an unfollow and a star, and a second launch that closes without importing. Run the full suite.

## 3. Phone check

- [x] 3.1 `scripts/check-apple-import.sh` as in design.md, layer 3. Done when it passes against the listener's real library with no taps, and fails on purpose with an older shortcut version.

## 4. Words and release

- [x] 4.1 The iCloud link from the listener's iPhone goes into the app's constant. The listener makes it from Shortcuts and sends it.
- [x] 4.2 `podcast_app_concept.md`: the line that says Apple Podcasts doesn't export names the shortcut. One line in the `CHANGELOG.md` 1.2 section: "Bring your shows from Apple Podcasts with a shortcut: choose which to follow and star, then import them in one tap."
- [x] 4.3 Format, lint, the 700-line check, core tests, the full UI suite, and the phone check. A video of the sheet, the list and Import for the listener to approve.

## Workflow follow-up

- Archive after the listener approves the result, then run `openspec validate --specs --strict`.
