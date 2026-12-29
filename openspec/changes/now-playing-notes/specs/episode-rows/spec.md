## ADDED Requirements

### Requirement: Release date in words
In the Inbox, the Queue, a show's page and Now Playing, an episode's release date SHALL read "Today", "Yesterday" or the number of days, such as "2 days ago", for its first week, counted in calendar days. From 7 days on, and for a date on a later day, it MUST be the full date, such as "24 Dec 2026".

#### Scenario: Two days ago
- **WHEN** on 29 December 2026 the Inbox and the Queue each hold an episode released on 27 December, and the listener opens one in Now Playing
- **THEN** the date in all three reads "2 days ago"

#### Scenario: Late last night
- **WHEN** at 8:00 the listener looks at an episode released at 23:00 the evening before
- **THEN** the date reads "Yesterday"

#### Scenario: A week old
- **WHEN** the episode came out 7 days ago
- **THEN** the full date shows
