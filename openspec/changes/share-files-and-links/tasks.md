## 1. Take Podlink links

- [x] 1.1 Add `PodlinkLink` to CasterrCore, which reads the four forms and rejects show links, other hosts, bad base64 and addresses that aren't http or https. Verify with package tests.
- [x] 1.2 Add the lookup from a `PodlinkLink` to a `DirectoryEpisode`: feed address from the link or Apple's lookup, then the feed's episode by GUID or MD5. Verify with package tests for each form, an episode that isn't in the feed, an unknown Apple ID and an offline fetch.
- [x] 1.3 Take Podlink links in `ShareViewController.takeLink`, with the new card messages. Verify that a link shared from Safari in the simulator shows the episode's title on the card.
- [x] 1.4 Let the `SHARED_LINK` fixture take Podlink links, and add a UI test to `SharingTests` that one lands at the top of the Queue. Verify that `SharingTests` passes.
- [x] 1.5 Measure the extension's peak memory with a feed of about 2,000 episodes. Verify that it stays well under about 120 MB, and record the number in design.md.

## 2. Send links without feed addresses

- [x] 2.1 Add the Apple ID and lookup date to `ShowRecord`, and find the ID after a feed is saved. Verify with package tests: a match, a same-name show with another feed, no match and an error. Verify on a simulator that a store that 1.4 saved, with a show in it, opens in 1.5 with the show kept.
- [x] 2.2 Build links from the Apple ID in `ShareText`, with no fallback address, and let the share buttons send text only. Verify with package tests that a private feed's address never appears in the text or the link, and with the sharing UI tests.
- [x] 2.3 Update `PRIVACY.md`, and prepare the same change for the privacy page in the `me` repo. Verify that both say show titles go to Apple's directory.

## 3. Share files

- [x] 3.1 Add Share File to rows and Now Playing for files in Shared with Casterr. Verify with a UI test that the share sheet opens with the file under its title.
- [x] 3.2 Give `ClipVideo` a frame rate, progress and cancelling, and make bars for a whole file. Verify that clips are unchanged, that a 20-minute file gives a 20-minute video, that cancelling leaves no file, and that an Ogg Opus voice note works.
- [x] 3.3 Add Share as Video with its badge, progress, Cancel and Try Again. Verify with a UI test, and send the listener a simulator video to approve the look.

## 4. Ship

- [x] 4.0 Point Open a Bug on GitHub at `oribarilan/casterr-support`, keeping the template and the versions field. Verify that the form opens with the versions filled in.
- [x] 4.1 Update both sharing sections of `podcast_app_concept.md`, set version 1.5 and add its `CHANGELOG.md` section. Verify that the version and the newest section match.
- [x] 4.2 Run the format, the strict lint, all package tests and the UI tests. Verify that all pass.
- [x] 4.3 Add device checks: time a 20-minute Share as Video on the iPhone, and send it to Messages and WhatsApp. Verify that they are in `openspec/device-checks.md`.
