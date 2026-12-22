## 1. One Queue with a top and a bottom

- [x] 1.1 Make the top plain: `playNextIndex(in:)` returns the spot right after Now Playing, with no skip over earlier `.playNext` episodes. Update `StorageTests` and `TriageStoreTests` to the new order: the same-morning case puts B's episode above A's, and a shared item goes above an earlier one. Verify: `swift test` in `CasterrCore` passes.
- [x] 1.2 Play Next on an episode already in the Queue moves it straight to the spot after Now Playing (design decision 3). Add a test with the Queue A, B1, B2, X, where Play Next on B2 gives A, B2, B1, X. Verify: `swift test` passes.

## 2. Play in order

- [x] 2.1 Add `Subscription.playInOrder: Bool = true`, `SubscriptionInfo.playInOrder`, and `Library.setPlayInOrder(_:_:)`. Test that a new follow reads true and that the setter saves. Verify: `swift test` passes.
- [x] 2.2 Add `queueIndex(for:in:top:)` (design decision 1) and use it in `relocate`. Add a `PlayInOrderTests` suite with one test for each scenario of the queue spec's "Play in order" requirement, plus the triage spec's "Two episodes in one refresh", with the switch on and off. Verify: `swift test` passes, and `LibraryThreadTests` still passes.

## 3. Show page

- [x] 3.1 Change the Play next caption to "At the top of the Queue", and add the Play in order switch as the last row of the new-episode section, with the caption "Earlier episodes first. Turn it off for news." (design decision 6). Save it with `model.change(.follows)`. Verify: the app builds with no warnings, and a simulator screenshot of an Inbox show and a Queue show shows the switch last, with the caption on one line.
- [x] 3.2 Add a UI test to `ShowsTests`: follow a show, see Play in order on, turn it off, leave the page and come back, and it's still off. Verify: the test passes on the simulator.

## 4. Words and version

- [x] 4.1 Update `podcast_app_concept.md`:
  - The Play next row of the level table becomes "Go to the top of the Queue".
  - The sentence "Play next episodes stack above anything you queued yourself." becomes a sentence on Play in order.
  - Add "Play in order" to the Words section if it needs a definition there.

  Verify: no line in the file still says Play next episodes stack.
- [x] 4.2 Set `MARKETING_VERSION` to the next minor version and add its `CHANGELOG.md` section, with one line each for Play Next going to the top and the Play in order switch. Run `swift format -i -r -p .`, `swift format lint --strict -r -p .`, the core tests and the full UI suite. Verify: the lint shows no findings and all tests pass.

## Workflow follow-up

- Send the listener a simulator video of the switch and of a Queue where a Play next episode lands on top, for approval of the look.
- Archive the change after approval, then run `openspec validate --specs --strict`.
