## MODIFIED Requirements

### Requirement: Subscribe by RSS URL
The system SHALL let the listener subscribe to a show by entering its RSS feed URL. The system MUST fetch and parse the feed before it confirms the subscription. A failed follow MUST say why, as Follow error messages says.

#### Scenario: Valid feed URL
- **WHEN** the listener enters the URL of a valid podcast RSS feed
- **THEN** the system subscribes to the show and shows its title, artwork, and episodes

#### Scenario: URL that is not a podcast feed
- **WHEN** the listener enters a URL that does not return a parsable RSS feed with audio enclosures
- **THEN** the system does not subscribe, says "That feed isn't a podcast Casterr can read.", and offers Report a Bug

#### Scenario: Feed unreachable
- **WHEN** the feed URL cannot be fetched because of a network or server error while the phone is online
- **THEN** the system does not subscribe, says "Couldn't reach the show's feed. Try again later.", and offers Report a Bug

#### Scenario: Offline
- **WHEN** the listener follows a show while the phone has no connection
- **THEN** the system does not subscribe, says "You're offline. Connect and try again.", and doesn't offer Report a Bug

#### Scenario: Report a Bug from a failed follow
- **WHEN** a follow in Add Show failed because the feed couldn't be reached and the listener taps Report a Bug
- **THEN** the Report a Bug page opens inside the Add Show sheet, and Back returns to the message

#### Scenario: Already subscribed
- **WHEN** the listener enters a feed URL for a show they already follow
- **THEN** the system does not create a second subscription and opens the existing show

## ADDED Requirements

### Requirement: Follow error messages
A failed follow SHALL say "You're offline. Connect and try again." only when the phone has no connection, "Couldn't reach the show's feed. Try again later." for any other network or server error, and "That feed isn't a podcast Casterr can read." when the feed can't be read. Except offline, the message MUST offer Report a Bug, which opens the Report a Bug page in place, inside the sheet the listener is on.

#### Scenario: Offline means no connection
- **WHEN** iOS refuses a feed's address while the phone is online
- **THEN** the message is "Couldn't reach the show's feed. Try again later.", not the offline one

### Requirement: Load http addresses over https
The system SHALL load each `http://` feed, artwork and audio address over https, and MUST never load one over plain http. It MUST keep the addresses as the feed gives them, so show and episode identity, downloads and sync don't change. When the server has no https, the load MUST fail as the feed couldn't be reached.

#### Scenario: A feed with an http address
- **WHEN** the listener follows ציון 3, whose feed address is `http://tziun3.co.il/?feed=podcast`
- **THEN** the system loads the feed from `https://tziun3.co.il/?feed=podcast`, and the show appears with its art and episodes

#### Scenario: Art and audio with http addresses
- **WHEN** an episode's audio address or a show's art address starts with `http://`
- **THEN** the system plays, downloads and shows them from the same address with `https://`

#### Scenario: The same show either way
- **WHEN** the listener follows a show by its `http://` address and later by its `https://` address
- **THEN** the system does not create a second subscription
