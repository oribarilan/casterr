## MODIFIED Requirements

### Requirement: Play next
A show at the Play next level MUST put each new episode at the top of the Queue, right after Now Playing, as the "Play in order" requirement of the Queue allows. Of several new episodes from one refresh, the latest MUST end up highest when the show's Play in order is off, and they MUST stay in release order when it is on.

#### Scenario: Two play-next shows release the same morning
- **WHEN** play-next shows A and B release episodes, A's first, and the Queue holds Now Playing then 3 episodes the listener queued
- **THEN** the Queue is Now Playing, B's episode, A's episode, then the 3 queued episodes in their order

#### Scenario: Empty Queue
- **WHEN** a play-next show releases an episode and the Queue is empty
- **THEN** the episode is the only item in the Queue

#### Scenario: Two episodes in one refresh
- **WHEN** a refresh finds episodes 7 and 8 of a play-next show and the Queue holds Now Playing then X
- **THEN** with Play in order on the Queue is Now Playing, 7, 8, X, and with it off the Queue is Now Playing, 8, 7, X
