## ADDED Requirements

### Requirement: Show page when the feed can't load
When the feed of a show the device doesn't have can't be loaded, the show page SHALL stop its placeholders and say why, with the same messages and the same Report a Bug link as a failed follow. A Follow or Star that fails on the show page MUST say why in the same way, and the button MUST go back. Pulling down MUST try the feed again.

#### Scenario: Open from Find Shows with no connection
- **WHEN** the listener opens a show from Find Shows with no connection
- **THEN** the page keeps the directory's name, host and art, the shimmering rows go away, and it reads "You're offline. Connect and try again."

#### Scenario: Follow fails
- **WHEN** the listener taps Follow on a show page and the feed can't be reached
- **THEN** the button goes back to Follow and the page says why
