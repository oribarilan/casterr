# Design

## Context

The twin (`teaser/index.html`) draws each beat from its own story times, and the `cuts` table maps story time onto video time on the track's grid (120 BPM: whole seconds are beats, even seconds start bars). `music.js` cuts the track from three sync points: the pop, the pause and the resume. The listener's story decisions are in the proposal.

## Decisions

### Write the beats on the grid

The new beats are written at their video times from the start, so the `cuts` table becomes the identity: `[[0, 0], [24, 24]]`, with the badge's pop at 2.0 s. The table and `storyAt`/`videoAt` stay, so a later retime is one row. Alternative: keep the old story times and warp them. Rejected: almost every beat changes, so the old times carry no value.

### Reuse the parts that stay

The hook, the Inbox card swipe and the leaving rows, Cassy's cheer, Now Playing with Back a Beat, the bookmark and its note, the privacy lines and the end card already exist. They move to their new times. The lanes, the rule card and the Queue beat go, with their CSS and content.

### The hook into the Inbox

The phone is in place behind the badge from the start, faded out. As the badge pops, the phone fades and scales in under the pieces, so there is no cut. The variants (task 2.1) differ in how the pieces leave and how the Inbox arrives.

### Cassy in every beat

Cassy is one element on the stage, outside the phone, drawn as the sticker from the app. Each beat poses her with `style()`: where she stands, her size, her rotation and a pose class. The cheer that exists becomes one of her poses. The variants (task 2.2) differ in her place and her reactions.

### Keyed variants

A variant is a named set of values for one section, chosen with `?variant=<key>` in the page. The page draws the key in a corner when `?variant=` is set, because this ffmpeg has no `drawtext`. A script renders each variant of a section at 30 fps and stacks them side by side into one clip. After the listener picks, the chosen values become the defaults and the other variants are removed, so the page holds one story.

## Risks / Trade-offs

- [Cassy in every beat can crowd the captions and the phone] → Each beat places her where the caption and the tap aren't. The variants show the options.
- [24 s is tight for the bookmark note to read] → The note has 4 s. If it doesn't read, the listener picks from variants with a shorter note.
- [The 3D change is half done on the old story] → Its stage and export don't depend on the story. Only its camera table changes, after this change.
