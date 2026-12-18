## ADDED Requirements

### Requirement: Apple Podcasts row in onboarding
Onboarding's Find Shows SHALL show a row "Coming from Apple Podcasts? Bring your shows." above the top shows, which opens the Import from Apple Podcasts sheet. The row MUST show only while the listener follows no shows.

#### Scenario: First launch
- **WHEN** the listener opens Find Shows from the welcome screen
- **THEN** the Apple Podcasts row sits above the top shows, and tapping it opens the Import from Apple Podcasts sheet

#### Scenario: After following
- **WHEN** the listener follows a show and opens Find Shows from the + menu
- **THEN** the Apple Podcasts row isn't shown
