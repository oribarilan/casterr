## MODIFIED Requirements

### Requirement: Subscribe and star from the directory
Each directory show SHALL offer Follow, which starts the show at the Inbox level, and Star, which follows it starred, with new episodes going to the Queue. Tapping Star again MUST remove only the star. Tapping a followed show's Follow button again MUST unfollow. Tapping the rest of the row MUST open the show's page. A failed follow MUST show its message and Report a Bug from Follow error messages above the results, never raw system text.

#### Scenario: Star a show
- **WHEN** the listener stars a show they don't follow
- **THEN** the system follows it starred, at the Auto-queue level, and its newest episode is in the Queue

#### Scenario: Subscribe without a star
- **WHEN** the listener follows a show from search with Follow
- **THEN** its level is Inbox and its newest episode is in the Inbox

#### Scenario: Open a show from Find Shows
- **WHEN** the listener taps the title of a show they don't follow in Find Shows
- **THEN** the show's page opens with its episodes, and the show stays unfollowed

#### Scenario: A follow fails in Find Shows
- **WHEN** the listener taps Follow on a show whose feed doesn't answer, while the phone is online
- **THEN** the button goes back to Follow, "Couldn't reach the show's feed. Check your connection, or try again later." shows above the results with Report a Bug, and Report a Bug opens the Report a Bug page inside Find Shows
