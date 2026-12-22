# triage Specification

## Purpose
Sorts new episodes for the listener, per show, so something good is ready to play without manual triage, and makes every automatic move visible and reversible.

## Requirements

### Requirement: Triage levels
Each subscription SHALL have one triage level: Inbox, Auto-queue, Play next, or Skip. A new subscription MUST start at Inbox. The system SHALL let the listener change a show's level on its show page.

#### Scenario: New subscription
- **WHEN** the listener subscribes to a show
- **THEN** the show's level is Inbox

#### Scenario: Change level
- **WHEN** the listener sets a show's level to Auto-queue
- **THEN** the show page shows Auto-queue and later new episodes follow it

### Requirement: New episodes follow the level
On refresh, each new episode of a subscribed show SHALL move according to the show's level. Auto-queue adds it to the end of the Queue. Play next adds it as the "Play next" requirement says. Inbox puts it in the Inbox. Skip moves it to the archive with the reason "skipped". A new episode is one that was published after the show's triage date and has never had a place. Subscribing sets the triage date.

#### Scenario: Auto-queue show releases an episode
- **WHEN** an Auto-queue show publishes a new episode and the app refreshes
- **THEN** the episode is the last item in the Queue with the reason "auto-queued"

#### Scenario: Inbox show releases an episode
- **WHEN** an Inbox show publishes a new episode and the app refreshes
- **THEN** the episode is in the Inbox

#### Scenario: Skip show releases an episode
- **WHEN** a Skip show publishes a new episode and the app refreshes
- **THEN** the episode is in the archive with the reason "skipped"

#### Scenario: Feed data re-fetched
- **WHEN** the feed cache is wiped and every feed is fetched again
- **THEN** no already-triaged episode is triaged a second time

#### Scenario: Episode the listener already placed
- **WHEN** a new episode already has a place because the listener acted on it
- **THEN** triage leaves it where it is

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

### Requirement: Inbox
The system SHALL show the Inbox episodes newest first. From the Inbox the listener SHALL be able to add an episode to the Queue by swiping right, remove it by swiping left (to the archive with the reason "dismissed"), or play it. The Queue screen SHALL show an "Inbox · N new" row linking to the Inbox when N is at least 1, where N counts the Inbox episodes and the cards.

#### Scenario: Count on the Queue screen
- **WHEN** the Inbox holds 3 episodes and 1 card
- **THEN** the Queue screen shows "Inbox · 4 new" and tapping it opens the Inbox

#### Scenario: Empty Inbox
- **WHEN** the Inbox holds no episodes and no cards
- **THEN** the Queue screen shows no Inbox row

#### Scenario: Queue from the Inbox
- **WHEN** the listener adds an Inbox episode to the Queue
- **THEN** it leaves the Inbox and becomes the last Queue item

#### Scenario: Dismiss
- **WHEN** the listener swipes an Inbox episode left and taps Remove
- **THEN** it moves to the archive with the reason "dismissed" and its show page caption reads "Removed"

### Requirement: Inbox expiry hints
Under its episodes the Inbox SHALL say how long unplayed episodes wait, and that line MUST open Settings at the Inbox section. A row SHALL say when its episode will be removed only in the episode's last 3 days.

#### Scenario: Expiry line
- **WHEN** the global period is 14 days
- **THEN** the Inbox says "Unplayed episodes are removed after 14 days ›" and tapping it opens Settings at the Inbox section

#### Scenario: Countdown
- **WHEN** an Inbox episode has 2 days left and another has 10
- **THEN** the first row ends with "removed in 2 days" and the second shows no countdown

### Requirement: Inbox swipe tip
The first Inbox visit SHALL show a one-time tip on the card that teaches the swipes.

#### Scenario: First visit
- **WHEN** the listener opens the Inbox for the first time
- **THEN** a tip on the card says "Swipe right to queue an episode, or left to remove it."

#### Scenario: Seen the row tip before
- **WHEN** the listener saw the swipe tip on an Inbox row in an earlier version and opens the Inbox with the card
- **THEN** the tip shows once on the card

