## Context

`Player.play()` always moves the episode to the top of the Queue, and a paused episode is loaded at launch only from the first Queue item. So the loaded episode is always queued. Today Played (`Library.markPlayed`), Remove (`removeFromQueue`) and Unfollow with removal change only the library, and nothing tells the player. `Player.episodeEnded()` already holds the hand-over: it marks the episode played, clears the episode, stops for an end-of-episode or end-of-chapter sleep timer, then starts `playableQueue().first` or sets `queueRanOutAt`.

## Goals / Non-Goals

**Goals:** the loaded episode and the first Queue item agree after every listener change, with one check in one place.

**Non-Goals:** changes that arrive from iCloud, shared-file Delete, and the end-of-episode flow itself.

## Decisions

- **One check after each change, not a call at each button.** `AppModel.change` runs every listener change. After the work, when the areas include `.episodes` or `.follows`, it calls `player.letGoIfUnqueued()`. The player reads the loaded episode's place. If it is still `.queue`, nothing happens. This covers Played, Remove and Unfollow from the Queue, the show page, the long-press menus and CarPlay without touching each action. The other option, a call after each of the three or four actions, is more code and misses the next action that someone adds. Cost: one small read after each episode change.
- **`letGoIfUnqueued` reuses the end-of-episode hand-over.** It saves progress first, so Remove keeps the listened position. Then, if the episode was playing, it does what `episodeEnded` does after the mark: clear the episode, honor the sleep timer, start the next playable episode or set `queueRanOutAt`. The shared part moves into one private method that both call. If it was paused, it calls `unload`, and `AppModel`'s existing observer on `player.episode` runs `loadUpNext`, which shows "Up next" or loads a started episode paused.
- **The check runs before the revisions are bumped,** so the Queue reloads once with the new first episode and the player already changed.

## Risks / Trade-offs

- A change made while an episode is loading for the first time could read the place before `moveToTop` saves. `play()` saves the move before it starts, so the order holds. The core tests cover play followed by a change.
- An end-of-chapter sleep timer clears too when the listener marks the episode played. That matches what happens at the episode's end.
