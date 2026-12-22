## MODIFIED Requirements

### Requirement: Share to Casterr
Casterr SHALL appear in other apps' share sheets for audio files and web links. A shared audio file or Apple Podcasts episode link SHALL go to the top of the Queue like Play next: right after Now Playing, as the Queue's "Play in order" requirement allows, or first in an empty Queue. It MUST arrive when the app next opens or comes to the front, and within a few seconds when the app is running. Of several files, the system SHALL take the first audio file.

#### Scenario: Share while Casterr is closed
- **WHEN** the Queue is empty and the listener shares an MP3 from Files, then opens Casterr
- **THEN** the episode is first in the Queue

#### Scenario: Share while Casterr is playing in the background
- **WHEN** Casterr is playing and the listener shares an M4A from WhatsApp
- **THEN** within a few seconds the shared episode is second in the Queue, right after the playing episode, which keeps playing
