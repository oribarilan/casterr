## MODIFIED Requirements

### Requirement: New-episode settings
The show page SHALL show where the show's new episodes go in one row that reads "New episodes go to", with the current choice (Inbox, Queue, Play next, or Skip) and an up-down chevron on the right. Tapping the row MUST open a menu in place with the four choices, each with its short explanation: Inbox "Wait for me to decide", Queue "Add to the end", Play next "At the top of the Queue", Skip "Only on this page". The show page MUST NOT open a sheet for these settings.

#### Scenario: Change to Play next
- **WHEN** the listener taps the New episodes row on an Inbox show and picks Play next
- **THEN** the row reads "New episodes go to: Play next" and the Removed after row goes away

## ADDED Requirements

### Requirement: Play in order switch
A followed show's page SHALL show a "Play in order" switch as the last row of the new-episode settings, under "Removed after" when that row shows, with the caption "Earlier episodes first. Turn it off for news." on one line under its name. The switch MUST start on, MUST sync like the show's other settings, and MUST show at every level.

#### Scenario: A new follow
- **WHEN** the listener follows a show and looks at its new-episode settings
- **THEN** the last row reads "Play in order" with its caption, and the switch is on

#### Scenario: Turn it off
- **WHEN** the listener turns Play in order off on a news show and leaves the page
- **THEN** the switch is still off when the page opens again, and on the listener's other devices after they sync
