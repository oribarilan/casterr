## Why

When a listener shares an episode, Casterr sends a Podlink link (`pod.link/…`). A friend who also uses Casterr can't open it in Casterr: the Podlink page doesn't list Casterr, and Casterr's share sheet takes only Apple Podcasts links. Today the friend must tap Apple Podcasts on the Podlink page, then share from there.

Two more gaps came up in the same talk. The links Casterr sends hold the show's feed address, and the address of a paid or private feed can hold the listener's personal key. And a file in Shared with Casterr can't be shared at all.

This is not a roadmap milestone. It's a request from the listener on 2026-12-25, after 1.4 went to review. It ships as the next minor version.

## What Changes

- Casterr's share sheet takes Podlink episode links, in all four of Podlink's forms: the show as its Apple ID or as its feed address in URL-safe base64, and the episode as its GUID in base64 or as the MD5 of its GUID.
- A shared Podlink episode link works like a shared Apple Podcasts link: the episode goes to the top of the Queue, the show stays unfollowed, an episode you already have is reused, and an offline pickup waits.
- Casterr reads the link itself. It never calls Podlink. It gets the feed address from the link, or from Apple's lookup when the link has an Apple ID, then finds the episode in the feed.
- **Links without feed addresses.** Podlink links that Casterr sends use the show's Apple Podcasts ID instead of its feed address. A show that Apple doesn't list with the same feed address, such as a private feed, goes out as text with no link.
- **Share File** sends a file from Shared with Casterr as it is.
- **Share as Video** turns the whole file into a square video like a clip, with the badge "Shared from Casterr". It's for people who don't have Casterr; Casterr's share sheet doesn't take videos.
- **Open a Bug on GitHub** opens the bug form of the public support repository, `oribarilan/casterr-support`, so it keeps working after the code repository goes private. The listener approved this for the same version on 2026-12-25.
- The confirmation card's text for the wrong kind of item says "podcast episode links" instead of "Apple Podcasts episode links".

Out of scope: Podlink show links with no episode (the card says Casterr takes episode links), getting Casterr listed on Podlink's page, a `casterr://` link format, links to oribi.sh that open Casterr, other link services such as episodes.fm, Share as Video for episodes of shows (it would republish the publisher's whole episode), Share Clip for files, and the audio address in a bookmark export.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `settings`: "Open a bug on GitHub" opens the support repository's form.
- `sharing`: "Share to Casterr" and the confirmation take Podlink episode links. A new requirement, "Podlink link forms", lists the links; "Shared Podlink links", says how Casterr finds the episode. Share an episode, a show and a clip change their link. New requirements cover feed addresses, Share File and Share as Video.

## Impact

- `CasterrCore`: a new `PodlinkLink` type that reads the link, and a function that finds the episode in the show's feed and returns a `DirectoryEpisode`, reusing `AppleDirectory.shows(ids:)`, `FeedFetcher` and `FeedParser`. MD5 comes from CryptoKit.
- `CasterrShare/ShareViewController.swift`: `takeLink` tries a Podlink link when the URL isn't an Apple Podcasts link. New card messages.
- `Casterr/SharedInbox.swift`: the `SHARED_LINK` UI test fixture also takes Podlink links. The app side of a link (`FeedService.playNext`) doesn't change.
- `podcast_app_concept.md`: the share sheet paragraph names Podlink links.
- `ShowRecord` gets the show's Apple Podcasts ID and the date of the last lookup, both optional. They are feed data, so they don't sync.
- `ShareText`, `ArtShareLink`, `EpisodeRow`, `NowPlayingView`, `ShowView` and `ShowsView`: the link becomes optional, and files get their two actions. `ClipVideo` gets a frame rate, progress and cancelling.
- Privacy: Casterr will search Apple's directory for the title of each show it has no Apple ID for, including private ones. `PRIVACY.md` and the privacy page on oribi.sh must say so.
- Version 1.5 with a changelog line.
