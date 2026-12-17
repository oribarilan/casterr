# look-and-feel Specification

## Purpose
Gives Casterr its Tangerine look and a mascot, Cassy, who explains the automation in her own voice.

## Requirements

### Requirement: Tangerine look
The app SHALL use a tangerine accent in light and dark appearance, heavy rounded large titles, and rounded type for text.

#### Scenario: Dark mode
- **WHEN** the device is in dark mode
- **THEN** the accent is the lighter tangerine and text on it stays readable

### Requirement: Show art
Episode rows in the Queue, Inbox, and show page SHALL show their show's artwork. The Shows tab SHALL show followed shows as a grid of artwork with titles. The show page SHALL open with a large artwork header. The mini player SHALL show the current show's artwork. A show without artwork MUST show a placeholder with its first letter.

#### Scenario: Shows grid
- **WHEN** the listener follows 9 shows
- **THEN** the Shows tab shows 9 artwork tiles with titles, starred shows under their own heading, and failing feeds marked with a warning

#### Scenario: No artwork
- **WHEN** a feed has no artwork
- **THEN** its rows and tile show a tangerine placeholder with the show's first letter

### Requirement: Now Playing tint
Now Playing SHALL use a background color taken from the show's artwork, darkened enough for white text to stay readable. Now Playing SHALL show the standard iOS grab handle at its top, so the listener can see it swipes down to close.

#### Scenario: Tinted background
- **WHEN** an episode with mostly green artwork is playing
- **THEN** Now Playing has a dark green background with white text

#### Scenario: Grab handle
- **WHEN** the listener opens Now Playing
- **THEN** a grab handle shows at the top of the sheet

### Requirement: Idle loops
When Cassy has no job to show, she SHALL play one of eight idle loops (blink, wink, look around, breathe, reel twitch, hum, yawn, peek) at random, 0.7 to 1.2 seconds after appearing and then 0.7 to 1.2 seconds after each loop ends, never the same loop twice in a row, so she moves most of the time. Reduce Motion MUST stop the loops.

#### Scenario: Rule card avatar
- **WHEN** a rule card stays on screen for a minute
- **THEN** Cassy plays many different loops with pauses of at most 1.2 seconds between them

#### Scenario: Welcome screen
- **WHEN** the welcome screen appears
- **THEN** Cassy starts a loop within 1.2 seconds and is moving most of the time she's on screen

### Requirement: Cassy's moods
Cassy SHALL appear as a sticker-style cassette in three functional moods: dozing, cheering, and dizzy. Her animations MUST stay still when Reduce Motion is on. Now Playing MUST NOT show Cassy, so the show's artwork leads there.

#### Scenario: Empty Queue
- **WHEN** the Queue is empty
- **THEN** Cassy dozes above the empty-state message and its Find shows button

#### Scenario: Empty Inbox
- **WHEN** the Inbox holds no episodes and no cards
- **THEN** Cassy cheers above the message "Inbox zero!"

#### Scenario: Failing feed
- **WHEN** a show's last refresh failed
- **THEN** its show page shows Cassy dizzy beside the error and when the feed last worked

### Requirement: Cassy presents rule cards
Rule cards SHALL show Cassy beside a short question with the show name in accent text and the reason underneath. The card MUST offer one accept button. A small ✕ and a swipe left MUST dismiss the card for 30 days. A "…" menu MUST hold "Never ask about this show" and, on the Ignored card, Unfollow.

#### Scenario: Auto-queue card
- **WHEN** the Auto-queue card applies to Tape Hiss
- **THEN** the card asks "Queue new Tape Hiss episodes for you?" with "You play it the day it drops." underneath and a Queue Them button

#### Scenario: Swipe to dismiss
- **WHEN** the listener swipes a card left
- **THEN** the card is gone for 30 days

### Requirement: Playback problems in Cassy's toast
When an episode can't stream offline or its audio fails, Cassy SHALL say so in her toast, on any screen, instead of as text in Now Playing.

#### Scenario: Offline
- **WHEN** the listener plays an episode that isn't downloaded while offline
- **THEN** Cassy's toast says "You're offline, and this one isn't downloaded yet."

### Requirement: Refresh summary
After a refresh started while the app is open that placed or expired episodes, Cassy SHALL show a toast summing up what moved, in her first person. Tapping it MUST open the Inbox. A refresh that moved nothing MUST NOT show a toast.

