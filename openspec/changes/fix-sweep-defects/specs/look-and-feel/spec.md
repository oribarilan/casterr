## MODIFIED Requirements

### Requirement: Refresh summary
After a refresh started while the app is open that placed or expired episodes, Cassy SHALL show a toast summing up what moved, in her first person. Tapping it MUST open the Inbox, also when Now Playing is open, which closes for it. It MUST NOT replace the message that offers What's New. A refresh that moved nothing MUST NOT show a toast.

#### Scenario: Mixed refresh
- **WHEN** a refresh puts 1 episode in the Inbox, queues 1, and expires 2
- **THEN** the toast says "2 new episodes. I queued 1 and removed 2 old ones from your Inbox."

#### Scenario: Quiet refresh
- **WHEN** a refresh finds nothing new and expires nothing
- **THEN** no toast shows

#### Scenario: Tapped in Now Playing
- **WHEN** Now Playing is open, the refresh summary shows, and the listener taps it
- **THEN** Now Playing closes and the Inbox opens

#### Scenario: Right after an update
- **WHEN** Cassy says "I learned some new tricks." and a refresh that placed episodes ends while that message shows
- **THEN** the message stays, and no refresh summary shows
