## Context

Apple Podcasts on iOS has no export and no API for other apps. Shortcuts has "Get Podcasts from Library" and "Get Details of Podcast", which give a show's name, feed URL, Store ID and Store URL. A community report (Spoken Margins, 2026) says a shortcut built from those runs on an iPhone and gets feed URLs. We haven't confirmed that the feed URL is filled for every show. Shows that exist only on Apple Podcasts have no public feed.

Casterr already has the parts the list needs. `AppleDirectory` does a batched lookup by Apple IDs inside `topShows`. `DirectoryShow` is what Find Shows lists. The Find Shows row has the star and the follow button. `FeedService.subscribe` follows one show, and the OPML import shows how to follow many and collect the failures. The simulator has neither the Podcasts app nor Shortcuts, as far as we know, so the shortcut itself can only run on a real iPhone.

## Goals / Non-Goals

**Goals:**
- Two taps from Casterr to a list of your Apple Podcasts shows, and one more to follow them.
- Every part checked by a machine: Casterr's side in the simulator test suite, and the real shortcut on the paired iPhone by a script, with nothing followed during the check.

**Non-Goals:** knowing from inside Casterr whether the shortcut is installed (iOS gives no way); a Mac route.

## Decisions

- **The shortcut calls an App Intent, not the share sheet.** `ImportShowsIntent` takes one text parameter and has `openAppWhenRun`. The listener doesn't pick Casterr from a list, and the phone check can run the whole path. Alternative: Share with an OPML file. Rejected, because the listener has to pick, and a script can't.
- **The payload is JSON, not OPML.** The shortcut builds a list of dictionaries and passes it as text: `{"version": 1, "count": 40, "shows": [{"name": "…", "feed": "…", "id": "…"}]}`. Shortcuts turns a dictionary into JSON on its own, while building XML in Shortcuts means escaping "&" and "<" in titles by hand. `version` is the shortcut's version, so the phone check can tell a stale copy. `count` is what "Get Podcasts from Library" returned, so the check can tell whether any show got lost on the way.
- **Apple's lookup fills in the rest.** The list needs art and an author, and some shows may lack a feed. One batched lookup of the IDs (the call `topShows` already makes, pulled out as `shows(ids:)`) gives `DirectoryShow`s with art, author and feed. The feed from the shortcut wins when both exist, because it's the one the listener's Apple Podcasts uses. A show with neither is "Only on Apple Podcasts".
- **The list reuses Find Shows' row,** with its own state: choices are kept in memory until Import, not saved per tap as in Find Shows. Import follows the chosen shows through `FeedService.subscribe`, in parallel like the OPML import, then stars, then reports failures with the existing report view.
- **The shortcut's source is in the repository.** It's kept as a readable plist (`shortcuts/Send My Shows to Casterr.plist`) and signed with `shortcuts sign --mode anyone` on the Mac. Casterr links to an iCloud share link for it. Apple makes that link only from the Shortcuts app, so making it is a one-time step for the developer on their iPhone at release, and again whenever the shortcut changes. The link lives in one constant in the app.

## Verification

Three layers, from cheapest to the real phone:

1. **Core tests (simulator, every run).** A payload fixture with the awkward cases: a title with "&" and Hebrew, a show without a feed but with an ID, a show with neither, a show already followed, the same show twice, an http feed. The test asserts the parsed rows and their order. Lookup tests use the existing stubbed `URLSession`, as the directory tests do. Import tests use the player-test library with a fake feed loader: unfollowed rows stay unfollowed, stars stick, and one failing feed doesn't stop the rest.
2. **UI test (simulator, every run).** The test launches with `APPLE_IMPORT_FIXTURE` set to the payload, the way `SHARED_FIXTURE` delivers a shared file. The app treats it exactly as if Import Shows had received it, because it goes through the same function. The test opens the sheet from the + menu, checks the list (Follow on, Following and Only on Apple Podcasts at the bottom), unfollows one show, stars one, taps Import, and checks the Shows tab. A second launch closes the list without Import and checks that nothing is followed.
3. **Phone check (`scripts/check-apple-import.sh`, before a release, no taps).**
   - It builds and installs the Debug app on the paired iPhone.
   - It runs the shortcut with `xcrun devicectl device process launch --payload-url "shortcuts://run-shortcut?name=Send%20My%20Shows%20to%20Casterr" com.apple.shortcuts`.
   - In a Debug build, Import Shows also writes what it received to `Documents/last-apple-import.json`. The list waits for Import, so nothing is followed.
   - The script waits for the file, copies it back with `xcrun devicectl device copy from --domain-type appDataContainer --domain-identifier sh.oribi.Casterr`, and checks it:
     - `version` matches the repository's shortcut, or the script asks for the new link to be added again;
     - the number of shows equals `count`;
     - every feed address downloads as a podcast feed whose title matches the show's name, allowing small differences;
     - shows without a feed are reported.
   - Setup, once: the listener adds the shortcut and allows it to read Podcasts. The phone must be unlocked while the script runs.

## Risks / Trade-offs

- [The feed URL may be empty for some shows on iOS] → The Apple ID lookup fills it in; the phone check reports how many came from each.
- [`devicectl` may not open `shortcuts://` links or copy files out of the app's data on this Xcode] → Try both commands first, in task 1.1, before building anything. If either fails, the fallback is that the Debug build sends the received payload to the Mac over the cable in the same way the other phone scripts read logs, or the check keeps one tap: the listener runs the shortcut.
- [The listener can't tell whether they added the shortcut] → The sheet makes Run the main button once Get was tapped. If the shortcut is missing, Shortcuts says so itself.
- [A renamed shortcut breaks Run] → The run link uses the shortcut's name. The sheet's text says to keep the name.
