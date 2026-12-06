# Spec Delta

## MODIFIED Requirements

### Requirement: Page content
The page SHALL show, top to bottom: the app icon, "Casterr", "Podcasts, not homework.", "Guilt-free, private, and open source.", the App Store button, the teaser video, Inbox, Queue and Now Playing screenshots, the README's five "What it does" paragraphs, and links to the GitHub repository, the privacy policy, support (GitHub issues) and the MPL-2.0 license.

#### Scenario: First visit
- **WHEN** a visitor opens the page
- **THEN** they see the icon, the name, both lines and the App Store button without scrolling on a phone

#### Scenario: Same words as the README
- **WHEN** the README's "What it does" paragraphs change
- **THEN** the page's paragraphs change in the same commit

## ADDED Requirements

### Requirement: Teaser video
The page SHALL show the teaser as a `<video>` from its own folder: a 720x1280, 30 fps copy of the full export, at most 3 MB. It SHALL play muted, loop and play inline, with controls and a poster image. It SHALL need no JavaScript. When the teaser is rendered again, the web copy and the poster SHALL change in the same commit.

#### Scenario: Plays on iPhone
- **WHEN** a visitor opens the page in Safari on an iPhone
- **THEN** the teaser plays muted inside the page, loops, and can be paused

#### Scenario: Before it plays
- **WHEN** the video hasn't loaded yet
- **THEN** the poster image shows in its place, at the same size
