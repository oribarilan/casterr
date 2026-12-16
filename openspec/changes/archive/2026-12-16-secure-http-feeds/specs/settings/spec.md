## MODIFIED Requirements

### Requirement: What the bug report holds
The bug report SHALL hold only: the Casterr version and build, the iOS version, the iPhone model, the values of the settings on the Settings page, counts of followed shows, starred shows, Queue, Inbox, bookmarks and downloads, the number of shows whose last refresh failed for each kind of error, the number of follows that failed in the last 30 days for each kind of error and error code, and the freeze and crash reports from iOS.

#### Scenario: Errors by kind
- **WHEN** 2 shows failed their last refresh because the feed couldn't be reached
- **THEN** the report lists "Couldn't reach the feed: 2" and nothing about which shows

#### Scenario: Failed follows
- **WHEN** a follow failed yesterday because iOS refused a plain http address
- **THEN** the report lists "Couldn't reach the feed (-1022): 1" under failed follows, and nothing about which show

#### Scenario: Old failed follows
- **WHEN** the only failed follow was 31 days ago
- **THEN** the report lists no failed follows
