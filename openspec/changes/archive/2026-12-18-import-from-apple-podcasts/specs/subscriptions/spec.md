## ADDED Requirements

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
