## MODIFIED Requirements

### Requirement: Share to Casterr
Casterr SHALL appear in other apps' share sheets for audio files and web links. A shared audio file, Apple Podcasts episode link or Podlink episode link SHALL go to the top of the Queue like Play next: right after Now Playing, as the Queue's "Play in order" requirement allows, or first in an empty Queue. It MUST arrive when the app next opens or comes to the front, and within a few seconds when the app is running. Of several files, the system SHALL take the first audio file.

#### Scenario: Share while Casterr is closed
- **WHEN** the Queue is empty and the listener shares an MP3 from Files, then opens Casterr
- **THEN** the episode is first in the Queue

#### Scenario: Share while Casterr is playing in the background
- **WHEN** Casterr is playing and the listener shares an M4A from WhatsApp
- **THEN** within a few seconds the shared episode is second in the Queue, right after the playing episode, which keeps playing

#### Scenario: Podlink link from a friend
- **WHEN** a friend sends a Podlink episode link that Casterr made, and the listener shares it from Messages to Casterr
- **THEN** the episode is next in the listener's Queue

### Requirement: Share confirmation
After a share, the extension SHALL show a card with Cassy. When the item was accepted, the card MUST say "Up next in your Queue" with the episode's title when it's known (the file's title tag or file name, or the episode's title from Apple or from its feed) and close by itself after about 1.5 seconds. When it wasn't, the card MUST say why and stay until the listener taps Done.

#### Scenario: Accepted
- **WHEN** the listener shares "Voice memo 12.m4a"
- **THEN** the card shows "Up next in your Queue" and "Voice memo 12", then closes by itself

#### Scenario: Not something Casterr takes
- **WHEN** the listener shares a link to a news article
- **THEN** the card says Casterr takes audio files and podcast episode links, and stays until Done

#### Scenario: Audio Casterr can't play
- **WHEN** the listener shares an audio file Apple's player can't play
- **THEN** the card says Casterr can't play that kind of file, nothing is queued, and the card stays until Done

#### Scenario: Offline link
- **WHEN** the listener shares an Apple Podcasts link with no connection
- **THEN** the card says Casterr couldn't reach Apple Podcasts and stays until Done

#### Scenario: Offline Podlink link
- **WHEN** the listener shares a Podlink episode link with no connection
- **THEN** the card says Casterr couldn't reach the show and stays until Done

### Requirement: Share an episode
The system SHALL let the listener share an episode from Now Playing and from the action line of episode rows in the Queue, the Inbox and show pages. It MUST send "Episode – Show", with no time, and the episode's Podlink link, built from the show's Apple Podcasts ID and the episode's GUID; an episode with no GUID links to the show on Podlink. A show with no known Apple Podcasts ID sends only the text. The share sheet MUST show the show's art.

#### Scenario: Episode with its own page
- **WHEN** the listener shares ATP episode 718 from its row
- **THEN** the message is "718: The Warp Zone – Accidental Tech Podcast" with a `https://pod.link/…/episode/…` link to that episode

#### Scenario: Feed without episode pages
- **WHEN** every episode in a feed links to the same show page, and the listener shares one
- **THEN** the message still carries that episode's own Podlink link

#### Scenario: From Now Playing
- **WHEN** the listener shares from Now Playing at 12:34
- **THEN** the message is "Episode – Show" with no time

#### Scenario: Shared file
- **WHEN** the listener opens the action line of a file on the Shared with Casterr page
- **THEN** Share offers the file itself and Share as Video, and no link

#### Scenario: From the Queue
- **WHEN** the listener taps Share in a Queue row's action line
- **THEN** the share sheet opens with "Episode – Show" and its link

#### Scenario: Episode with no GUID
- **WHEN** the listener shares an episode whose feed item has no GUID
- **THEN** the link is the show's Podlink page

### Requirement: Share a show
The show page SHALL let the listener share the show: its name and its Podlink page, built from its Apple Podcasts ID. A show with no known Apple Podcasts ID sends only its name. The built-in Shared with Casterr show MUST NOT offer it.

