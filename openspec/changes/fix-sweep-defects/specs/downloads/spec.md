## ADDED Requirements

### Requirement: A download survives a new file type
A downloaded episode SHALL stay downloaded when a later refresh gives its audio another file type, such as MP3 in place of M4A. The system MUST find the file it has, and MUST NOT leave the episode without a file while it is among the episodes to keep downloaded.

#### Scenario: File type changes after the download
- **WHEN** an episode downloaded as M4A is listed as MP3 after a refresh
- **THEN** its row still reads Downloaded and it plays from the file
