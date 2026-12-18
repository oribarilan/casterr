# subscriptions Specification

## Purpose
Lets the listener follow podcast shows from their public RSS feeds, keeps each show's episodes current, and gives every show and episode a stable identity that survives re-fetching.

## Requirements

### Requirement: Subscribe by RSS URL
The system SHALL let the listener subscribe to a show by entering its RSS feed URL. The system MUST fetch and parse the feed before it confirms the subscription. A failed follow MUST say why, as Follow error messages says.

#### Scenario: Valid feed URL
- **WHEN** the listener enters the URL of a valid podcast RSS feed
- **THEN** the system subscribes to the show and shows its title, artwork, and episodes

#### Scenario: URL that is not a podcast feed
- **WHEN** the listener enters a URL that does not return a parsable RSS feed with audio enclosures
- **THEN** the system does not subscribe, says "That feed isn't a podcast Casterr can read.", and offers Report a Bug

#### Scenario: Feed unreachable
- **WHEN** the feed URL cannot be fetched because of a network or server error while the phone is online
- **THEN** the system does not subscribe, says "Couldn't reach the show's feed. Try again later.", and offers Report a Bug

#### Scenario: Offline
- **WHEN** the listener follows a show while the phone has no connection
- **THEN** the system does not subscribe, says "You're offline. Connect and try again.", and doesn't offer Report a Bug

#### Scenario: Report a Bug from a failed follow
- **WHEN** a follow in Add Show failed because the feed couldn't be reached and the listener taps Report a Bug
- **THEN** the Report a Bug page opens inside the Add Show sheet, and Back returns to the message

#### Scenario: Already subscribed
- **WHEN** the listener enters a feed URL for a show they already follow
- **THEN** the system does not create a second subscription and opens the existing show

### Requirement: Import subscriptions from OPML
The system SHALL let the listener import an OPML file and subscribe to every feed it lists. One bad feed MUST NOT stop the import of the others.

#### Scenario: OPML with valid feeds
- **WHEN** the listener imports an OPML file that lists 30 valid feeds
- **THEN** the system subscribes to all 30 shows

#### Scenario: OPML with some failing feeds
- **WHEN** an imported OPML file lists feeds where some cannot be fetched or parsed
- **THEN** the system subscribes to the feeds that work and lists the ones that failed with the reason for each

#### Scenario: OPML with feeds already followed
- **WHEN** an imported OPML file lists shows the listener already follows
- **THEN** the system skips them without creating duplicates

#### Scenario: File that is not OPML
- **WHEN** the listener picks a file that is not valid OPML
- **THEN** the system imports nothing and tells the listener that the file is not an OPML file

### Requirement: Unsubscribe
The system SHALL let the listener unsubscribe from a show. Its queued episodes MUST stay in the Queue, unless the listener chooses to remove them when they unfollow. Then every queued episode of that show MUST leave the Queue, except the playing one, which MUST keep playing and stay. Episodes of that show that are in the Inbox MUST move to the archive with the reason "unsubscribed". Bookmarks and listening progress MUST stay.

#### Scenario: Unsubscribe with queued episodes
- **WHEN** the listener unsubscribes from a show that has 2 episodes in the Queue, and doesn't choose to remove them
- **THEN** the show leaves the subscription list and both episodes stay in the Queue in their positions

#### Scenario: Unsubscribe and remove queued episodes
- **WHEN** the listener unsubscribes from a show that has 3 episodes in the Queue and chooses to remove them
- **THEN** the show leaves the subscription list, the 3 episodes leave the Queue, and the other Queue episodes keep their order

#### Scenario: Playing episode stays
- **WHEN** an episode of a show is playing, 2 more of its episodes are queued, and the listener unsubscribes and chooses to remove them
- **THEN** the 2 episodes leave the Queue, and the playing episode keeps playing and stays first in the Queue

#### Scenario: Bookmarks stay
- **WHEN** the listener unsubscribes from a show with a bookmark and chooses to remove its queued episodes
- **THEN** the bookmark stays in Bookmarks

#### Scenario: Unsubscribe with Inbox episodes
- **WHEN** the listener unsubscribes from a show that has 3 episodes in the Inbox
- **THEN** those episodes move to the archive and the Inbox no longer lists them

#### Scenario: Feed stops refreshing
- **WHEN** the listener has unsubscribed from a show
- **THEN** the system no longer fetches that show's feed

