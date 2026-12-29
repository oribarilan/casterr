## MODIFIED Requirements

### Requirement: Hosting
The site SHALL be one page served by GitHub Pages from the `docs/` folder on main. A push to main that changes `docs/` SHALL update the site with no build step. Until a custom domain is set, the address SHALL be `oribarilan.github.io/casterr`.

#### Scenario: Update
- **WHEN** a commit that changes `docs/index.html` lands on main
- **THEN** the page at `oribarilan.github.io/casterr` shows the change within a few minutes

### Requirement: Page content
The page SHALL show, top to bottom: the app icon, "Casterr", "Podcasts, not homework.", "Guilt-free and private.", the App Store button, the teaser video, Inbox, Queue and Now Playing screenshots, the README's five "What it does" paragraphs, and links to the privacy and support pages on `www.oribi.sh/casterr`.

#### Scenario: First visit
- **WHEN** a visitor opens the page
- **THEN** they see the icon, the name, both lines and the App Store button without scrolling on a phone

#### Scenario: Same words as the README
- **WHEN** the README's "What it does" paragraphs change
- **THEN** the page's paragraphs change in the same commit
