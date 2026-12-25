## MODIFIED Requirements

### Requirement: Minutes left on a started episode
A row of an episode that has progress and isn't played SHALL show the minutes left, rounded up, such as "18 min left", in place of its length. The row of the episode the player holds MUST follow the player, so it says the same minutes as the mini player.

#### Scenario: Started episode
- **WHEN** a 31-minute episode was played for 13 minutes and the listener opens any screen that lists it
- **THEN** its row shows "18 min left" after the date, and no length

#### Scenario: Not started
- **WHEN** an episode has no progress
- **THEN** its row shows its length, such as "31:12"

#### Scenario: Just listened
- **WHEN** the listener plays half of a queued episode, pauses, and looks at the Queue
- **THEN** its row shows the same minutes left as the mini player, without a reload
