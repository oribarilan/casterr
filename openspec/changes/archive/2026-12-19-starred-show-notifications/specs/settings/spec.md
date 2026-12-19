## ADDED Requirements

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
