## ADDED Requirements

### Requirement: Episode links in shared text
Casterr SHALL also appear in other apps' share sheets for plain text. The system SHALL take the first Apple Podcasts or Podlink episode link in the text and treat it as if the link itself had been shared. When the text holds no such link, the card MUST say what Casterr takes, as for any other item it doesn't take.

#### Scenario: Message from a friend
- **WHEN** a friend sends "718: The Warp Zone – Accidental Tech Podcast" with its Podlink link in one WhatsApp message, and the listener shares that message to Casterr
- **THEN** the card shows "Up next in your Queue" with the episode's title, and the episode is next in the Queue

#### Scenario: Another link comes first
- **WHEN** the shared text holds a link to a news article and then an Apple Podcasts episode link
- **THEN** the system takes the episode link

#### Scenario: Text with no episode link
- **WHEN** the listener shares "See you at eight" to Casterr
- **THEN** the card says Casterr takes audio files and podcast episode links, and stays until Done
