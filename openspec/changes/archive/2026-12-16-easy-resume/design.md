## Context

Back a Beat lives in `CasterrCore/Player/BackABeat.swift`. `Player.pause()` keeps the pause point in memory (`pausePoint`), and `resume()` calls `backABeat(from:)`. That reads loudness from the engine's tap and seeks to `BackABeat.resumePoint`. The tap (`AudioTap`) keeps a ring of 10 ms loudness readings for the last 15 s that played. `QuietGaps` turns readings into quiet runs, and the clip editor uses it too. After a relaunch, `pausePoint` is gone and the ring is empty, so the next play resumes at the saved position.

The clip editor already reads audio that isn't playing: `ClipFetcher` decodes the downloaded file, or makes a ranged fetch of a constant-bitrate MP3 stream, and gives up with `needsDownload` for M4A, variable-bitrate MP3, or servers without ranges.

The windows and the longest-silence rule were chosen by ear and measured offline on 200 pauses (see proposal.md, Why).

## Goals / Non-Goals

**Goals:**
- One pure function that picks the resume point from readings, the switch, and the time since the pause, tested without audio.
- The same pick whether the readings come from the tap or from reading the audio again.

**Non-Goals:**
- Reading a stream again after a relaunch. A streamed episode then resumes at the pause point, as today.
- Keeping pauses across devices.

## Decisions

**The pick.** `EasyResume.resumePoint(pausedAt:readings:window:)` keeps today's first steps. It finds the quiet runs in up to 24 s before the pause point, and if the pause fell in a run, speech stopped where that run began and the run doesn't count. Then:
- With a window (near, far) it takes the longest gap reaching into `speechStopped - far ... speechStopped - near`, with the later one on a tie, and resumes at its middle, clamped into the window, as today.
- With no gap in the window it takes the gap whose nearer edge is closest to the window.
- With no gap at all it returns the pause point.
Alternative: keep "latest" for short pauses. Rejected: by ear and in the numbers, the longest silence lands on phrase breaks more often (54% against 41%).

**The window.** `EasyResume.window(isOn:away:)` returns 2-6 s when off. When on, it returns 2-6 s under 3600 s, 5-12 s under 28800 s, and 8-20 s from then on. The thresholds are constants next to the windows, so tuning them later is a one-line change.

**The setting.** An `easyResume: Bool = true` field on `UserSettings`, read and written like `voiceBoost`. The field has a default, so the store migrates by itself and CloudKit accepts it. `Player` reads it from the library in `resume()`, which is already async and off the main thread.
Alternative: a menu of four choices (Automatic, Where I paused, Less context, More context). Rejected by the listener for a single switch: the 2-6 s step suits quick breaks, and the other fixed choices were unlikely to be used.

**The pause memory.** On pause, `Player` writes the episode key, the pause point, and the wall-clock time to `UserDefaults` under one key; a seek, a skip, a new episode, or a play clears it. The in-memory `pausePoint` goes away; the stored one replaces it. On `load(_:)` after a launch, the player keeps the stored pause only if its episode key and position match the loaded episode, so a seek on another device or a stale entry doesn't move playback.
Alternative: a SwiftData field. Rejected: it would sync through iCloud, and a pause belongs to the iPhone it happened on.

**The readings.** `AudioTap`'s ring grows from 15 s to 30 s (24 s of look-back plus a margin), about 3,000 readings. `resume()` first asks the engine for the ring's readings. If they don't reach 24 s before the pause point (or the start of the episode) and the episode is downloaded, it calls a new engine method, `loudness(ofFile:from:to:) async -> [Loudness]`. In `AVPlayerEngine` that decodes the stretch from the file with `ClipFetcher.samples` and turns it into readings with `Loudness.readings(from:sampleRate:startingAt:)`. A 24 s decode from a local file takes milliseconds, so there's no time limit. `FakeEngine` gets the same method for tests. Each resume after a pause of an hour or more logs where its readings came from: the ring, the file, or none.
Alternative: also make a ranged fetch of a constant-bitrate MP3 stream, as the clip editor does. Deferred: it adds a network wait, a time limit and offline cases, and the top Queue episodes are usually downloaded. The log lines show whether it's needed.

**Play shows at once.** `resume()` sets `isPlaying` before it awaits the file read, which is short enough that the audio starts as it does today.

**The toast.** `Player` reports when it went back further than 2 to 6 s. The app shows Cassy's toast if it's in the foreground and the toast hasn't shown yet, and only then marks it shown, as `CassyTip.once` does. Tapping the toast opens Settings at Playback, like the refresh toast opens the Inbox.
Alternative: a tip on Now Playing's slider, with the toast elsewhere. Rejected by the listener to keep one path.

**The rename.** `BackABeat` becomes `EasyResume`; `shortestGap` and `quietShare` move to `QuietGaps`, where the clip editor already uses them. Log messages say Easy Resume.

## Risks / Trade-offs

- [A streamed episode resumed after a relaunch gets no Easy Resume] → Same as today. The top Queue episodes download on Wi-Fi, and the log lines show how often it happens.
- [A long pause with the app alive could find the ring emptied, for example after a media services reset] → The ring check falls back to reading the file again, the same as after a relaunch.
- [The thresholds and windows were tuned on 7 shows] → They're constants next to each other; a small follow-up change can adjust them and the window scenarios after a week of use.

## Migration Plan

Ships as 1.1. The new `UserSettings` field has a default, so no migration step. An older build on another device ignores the field. No stored pause exists on first launch of 1.1, so the first resume after the update behaves as at the pause point or with a full ring, as today.
