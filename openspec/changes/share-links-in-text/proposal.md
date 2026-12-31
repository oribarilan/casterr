## Why

The listener shared a WhatsApp message with a Podlink link on 2026-12-31, and Casterr wasn't in the share sheet. Casterr appears for audio files and web links, and WhatsApp most likely shares a message as plain text, even when it holds a link. What's New in 1.5 says that a friend's episode link can be shared to Casterr, and WhatsApp is a common place to get one. The listener approved the fix for the version after 1.6. It is not a roadmap milestone.

## What Changes

- Casterr appears in the share sheet for text too, and takes the first Apple Podcasts or Podlink episode link in it.
- Text with no episode link gets the card's message for things that Casterr doesn't take. iOS can't look inside the text before it lists the apps, so Casterr also appears for text with no link.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `sharing`: a new requirement for links in shared text.

## Impact

The activation rule in `project.yml`, `CasterrShare/ShareViewController.swift`, a new `EpisodeLink` in CasterrCore, the "Sharing to Casterr" section of `podcast_app_concept.md`, version 1.6.1 and its changelog line. No change to what Casterr sends.
