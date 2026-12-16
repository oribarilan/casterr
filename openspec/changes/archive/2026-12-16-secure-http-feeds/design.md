## Context

See proposal.md, Why. Casterr has no App Transport Security exception, so iOS refuses every plain http load. `ShowKey(feedURL:)` already turns http into https for the key, so `http://` and `https://` addresses are the same show. Feed, art and audio addresses are loaded in five places: `FeedFetcher.fetch`, `ArtCache.data(for:)`, `AVPlayerEngine` (the `AVURLAsset`), `Downloader` (both sessions), and `ClipAudio`'s ranged fetch. `DownloadStore` uses the audio address only for the file extension.

`FeedService.fetchAndParse` turns every `FeedFetchError.network` into `SubscribeError.offline`. Find Shows shows `error.localizedDescription` from `model.change`, and `SubscribeError` has no description, so it prints "SubscribeError error 3". Add Show has its own messages in a switch.

The bug report is built from typed values only and promises no addresses (settings spec, Nothing personal in the bug report).

## Goals / Non-Goals

**Goals:**
- One rule for http, applied where each load starts, and nowhere else.
- One message for each follow failure, in one place.

**Non-Goals:**
- A fallback to plain http.
- Messages for failures other than following (refresh, import, playback keep theirs).

## Decisions

**Upgrade at the load, not in the data.** A `URL.secure` extension in `CasterrCore` returns the address with `https` when its scheme is `http`, and the address unchanged otherwise. Each of the five load sites calls it on the address it loads. The feed's addresses stay as they are in the store, so episode keys (which hold the audio address), downloads and sync don't move.
- Alternative: rewrite the addresses when the feed is parsed. Rejected: episode keys hold the audio address, so every http episode would get a new key, losing its state and its download.
- Alternative: `NSAllowsArbitraryLoads` in Info.plist. Rejected: it loads feeds and audio unencrypted, so anyone on the same network can see or change them, and App Review asks for a reason.

**Offline means no connection.** `fetchAndParse` maps `URLError` codes `.notConnectedToInternet`, `.networkConnectionLost`, `.dataNotAllowed` and `.internationalRoamingOff` to `offline`, and every other network error, iOS's refusal of plain http (-1022) included, to `unreachable`.

**Messages on the error.** `SubscribeError` conforms to `LocalizedError` with the messages from the spec, and an `offersReport` property that is false for `offline` and `invalidURL`. Add Show drops its switch and uses the description. Find Shows keeps the failed follow's `SubscribeError` from its save, not only the text, so it can show Report a Bug.

**Report a Bug in place.** Add Show and Find Shows each have their own navigation stack, so Report a Bug is a `NavigationLink` to `BugReportView` there. The listener comes back with Back to the message. There's no jump to Settings, which would close the sheet and lose the search.
- Alternative: Cassy's toast opening Settings at Report a Bug, as the Easy Resume toast opens Playback. Rejected: the toast shows under an open sheet, and closing the sheet loses what the listener was doing.

**Failed follows, kept on the device.** `FeedService.subscribe` records each failure as its kind, its code (the `URLError` code or the HTTP status, or none) and the time, in `UserDefaults`, like `PauseMemory`. That way it doesn't sync, and the store needs no new field. Entries older than 30 days are dropped when the list is read or written, and at most 50 are kept. To know the code, `fetchAndParse` throws an internal error that carries it, and `subscribe` maps it to `SubscribeError` after recording. `refresh` and `preview` map it the same way and record nothing. The report gets a "Failed follows (last 30 days)" section that counts entries by kind and code, for example "Couldn't reach the feed (-1022): 1", with the same kind names as feed errors.

## Risks / Trade-offs

- [A server with https on another host name, or a bad certificate] → The load fails as unreachable, where today it fails anyway. The failed follow is in the report with its code.
- [An error code says a little about the listener's network] → A number like -1022 or 404 names no show, address or person, and the listener sees the report before sharing it.

## Migration Plan

Ships in 1.1, with Easy Resume. No data changes. Shows that failed to follow before can be followed again; subscribed shows with `http://` addresses refresh again on the next refresh.
