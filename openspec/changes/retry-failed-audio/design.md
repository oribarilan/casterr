## Context

`Player.resume()` calls `engine.play` on whatever the engine has loaded. When an `AVPlayerItem` fails (`status == .failed`, or `failedToPlayToEndTime` in the middle), `AVPlayerEngine` reports it once through `onFailure`, and `Player.failed` sets `isPlaying = false` and `errorMessage`. The failed item stays in the `AVPlayer`. A failed item never plays again, and its status never changes, so no second report comes. `errorMessage` keeps its old text, so `AppModel`'s observer sees no change and shows no toast. A probe with a local server that fails and then recovers confirmed it: after the recovery, play showed the pause button, time stayed at 0:00, and the server got no new request.

## Goals / Non-Goals

**Goals:** a press of play after a failure always asks for the audio again, and every failure shows a toast.

**Non-Goals:** a retry on its own, and slow streams that have not failed.

## Decisions

- **The player reloads, not the engine.** `Player` gets `private var audioFailed = false`. `failed(_:)` sets it. `resume()` checks it: when set, it saves progress, then calls `prepare(key)`, which loads the URL at the saved position, clears `errorMessage` and resets state, then plays as usual. `prepare` clears the flag. Doing it in `Player` keeps `AVPlayerEngine` unchanged and lets the fake engine test it. The other option, the engine rebuilding its item when `play` finds it failed, hides the state from `Player` and can't be tested without AVFoundation.
- **The message comes from the error and the errors under it.** `AVPlayerItem` errors are often `AVFoundationErrorDomain` errors with the `URLError` in `NSUnderlyingErrorKey`. A small pure function in `CasterrCore` walks the error and its underlying errors. `.notConnectedToInternet` and `.dataNotAllowed` give the offline message. `.timedOut`, `.networkConnectionLost`, `.cannotConnectToHost`, `.cannotFindHost` and `.dnsLookupFailed` give the dropped-connection message. Everything else keeps "This episode wouldn't play. Its audio may have moved." Core tests cover each group, wrapped and bare.
- **A second failure toasts again** because `prepare` clears `errorMessage` before the new load, so the next failure changes it from nil.

## Risks / Trade-offs

- The probe used HTTP 503 for the failure. A real cellular drop gives a URL error instead. Both go through `onFailure`, so the reload path is the same, but the message mapping can only be checked for real on the iPhone.
- The background preload story is likely but not confirmed: there are no logs from the listener's iPhone. The fix covers it either way, because any failed load reloads on play.
