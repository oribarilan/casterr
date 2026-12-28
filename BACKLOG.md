# Backlog

Work we started and parked, and ideas we haven't started. Each entry says why it waits and where to pick it up.

## CarPlay (parked 2026-11-20)

The code is in the active change `openspec/changes/add-carplay`. It builds and ships inert. It waits for a check in the simulator's CarPlay display, and real cars wait for Apple's CarPlay audio entitlement. The disconnect method now matches Apple's protocol (`templateApplicationScene(_:didDisconnectInterfaceController:)`, fixed in the code-hygiene change), so disconnect should run; it is not yet tested in a CarPlay display.

Not needed for the first launch (decided 2026-12-02). Xcode 27 has no CarPlay window: Device Hub replaced the Simulator app and doesn't offer one. To pick it up, request Apple's CarPlay audio entitlement at https://developer.apple.com/contact/carplay/, then test with Apple's CarPlay Simulator app and the iPhone, or in a car.

Next steps (added 2026-12-10):

1. Request the entitlement now. Apple's wait (days to weeks) is the long pole, so start it early.
2. Meanwhile, try Casterr in a car without the entitlement. Casterr already feeds the system media session (`NowPlayingBridge`), and CarPlay's built-in Now Playing screen probably shows it (not yet confirmed). Check that it shows the art, play and pause, skip back 15 and forward 30, and that the steering-wheel next and previous buttons run the headphone double and triple press actions.
3. When the entitlement arrives, install a build that carries it and run the open tasks in `add-carplay` (2.1 to 2.5).

If the built-in Now Playing is good enough in the car, the CarPlay scene adds only the Queue list and the Bookmark and Speed buttons, and it can stay parked longer.

## Skip silences (parked 2026-11-21)

Shorten long pauses while an episode plays. It waits because Apple's player (AVPlayer) can't drop audio: the audio tap must return as much sound as it receives. Two ways to try later. One is to raise the speed briefly while a pause plays; first test on the simulator how far ahead of the speaker the tap hears the sound, because a late speed change clips words. The other is our own audio pipeline (AVAudioEngine), which can really cut pauses but is a big rewrite and makes streaming harder.

## Listening sessions (added 2026-11-24)

The listener says how long they have ("I have 25 minutes") and Casterr plays Queue episodes that fit. Not started. It's on the after-MVP list in `podcast_app_concept.md`. Nothing blocks it.

## Transcripts (added 2026-11-24)

Show the episode's transcript in Now Playing. Use the feed's transcript when it has one; Apple's speech recognizer could fill in English shows that don't. Not started. It's on the after-MVP list.

## Topic-aware learning (added 2026-11-24)

Let rule cards judge an episode by its topic, using Apple's on-device model. Today learning uses behavior only. Not started. Smart bookmarks (change `smart-bookmarks`) showed the model answers in about a second on the phone, in the background too.

## Apple Watch (added 2026-11-24)

Control playback and bookmark from the watch. Not started. It's on the after-MVP list.

## App Store name check (added 2026-11-24)

Check the name Casterr for trademarks and on the App Store before launch. Not started. It's an open question in `podcast_app_concept.md` and must be settled before the public release.

## Email for bug reports (added 2026-11-28)

Let a listener without a GitHub account send the Report a Bug file, for example by email. Not started. It waits only for a public email address in the app.

## Status words in Now Playing (added 2026-12-02)

Show the episode's download status ("Downloaded", "Downloading N%") subtly in the Now Playing sheet, and maybe other status words from the episode rows. Not started. Nothing blocks it.

## Render previews through Xcode (added 2026-12-10)

Let Claude Code render the `#Preview`s through Xcode's own tools and check them for clipping, contrast, dark mode and the largest text size. The previews are written; nothing is rendered yet. It waits for setup at the Mac: turn on Xcode > Settings > Intelligence > Model Context Protocol > "Allow external agents to use Xcode tools", run `claude mcp add --transport stdio xcode -- xcrun mcpbridge`, restart Claude Code, and approve Xcode's dialog with the option that remembers the agent. A raw `xcrun mcpbridge` script connected but its tool list never came back, most likely because the dialog was waiting. Xcode 27's preview tool picks a preview by its position in the file, so keep the order of previews in a file stable. If it doesn't work out, use simulator screenshots or a snapshot-testing library.

## Sort the Queue (added 2026-12-10)

Let the listener sort the Queue three ways: by when each episode was queued, by release date oldest first, and by release date newest first. Not started. The idea so far: make it a one-time re-sort that rewrites the Queue order, not a sorted view, because the Queue order is what plays next, and a separate view would leave "Up next", dragging and the up-next bar unclear. The loaded episode stays first. A re-sort replaces an order the listener arranged by hand and has no undo, so it should ask first. Play next episodes are sorted in with the rest. Check the use case before building: if it's mostly catching up on a serial show, "Add all to Queue, oldest first" on the show page may be enough. Queue order rules: `openspec/specs/queue/spec.md`, "Manage Queue order".

## App Store listing for the next version (added 2026-12-10)

These listing changes can only go out with a new version, so make them in App Store Connect when the next version (1.0.6) is prepared. The description's BOOKMARKS AND NOTES paragraph becomes "Save the moments worth keeping. Casterr writes a short note for each one, right on your iPhone, so you can export or share them." (the README and website already say this). The Marketing URL changes from the GitHub repo to https://oribarilan.github.io/casterr/; the API refused it on the live 1.0 version. Upload the new 6.9-inch screenshots in `appstore/screenshots/` (chosen 2026-12-10), in order 1 to 7; screenshots also change only with a new version.

## Accessibility labels on the App Store (added 2026-12-10)

The store page says the developer hasn't said which accessibility features Casterr supports. Fill in Apple's accessibility labels in App Store Connect; that needs no new version. Claim only what is checked: Dark Interface is supported; Larger Text needs a pass over the main screens at the largest text size (the previews help); VoiceOver needs a real pass through the common tasks before it is claimed. Not started.

## AI summary when sharing a video or a clip (added 2026-12-28)

An idea, not started. When the listener shares a file's video or a clip, offer an AI summary to go with it. For a video the summary comes from the episode's and the show's data. For a clip it comes from the same data plus the clipped section.
