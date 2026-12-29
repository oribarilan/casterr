## Why

Casterr tells "no connection" from "the feed didn't answer" by the error that iOS gives for the request. On Wi-Fi that is joined but has no internet, iOS reports a timeout or an unknown host, so the listener sees "Couldn't reach the show's feed. Try again later." That points at the show when the cause is the listener's connection. The listener checked the show page on the iPhone on 2026-12-28 and chose to reword the message over adding a connection check. It is not a roadmap milestone.

## What Changes

- The message for a feed that can't be reached becomes "Couldn't reach the show's feed. Check your connection, or try again later." It shows where the old one did: a failed follow in Find Shows and by address, and a show page that can't load.
- "You're offline. Connect and try again." stays for the errors that mean no connection, and Report a Bug stays under the other messages.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `subscriptions`: the text of the unreachable message in Subscribe by RSS URL and Follow error messages.
- `discovery`: the same text in Subscribe and star from the directory.

## Impact

`SubscribeError.errorDescription` in `CasterrCore/Sources/CasterrCore/Feeds/FeedService.swift`, the tests that quote the text, version 1.5.2 and its changelog line.