### Requirement: Refresh feeds
The system SHALL refresh all subscribed feeds when the app comes to the foreground, when the listener pulls to refresh, and in the background when iOS allows it. A refresh MUST NOT block playback or the user interface, and a feed that fails MUST NOT stop the others.

#### Scenario: New episode published
- **WHEN** a subscribed feed has a new episode and the app comes to the foreground
- **THEN** the new episode appears on the show page

#### Scenario: One feed fails
- **WHEN** one subscribed feed returns an error during a refresh
- **THEN** the other feeds still refresh and the failing show displays when it last refreshed successfully

#### Scenario: Background refresh
- **WHEN** iOS runs a background refresh and an Auto-queue show has a new episode
- **THEN** the episode is added to the Queue and, if it is within the download setting and the phone is on Wi-Fi, its download starts

### Requirement: Stable show identity
The system SHALL identify a show by its normalized feed URL at the time of subscribing. That identity MUST NOT change afterward. When a feed declares a new feed URL, the system MUST keep the same show and the same subscription.

#### Scenario: Feed moves to a new URL
- **WHEN** a subscribed feed declares a new feed URL with `itunes:new-feed-url`
- **THEN** the system fetches the new URL from then on and the subscription and queued episodes are unchanged

#### Scenario: Same feed with a different URL form
- **WHEN** the listener subscribes to a URL that differs from an existing subscription only in scheme, letter case of the host, or a trailing slash
- **THEN** the system treats it as the same show

### Requirement: Stable episode identity
The system SHALL identify an episode within its show by the feed item's GUID, and otherwise by its audio URL. Re-fetching a feed MUST NOT create duplicate episodes or lose the listener's progress or Queue position.

#### Scenario: Publisher edits an episode
- **WHEN** a refreshed feed changes an episode's title or description but keeps its GUID
- **THEN** the system updates the episode in place and keeps its progress and Queue position

#### Scenario: Episode without a GUID
- **WHEN** a feed item has no GUID
- **THEN** the system identifies it by its audio URL

#### Scenario: Feed data wiped
- **WHEN** the cached feed data is deleted and every feed is fetched again
- **THEN** every subscription, Queue position, and progress value still refers to the correct episode

### Requirement: Subscribing places the newest episode
Subscribing SHALL put the show's newest episode through the show's triage level, which starts at Inbox. Older episodes MUST get no place and appear only on the show page.

#### Scenario: Subscribe to a show with a back catalog
- **WHEN** the listener subscribes to a show with 200 published episodes
- **THEN** the newest episode is in the Inbox, the other 199 have no place, and the show page lists all 200, newest first

### Requirement: Export subscriptions as OPML
The system SHALL export every subscription as an OPML 2.0 file with each show's title and current feed address, through the share sheet.

#### Scenario: Export and import elsewhere
- **WHEN** the listener exports their subscriptions and imports the file into Casterr on another device
- **THEN** the other device subscribes to the same shows

### Requirement: Search your shows
Searching on the Shows tab SHALL show only the shows the listener follows that match, in the grid, and no shows from the directory. A followed show MUST match when every word of the search appears in its title or author, ignoring case and accents. With no match, the tab MUST say that none of the listener's shows match, and offer Search Podcasts. While the listener follows no shows, the Shows tab is Find Shows and its search covers the directory.

#### Scenario: Split results
- **WHEN** the listener follows Planet Money and searches "planet"
- **THEN** the grid shows only Planet Money, and no directory shows appear

#### Scenario: Partial words
- **WHEN** the listener searches "pock econ"
- **THEN** a followed show named Pocket Economics matches

#### Scenario: No match
- **WHEN** the listener follows Planet Money and searches "zzz"
- **THEN** the tab says "None of your shows match “zzz”" and shows a Search Podcasts button

### Requirement: Starred shows
The listener SHALL be able to star a followed show as a favorite, separate from where its new episodes go. Starring a show whose new episodes go to the Inbox MUST set them to the Queue; other settings stay. The setting MAY change later and the show stays starred. Unstarring MUST remove only the star. The Shows tab SHALL list starred shows under "Starred", then the rest under "More Shows", both A to Z.

#### Scenario: Star an Inbox show
- **WHEN** the listener stars a followed show whose new episodes go to the Inbox
- **THEN** the show is starred and its new episodes go to the end of the Queue

#### Scenario: Star a Play next show
- **WHEN** the listener stars a show set to Play next
- **THEN** the show is starred and stays set to Play next

