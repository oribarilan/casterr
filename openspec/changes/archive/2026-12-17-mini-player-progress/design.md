## Context

The mini player is `MiniPlayer` in `RootView.swift`, shown in the tab view's bottom accessory, which iOS draws as a glass capsule above the tab bar. The player already publishes `position` and `duration` as playback advances. Now Playing's sleep timer works out the minutes left in the episode in its own private `episodeMinutesLeft`, rounded up and at least 1; episode rows and the chapter pill round the same way.

## Goals / Non-Goals

**Goals:** one calculation of the part heard and the minutes left, shared by the mini player and the sleep timer; a line that sits on the capsule's own edge.

**Non-Goals:** smoothing the line between time updates. Over a 30-minute episode the bar's 380 pt width moves about 0.2 pt a second, so steps don't show.

## Decisions

- **The player gives `fractionHeard` and `minutesLeft`.** Both are nil when the duration is unknown. `fractionHeard` is clamped to 0...1. Now Playing's `episodeMinutesLeft` goes away in favor of `player.minutesLeft`. Alternative: compute in the view, as today. Rejected because the two copies would drift, and the core target can test the math without the UI.
- **The line is an overlay on the accessory's content, reaching down to the glass bar's edge.** `MiniPlayer` gets `.overlay(alignment: .bottomLeading)` with a 3 pt tangerine rectangle whose width is the fraction of the bar's width. iOS 27 lays the content out the bar's full width but 5.5 pt above its bottom edge, and clips the content to the bar's capsule. So the overlay reaches down 5.5 pt (`barInset`, measured in a simulator screenshot), and iOS's own clip cuts the line's ends round, as in mockup A1. The overlay is hidden from VoiceOver.
- **The second line is one `Text`:** the show's title, then " · N min left" when known. It keeps `lineLimit(1)`, so a long show title is cut before the minutes would be. Alternative: two `Text`s with the minutes kept whole. Rejected for now as more code. If a long title hides the minutes in testing, keep the minutes and cut the title.

## Risks / Trade-offs

- [The 5.5 pt inset is measured, not given by an API, so a later iOS could change it and leave the line floating or cut thin] → The screenshot in `testMiniPlayerOpensFromAnywhere` ("Mini Player Progress") shows the bar; check it after each iOS update.
- [A long show title hides "min left"] → See the second-line decision. "Accidental Tech Podcast · 37 min left" fits with room to spare in the video.
