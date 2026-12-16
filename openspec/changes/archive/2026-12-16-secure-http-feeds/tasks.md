## 1. Load http addresses over https

- [x] 1.1 `URL.secure` in `CasterrCore`: `http` becomes `https`; `https`, file and other addresses stay. Core tests for http, https, uppercase HTTP, a file URL, and an address with a port, path and query.
- [x] 1.2 `FeedFetcher.fetch` loads `url.secure`. Core test with a stub session that records the requested address for an http feed.
- [x] 1.3 `ArtCache`, `AVPlayerEngine`, both `Downloader` sessions and `ClipAudio`'s ranged fetch load `.secure` addresses. The stored audio address, the episode key and the download file name don't change. A core test that a download of an http episode is found again by its stored address.

## 2. Why a follow failed

- [x] 2.1 `fetchAndParse` throws an internal error with the `URLError` code or HTTP status. `subscribe`, `refresh`, `preview` and `playNext` map it to `SubscribeError`: offline only for no connection (the four codes in design.md), unreachable for the rest. Core tests with a stub session: not connected is offline, -1022 and a TLS failure are unreachable, a 404 is unreachable, and refresh records the same kinds as before.
- [x] 2.2 `SubscribeError` conforms to `LocalizedError` with the spec's messages, and `offersReport` is false for offline and invalid address. Core tests for each message and for `offersReport`.
- [x] 2.3 `FollowFailures` keeps each failed follow (kind, code, time) in `UserDefaults`, drops entries older than 30 days and keeps at most 50. `subscribe` records each failure. UI tests start with it empty, as they do with the stored pause. Core tests with a fake clock: one failure recorded, one at 31 days dropped, the 51st dropping the oldest, and nothing recorded by refresh.

## 3. The message and Report a Bug

- [x] 3.1 Add Show uses the error's description in place of its switch, and shows Report a Bug under the message when `offersReport` is true, opening `BugReportView` in the sheet's stack.
- [x] 3.2 Find Shows keeps the failed follow's error and shows its message above the results, with Report a Bug when `offersReport` is true, opening `BugReportView` in Find Shows' stack. The Follow or Star button goes back as today.
- [x] 3.3 UI tests:
  - Find Shows, in Israel's store, follows ציון 3, whose address is `http://tziun3.co.il/?feed=podcast`. The test fails without the https upgrade.
  - Add Show with an address whose server doesn't answer shows "Couldn't reach the show's feed. Try again later." and Report a Bug.
  - Report a Bug opens the Report a Bug page inside the sheet, and Back returns to the message.

## 4. The bug report

- [x] 4.1 `BugReport` gets a "Failed follows (last 30 days)" section, counted by kind and code, from `FollowFailures`; "None" when empty. The Report a Bug page's "Recent errors and freezes" line covers it. Core tests: the section lists "Couldn't reach the feed (-1022): 1", and a report after a failed follow of a named show holds neither its name nor its address.

## 5. Release

- [x] 5.1 In the 1.1 `CHANGELOG.md` section, with Easy Resume and `search-all-podcasts`: "You can now follow shows whose feed address starts with http." and "When following a show fails, Casterr says why and lets you report a bug."
- [x] 5.2 Format, lint, the 700-line check, core tests, and the full UI suite.

## Workflow follow-up

- Archive after the listener approves the result, then run `openspec validate --specs --strict`.
