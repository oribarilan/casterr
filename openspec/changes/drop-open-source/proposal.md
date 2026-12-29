## Why

Casterr's repository will become private, so nothing may say that the code is open. The listener asked for it on 2026-12-29. It is not a roadmap milestone.

## What Changes

- The README, the website, the concept and the agent instructions no longer say "open source", and the MPL-2.0 license file goes. Copies that people already have stay under MPL-2.0.
- The tagline becomes "Guilt-free and private.", as on www.oribi.sh/casterr.
- The website's footer links to the privacy and support pages on www.oribi.sh/casterr, and no longer to the repository or the license. The README sends bugs and ideas to `casterr-support`.
- Settings gets a Credits page with the license notice of FeedKit, the library that reads feeds. Its MIT license asks for the notice in every copy, and the app has none today.
- The teaser spec says "Just podcasts.", which the teaser has shown since 2026-12-24.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `website`: Hosting and Page content no longer name a public repository, open source or the license.
- `settings`: a new Credits page.
- `teaser`: the last words of the Promises scenario in Storyboard.

## Impact

`README.md`, `docs/index.html`, `podcast_app_concept.md`, `AGENTS.md`, `CONTRIBUTING.md`, `LICENSE`, `Casterr/Screens/CreditsView.swift` and `SettingsView.swift`. The Credits page ships in 1.6 with a changelog line. The App Store description still says "open source" until the next release changes it.
