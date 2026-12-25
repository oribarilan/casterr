## MODIFIED Requirements

### Requirement: Manage Queue order
The system SHALL let the listener add an episode to the bottom of the Queue with Add to Queue or the Inbox swipe, or to the top, right after Now Playing, with Play Next. The listener SHALL be able to remove an episode by swiping left or from its action line, which leaves it removed like a removed Inbox episode, and move an episode to any position under the loaded episode by long-pressing and dragging, without an Edit button. The system MUST NOT reorder the Queue on its own.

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

### Requirement: The loaded episode stays first
The episode the player holds, playing or paused, SHALL stay the first item in the Queue. It MUST NOT be dragged, and a row dropped above it MUST land right under it. With nothing loaded, a row MAY be dragged to the first position.

#### Scenario: Drag above the loaded episode
- **WHEN** the first episode is paused in the player and the listener drags the third episode above it
- **THEN** the dragged episode is second, and the first row still reads "Paused"

#### Scenario: Drag to the top with nothing loaded
- **WHEN** nothing is loaded, the first row reads "Up next", and the listener drags the third episode above it
- **THEN** the dragged episode is first and reads "Up next"
