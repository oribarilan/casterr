## 1. The notes as text

- [x] 1.1 Add `ShowNotesText`, which turns notes into an `AttributedString` with paragraphs and links, and expose it on the episode. Package tests: paragraphs and lists, entities, a link, a bare address, a mail address, a `javascript:` link that stays text, a picture that is dropped, Hebrew, and empty notes

## 2. Now Playing

- [x] 2.1 Move the controls to the bottom in the new order, move AirPlay into the row with the look of the other buttons, and let the art shrink. Change `testAirPlay` to the new place
- [x] 2.2 Make the chapter pill at least 44 points tall and 200 wide, and give every button a tap area of at least 44 by 44. UI test: the frames of the pill and the buttons
- [x] 2.3 Show the release date next to the show name and the first lines of the notes under them, for an episode with both, with one of them, and for a shared file
- [x] 2.3b Show the date as "Today", "Yesterday" or "2 days ago" for the first week, in Now Playing and in every episode row. Package tests: each form, late last night, a week old, and a future date
- [x] 2.4 Open the notes in place of the art, with Close notes above the controls. UI tests: open from the start of the lines and close from the text and from Close notes, the controls don't move, a link exists, and the art comes back when another episode starts

## 3. Finish

- [x] 3.1 Check in the simulator on the smallest and the largest iPhone, with large text, with Reduce Motion, with VoiceOver names, with Hebrew notes, and with the sleep timer counting down. Send the listener screenshots and a video
- [x] 3.2 Update the Player section of `podcast_app_concept.md`, set version 1.6 and add its changelog section
- [x] 3.3 Run the package tests, the full UI tests, the lint and `openspec validate now-playing-notes --strict`
- [x] 3.4 iPhone check: AirPlay opens the device list from the button row and turns tangerine on a speaker, and a link in the notes opens in the browser while the episode plays on
