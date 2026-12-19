# notifications Specification

## Purpose

Notifications tell the listener about new episodes of starred shows, found by a background refresh, after Cassy asks and iOS allows them.

## Requirements

### Requirement: New episodes of starred shows
When a background refresh places new episodes of a starred show in the Queue or the Inbox, Casterr SHALL post one notification for each, if notifications are on. It MUST NOT notify for shows that aren't starred, for episodes the show's level skips, for a refresh while Casterr is open, or for the older episodes of a show when it is followed, imported or starred. Each device MUST notify on its own.

#### Scenario: Starred show publishes
- **WHEN** notifications are on, Planet Money is starred, and a background refresh queues its new episode
- **THEN** Casterr posts one notification for that episode

#### Scenario: Show not starred
- **WHEN** a background refresh puts a new episode of a show that isn't starred in the Inbox
- **THEN** Casterr posts no notification

#### Scenario: Two episodes
- **WHEN** a background refresh finds two new episodes of starred shows
- **THEN** Casterr posts two notifications

#### Scenario: Casterr is open
- **WHEN** the listener pulls to refresh and a starred show has a new episode
- **THEN** the episode is queued and no notification is posted

#### Scenario: Starring a show with older episodes
- **WHEN** the listener stars a followed show with 200 older episodes
- **THEN** Casterr posts no notification for them

#### Scenario: Skipped episode
- **WHEN** a starred show's new episodes are set to Skip and a background refresh finds one
- **THEN** Casterr posts no notification

#### Scenario: Notifications off
- **WHEN** notifications are off and a background refresh queues a starred show's new episode
- **THEN** Casterr posts no notification

### Requirement: Notification content
A notification SHALL read "New from" and the show's name as its title, with the episode's title as its text. Notifications from the same show MUST group together. Tapping one MUST open Casterr on the show's page. Casterr MUST NOT show a badge on its app icon.

#### Scenario: What it says
- **WHEN** Planet Money's episode "The rise of gift guides" arrives in a background refresh
- **THEN** the notification reads "New from Planet Money" and "The rise of gift guides"

#### Scenario: Tap
- **WHEN** the listener taps a notification for a Planet Money episode
- **THEN** Casterr opens on Planet Money's page, with that episode in its list

#### Scenario: No badge
- **WHEN** Casterr has posted notifications that the listener hasn't opened
- **THEN** Casterr's app icon shows no badge

### Requirement: Ask before iOS asks
The first time the listener stars a show after this version arrives, wherever they star it, Casterr SHALL show Cassy's tip on the star, before iOS asks for permission. It reads "Want a heads-up for" and the show's name, then "When Casterr finds a new episode of a starred show, it can let you know. Turn it off anytime in Settings.", with Notify Me and Not Now. The tip MUST show at most once.

#### Scenario: First star on a show page
- **WHEN** the listener stars Planet Money on its page for the first time since updating
- **THEN** Cassy's tip points at the star and asks "Want a heads-up for Planet Money?"

#### Scenario: Notify Me
- **WHEN** the listener taps Notify Me
- **THEN** the tip closes and iOS asks for permission to send notifications

#### Scenario: Not Now
- **WHEN** the listener taps Not Now, then stars another show
- **THEN** the tip closes, iOS doesn't ask, notifications stay off, and no tip shows on the second star

#### Scenario: Wherever the star is
- **WHEN** the first star after updating happens in Find Shows, in onboarding, or in the Import list
- **THEN** the tip shows there, pointing at that star

#### Scenario: Star from a Shows tile's menu
- **WHEN** the first star after updating comes from a Shows tile's long-press menu
- **THEN** the tip points at that tile

#### Scenario: After onboarding's star tip
- **WHEN** the listener taps a star in onboarding while Cassy's tip about starring shows
- **THEN** that tip closes and the notification tip shows in its place

#### Scenario: Already starred before updating
- **WHEN** a listener with starred shows updates and stars nothing new
- **THEN** no tip shows, and notifications stay off until they turn them on in Settings

#### Scenario: Unstarring
- **WHEN** the first star tap after updating unstars a show
- **THEN** no tip shows
