## 1. Find Shows with a first search

- [x] 1.1 `FindShowsView` takes an optional first search and starts its search field with it, so `DiscoverView` searches it at once with the usual pause. The + menu and onboarding pass none and work as today. Checked by the UI test in 2.3.

## 2. The Shows tab's search

- [x] 2.1 `ShowsView` opens Find Shows with a search: the sheet keeps the words it opened with, and Find Shows in the + menu opens it with none. Done returns to the Shows tab with its search and matches as they were.
- [x] 2.2 Under the matching shows, a row "Search podcasts for “<search>”" with the magnifying glass, in the accent color, that opens Find Shows with the search. It shows only while the search has words. When nothing matches, the `ContentUnavailableView` says "None of your shows match “<search>”" with a Search Podcasts button that does the same, in place of "No Results".
- [x] 2.3 `ShowsTests`: the search test checks the row under "planet", that it opens Find Shows with "planet" typed and directory shows in it, that Done keeps the Shows search, and that "zzz" shows the new message and its button opens Find Shows with "zzz". Update the assertion that looks for "No Results". Run the full UI suite.

## 2b. Find Shows loading

- [x] 2.4 `DiscoverView`: while a search has neither results nor a message, shimmering placeholder rows shaped like directory rows show under "Results" in place of the loading Cassy, also before the first load starts. The loading Cassy stays for the top shows. The first search of a Find Shows that opens with words skips the pause for typing. Checked by the UI tests in 2.3 and by the full suite.

## 3. Words and release

- [x] 3.1 `podcast_app_concept.md`: the line on the Shows tab's search says that a row under the matches, or a button when none match, opens Find Shows with the same words.
- [x] 3.2 Easy Resume's 1.1 isn't released yet, so this ships in 1.1: one more line in its `CHANGELOG.md` section: "When you search your shows, you can search all podcasts for the same words in one tap."
- [x] 3.3 Format, lint, the 700-line check, core tests, and the full UI suite. A video of the row, the empty screen and Done for the listener to approve.

## Workflow follow-up

- Archive after the listener approves the result, then run `openspec validate --specs --strict`.
