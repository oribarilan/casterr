## MODIFIED Requirements

### Requirement: Queue is the home screen
The system SHALL show the Queue as the home screen, in the first of the app's tabs. The first item in the Queue SHALL be the episode the player plays, and its label MUST say what it's doing: "Playing" with a moving waveform while audio plays, "Loading" with a spinner while the player waits for audio, "Paused" when it's loaded but stopped, or "Up next" when nothing is loaded. An empty Queue SHALL point at what's waiting in the Inbox when anything is, and otherwise lead to the Shows tab.

#### Scenario: Open the app with a non-empty Queue
- **WHEN** the listener opens the app and the Queue has 5 episodes
- **THEN** the Queue tab is selected and lists the 5 episodes in order with the first labeled "Up next"

#### Scenario: Playing
- **WHEN** the first episode is playing
- **THEN** its label reads "Playing" with a moving waveform

#### Scenario: Loading
- **WHEN** the listener plays a streamed episode and the player is still waiting for audio
- **THEN** its label reads "Loading" with a spinner, the mini player shows a spinner instead of the pause meter, and when audio starts the label reads "Playing"

#### Scenario: Empty Queue with a waiting episode
- **WHEN** the Queue is empty and 1 episode is in the Inbox
- **THEN** Cassy says "Your Queue is empty, but 1 new episode is waiting." with an Open Inbox button

#### Scenario: Open the app with an empty Queue
- **WHEN** the Queue and the Inbox are empty
- **THEN** the home screen tells the listener that nothing is queued and links to the Shows tab
