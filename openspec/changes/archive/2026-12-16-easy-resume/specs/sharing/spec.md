## MODIFIED Requirements

### Requirement: Clip edges snap to pauses
In the clip editor, an edge SHALL snap to the middle of a quiet gap between words, found the way Easy Resume finds them, when it comes within half a second of one, with a light haptic tick. Dragging further MUST free it. The default clip's edges MUST also snap to the nearest gaps when the editor opens. Where no gap is near, an edge MUST move freely.

#### Scenario: Snap while dragging
- **WHEN** the listener drags the start edge to 12:03.6 and there's a pause from 12:03.1 to 12:03.3
- **THEN** the start snaps to 12:03.2 with a tick

#### Scenario: Pull free
- **WHEN** the listener keeps dragging the start edge past the pause to 12:02.5
- **THEN** the start follows to 12:02.5

#### Scenario: Default clip snaps
- **WHEN** the editor opens at 12:19 and the nearest pauses to 12:04 and 12:34 are at 12:04.4 and 12:33.8
- **THEN** the clip is 12:04.4 to 12:33.8

#### Scenario: Music under the voices
- **WHEN** no quiet gap lies within half a second of an edge
- **THEN** the edge moves freely and doesn't snap
