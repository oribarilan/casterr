# Tasks

## 1. The shorter story

- [x] 1.1 Rewrite the beats in `teaser/index.html` to the 20-second plan: the left swipe and the second card, the Queue with the queued row sliding in at the bottom, Bookmarks with the whole note, the promises line, and the end card with the wink at 18. Set the captions and the end to 20 s. Make the music play straight through, with only the pop as a cut point, and no clicks. Verify: a contact sheet every 0.5 s shows the story in order, every frame renders the same in any seek order, and the pop, the swipes, the taps, the promise words and the wink land on onsets in the music.
- [x] 1.2 Remove Now Playing, the waveform, the bookmark toast, the typing, the clicks and their CSS and twin content. Verify: no element or style that no beat uses is left, and 1.1's checks still pass.
- [x] 1.3 Place Cassy again for the new beats, with her move into the app on the cheer, and her faces and nods on the new times. Verify: she is on screen and reacts in every beat before the end card, and she doesn't cover a caption or a tap.
- [x] 1.4 Replace the Bookmarks beat with the features in Now Playing (speed, voice boost, chapters, the note, "And more."), and move the promises to 14 and the end card to 18, with the wink at 20. Bring back Now Playing and the toast without the waveform, and add the chapter pill. Place Cassy for the run. Verify: 1.1's checks pass at the new times, and each feature shows with its control on its beat.
- [x] 1.5 Move the camera in close on each feature's control, and put the feature's name in a label next to the control in place of the captions. Verify: the listener picks it over the wide shot with captions.
- [x] 1.6 Slow the teaser to about 44 seconds: more room in the Inbox and the Queue, three seconds for each feature, and slower camera moves. Verify: 1.1's checks pass at the new times.
- [x] 1.7 Make the features before the note about 10% faster and type the note in two seconds. Show each beat's words in a label next to what they name, with the camera close enough to read it, and keep big text only for words about the whole stage. Verify: 1.1's checks pass, and no label covers a tap.

## 2. Ship

- [x] 2.1 Show the listener the full 2D teaser, and tune any section they ask for with keyed variants. Verify: the listener approves it.
- [x] 2.2 Render the full 2D teaser, its web copy and its poster. Verify: a 42-second MP4 with sound, and `docs/videos/casterr-teaser.mp4` at most 3 MB.

## Workflow follow-up

- After this change is archived, finish `add-teaser-3d` on this story.