#### Scenario: Mixed refresh
- **WHEN** a refresh puts 1 episode in the Inbox, queues 1, and expires 2
- **THEN** the toast says "2 new episodes. I queued 1 and removed 2 old ones from your Inbox."

#### Scenario: Quiet refresh
- **WHEN** a refresh finds nothing new and expires nothing
- **THEN** no toast shows

### Requirement: End of the Queue
When the last Queue episode plays to its end, Cassy SHALL offer to check for new episodes. Choosing Check Now MUST refresh. The offer MUST NOT show when the end-of-episode sleep timer stopped playback.

#### Scenario: Queue runs out
- **WHEN** the only Queue episode finishes
- **THEN** Cassy says "That's the lot. Want me to check for new episodes?" with Check Now

### Requirement: Cassy in onboarding and bookmarks
Onboarding SHALL open with Cassy introducing herself and starring. The first star MUST make her cheer. The bookmark toast SHALL show Cassy cheering.

#### Scenario: First star
- **WHEN** the listener stars their first show in onboarding
- **THEN** Cassy cheers and says "Nice pick! I'll queue its new episodes."

### Requirement: One word per idea
All text in the app SHALL use one word per idea: "Remove" when an episode leaves the Inbox or Queue, by the listener or automatically; "Skip" for a show whose new episodes never enter them; "Dismiss" only for Cassy's cards and tips; and "Delete" only for bookmarks and shared files. The word "archive" MUST NOT appear in the app.

#### Scenario: Removing from the Queue
- **WHEN** the listener swipes a Queue episode left
- **THEN** the action says "Remove", not "Delete"

#### Scenario: Automatic removal
- **WHEN** an Inbox episode expires after 7 days
- **THEN** its row reads "Removed after 7 days" and the refresh summary says "removed 1 old one from your Inbox"

#### Scenario: Deleting a shared file
- **WHEN** the listener swipes a file on the Shared with Casterr page
- **THEN** the action says "Delete"

### Requirement: Show art on the device
Show art SHALL be kept on the device once loaded and shown from there, wherever it appears, offline too. A followed show's art MUST still show offline at every size after iOS frees space, once it has loaded or a refresh has run since the follow. Art that downloads MUST shimmer soft grey, still grey with Reduce Motion, then fade in, and art on the device MUST appear with no shimmer. A show with no art, or art that fails to load, MUST show the tangerine square with its first letter.

#### Scenario: Offline grid
- **WHEN** the listener follows shows whose art has loaded, then opens the Shows tab offline
- **THEN** every show's art appears

#### Scenario: Offline after iOS frees space
- **WHEN** the listener follows 7 shows and has only seen their art in Queue rows, iOS then deletes the app's cached files, and the listener opens the Shows tab in flight mode
- **THEN** all 7 shows' art appears in the grid

#### Scenario: Followed without seeing the art
- **WHEN** the listener follows a show from a link without opening its page, a refresh runs, and the listener later opens the Shows tab offline
- **THEN** that show's art appears

#### Scenario: New art in the feed
- **WHEN** a followed show's feed changes its art and a refresh runs
- **THEN** the new art shows, offline too, and the old art is no longer kept

#### Scenario: Unfollowed show
- **WHEN** the listener unfollows a show and a refresh runs
- **THEN** its art is no longer kept outside the cache

#### Scenario: No reload
- **WHEN** the listener scrolls the Shows grid away and back
- **THEN** the art appears at once, with no letter placeholder in between

#### Scenario: First download
- **WHEN** Find Shows lists a show whose art isn't on the device yet
- **THEN** its square shimmers grey until the art arrives, then fades into it

#### Scenario: No art
- **WHEN** a show's feed has no art
- **THEN** its square is tangerine with the show's first letter

### Requirement: Refresh progress on the Queue
While shows refresh, the Queue SHALL show a thin tangerine line under its title that fills as each show is checked, fills to the end when the refresh finishes, and then fades out. The line MUST NOT move the list, and it MUST show whether the refresh came from a pull or from opening the app. VoiceOver SHALL read it as "Checking for new episodes" with how much is done.

#### Scenario: Refresh on opening the app
- **WHEN** the listener opens the app and 2 of 4 shows have been checked
- **THEN** the line under the Queue's title is half filled and the episodes have not moved

#### Scenario: Refresh ends
- **WHEN** the last show has been checked
- **THEN** the line fills to the end and fades out, and Cassy's summary toast shows if anything moved

