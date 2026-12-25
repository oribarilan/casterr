## MODIFIED Requirements

### Requirement: Stable show identity
The system SHALL identify a show by its normalized feed URL at the time of subscribing. That identity MUST NOT change afterward. When a feed declares a new feed URL, the system MUST keep the same show and the same subscription, and following the new URL MUST count as already following that show.

#### Scenario: Feed moves to a new URL
- **WHEN** a subscribed feed declares a new feed URL with `itunes:new-feed-url`
- **THEN** the system fetches the new URL from then on and the subscription and queued episodes are unchanged

#### Scenario: Same feed with a different URL form
- **WHEN** the listener subscribes to a URL that differs from an existing subscription only in scheme, letter case of the host, or a trailing slash
- **THEN** the system treats it as the same show

#### Scenario: Follow at the new address
- **WHEN** a followed show's feed moved, and the listener follows the show again at its new address, for example from Find Shows
- **THEN** nothing is added: the show is followed once, and Find Shows marks it as followed

#### Scenario: Import a moved show with a star
- **WHEN** the Apple Podcasts import lists a followed show at its moved address and the listener stars it there
- **THEN** the followed show gets the star
