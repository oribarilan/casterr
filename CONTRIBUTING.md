# Contributing

Casterr is made by one person in their spare time. Here's how to help in a way that fits.

## Report a bug

[Open a bug report](https://github.com/oribarilan/casterr-support/issues/new?template=bug.yml). Say what you did, what you expected, and what happened instead. Include your iPhone model, your iOS version, and the Casterr version from Settings. The show's name and a screenshot or screen recording help a lot.

## Suggest an idea

[Open an idea](https://github.com/oribarilan/casterr-support/issues/new?template=idea.yml). Start with the problem you have, not only the feature you'd like. Casterr's first rule is simplicity, so the best ideas make the app easier to use or add as little as possible. Some good ideas won't fit, and that's okay.

## Pull requests

Casterr doesn't take pull requests. Writing every line myself keeps the app small and consistent, and keeps review from eating the few hours a week I have for it.

## Build your own copy

You need a Mac with Xcode 27 and [XcodeGen](https://github.com/yonaskolb/XcodeGen). The Xcode project is generated from `project.yml` and isn't checked in.

```sh
brew install xcodegen
xcodegen generate
open Casterr.xcodeproj
```

The simulator needs no setup. To run on your own iPhone, change the bundle IDs and the App Group from `sh.oribi` to your own. They're in `project.yml` and the `.entitlements` files, and also in two places in the code: the `appGroup` constant in `CasterrCore/Sources/CasterrCore/SharedDrop.swift`, and the share extension ID in `Casterr/Screens/ClipEditor.swift`. Then pick your team in Xcode's Signing settings.

Run the core tests (feeds, storage, triage) on your Mac:

```sh
swift test --package-path CasterrCore
```

Run the UI tests on a simulator. They need a network connection, because they follow a real public feed and stream an episode:

```sh
xcodebuild -project Casterr.xcodeproj -scheme Casterr -destination 'platform=iOS Simulator,name=iPhone 18 Pro' test
```

### Code style

The code is formatted and linted with swift-format, which comes with Xcode. Its settings are in `.swift-format`: the defaults, with 4-space indents and 120-character lines.

```sh
swift format -i -r -p .              # format every Swift file in place
swift format lint --strict -r -p .   # list what's left; every finding is an error
```

Warnings are errors in every target, so a build with a warning fails. Fix the warning rather than silencing it.

Keep each Swift file under 700 lines, and give each file and each type one job. When a type grows, split it into extensions in their own files, the way `Library` is split in `CasterrCore/Sources/CasterrCore/Storage/`.

A pre-push hook checks the lint and the 700-line limit before every push. Turn it on once after cloning, and have `git blame` skip the commit that formatted the whole codebase:

```sh
git config core.hooksPath .githooks
git config blame.ignoreRevsFile .git-blame-ignore-revs
```

### iCloud sync

Sync uses the iCloud container `iCloud.sh.oribi.Casterr`. A copy under your own bundle ID needs its own container, which needs a paid Apple Developer account:

1. In `Casterr/Casterr-Device.entitlements` and `Casterr/CarPlay-Simulator.entitlements`, replace `iCloud.sh.oribi.Casterr` with your container. Name it `iCloud.` plus your bundle ID, for example `iCloud.com.yourname.Casterr`, because the iCloud Sync row in Settings reads that default container. Container IDs can't be deleted once created.
2. Run `xcodegen generate` and build to a phone signed in to iCloud, with automatic signing. Xcode creates the container on the first signed build.
3. Check the records in the [CloudKit dashboard](https://icloud.developer.apple.com/dashboard). Before a TestFlight build, deploy the schema from Development to Production there.

## Releasing

Publishing a GitHub Release sends that version to App Review, and it goes live as soon as Apple approves it. The workflow is `.github/workflows/release.yml`.

1. Bump `MARKETING_VERSION` and add its `CHANGELOG.md` section in the same commit, as `AGENTS.md` describes. The changelog lines become the App Store's What's New.
2. Push, then publish a GitHub Release tagged `v` plus the version, for example `v1.1`.
3. The workflow checks the tag against the version, builds and uploads with `scripts/testflight.sh`, waits for Apple to process the build, and submits it with `scripts/submit.py`. Apple's review usually takes a day or two.

The workflow needs this setup once:

- An App Store Connect API key with the Admin role. Cloud signing for the App Store needs it.
- Repository secrets `ASC_KEY_ID`, `ASC_ISSUER_ID` and `ASC_PRIVATE_KEY` (the text of the `.p8` file), and a repository variable `DEVELOPMENT_TEAM`.
- The store listing and App Privacy answers, filled in once in App Store Connect.
- The CloudKit schema, deployed to Production.

To do the same from your Mac, set `ASC_KEY_PATH`, `ASC_KEY_ID` and `ASC_ISSUER_ID`, then run `DEVELOPMENT_TEAM=<team> scripts/testflight.sh --upload` and `scripts/submit.py <version> <build>` with the build number it prints. `scripts/submit.py <version> --check` shows what it would do and changes nothing.

## How the project is laid out

- `Casterr/` is the app, `CasterrShare/` the share extension, and `CasterrUITests/` the UI tests.
- `CasterrCore/` is a Swift package with the logic that doesn't need UIKit, and most of the tests.
- `podcast_app_concept.md` holds the product decisions.
- `openspec/` holds a spec for every behavior and the history of each change.
- `AGENTS.md` lists the rules the code follows, written for coding agents and useful for people too.
- `CHANGELOG.md` is what the app shows in What's New.
- `docs/` is the website, a single page that GitHub Pages serves from main.
- `appstore/screenshots.py` makes the App Store screenshots and the README's GIF from the same HTML twin as the teaser.
- `teaser/` is the teaser video, played by an HTML twin of the app. Run `swift teaser/assets.swift` once, open `teaser/index.html` through a local web server to preview, and run `teaser/export.py` (Playwright for Python and ffmpeg) to render the MP4.
  The music is "Turn This Up a Little Louder!" by Michael Ramir C., from [Mixkit](https://mixkit.co/free-stock-music/turn-this-up-a-little-louder-1048/), under the [Mixkit Stock Music Free License](https://mixkit.co/license/). The assets script downloads it. Don't commit it.
  The website's copy comes from that MP4: `ffmpeg -i teaser/out/casterr-teaser.mp4 -vf "scale=720:1280:flags=lanczos,fps=30" -c:v libx264 -pix_fmt yuv420p -crf 26 -preset slow -c:a aac -b:a 96k -movflags +faststart docs/videos/casterr-teaser.mp4`, and the poster is a frame from the end card in `docs/images/teaser-poster.jpg`.