### Requirement: Pause meter in the mini player
While an episode plays, the mini player's pause icon SHALL keep its shape and fill each bar with tangerine from the bottom as loud as the voice is: the left bar over the last quarter second, the right one a tenth of a second later, against the loudest moment of the last 3 seconds. The fill MUST glide, easing out. With Reduce Motion it MUST be the plain pause icon; paused, the play icon.

#### Scenario: Speaking
- **WHEN** the host speaks a loud sentence
- **THEN** both bars fill most of the way, the right one following the left by a tenth of a second

#### Scenario: Pause between phrases
- **WHEN** the voice stops between phrases
- **THEN** the fill sinks back and the icon looks like the plain pause icon

#### Scenario: Reduce Motion
- **WHEN** Reduce Motion is on and an episode plays
- **THEN** the mini player shows the plain pause icon with no fill

### Requirement: Pause meter in Now Playing
While an episode plays, Now Playing's pause button SHALL keep its white circle and fill its two bars with tangerine exactly as the mini player's pause meter does: the same levels, glide, and lag. With Reduce Motion it MUST be the plain pause icon; paused, the play icon.

#### Scenario: Speaking in Now Playing
- **WHEN** the host speaks a loud sentence with Now Playing open
- **THEN** the big pause button's bars fill most of the way, moving with the mini player's

#### Scenario: Reduce Motion in Now Playing
- **WHEN** Reduce Motion is on
- **THEN** Now Playing shows the plain pause icon

### Requirement: Follow and Star spin
When the listener follows or stars a show, in Find Shows or on the show page, the button's icon SHALL spin into its new state: the star MUST turn as it fills, and the plus MUST turn a quarter turn into the check. Unfollow and Unstar MUST NOT spin. An icon MUST NOT spin when a screen opens or reloads with a show already followed or starred. With Reduce Motion on, the icons MUST change without spinning.

#### Scenario: Star in Find Shows
- **WHEN** the listener taps the star on Planet Money in Find Shows
- **THEN** the star turns as it fills

#### Scenario: Follow on the show page
- **WHEN** the listener taps Follow on Planet Money's page
- **THEN** the plus turns into the check and the button says Following

#### Scenario: Unstar stays quiet
- **WHEN** the listener taps Starred on Planet Money's page
- **THEN** the icon changes to the empty star without spinning

#### Scenario: Opening a followed show
- **WHEN** the listener opens the page of a show they already follow and starred
- **THEN** Following and Starred show without spinning

#### Scenario: Reduce Motion
- **WHEN** Reduce Motion is on and the listener stars a show
- **THEN** the star fills without spinning

### Requirement: Progress line in the mini player
While an episode is loaded and its length is known, the mini player SHALL show a 3 pt tangerine line along its bottom edge, from the left end, as long as the part of the episode already heard. The line MUST follow the bar's rounded ends and MUST NOT have a track behind it. It MUST follow playback, a jump, and a skip, playing or paused. When the length isn't known, the mini player MUST show no line. VoiceOver MUST NOT read the line.

#### Scenario: Partway through
- **WHEN** an episode of 40 minutes is loaded at 16 minutes
- **THEN** the line covers 40% of the mini player's bottom edge from the left

#### Scenario: A jump in Now Playing
- **WHEN** the listener drags Now Playing's slider from 10 to 30 minutes and closes Now Playing
- **THEN** the mini player's line shows 30 minutes in

#### Scenario: Paused
- **WHEN** the listener pauses
- **THEN** the line stays where it is

#### Scenario: Length unknown
- **WHEN** an episode's feed gives no length and the audio hasn't told it yet
- **THEN** the mini player shows no line

### Requirement: Minutes left in the mini player
While an episode is loaded and its length is known, the mini player's second line SHALL read the show's name and the minutes left, rounded up and at least 1, such as "Planet Money · 23 min left". When the length isn't known, it MUST show only the show's name.

#### Scenario: Partway through
- **WHEN** an episode of 40 minutes is loaded at 16 minutes
- **THEN** the second line reads the show's name and "24 min left"

#### Scenario: Last seconds
- **WHEN** 20 seconds of the episode are left
- **THEN** the second line says "1 min left"

#### Scenario: Length unknown
- **WHEN** an episode's feed gives no length and the audio hasn't told it yet
- **THEN** the second line shows only the show's name