#### Scenario: Change the setting of a starred show
- **WHEN** the listener sets a starred show's new episodes to the Inbox
- **THEN** its new episodes go to the Inbox and the show stays starred

#### Scenario: Unstar
- **WHEN** the listener unstars a show set to Queue
- **THEN** the show is no longer starred and stays set to Queue

#### Scenario: Shows tab sections
- **WHEN** the listener follows 9 shows and has starred 3
- **THEN** the Shows tab lists the 3 under "Starred" and the other 6 under "More Shows"

#### Scenario: Nothing starred
- **WHEN** no followed show is starred
- **THEN** the Shows tab shows one grid with no headings

### Requirement: Star on episode rows
An episode of a starred show SHALL show a small gray star at the start of its status line in the Queue and the Inbox. A show page MUST leave it out.

#### Scenario: Starred show in the Queue
- **WHEN** a Queue episode belongs to a starred show
- **THEN** its status line starts with a small gray star

#### Scenario: Starred show's own page
- **WHEN** the listener opens a starred show's page
- **THEN** its episode rows show no star

### Requirement: Long-press menu on Shows tiles
A long press on a show's tile on the Shows tab, also while searching, SHALL open a menu with the tile lifted above it. The menu MUST list Star, or Unstar when the show is starred, then Share Show, then Unfollow last and in red. Star and Unstar MUST work as Star on the show page, and Share Show MUST share the same message as Share Show on the show page. A tap on a tile MUST still open the show's page. The tile for files shared to Casterr MUST NOT have the menu.

#### Scenario: Menu on a tile
- **WHEN** the listener long-presses the Planet Money tile, which isn't starred
- **THEN** a menu opens with Star, Share Show and Unfollow, with Unfollow in red

#### Scenario: Star from the menu
- **WHEN** the listener chooses Star from the Planet Money tile's menu
- **THEN** Planet Money moves under "Starred"

#### Scenario: Unstar from the menu
- **WHEN** the listener long-presses a starred show's tile
- **THEN** the menu's first item is Unstar, and choosing it moves the show under "More Shows"

#### Scenario: Tap still opens the show
- **WHEN** the listener taps the Planet Money tile
- **THEN** Planet Money's page opens

#### Scenario: No menu on shared files
- **WHEN** the listener long-presses the tile for files shared to Casterr
- **THEN** no menu opens

### Requirement: Unfollow from a Shows tile
Unfollow in a Shows tile's menu SHALL ask the same question as the show page, with the same buttons, and MUST unfollow only after the listener confirms. Unfollowing MUST do the same as unfollowing from the show page.

#### Scenario: Unfollow asks first
- **WHEN** the listener chooses Unfollow from the Planet Money tile's menu, and no Planet Money episode is queued
- **THEN** the question "Episodes you queued stay in your Queue." opens, and Planet Money stays followed until the listener confirms

#### Scenario: Unfollow from the menu
- **WHEN** the listener chooses Unfollow from the Planet Money tile's menu and confirms
- **THEN** Planet Money is no longer followed and its tile leaves the Shows tab

#### Scenario: Remove queued episodes from a tile
- **WHEN** 2 Planet Money episodes are queued, and the listener chooses Unfollow from its tile's menu and then "Unfollow and Remove"
- **THEN** Planet Money is no longer followed, its tile leaves the Shows tab, and the 2 episodes leave the Queue

### Requirement: Follow error messages
A failed follow SHALL say "You're offline. Connect and try again." only when the phone has no connection, "Couldn't reach the show's feed. Try again later." for any other network or server error, and "That feed isn't a podcast Casterr can read." when the feed can't be read. Except offline, the message MUST offer Report a Bug, which opens the Report a Bug page in place, inside the sheet the listener is on.

#### Scenario: Offline means no connection
- **WHEN** iOS refuses a feed's address while the phone is online
- **THEN** the message is "Couldn't reach the show's feed. Try again later.", not the offline one

### Requirement: Load http addresses over https
The system SHALL load each `http://` feed, artwork and audio address over https, and MUST never load one over plain http. It MUST keep the addresses as the feed gives them, so show and episode identity, downloads and sync don't change. When the server has no https, the load MUST fail as the feed couldn't be reached.

#### Scenario: A feed with an http address
- **WHEN** the listener follows ציון 3, whose feed address is `http://tziun3.co.il/?feed=podcast`
- **THEN** the system loads the feed from `https://tziun3.co.il/?feed=podcast`, and the show appears with its art and episodes