### Requirement: Inbox expiry
An Inbox episode untouched for its expiry period SHALL move to the archive with the reason "expired". The period SHALL be a global setting of 14 days by default, with options of 1, 3, 7, 14, or 30 days or never. Each show SHALL follow the global period unless the listener turns off "Use my default" in the show's new-episode settings and picks the show's own value, which MAY equal the global one. Expiry MUST run on every refresh.

#### Scenario: Episode expires
- **WHEN** an episode has been in the Inbox for 15 days and the period is 14 days
- **THEN** after the next refresh it is in the archive with the reason "expired"

#### Scenario: Show override
- **WHEN** the global period is 14 days and a show uses its own value of 3 days
- **THEN** that show's Inbox episodes expire after 3 days

#### Scenario: Own value equal to the default
- **WHEN** a show uses its own value of 14 days and the listener changes the global period to 7 days
- **THEN** that show's episodes still expire after 14 days

#### Scenario: Never
- **WHEN** the period for a show is never
- **THEN** that show's Inbox episodes do not expire

### Requirement: Explain automatic moves
Every episode row SHALL show the reason for the episode's latest automatic move: "Auto-queued", "Play next", "Skipped by show setting", or "Removed after N days".

#### Scenario: Expired episode on the show page
- **WHEN** the listener opens the show page of an episode that expired after 7 days
- **THEN** the episode row reads "Removed after 7 days"

### Requirement: Newest Inbox episode on a card
The Inbox SHALL show its newest episode on a card above the other episodes, with the show's art, the show's name, the title, the gray status line that a row shows, and the first three lines of the description without HTML. The other episodes MUST show as rows under the heading "Also new · N", where N counts them. A tap on the card MUST open the same line of actions as a row.

#### Scenario: Several episodes
- **WHEN** the Inbox holds 5 episodes
- **THEN** the newest is on the card and the other 4 are rows under "Also new · 4"

#### Scenario: One episode
- **WHEN** the Inbox holds 1 episode
- **THEN** it is on the card and there is no "Also new" heading

#### Scenario: Tap the card
- **WHEN** the listener taps the card
- **THEN** the line of actions opens under it, with Play first

### Requirement: Swiping the Inbox card
A swipe right on the card SHALL add its episode to the Queue, and a swipe left SHALL remove it, as on a row. The card MUST follow the finger, with a Queue or Remove label that shows on the side it moves to. Let go past the point of acting and the card MUST act, with a light tap of feedback at that point; let go before it and the card MUST spring back. The next episode MUST then take the card and leave the rows.

#### Scenario: Queue from the card
- **WHEN** the listener swipes the card right past the point of acting
- **THEN** its episode becomes the last Queue item, and the next episode moves from the rows onto the card

#### Scenario: Remove from the card
- **WHEN** the listener swipes the card left past the point of acting
- **THEN** its episode moves to the archive with the reason "dismissed"

#### Scenario: Change of mind
- **WHEN** the listener drags the card halfway and lets go
- **THEN** it springs back and nothing changes

#### Scenario: VoiceOver
- **WHEN** VoiceOver focuses the card
- **THEN** it reads like a row and offers the actions Add to Queue and Remove

### Requirement: Inbox card moves smoothly
While dragged, the card SHALL tilt toward the side it moves to. When it acts it MUST fly off on that side, and the rows MUST slide up as the next episode takes the card. With Reduce Motion on, the card MUST follow the finger without tilting and fade out in place of flying off.

#### Scenario: Fly off
- **WHEN** the listener swipes the card right and lets go
- **THEN** the card flies off to the right and the rows below slide up

#### Scenario: Reduce Motion
- **WHEN** Reduce Motion is on and the listener swipes the card
- **THEN** the card doesn't tilt and fades out when it acts

### Requirement: Inbox card on a pile
When more episodes wait under the card, a second card SHALL show behind it, turned a little and peeking out below, so the card looks like the top of a pile that it comes off. The card on top MUST stay straight. The card behind MUST stay in place while the listener drags the card on top, and MUST NOT be read by VoiceOver.

#### Scenario: More episodes waiting
- **WHEN** the Inbox holds 3 episodes
- **THEN** a turned card peeks out under the straight card on top

#### Scenario: Last episode
- **WHEN** the Inbox holds 1 episode
- **THEN** no card shows behind the card

#### Scenario: Drag the card
- **WHEN** the listener drags the card sideways
- **THEN** the card behind stays where it is
