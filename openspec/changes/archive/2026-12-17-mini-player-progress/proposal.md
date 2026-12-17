## Why

The mini player shows what's playing but not how far along it is. To see whether there's time to finish an episode before the train stops, you have to open Now Playing. A thin line and the minutes left on the bar answer that at a glance, without opening anything.

This is not a roadmap milestone. It's an improvement from daily use after launch. 1.1 is in App Review, so this ships in 1.2.

The look was chosen from keyed mockups on 2026-12-16 and 2026-12-17: a line on the bar's bottom edge (A1, "As is") over a line under the words (A3), a ring around the pause button (B), and a fill behind the bar (C), together with the minutes left in words (D).

## What Changes

- A 3 pt tangerine line runs along the bottom edge of the mini player, from the left, as long as the part of the episode already heard. It follows the bar's rounded ends, and has no gray track behind it.
- The mini player's second line reads the show and the minutes left, such as "Planet Money · 23 min left", rounded up as on episode rows.
- When the episode's length isn't known yet, the bar shows no line and only the show's name, as today.

Out of scope: the Up Next bar (shown when nothing is loaded, for an episode never started), the smaller mini player that iOS shows when the tab bar shrinks (Casterr doesn't shrink it), seeking from the mini player, and any change to Now Playing.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `look-and-feel`: two new requirements, Progress line in the mini player and Minutes left in the mini player.

## Impact

- `Casterr/Screens/RootView.swift`: `MiniPlayer` draws the line and adds the minutes left to its second line.
- `CasterrCore/Sources/CasterrCore/Player/Player.swift`: the player gives the part heard and the minutes left, so the mini player and Now Playing's sleep timer share one calculation.
- `Casterr/Screens/NowPlayingView.swift`: the sleep timer's "End of episode" uses the player's minutes left in place of its own copy.
- Tests: a core test for the part heard and the minutes left; a UI test that the mini player shows "min left".
- `podcast_app_concept.md`: the mini player line says it shows how far along you are.
- `project.yml` and `CHANGELOG.md`: version 1.2 with one line.