#### Scenario: Art and audio with http addresses
- **WHEN** an episode's audio address or a show's art address starts with `http://`
- **THEN** the system plays, downloads and shows them from the same address with `https://`

#### Scenario: The same show either way
- **WHEN** the listener follows a show by its `http://` address and later by its `https://` address
- **THEN** the system does not create a second subscription

### Requirement: Import from Apple Podcasts
The Shows tab's + menu SHALL offer "Import from Apple Podcasts", which opens a sheet titled "Bring your shows over": three show tiles passing to Cassy, one big button, and a link under it that offers the other step. The big button MUST be "Get the Shortcut" until the listener has tapped it once or shows have arrived from the shortcut, and "Run the Shortcut" after that. A small line asks the listener to keep the shortcut's name.

#### Scenario: First time
- **WHEN** the listener taps Import from Apple Podcasts for the first time
- **THEN** the sheet's big button is Get the Shortcut, and the link under it says "Already have it? Run the Shortcut"

#### Scenario: Shortcut already added
- **WHEN** the listener tapped Get the Shortcut before, or imported with the shortcut before, and opens the sheet again
- **THEN** the big button is Run the Shortcut, and the link says "Need the shortcut? Get it"

#### Scenario: Shortcut missing
- **WHEN** the big button is Run the Shortcut but the listener never added the shortcut
- **THEN** Shortcuts says it can't find the shortcut, and the sheet's link still offers Get it

### Requirement: Shortcut sends the library
The Casterr shortcut SHALL read every show in the listener's Apple Podcasts library and send each show's name, feed address and Apple ID, and how many shows it read, to Casterr's Import Shows action in one call. It MUST send a show even when its feed address is empty.

#### Scenario: Whole library
- **WHEN** the listener follows 40 shows in Apple Podcasts and runs the shortcut
- **THEN** Casterr opens with 40 shows in the import list

#### Scenario: Show only on Apple Podcasts
- **WHEN** a show in the library has no public feed
- **THEN** it still reaches Casterr, with its name and Apple ID

### Requirement: Import Shows action
Casterr SHALL offer an "Import Shows" action to Shortcuts. It MUST open Casterr on the import list for the shows it received. A show with no feed address MUST get one from Apple's lookup by its Apple ID when Apple has one. Text that isn't a list of shows MUST open nothing and say the shortcut sent something Casterr can't read.

#### Scenario: Missing feed found
- **WHEN** a show arrives with an Apple ID and no feed address, and Apple's lookup has its feed
- **THEN** the list shows it with Follow on

#### Scenario: Unreadable input
- **WHEN** another shortcut passes plain text to Import Shows
- **THEN** Casterr shows no list and says it couldn't read what the shortcut sent

### Requirement: Import list
The import list SHALL look like Find Shows: each show's art, title and author, a star, and a follow button, with Follow already on. The listener MAY unfollow or star any show. Shows the listener already follows MUST sit below the others under "Already Following", and can't be changed there. Shows with no feed MUST sit last under "Only on Apple Podcasts", with a footer that says why, and can't be followed. Either section is hidden when empty.

#### Scenario: List opens
- **WHEN** the shortcut sends 40 shows, 3 already followed and 2 without a feed
- **THEN** 35 shows are listed with Follow on, then the 3 under Already Following and the 2 under Only on Apple Podcasts

#### Scenario: Show with no feed
- **WHEN** a show in the list has no public feed
- **THEN** it sits under Only on Apple Podcasts, whose footer says "These shows have no public feed, so only Apple Podcasts can play them."

#### Scenario: Choices
- **WHEN** the listener unfollows one show and stars another
- **THEN** the first shows Follow off and the second shows a filled star with Follow on

### Requirement: Import button
The import list SHALL end with an Import button that counts the shows to follow, such as "Import 34 Shows". Tapping it MUST follow those shows, star the starred ones, close the list, and open the Shows tab. While the shows follow, Cassy says "Following 34 shows…", then "Your shows are here." One show that fails to follow MUST NOT stop the others; the failures MUST be listed with their reasons, as for an OPML import. Closing the list without Import MUST follow nothing.

#### Scenario: Import
- **WHEN** the listener taps Import 34 Shows
- **THEN** the 34 shows are followed, the starred one is starred, and the Shows tab shows them

#### Scenario: Closed without importing
- **WHEN** the listener closes the import list
- **THEN** no show is followed
