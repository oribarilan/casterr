## Why

Following ציון 3 from Find Shows failed with "The operation couldn't be completed. (CasterrCore.SubscribeError error 3.)". The show's feed address in Apple's directory is `http://tziun3.co.il/?feed=podcast`. iOS refuses plain http unless an app opts out, so the feed never loads. The same address works over https, and following it with `https://` works in the simulator. One feed in Israel's top 100 has an `http://` address, this one.

Three things went wrong on top of that. Casterr files the refusal as "offline", although the phone was online. Find Shows shows the raw system text instead of a message. And the bug report holds nothing about it, because it lists only failed refreshes, not failed follows.

This is not a roadmap milestone. It's a bug fix from daily use after launch, and it ships in 1.1 with Easy Resume and `search-all-podcasts`.

## What Changes

- Casterr loads `http://` feed, art and audio addresses over https. The addresses it keeps don't change, so show and episode keys, downloads and sync stay as they are. A server with no https still fails, now as "couldn't reach the feed".
- A follow fails as "offline" only when the phone has no connection. Any other network failure is "couldn't reach the feed".
- Every failed follow shows a message that says why: offline, the feed didn't answer, or not a podcast feed. That applies to Find Shows, which today shows raw system text, and to Add Show.
- When a follow fails for a reason other than the connection, the message offers Report a Bug. It opens the Report a Bug page in place, inside the sheet the listener is on.
- The bug report lists the failed follows of the last 30 days by kind of error and the system's error code, for example "Couldn't reach the feed (-1022): 1". No show names and no addresses, as the report promises.

Out of scope: allowing plain http loads (an iOS setting that would send listening traffic unencrypted), retrying a failed follow on its own, the loading look of Find Shows' first search, and the show page's Follow and Star, which today flip back without a message when a follow fails (its own change, since it needs a place for the message).

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `subscriptions`: Subscribe by RSS URL tells offline apart from an unreachable feed, offers Report a Bug, and follows `http://` feeds over https.
- `discovery`: Follow and Star in Find Shows show a message that says why a follow failed, with Report a Bug.
- `settings`: the bug report holds the failed follows by kind and error code.

## Impact

- `CasterrCore`:
  - `FeedFetcher` loads over https.
  - `FeedService` maps the connection errors to offline and records failed follows.
  - `SubscribeError` gets its messages.
  - `BugReport` and `Library+BugReport` get the failed follows section.
  - Core tests for each.
- `Casterr`:
  - `ArtCache`, `AVPlayerEngine`, `Downloader` and `ClipAudio` load over https.
  - `DiscoverView` and `ShowsView` (Add Show) show the message and Report a Bug.
- `CasterrUITests`: Add Show with an `http://` feed address follows the show.
- `CHANGELOG.md`: lines in the 1.1 section.
