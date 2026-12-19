# settings Specification

## Purpose
The one place for global defaults; everything per show stays in context.

## Requirements

### Requirement: Global defaults
The system SHALL have a Settings screen, opened from a gear on the Queue, with the global defaults: how long unplayed episodes wait in the Inbox (1d, 3d, 7d, 14d, 30d, Never), how many Queue episodes stay downloaded (Off, 1, 3, 5, 10), the default speed, and whether voice boost is on. It SHALL also hold Clear Cache. Each default SHALL say how it relates to per-show settings. A link from elsewhere MUST be able to open Settings at a section, briefly highlighted.

#### Scenario: Open from the Inbox
- **WHEN** the listener taps the expiry line in the Inbox
- **THEN** Settings opens with the Inbox section highlighted

#### Scenario: Turn downloads off
- **WHEN** the listener sets Keep downloaded to Off
- **THEN** downloaded files are deleted and no download starts

#### Scenario: Turn voice boost on
- **WHEN** the listener turns on Voice boost in the Playback section, under Default speed
- **THEN** the playing episode gets the boost right away if its show has no choice of its own, and the footer says a show can have its own from Now Playing

### Requirement: Clear cache
Settings SHALL have a Storage section with Clear Cache, showing how much space the saved show art and popular lists take. Tapping it MUST delete them, so they download again when needed, and MUST confirm with a checkmark and "Cleared" for a moment. The art of followed shows, downloaded episodes, bookmarks, and shared files MUST stay, and the size shown MUST NOT count them. The section MUST also show the space downloaded episodes take, with no action.

#### Scenario: Clear the cache
- **WHEN** the listener taps Clear Cache
- **THEN** the button shows a checkmark and "Cleared", the size shown drops within a few seconds, downloaded episodes stay, and the art of shows the listener doesn't follow downloads again the next time it appears

#### Scenario: Followed shows' art stays
- **WHEN** the listener taps Clear Cache, then opens the Shows tab in flight mode
- **THEN** every followed show's art appears

#### Scenario: Downloads size
- **WHEN** three Queue episodes of about 70 MB each are downloaded and the listener opens Settings
- **THEN** Storage shows "Downloaded episodes" with about 210 MB, and no button to delete them

### Requirement: Download size
Under the Keep downloaded picker, Settings SHALL say how much space the current choice takes: "About 210 MB for the top 3." It MUST add up the sizes the feeds list for that many top Queue episodes, downloaded or not, and estimate an episode at 128 kbps from its length when its feed gives no plausible size. Shared files MUST NOT count. Off, or nothing to count, MUST show no line.

#### Scenario: Pick a choice
- **WHEN** the Queue starts with three episodes of 70 MB each and the listener picks 3
- **THEN** the line reads "About 210 MB for the top 3"

#### Scenario: Tap another choice
- **WHEN** the listener taps 10 with only five episodes in the Queue
- **THEN** the line adds up those five and still says "for the top 10"

#### Scenario: No size in the feed
- **WHEN** an episode's feed lists no file size and the episode is 60 minutes long
- **THEN** it counts as about 58 MB

#### Scenario: Off
- **WHEN** the listener picks Off
- **THEN** no size line shows

### Requirement: Headphone and car buttons setting
Settings SHALL have a "Headphone and car buttons" section right after Playback, with two pickers, Double press and Triple press. Each MUST offer Skip forward 30, Skip back 15, and Bookmark. The defaults MUST be Bookmark for double press and Skip back 15 for triple press. The footer MUST say what each press does now, joined into one sentence when both match, and that other headphones and cars do the same with their next and previous buttons.

#### Scenario: Defaults
- **WHEN** the listener opens Settings for the first time
- **THEN** Double press shows Bookmark, Triple press shows Skip back 15, and the footer reads "Double press bookmarks, with a chime. Triple press skips back 15. Other headphones and cars do the same with their next and previous buttons."

#### Scenario: Change a press
- **WHEN** the listener sets Triple press to Skip forward 30
- **THEN** the footer says "Triple press skips forward 30" and the next triple press skips forward

#### Scenario: Both the same
- **WHEN** the listener sets both presses to Skip forward 30
- **THEN** the footer starts with "Double and triple press skip forward 30."

#### Scenario: Another device
- **WHEN** the listener changes Double press on one iPhone signed in to the same iCloud account as another
- **THEN** the other iPhone uses the new choice after it syncs

### Requirement: Report a Bug page
Settings SHALL have a "Report a Bug" row in About that opens the Report a Bug page. The page MUST lead with "Nothing personal in it" and "No show names, episode titles, feed addresses or anything that identifies you.", then list what the report holds under "Only this": Versions and iPhone model, Your settings and counts, Recent errors and freezes.

#### Scenario: Open the page
- **WHEN** the listener taps Report a Bug in Settings
- **THEN** the page opens with "Nothing personal in it" first, then the "Only this" list, See and Share Report, and Open a Bug on GitHub

