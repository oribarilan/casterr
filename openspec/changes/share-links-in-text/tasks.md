## 1. Take links in text

- [x] 1.1 Add `EpisodeLink.first(in:)` to CasterrCore, which finds the first Apple Podcasts or Podlink episode link in a text. Verify with package tests: a message as Casterr sends it, another link first, no episode link, punctuation after the link
- [x] 1.2 Accept plain text in the activation rule, and take its link in `ShareViewController`. Verify in the simulator with a small app that shares plain text: Casterr is missing from its share sheet before the change and there after it, a message with a link queues the episode, and text with no link shows the card's message

## 2. Release

- [x] 2.1 Update "Sharing to Casterr" in `podcast_app_concept.md`, set version 1.6.1 and add its changelog section
- [x] 2.2 Run the package tests, the full UI tests, the lint and `openspec validate share-links-in-text --strict`
- [x] 2.3 Add an iPhone check to `openspec/device-checks.md`: share a WhatsApp message with an episode link to Casterr
