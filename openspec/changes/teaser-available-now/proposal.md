# Proposal

## Why

Apple approved Casterr 1.0, and it is on the App Store. The teaser's end card and the website still say "Coming soon".

## What Changes

- **Teaser end card:** the pill reads "Available now on the App Store". The teaser is rendered again, and the website's copy and poster are updated.
- **Website:** the button becomes Apple's "Download on the App Store" badge, linking to Casterr's store page, as the website spec already requires after approval. The badge files are served from the site.
- **README:** the same badge under the tagline, and "Get it" links to the store page.

The store link has no country code (`https://apps.apple.com/app/casterr-podcasts/id6838503257`), so Apple opens the visitor's own store.

## Capabilities

### Modified Capabilities

- `teaser`: the end card's last line.

## Impact

`teaser/index.html`, `docs/index.html`, `docs/images/`, `docs/videos/casterr-teaser.mp4`, `README.md`.
