# Spec Delta

## MODIFIED Requirements

### Requirement: Teaser video
The page SHALL show the teaser as a `<video>` from its own folder: a 720x1280, 30 fps copy of the full export with its sound, at most 3 MB. It SHALL play muted, loop and play inline, with controls and a poster image. The sound SHALL play only when the visitor turns it on. It SHALL need no JavaScript. When the teaser is rendered again, the web copy and the poster SHALL change in the same commit.

#### Scenario: Plays on iPhone
- **WHEN** a visitor opens the page in Safari on an iPhone
- **THEN** the teaser plays muted inside the page, loops, and can be paused

#### Scenario: Before it plays
- **WHEN** the video hasn't loaded yet
- **THEN** the poster image shows in its place, at the same size

#### Scenario: Turn the sound on
- **WHEN** a visitor turns the sound on in the video controls
- **THEN** the teaser plays with its music
