# website Specification

## Purpose
Casterr's public web page: a single page that gets visitors to install the app, hosted free from the public repository.

## Requirements

### Requirement: Hosting
The site SHALL be one page served by GitHub Pages from the `docs/` folder on main of the public repository. A push to main that changes `docs/` SHALL update the site with no build step. Until a custom domain is set, the address SHALL be `oribarilan.github.io/casterr`.

#### Scenario: Update
- **WHEN** a commit that changes `docs/index.html` lands on main
- **THEN** the page at `oribarilan.github.io/casterr` shows the change within a few minutes

### Requirement: Page content
The page SHALL show, top to bottom: the app icon, "Casterr", "Podcasts, not homework.", "Guilt-free, private, and open source.", the App Store button, the teaser video, Inbox, Queue and Now Playing screenshots, the README's five "What it does" paragraphs, and links to the GitHub repository, the privacy policy, support (GitHub issues) and the MPL-2.0 license.

#### Scenario: First visit
- **WHEN** a visitor opens the page
- **THEN** they see the icon, the name, both lines and the App Store button without scrolling on a phone

#### Scenario: Same words as the README
- **WHEN** the README's "What it does" paragraphs change
- **THEN** the page's paragraphs change in the same commit

### Requirement: App Store button
Until Apple approves Casterr 1.0, the button SHALL read "Coming soon to the App Store" and link nowhere. After approval, it SHALL be Apple's "Download on the App Store" badge linking to Casterr's store page, changed in the same commit as the README's store link.

#### Scenario: Before approval
- **WHEN** a visitor opens the page while 1.0 is in review
- **THEN** the button reads "Coming soon to the App Store" and tapping it does nothing

#### Scenario: After approval
- **WHEN** Apple approves 1.0 and the link commit lands
- **THEN** the button is Apple's badge and opens Casterr's App Store page

### Requirement: Look
The page SHALL use Casterr's tangerine accent and the system rounded font, and follow the visitor's light or dark setting, screenshots included. Text SHALL have at least 4.5:1 contrast in both. At 375 points wide, the page MUST NOT scroll sideways.

#### Scenario: Dark mode
- **WHEN** a visitor's device is in dark mode
- **THEN** the page has a dark background and shows the dark screenshots

#### Scenario: Phone width
- **WHEN** the page is 375 points wide
- **THEN** everything fits the width and the screenshots scale down

### Requirement: Nothing from other sites
The page MUST NOT run JavaScript, set cookies, use analytics or load fonts, images, styles or anything else from another site. Every file it loads SHALL come from the same Pages site.

#### Scenario: Network check
- **WHEN** the page loads in a browser with its network log open
- **THEN** every request goes to the page's own address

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
