## Why

Some listeners use the Queue as a list of what's worth hearing, newest first, and want a new episode on top. Today two things work against that. The Play next level stacks new episodes under older Play next episodes, so last week's stays above today's. Nothing keeps a story show in order when its episodes are added at different times.

This is not a roadmap milestone. It's a change from listener feedback after 1.3.1, decided with the listener on 2026-12-21 and 2026-12-22. It ships as the next minor version, ahead of CarPlay, which waits for Apple's entitlement.

## What Changes

- **One Queue with a top and a bottom.** The hidden Play next group goes away. The top is right after Now Playing.
- **Top:** the Play Next action, a Play next show's new episodes, and shared items. **Bottom:** the Inbox swipe, Add to Queue, and an Auto-queue show's new episodes.
- **Play in order**, a new switch in each followed show's settings, on by default: when an episode is added to the Queue, that show's episodes stay in release order. The episode goes right under an earlier episode of its show, or right above a later one. If dragging has mixed them up, under the earlier one wins.
- **Exceptions:** dragging, Play Next on an episode already in the Queue (it goes right after Now Playing), and pressing Play (it goes first).
- With Play in order off, or for a show that isn't followed (including Shared with Casterr), episodes go plainly to the top or the bottom.
- The Play next level's caption becomes "At the top of the Queue". The action keeps the name Play Next.
- Existing Queues aren't reordered. Only episodes added from now on follow the new rules.
- **BREAKING (behavior):** two Play next releases on the same morning now play newest first, unless they're from the same show with Play in order on.

Out of scope: sorting the Queue, a global setting for where Add to Queue goes, reading the feed's serial or episodic tag (a survey of 634 feeds on 2026-12-21 found "episodic" on most shows that are really serial), a Cassy tip for the switch, and changes to the Queue level's caption.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `queue`: Manage Queue order (top and bottom, and the Play in order rule with its exceptions).
- `triage`: Play next (new episodes go to the top; the same-morning scenario flips).
- `sharing`: Share to Casterr (a shared item goes to the top, with no group of earlier Play next episodes).
- `show-page`: New-episode settings (the Play next caption and the Play in order switch).

## Impact

- `CasterrCore/Sources/CasterrCore/Storage/Library.swift` and `Library+Queue.swift`: where `relocate` inserts into the Queue, and the top spot without the Play next group.
- `CasterrCore/Sources/CasterrCore/Storage/Library+Feeds.swift`: Play Next on an episode already queued goes exactly to the top.
- `CasterrCore/Sources/CasterrCore/Storage/Models.swift`: `Subscription.playInOrder`, default true, so sync needs no migration.
- `Casterr/Screens/ShowView.swift`: the switch and the caption.
- Core tests (`StorageTests`, `TriageStoreTests`, a new suite for the rule) and a UI test for the switch.
- `podcast_app_concept.md`, `project.yml` and `CHANGELOG.md`. The website and README don't describe Queue placement and stay as they are.
