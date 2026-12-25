## MODIFIED Requirements

### Requirement: Duplicates merge
When more than one record exists for the same episode, show, or settings, the system SHALL keep one. For an episode, the record with the latest move MUST win, unless "A refresh's placement gives way" applies, and the earliest first-play time MUST be kept. For a show, the earliest subscription MUST win. For settings, the most recently changed record MUST win. The Queue MUST be numbered 1 to N after a merge.

#### Scenario: Two devices place the same new episode
- **WHEN** one device puts a new episode in the Inbox and, before syncing, another device puts it in the Queue later
- **THEN** after both sync, the episode has one state, in the Queue

#### Scenario: New device with default settings
- **WHEN** a new device creates default settings before the listener's settings arrive from iCloud
- **THEN** the listener's settings win

## ADDED Requirements

### Requirement: A refresh's placement gives way
When a refresh places an episode as new, it does so because the device has no state for it. When more than one record exists for an episode, such a record MUST NOT win over a record with a move by the listener or an Inbox expiry, even when the placement is later. Among records of the same kind, the latest move MUST win. Until the records merge, the system MUST read and write the record that the merge keeps. Sharing an episode to Casterr is a move by the listener.

#### Scenario: Refresh before the states arrive
- **WHEN** the listener played an episode on their iPhone weeks ago, and a new iPad refreshes its feeds and puts that episode in its Inbox before the iPhone's episode states arrive from iCloud
- **THEN** after the next refresh the episode has one state, played, on both devices, and it is not in the Inbox

#### Scenario: A later move by the listener
- **WHEN** a refresh puts an episode in the Inbox on one device and the listener then queues it on another
- **THEN** after both sync, the episode has one state, in the Queue

#### Scenario: Listening before the merge
- **WHEN** a refresh on a new iPad placed an episode, the iPhone's record of it arrives with 20 minutes heard, and the listener plays the episode on the iPad before the next refresh
- **THEN** it plays from 20 minutes, and what they hear on the iPad is kept after the merge

#### Scenario: Share before the states arrive
- **WHEN** the listener shares a link to an episode on a new iPad, and the record that says they played it on the iPhone weeks ago arrives later
- **THEN** after both sync, the episode is in the Queue
