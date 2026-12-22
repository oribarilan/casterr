## Context

Every way into the Queue ends in `Library.relocate(_:to:reason:)`. It inserts at `playNextIndex(in:)` when the reason is `.playNext` and at the end otherwise. `playNextIndex` finds Now Playing (the first queued episode this device knows), then skips the episodes whose latest move is `.playNext`. That skip is the hidden Play next group this change removes.

The callers:
- Triage (`Library+Triage.swift`) places a show's new episodes oldest first, with the level's reason.
- `addToQueue` (Add to Queue and the Inbox swipe) uses `.listener`.
- `playNext` (shared items and Apple Podcasts links) uses `.playNext`.
- `playNextByListener` (the Play Next action) calls `playNext`, then records `.listener` so the row shows no "Play next" reason.
- `moveToTop` (Play) relocates, then moves the episode to index 0.

An episode key starts with its show key, and `EpisodeRecord.publishDate` holds the release date. `Subscription` is synced user data.

## Goals / Non-Goals

**Goals:**
- One function decides every insertion spot, so the rule can't differ between sources.
- No migration. Old `.playNext` reasons on queued episodes stay. They only stop forming a group.

**Non-Goals:**
- Reordering anything already in the Queue, including when the switch changes.
- Changing how sync merges Queue positions.

## Decisions

**1. The spot comes from one function, `queueIndex(for:in:top:)`.** It starts from the top (right after Now Playing) or the bottom (the end). If the show is followed and its `playInOrder` is on, it reads the release dates of that show's queued episodes:
- `upper` is the index of the first later episode, and the spot becomes at most `upper`.
- `lower` is one past the last earlier episode, and the spot becomes at least `lower`.
- Finally, the spot is at least the top.

`lower` is applied after `upper`, so "under the earlier one" wins when dragging has mixed them up. Applying the top last keeps an episode below Now Playing. Episodes with the same date, or without one, don't constrain the spot.

The alternative was to sort the show's episodes after each insert. That would move episodes already queued, which the spec forbids.

**2. Top or bottom comes from the reason.** `.playNext` goes to the top, everything else to the bottom, as today. `playNextIndex` becomes the plain top: right after Now Playing, with no skip over the Play next group.

**3. Play Next on a queued episode skips the rule.** `playNext` already takes the episode out before putting it back. When it was queued, it moves straight to the top with `move(_:to:)` instead of going back through the rule. Pressing Play already ends in `move(_:to: 0)`, so it needs no change.

**4. `Subscription.playInOrder: Bool = true`.** A default keeps CloudKit sync free of migration, and existing follows get the switch on. Shows with no subscription (Shared with Casterr, a show reached only by a link) have no switch, so the rule doesn't apply to them.

**5. Batches need no special case.** Triage places oldest first. With the switch on, each later episode goes under the earlier one; with it off, each goes to the top above the last, so the newest ends highest. Both results come from the rule.

**6. The switch is a `Toggle` in the show page's new-episode section,** after the Removed after row, with the caption as a second `Text` in its label. It saves through `model.change(.follows)` like the level does.

## Risks / Trade-offs

- [The rule reads release dates of the show's queued episodes on every insert] → It fetches only that show's queued records by key, and a Queue holds tens of episodes, so this stays well off the main thread inside `Library`.
- [A listener with an existing Play next group sees new arrivals go above it] → This is what was decided: there is no group. The changelog line says Play Next now goes to the top.
- [Two devices add episodes of one show at the same time] → Each device applies the rule to the Queue it has. Sync keeps the latest move, so order can be off until the next add; it's rare and the listener can drag.
