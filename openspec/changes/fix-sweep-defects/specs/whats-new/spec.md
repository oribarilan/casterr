## MODIFIED Requirements

### Requirement: What's New after an update
On the first launch after the version changes, Cassy SHALL say "I learned some new tricks." with See. See MUST open What's New, also when Now Playing is open, which closes for it, listing every version newer than the last one seen, newest first, with its lines. It MUST show once per update. A first install MUST NOT show it; the welcome screen comes first.

#### Scenario: One update
- **WHEN** the listener opens version 0.3 for the first time after using 0.2
- **THEN** Cassy says "I learned some new tricks." and See opens What's New with the 0.3 lines

#### Scenario: Skipped versions
- **WHEN** the listener updates from 0.2 straight to 0.5
- **THEN** What's New lists 0.5, 0.4 and 0.3, newest first

#### Scenario: First install
- **WHEN** the listener opens Casterr for the first time
- **THEN** the welcome screen shows and Cassy says nothing about new tricks

#### Scenario: Second launch
- **WHEN** the listener opens 0.3 again after Cassy already told them
- **THEN** Cassy says nothing about new tricks

#### Scenario: See in Now Playing
- **WHEN** Cassy says "I learned some new tricks." while Now Playing is open and the listener taps See
- **THEN** Now Playing closes and What's New opens