### Requirement: Share the bug report
See and Share Report SHALL open the report in the iOS preview, from which the listener can share it. Casterr MUST NOT send the report anywhere by itself.

#### Scenario: See the report before sharing
- **WHEN** the listener taps See and Share Report
- **THEN** the report opens in the preview, and its Share button offers Save to Files and other apps

### Requirement: Open a bug on GitHub
Open a Bug on GitHub SHALL open the repository's bug form in the browser, with the Casterr version, the iOS version and the iPhone model filled in. The footer under the buttons MUST say "Attach the report to the bug."

#### Scenario: Open the bug form
- **WHEN** the listener taps Open a Bug on GitHub
- **THEN** the bug form opens in the browser with the versions field filled in

### Requirement: What the bug report holds
The bug report SHALL hold only: the Casterr version and build, the iOS version, the iPhone model, the values of the settings on the Settings page, counts of followed shows, starred shows, Queue, Inbox, bookmarks and downloads, the number of shows whose last refresh failed for each kind of error, the number of follows that failed in the last 30 days for each kind of error and error code, and the freeze and crash reports from iOS.

#### Scenario: Errors by kind
- **WHEN** 2 shows failed their last refresh because the feed couldn't be reached
- **THEN** the report lists "Couldn't reach the feed: 2" and nothing about which shows

#### Scenario: Failed follows
- **WHEN** a follow failed yesterday because iOS refused a plain http address
- **THEN** the report lists "Couldn't reach the feed (-1022): 1" under failed follows, and nothing about which show

#### Scenario: Old failed follows
- **WHEN** the only failed follow was 31 days ago
- **THEN** the report lists no failed follows

### Requirement: Nothing personal in the bug report
The bug report MUST NOT hold show names, episode titles, feed or audio addresses, bookmark notes, shared file names, the listener's region, or any account or device identifier. An error MUST appear by its kind only, never with its message.

#### Scenario: Nothing personal in the report
- **WHEN** the listener follows Planet Money, has a bookmark with a note, and makes a report
- **THEN** the report doesn't contain "Planet Money", the feed address, the episode titles, or the note

### Requirement: Freeze and crash reports
Casterr SHALL keep the freeze and crash reports that iOS hands it, for 30 days, on the device. A kept report MUST hold only its kind, its time, its duration or exception type, the versions, and its call stacks as code addresses.

#### Scenario: A freeze from the last launch
- **WHEN** Casterr froze, and iOS handed its freeze report to Casterr on the next launch
- **THEN** the next bug report lists that freeze with its time, duration and call stacks

#### Scenario: Old freeze reports
- **WHEN** a freeze report is older than 30 days
- **THEN** Casterr deletes it and the bug report no longer lists it

### Requirement: Easy Resume setting
Settings SHALL have an Easy Resume switch in the Playback section, after Voice boost, on by default. The footer MUST say that after a pause Casterr goes back a few words, to a pause between them, and that with Easy Resume on it goes back further the longer the listener was away. The switch MUST sync through iCloud like the other settings.

#### Scenario: Default
- **WHEN** the listener opens Settings for the first time
- **THEN** Easy Resume is on

#### Scenario: Turn it off
- **WHEN** the listener turns Easy Resume off, pauses, and plays again 10 hours later
- **THEN** playback resumes 2 to 6 s back

#### Scenario: Another device
- **WHEN** the listener turns Easy Resume off on one iPhone signed in to the same iCloud account as another
- **THEN** the other iPhone has it off after it syncs

#### Scenario: In the bug report
- **WHEN** the listener shares a bug report
- **THEN** it lists whether Easy Resume is on with the other settings

### Requirement: Notifications switch
Settings SHALL have a Notifications section with a switch, "New episodes from starred shows", off until the listener turns it on here or taps Notify Me. Turning it on MUST ask iOS for permission if iOS hasn't asked yet. When iOS permission is off, the switch MUST show off, and its footer MUST say so with a link to Casterr's page in iOS Settings. The switch MUST stay on this device and not sync.

#### Scenario: Default
- **WHEN** the listener opens Settings and has never tapped Notify Me
- **THEN** New episodes from starred shows is off

#### Scenario: Turn it on
- **WHEN** the listener turns the switch on and iOS hasn't asked before
- **THEN** iOS asks for permission, and the switch stays on if the listener allows it

#### Scenario: iOS permission off
- **WHEN** the listener denied permission in iOS and opens Settings
- **THEN** the switch is off and its footer says notifications are off in iOS Settings, with a link there

#### Scenario: Turn it off
- **WHEN** the listener turns the switch off
- **THEN** Casterr posts no more notifications, and iOS permission stays as it was

#### Scenario: Another device
- **WHEN** the listener turns the switch on on one iPhone signed in to the same iCloud account as another
- **THEN** the other iPhone's switch doesn't change

#### Scenario: In the bug report
- **WHEN** the listener shares a bug report
- **THEN** it lists whether the switch is on and whether iOS allows notifications, with the other settings
