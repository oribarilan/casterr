## MODIFIED Requirements

### Requirement: Manage Queue order
The system SHALL let the listener add an episode to the bottom of the Queue with Add to Queue or the Inbox swipe, or to the top, right after Now Playing, with Play Next. The listener SHALL be able to remove an episode by swiping left or from its action line, which leaves it removed like a removed Inbox episode, and move an episode to any position by long-pressing and dragging, without an Edit button. The system MUST NOT reorder the Queue on its own.

#### Scenario: Add to end
- **WHEN** the listener taps "Add to Queue" on an episode of a show with no other episode in the Queue
- **THEN** the episode becomes the last item in the Queue

#### Scenario: Play Next goes to the top
- **WHEN** the Queue is Now Playing, X, Y, and the listener taps Play Next on an Inbox episode Z of a show with no other episode in the Queue
- **THEN** the Queue is Now Playing, Z, X, Y

#### Scenario: Reorder
- **WHEN** the listener long-presses the fourth item and drags it to the second position
- **THEN** the item is second and the relative order of all other items is unchanged

#### Scenario: Remove
- **WHEN** the listener swipes a Queue episode left and taps Remove
- **THEN** the episode leaves the Queue, keeps its listening progress, and its show page row reads "Removed"

#### Scenario: Order survives restart
- **WHEN** the app is closed and opened again
- **THEN** the Queue has the same items in the same order

## ADDED Requirements

### Requirement: Play in order
When an episode of a followed show whose Play in order switch is on comes into the Queue, its show's queued episodes MUST stay in release order: it goes right under the last earlier one if its spot is above that, or right above the first later one if its spot is below that. If both apply, under the earlier one wins. It MUST NOT go above Now Playing. Dragging, Play Next on a queued episode, and pressing Play are not limited by it, and it never moves episodes already queued.

#### Scenario: To the top under an earlier episode
- **WHEN** the Queue is Now Playing A, then B1, and B2 of the same show, a Play next show with Play in order on, arrives
- **THEN** the Queue is A, B1, B2

#### Scenario: To the top with no earlier episode
- **WHEN** the Queue is Now Playing A, then B1, and C5 of another Play next show arrives
- **THEN** the Queue is A, C5, B1

#### Scenario: To the bottom above a later episode
- **WHEN** the Queue is Now Playing A, then B1, B2, C1, and the listener adds B0, an older episode of B's show, with Add to Queue
- **THEN** the Queue is A, B0, B1, B2, C1

#### Scenario: Play in order off
- **WHEN** a news show at the Play next level has Play in order off, the Queue is Now Playing A, then N1 from yesterday, then X, and today's N2 arrives
- **THEN** the Queue is A, N2, N1, X

#### Scenario: Order mixed up by dragging
- **WHEN** the Queue is Now Playing A, then B3, then B1, because the listener dragged B1 down, and the listener adds B2 with Add to Queue
- **THEN** B2 goes right under B1, and the Queue is A, B3, B1, B2

#### Scenario: Play Next on a queued episode
- **WHEN** the Queue is Now Playing A, then B1, B2, X, and the listener taps Play Next on B2
- **THEN** the Queue is A, B2, B1, X

#### Scenario: A show that isn't followed
- **WHEN** the Queue holds a shared file from yesterday and the listener shares another
- **THEN** the new file goes right after Now Playing, above yesterday's

#### Scenario: Switching reorders nothing
- **WHEN** the listener turns Play in order off or on for a show
- **THEN** the Queue keeps its order, and only episodes added afterwards follow the new setting
