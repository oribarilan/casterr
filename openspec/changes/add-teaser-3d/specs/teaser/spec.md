## ADDED Requirements

### Requirement: 3D production
A second production SHALL remix the teaser in a three.js scene, on the same timing and music. It MAY place Cassy and the camera where they suit the stage. The phone screen SHALL be a glowing slab on a dark stage, filmed by a moving camera with depth of field, bloom, grain and a vignette, and the display's pixels SHALL show in close-ups. The captions and the full-frame scenes SHALL float above the screen in light text. The 2D teaser SHALL stay as it is.

#### Scenario: Same cuts
- **WHEN** a scene change or a key action plays in the 3D teaser
- **THEN** it plays at the same video time as in the 2D teaser, on the same beat of the music

#### Scenario: Pixels up close
- **WHEN** Now Playing pauses in the 3D teaser
- **THEN** the camera is close enough to the play button that the display's pixels show

#### Scenario: Captions in the air
- **WHEN** a caption shows in the 3D teaser
- **THEN** it floats above the screen in light text, and the hook, the privacy lines and the end card play on that same layer

#### Scenario: Cassy on the stage
- **WHEN** a beat with the phone plays in the 3D teaser
- **THEN** Cassy stands under the caption, behind the screen, and reacts as she does in the 2D teaser

#### Scenario: 2D unchanged
- **WHEN** the 2D export runs after this change
- **THEN** its frames are the same as before

### Requirement: 3D preview
Opened in a browser after the stills are saved, the 3D scene SHALL show any moment of the teaser with a scrubber, and `?t=<seconds>` SHALL open it at that moment. The preview MAY be silent.

#### Scenario: Jump to a moment in 3D
- **WHEN** the 3D page opens with `?t=12`
- **THEN** it shows the Back a Beat moment on the stage

### Requirement: 3D export
A script SHALL save each frame of the twin as two stills, the screen and the floating layer, then render the scene from them frame by frame into a 1080x1920 H.264 MP4 at 60 frames per second with the teaser's music, in the ignored output folder. It SHALL render a part or a lower frame rate for checks, and again from saved stills when only the scene changed. three.js SHALL come from the setup script and MUST NOT be committed.

#### Scenario: Full 3D render
- **WHEN** the listener runs the 3D export script
- **THEN** it writes a 1080x1920 MP4 of the teaser's length at 60 frames per second, with the teaser's music, that plays in QuickTime and in Chrome

#### Scenario: Stage change only
- **WHEN** the listener changes the camera and runs the script with saved stills
- **THEN** it renders the scene again without saving the stills again

#### Scenario: Same 3D frame twice
- **WHEN** the same moment is rendered twice, in any order of frames
- **THEN** both frames are the same

#### Scenario: No three.js
- **WHEN** the setup script hasn't downloaded three.js
- **THEN** the 3D export stops and names the setup command

