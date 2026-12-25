## MODIFIED Requirements

### Requirement: Ask before iOS asks
The first time the listener stars a show after this version arrives, wherever they star it, Casterr SHALL show Cassy's tip on the star, before iOS asks for permission. It reads "Want a heads-up for" and the show's name, then "When Casterr finds a new episode of a starred show, it can let you know. Turn it off anytime in Settings.", with Notify Me and Not Now. The tip MUST show at most once, and it MUST stay until the listener answers it.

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

#### Scenario: First star with no shows yet
- **WHEN** the listener follows no show and stars one in the Find Shows list on the Shows tab
- **THEN** the tip shows on that star and Find Shows stays, also after the follow lands; when the listener answers, the Shows tab shows the followed show
