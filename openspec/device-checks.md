# Device checks

Checks that need a real iPhone. They came from changes that are otherwise done and archived. Tick each one here after running it on a phone.


## M1 · Player core

- [ ] 5.3 Handle interruptions and route changes (pause during a call, resume when the system says to, pause when headphones disconnect), and verify on a device against the background-audio spec scenarios
- [ ] 5.4 Integrate system controls with the Now Playing framework (`MediaSession`): metadata, play, pause, skip 30 seconds forward and 15 back, seek. Verify the lock screen, Control Center, and headphone scenarios on a device. Switch to the MediaPlayer APIs only if a scenario is blocked, and record why in design.md
- [ ] 6.3 Build the OPML import flow (file picker, then a report sheet listing failed feeds and reasons), and verify by hand with the fixture OPML files
- [ ] 7.1 On a real device, import a real OPML export with 20+ shows, queue 5 episodes, listen with the phone locked, take a call, force-quit, and reopen. Verify that every M1 spec scenario holds, and list any failures as new tasks

## M3 · Downloads and refresh

- [ ] 3.2 Device check (needs the listener's phone): a download completes after leaving the app, a downloaded episode plays in airplane mode, a played or removed episode loses its file (the icon moves to the next episode), a cellular-only phone starts no download, and a background refresh triggered from the debugger logs "Background refresh started" and queues and downloads a new Auto-queue episode

## M8 · CloudKit sync

- [ ] 3.1 Phone check (needs the listener's setup): subscribe on a set-up phone and see the record in the CloudKit dashboard; queue an episode in the dashboard or on a second device and see it after reopening the app; reinstall and see the data return

## From the redesign

- [ ] Dizzy Cassy on a failing feed, and the end-of-Queue offer after the last episode finishes (not reachable in the UI tests).
- [ ] The exported OPML file arrives in Files or another app through the share sheet.

## Now Playing and Bookmarks

- [ ] A 15-minute sleep timer counts down on the moon button with the phone locked and unlocked, and playback pauses when it reaches 0:00.
- [ ] Export All and an episode's export arrive in Files or a notes app as Markdown files through the share sheet.

## Easy Resume

- [ ] With headphones, pause a talk show mid-sentence about 10 times (Pause button, headphones, lock screen, and once with a phone call) and resume each time. Playback restarts at a pause between phrases, not inside a word, a few seconds back. Do it once on a downloaded episode and once on a streamed one, and once at 1.5x.
- [ ] At 2x, pause mid-sentence and resume a few times: Easy Resume still restarts between phrases. Then drag the speed slider from 1.0x to 2.0x and back while playing: the elapsed time keeps moving and never freezes.
- [ ] Pause a few times during a silence between phrases, once a few seconds into a long silence, and once right after moving the slider and unplugging the headphones. Each resume goes back to an earlier gap (or stays put after the slider move), and never lands later than the pause. Do it on a streamed MP3 (for example Planet Money), on a downloaded one, and at 2x.
- [ ] With Easy Resume on: a quick pause goes back a few words; a pause of a few hours goes back further (5 to 12 s); a downloaded episode paused overnight with the app closed goes back 8 to 20 s.
- [ ] A streamed episode paused for a few hours with the app left open goes back 5 to 12 s. After a relaunch, a streamed episode resumes where you paused. The `easy-resume` log lines say where each long-break resume found its audio.
- [ ] With Easy Resume off, the same overnight pause goes back only a few words, and no toast shows.
- [ ] The first long-break resume from Now Playing shows Cassy's toast once, and tapping it opens Settings at Playback, highlighted. Do it again from the mini player on a fresh install. A resume from the lock screen shows nothing and doesn't use it up.

## Voice boost

- [ ] With headphones, play a show with a quiet guest or caller (for example וויקלי סינק) and switch voice boost on and off from Now Playing while it plays: the quiet voice gets close to the loud one, the switch is immediate, and nothing distorts. Do it once streamed and once downloaded. With boost on, change speed from 1x to 2x and back: the elapsed time keeps moving. Pause and resume with boost on: Easy Resume still restarts between phrases.

## Chapters

- [ ] Play an ATP or Connected episode (chapters in the file), streamed and downloaded: the pill shows the chapter and fills as it plays, the list marks played chapters and shows the time left in the playing one, a tap jumps there, and a chapter with its own picture shows it in place of the show art. Then play a וויקלי סינק episode (chapters from the show notes): the Hebrew titles line up on the right and jumping works.

## Sharing to Casterr

- [ ] Needs an Apple account signed in to Xcode first (App Groups need an explicit App ID). Share an MP3 from Files, a voice note from WhatsApp and one from Telegram, and an Apple Podcasts episode link from Messages: each shows the "Up next in your Queue" card with the right title and lands right after Now Playing. Share once while Casterr plays in the background: it arrives within a few seconds without interrupting. Delete a shared file on the Shared with Casterr page. On a second device, the shared file doesn't appear, and its bookmark shows with play disabled.

## Sharing from Casterr

- [ ] After the sharing fix: share an episode and a clip to Messages and to WhatsApp. The text is just "Episode – Show". The pod.link link opens that episode and lets you pick an app; try a brand-new episode and an older one, and note if a new one takes a while to appear. The clip's art looks sharp in both apps.
- [ ] Share a clip to WhatsApp: the video plays inline with the art and the badge, and check whether the caption with the link arrives. Make one clip of a streamed episode and one of a downloaded one, and listen that each starts and ends between words and matches what you heard (try an ad-inserting show such as Planet Money). Share Episode to Messages and check its preview, and Share Show. Check the loudness bars make pauses easy to see on a calm show, and tune `LoudnessBars.range` if not.

## Episode rows

- [ ] In the Queue, the Inbox and a show page, tap rows quickly one after another: the action line opens under each, moves smoothly, the buttons spring in, and nothing jumps. With Reduce Motion on, the buttons appear without the bounce. With VoiceOver, a row reads its status words and "Shows actions", and every button in the line is reachable. Share from a line opens the share sheet with the show's art.

## Stars

- [ ] Star and unstar shows from Find Shows and a show page, then change a starred show's New episodes setting: it stays starred and stays at the top of the Shows tab under Starred. With VoiceOver, an episode of a starred show in the Queue starts with "Starred".

## Refresh progress

- [ ] With all your shows, open the app from closed and pull to refresh on the Queue: the thin line under the title fills in steps as shows are checked, fills to the end, and fades out, and the list never moves. With VoiceOver, the line reads "Checking for new episodes" with a percentage.

## Download progress

- [ ] Open the app on cellular with Keep downloaded at 3 and new episodes at the top of the Queue: those rows say "Waiting for Wi-Fi". Join Wi-Fi: they change to "Downloading N%", the number rises, and then they say "Downloaded". The same words show for those episodes in the Inbox and on their show pages.

## Restoring the paused episode

- [ ] Play an episode for a minute, force quit Casterr, and reopen it: the mini player shows that episode paused (with no bookmark button), tapping it opens Now Playing at the same spot, and play resumes there without jumping back. Queue a brand-new episode at the top instead: the bar says "Up next · from your Queue" and opens the Queue.

## Waveforms

- [ ] Play a talk show with Now Playing open: the big pause button's bars fill with tangerine and move with the mini player's. With Reduce Motion on, both are plain pause icons. Share a 30-second clip to Messages and WhatsApp: the waveform along the bottom fills tangerine in time with the audio, and making the clip takes no more than a few seconds longer than before.

## Download on cellular

- [ ] On cellular, play an Inbox episode that isn't downloaded: its Queue row reads "Playing" with no "Waiting for Wi-Fi", and its line offers Download.
- [ ] On cellular, tap Download on the second Queue row: Cassy says "Downloading on cellular" with the size, only that row says "Downloading" with a rising percent, the third keeps "Waiting for Wi-Fi", and the file finishes.
- [ ] On Wi-Fi, and in Airplane Mode, no line offers Download.

## Download size

- [ ] In Settings, Keep downloaded shows "About … MB for the top 3." Tap 1, 5 and 10: the line follows, and for the current choice it's close to "Downloaded episodes" in Storage once the downloads finish.

## What's New

- [ ] Install a TestFlight build with a higher version over an older one: about a second after launch Cassy says "I learned some new tricks." and See opens What's New with only the new versions. Relaunch: no toast.
- [ ] Settings ends with About, "Version …" and the build number as the TestFlight build number; tapping it lists every version.

## Headphone and car buttons

- [ ] With AirPods in and an episode playing, double press: a chime plays over the episode, playback continues, and the bookmark is in Bookmarks. Triple press: playback goes back 15. Repeat with silent mode on: the chime still plays.
- [ ] While an episode plays, the lock screen and Dynamic Island show the 15 and 30 buttons, not next and previous track.
- [ ] In Settings, set Triple press to Skip forward 30: the next triple press skips forward. On a second iPhone on the same iCloud account, the choice arrives after a sync.
- [ ] In the car: the steering wheel's next and previous buttons follow the two choices, and the CarPlay Dashboard still shows 15 and 30.

## Show page while loading

- [ ] On cellular, open a show from Find Shows that you don't follow: its name, host and art show at once, the description and four episode rows shimmer, and then they fill in without the Follow button or the Episodes heading moving. The art doesn't flash or reload. Repeat in dark mode and with Reduce Motion on (the placeholders stay still).

## Long episode lists

- [ ] Open a show you follow with a long history (The Joe Rogan Experience has about 2,800 episodes): the page opens without a pause, scrolling is smooth, and the list ends after 30 episodes with "Show older episodes". Tap it: 30 more appear below without the list jumping. Open Played on a show with many played episodes: it works the same, and its count still counts all of them.

## Instant controls

- [ ] On a show page, open the new episodes settings and tap each tile, "Use my default", and a day: each lights up the moment you tap, on a show with a long history too.
- [ ] Follow a big show from Find Shows and from its page: the button says Following at once, and the episodes arrive a few seconds later. In Airplane Mode, Follow goes back to Follow. Star and Unstar flip at once in both places.
- [ ] In Settings, tap a new value for Remove unplayed episodes after, Keep downloaded, and Default speed: each shows at once.

## Follow and Star spin

- [ ] In Find Shows, tap the star on a show you don't follow: the star turns as it fills and the + turns into the check. Tap the + on another show: only the check turns in. Unstar and Unfollow swap without spinning.
- [ ] On a show page, tap Follow, then Star: each icon spins in. Tap Starred: no spin. Go back and open the page again: Following and Starred show without spinning.
- [ ] With Reduce Motion on (Settings > Accessibility > Motion), Follow and Star change without spinning.
- [ ] In light and dark mode, Following looks the same as before: a pale tangerine capsule with tangerine text.
- [ ] Tap Following: the Unfollow question opens pointing at the button.

## Tappable polish

- [ ] Open a show with a long description: two lines, then Show more. Tap anywhere on the text: it opens, with Show less. Tap again: it folds.
- [ ] Open a show whose description fits in two lines: no Show more, and tapping it does nothing.
- [ ] On Find Shows with the phone's region outside the United States, the country in "Popular now" is tangerine, like the chevron.
- [ ] In Settings, "What's New" in the About row is tangerine. In light and dark mode, all three are easy to read.

## Show page controls

- [ ] On a show you don't follow, tap Follow: the New episodes rows appear at once and fade in while the episodes slide down, with no jump, and the button fades to a grey Following as the plus spins into the check. Unfollow: the rows fade out and the episodes slide up. Pick a new choice in each menu: the value cross-fades. With Reduce Motion on, nothing slides or spins.
- [ ] Follow, Following and the round Star look right in light and dark mode, and the filled star is tangerine.

## Inbox card

- [x] (2026-12-02) With three or more episodes in the Inbox, drag the card sideways: it follows the finger and tilts, and Queue or Remove fades in. Let go halfway: it springs back. Drag past a third of the width: a light tap of feedback, then let go and it flies off, the next episode takes the card, and the rows slide up without a stutter.
- [x] (2026-12-02) Start a drag up or down on the card: the Inbox scrolls, and the card doesn't move.
- [x] (2026-12-02) With Reduce Motion on, the card doesn't tilt and fades out when it acts.
- [x] (2026-12-02) With VoiceOver on, the card reads like a row and its actions include Add to Queue and Remove.
- [x] (2026-12-02) The card looks right in light and dark mode.

## Tab taps

- [x] (2026-12-02) On the Shows tab, pull to refresh, then tap Cassy's message. The Inbox opens in the Queue tab.

## Long-press menus

- [x] (2026-12-02) Press and hold a Queue row, then drag it to a new place: it moves. If it doesn't, or the menu gets in the way of the drag, turn the menu off for Queue rows (`menu: false` in `QueueView`) in a 0.9.1.
- [x] (2026-12-02) Press and hold the Inbox card, an Inbox row and a Shows tile: each menu opens, and the card doesn't fly off. Share from one menu: the share sheet opens.

## Report a Bug

- [x] (2026-12-02) Run Casterr from Xcode on the iPhone and choose Debug > Simulate MetricKit Payloads. Open Settings > Report a Bug > See and Share Report: the report lists a freeze or crash with versions, a duration or exception type, and code addresses, and nothing with your region, show names or addresses. The model line says your iPhone (for example iPhone18,1).
- [ ] Share the report to Files, then tap Open a Bug on GitHub: Safari opens the bug form with the versions filled in, and the file drags into "Report from Casterr".

## AirPlay

- [x] (2026-12-02) Play an episode and open Now Playing. Tap the AirPlay button in the top left: Apple's list of audio devices opens. Pick a speaker or other headphones: the episode plays there, and the icon turns tangerine.
- [x] (2026-12-02) Pick the iPhone again: the episode plays on, and the icon is white again.

## Kept show art

- [x] (2026-12-02) Open the app online and let the refresh finish. Open Settings and tap Clear Cache, then turn on flight mode, quit Casterr and open it again: every followed show's art shows in the Shows grid, in Queue and Inbox rows, and in Now Playing.

## Smart bookmarks

- [x] (2026-12-03) Bookmark a downloaded English episode from Now Playing and leave the note empty: within a few seconds Bookmarks shows a one-sentence note that matches what was said. Do the same on a streamed English episode that isn't downloaded.
- [x] (2026-12-03) With the phone locked and on battery, bookmark with an AirPods double press: the bookmark has a note when you open Bookmarks. Then bookmark 5 times in a row, a minute apart, while locked: each gets a note, or note which keep only a transcript.
- [x] (2026-12-03) Tap Add Note on the toast and start typing before the note arrives: your text stays when you tap Done. Tap into a written note and tap Done without typing: the note stays.
- [x] (2026-12-03) Bookmark a Hebrew episode (for example וויקלי סינק): no note and no chevron.
- [x] (2026-12-03) The chevron shows and hides the transcript under the note, in light and dark mode, and VoiceOver reads it as Show transcript or Hide transcript.
- [x] (2026-12-03) Export the episode: each bookmark is a heading with its time and note, and the transcript is under it.

## Launch fixes

- [ ] Run a build from Xcode on the iPhone, follow a show, and open the [CloudKit console](https://icloud.developer.apple.com/dashboard): the `iCloud.sh.oribi.Casterr` container's Development private database has a subscription record. Then choose Deploy Schema Changes and deploy to Production. App Store and TestFlight builds can't save to iCloud until this is done.
- [ ] On two iPhones signed in to the same iCloud account, install a TestFlight build. Follow a show and queue an episode on one, then open Casterr on the other: the show and the episode are there.
- [ ] Quit Casterr. Online, share an Apple Podcasts episode link to Casterr: the card says "Up next in your Queue". Turn on flight mode and open Casterr: nothing is queued yet. Turn flight mode off, go to the Home Screen and open Casterr again: the episode plays next.
- [ ] Open Casterr's Settings: the iCloud Sync row reads On. In the iOS Settings app, tap your name, then iCloud, and turn Casterr off. Back in Casterr's Settings, the row reads Off, and a show you follow now doesn't appear on your other iPhone. Turn Casterr back on: the row reads On.
- [ ] Play a followed show's episode, then turn on flight mode, quit Casterr and open it again: the lock screen shows the show's art.

## Starred-show notifications

- [ ] Run a Debug build from Xcode on the iPhone. Star a show, tap Notify Me and allow notifications. Wait for a new episode of that show, or follow a show that publishes often. Go to the Home Screen, pause in the debugger and run `e -l objc -- (void)[[BGTaskScheduler sharedScheduler] _simulateLaunchForTaskWithIdentifier:@"casterr.refresh"]`, then continue: a notification "New from" the show arrives with the episode title, and a tap opens the show's page.

## Easy Resume after a short pause

- [ ] On the iPhone, pause mid-word, wait 1 minute and play: playback starts at the pause between words before the cut word, and no word starts cut. Pause for 10 minutes and play: a few words play again.
- [ ] 1.5 update: after the update from 1.4, the shows, the Queue, the Inbox and the place in each episode are as before. A few minutes later, Share on a public show's episode has a link.
- [ ] 1.5 sharing: share an episode of a public show to Messages; the link is `pod.link/<number>/episode/…` and opens the episode. Share that link from Messages to Casterr; the card shows the title and the episode is next in the Queue. Share an episode of a private or paid feed; it goes out as text with no link.
- [ ] 1.5 sharing: in Shared with Casterr, Share File on a file sends the audio under its title. Share as Video on a file of about 20 minutes: time it, check the progress line and Cancel, leave Casterr while it works and check Try Again, then send the video to Messages and to WhatsApp and check that it plays there with the badge and the waveform. Try a WhatsApp voice note too.
- [ ] 1.5 video size: share a one-minute clip and a file of about 20 minutes as videos from the iPhone. The clip is about 5 MB or less, the file about 30 MB, the wave moves smoothly and the art is sharp. On the simulator the encoder gave twice the bit rate that was set, so only the iPhone shows the real size.

## 1.5.1 fixes

- [ ] Play an episode, take a phone call and hang up: the episode plays again. Pause an episode, take a call and hang up: it stays paused.
- [ ] Sign a second iPhone or iPad in to the same iCloud account and install Casterr there: after it has refreshed twice, the Inbox on both devices holds no episode that was already played.
- [ ] Turn on flight mode and open a show from Find Shows that isn't on the phone: the page says "You're offline. Connect and try again." and nothing shimmers. Turn flight mode off and pull down: the episodes load.
- [x] (2026-12-31) Open Now Playing, go to the Home Screen for a while and come back when new episodes are due: tap Cassy's refresh message inside Now Playing, and the Inbox opens.
- [x] (2026-12-31) Share two audio files to Casterr one right after the other while it is open: both are in the Queue within a few seconds.

## Episode links in shared text

- [ ] In WhatsApp, share a message with a Podlink episode link to Casterr: Casterr is in the share sheet, the card says "Up next in your Queue" with the title, and the episode is next in the Queue. Share a message with no link: the card says what Casterr takes.
