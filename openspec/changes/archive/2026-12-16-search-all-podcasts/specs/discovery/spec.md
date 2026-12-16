## MODIFIED Requirements

### Requirement: Search
The system SHALL search the directory by name through the iTunes Search API, in the chart country's store, from Find Shows. A search MUST wait until typing pauses, so it stays within the API's rate limit, except a search that Find Shows opens with, which MUST start at once. While a search has no answer and no shows are listed, Find Shows MUST show shimmering placeholder rows under "Results". The Shows tab's search covers only followed shows, as Search your shows says.

#### Scenario: Search by name
- **WHEN** the listener types "planet money" in Find Shows and pauses
- **THEN** matching shows appear, each with a subscribe button

#### Scenario: Empty search
- **WHEN** the listener follows shows, taps the Shows tab's search field, and types nothing
- **THEN** the grid of their shows stays as it is, with no directory shows

#### Scenario: Placeholder rows while searching
- **WHEN** a search in Find Shows hasn't answered yet and no shows are listed
- **THEN** shimmering placeholder rows show under "Results", with no loading Cassy, and the results replace them

#### Scenario: Opened with a search
- **WHEN** Find Shows opens from the Shows tab's search with "money" typed
- **THEN** the search starts at once, with no pause for typing, and placeholder rows show until its results come

## ADDED Requirements

### Requirement: Search podcasts from the Shows tab
While the listener follows shows and searches on the Shows tab, the tab SHALL offer to search the directory for the same words: a row "Search podcasts for “<search>”" under the matching shows, or a Search Podcasts button when none match. Both MUST open Find Shows as a sheet, as Find Shows in the + menu does, with the search already typed and its results loading. Done MUST close it and return to the Shows tab's search.

#### Scenario: Row under your matches
- **WHEN** the listener follows Planet Money and searches "money" on the Shows tab
- **THEN** Planet Money shows in the grid, with a row "Search podcasts for “money”" under it

#### Scenario: Open Find Shows from the row
- **WHEN** the listener taps "Search podcasts for “money”"
- **THEN** a sheet titled "Find Shows" opens with "money" in its search field and directory shows that match, each with Follow and Star

#### Scenario: Open Find Shows when nothing matches
- **WHEN** none of the listener's shows match "huberman" and they tap Search Podcasts
- **THEN** Find Shows opens with "huberman" in its search field and its results loading

#### Scenario: Back to your search
- **WHEN** the listener opened Find Shows from the Shows tab's search and taps Done
- **THEN** the sheet closes and the Shows tab still shows their search and its matches

#### Scenario: No row without a search
- **WHEN** the listener taps the Shows tab's search field and types nothing
- **THEN** no Search podcasts row shows