#### Scenario: Show with a web page
- **WHEN** the listener shares Planet Money from its page
- **THEN** the message is "Planet Money" with a `https://pod.link/…` link to the show

### Requirement: Share a clip
Share in the clip editor SHALL make a square video of the art Now Playing shows, sharp at full size, with the Casterr badge, the clip's sound wave along the bottom, and the clip's audio, and open the share sheet with the same text and link as Share Episode. The clip MUST come from what the player plays. A streamed episode MUST fetch only the part it needs; when that can't work, the editor MUST say to download it, and offline say so.

#### Scenario: Downloaded episode
- **WHEN** the listener shares a 30-second clip of a downloaded episode
- **THEN** a square video with the show's sharp art, the "Clipped with Casterr" badge, the clip's sound wave, and that audio opens in the share sheet, with "Episode – Show" and the episode's Podlink link

#### Scenario: Streamed episode
- **WHEN** the listener opens the editor while streaming an MP3 episode
- **THEN** Casterr fetches about two minutes of the file, shows the bars, and shares the clip without downloading the episode

#### Scenario: Server can't send part of a file
- **WHEN** the episode is streamed from a server that can't send part of the file
- **THEN** the editor says "Download this episode to make a clip" and offers no Share

#### Scenario: Offline while streaming
- **WHEN** the listener opens the editor for a streamed episode with no connection
- **THEN** the editor says "You're offline. Connect to make a clip of a streamed episode." and offers no Share

#### Scenario: Fetched part starts with a fake frame
- **WHEN** the fetched part of a streamed MP3 starts with bytes that look like a frame of another format
- **THEN** the editor skips to the first real frame, shows the bars, and the clip's times match the episode

## ADDED Requirements

### Requirement: Podlink link forms
The system SHALL take a Podlink episode link (`pod.link/<show>/episode/<episode>`) in each of Podlink's forms: the show as its Apple Podcasts ID or as its feed address in base64, and the episode as its GUID in base64 or as the MD5 of its GUID. The system MUST read the link itself and MUST NOT contact Podlink. A Podlink link with no episode, or one it can't read, MUST count as something Casterr doesn't take.

#### Scenario: Link with an Apple ID
- **WHEN** the listener shares a `pod.link/<Apple ID>/episode/<base64 GUID>` link
- **THEN** Casterr finds the feed through Apple's lookup and that episode plays next

#### Scenario: Show that Apple lists only in the listener's country
- **WHEN** the listener shares a link with the Apple ID of a show that Apple lists in their country and not in the United States
- **THEN** Casterr finds the feed in their country's store and that episode plays next

#### Scenario: Episode as an MD5
- **WHEN** the listener shares a Podlink link whose episode part is the MD5 of the episode's GUID
- **THEN** Casterr finds the episode in the feed and it plays next

#### Scenario: Show link with no episode
- **WHEN** the listener shares `pod.link/<Apple ID>` with no episode part
- **THEN** the card says Casterr takes audio files and podcast episode links, and nothing changes

### Requirement: Shared Podlink links
For a shared Podlink episode link, the system SHALL find the episode in the show's feed and put it next in the Queue without following the show. When a followed show already has an episode with the same GUID, the system MUST use that episode. When the feed has no such episode, nothing MUST change. When the app can't reach the feed after the extension accepted the link, the link MUST wait for the next time the app opens.

#### Scenario: Link that Casterr made
- **WHEN** the listener shares a `pod.link/<base64 feed>/episode/<base64 GUID>` link to a Planet Money episode and doesn't follow Planet Money
- **THEN** that episode plays next and Planet Money stays unfollowed

#### Scenario: Episode of a show you follow
- **WHEN** the listener follows the show and shares a Podlink link to one of its episodes
- **THEN** the episode they already have moves to play next, with no duplicate show or episode

#### Scenario: Episode no longer in the feed
- **WHEN** the link's episode isn't in the show's feed
- **THEN** the Queue doesn't change and the card says Casterr couldn't find that episode

#### Scenario: Offline when the app picks it up
- **WHEN** the extension accepted a Podlink link, and the phone is offline when Casterr next opens
- **THEN** the link stays waiting, and the episode plays next once Casterr opens with a connection

### Requirement: Podlink links to very big feeds
When a Podlink link's feed is too big for the share sheet to read, the system SHALL accept the link without the episode's title and find the episode when the app picks the link up. A link that holds only the MD5 of the GUID MUST count as not found.

#### Scenario: Podlink link to a show with a very big feed
- **WHEN** the listener shares a Podlink link, with the GUID in base64, to a show whose feed is over 8 MB
- **THEN** the card shows "Up next in your Queue" with no title, and the episode plays next once the app has found it in the feed

### Requirement: Shared text never holds a feed address
Share Episode, Share Show and Share Clip MUST NOT send a feed address, an audio address or an address taken from the feed. The system SHALL use a show's Apple Podcasts ID only when Apple's directory lists that show with the same feed address. It MUST find the ID ahead of time, so that Share opens at once, also offline.

#### Scenario: Private feed
- **WHEN** the listener follows a paid show through a personal feed address and shares an episode
- **THEN** the message is "Episode – Show" with no link

#### Scenario: Private feed with a public twin
- **WHEN** Apple lists a show with the same name but a different feed address
- **THEN** the message has no link

#### Scenario: Apple not reached yet
- **WHEN** the listener shares an episode of a show that Casterr hasn't been able to look up
- **THEN** the share sheet opens at once with the text and no link

### Requirement: Share a file
For a file in Shared with Casterr, Now Playing and the action line of its rows SHALL offer Share File, which opens the share sheet with the audio file as it was received, named after the episode's title.

#### Scenario: Send to a friend
- **WHEN** the listener taps Share File on "Interview with Dana"
- **THEN** the share sheet opens with the audio file "Interview with Dana", and a friend can share it to their own Casterr

### Requirement: The sound wave in a video
In a clip's video and in a file's video, the sound wave SHALL move with the audio: the loudness at each moment is a bar, the bar for the moment that plays sits in the middle, the bars already heard are tangerine on its left, and the bars to come are white on its right. The art, the badge and the wave MUST be sharp at 1080 by 1080 pixels.

#### Scenario: Speech with pauses
- **WHEN** the listener plays a shared video of someone talking
- **THEN** the bars move from right to left through the middle, and a pause between words passes as a row of low bars at the moment it is heard

#### Scenario: Start and end
- **WHEN** the video starts or ends
- **THEN** at the start there are bars only to the right of the middle, and at the end only to its left

#### Scenario: One loud moment
- **WHEN** the audio has ordinary speech and one much louder moment
- **THEN** the bars of the ordinary speech are still tall, not a row of dots

### Requirement: A video stays small
A clip's video and a file's video SHALL stay small enough to send in a message, while the wave moves smoothly and the picture stays sharp. The wave MUST move at 30 frames a second in a video of up to 10 minutes.

#### Scenario: One-minute clip
- **WHEN** the listener shares a one-minute clip
- **THEN** the video is about 5 MB or less

#### Scenario: Twenty-minute file
- **WHEN** the listener shares a 20-minute file as a video
- **THEN** the video is about 30 MB

### Requirement: Share as Video
For a file in Shared with Casterr, the same places SHALL offer Share as Video, which makes a square video of the whole file, from start to end at normal speed: Cassy's art, the file's sound wave, and a badge in the top left corner with the app icon and "Shared from Casterr". While it makes the video, the system MUST show progress and a Cancel button. The share sheet then opens with the video and the episode's title.

#### Scenario: Twenty-minute file
- **WHEN** the listener taps Share as Video on a 20-minute file
- **THEN** progress shows, then the share sheet opens with a 20-minute video that has the badge and the whole audio

#### Scenario: Cancel
- **WHEN** the listener taps Cancel while Casterr makes the video
- **THEN** it stops, nothing is shared, and no part of the video stays on the phone

#### Scenario: Casterr leaves the screen
- **WHEN** the listener leaves Casterr before the video is ready and iOS stops the work
- **THEN** Casterr says the video wasn't finished and offers Try Again

#### Scenario: Episode of a show
- **WHEN** the listener opens Share for an episode that came from a show's feed
- **THEN** Share as Video isn't offered
