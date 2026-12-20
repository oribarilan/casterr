## Context

`EasyResume` (`CasterrCore/Sources/CasterrCore/Player/EasyResume.swift`) picks the resume point. `window(isOn:away:)` returns one of three windows: `short` (2 to 6 s) under an hour and always with the switch off, `middle` (5 to 12 s) from an hour, and `long` (8 to 20 s) from eight hours. `resumePoint(pausedAt:readings:window:)` finds where speech stopped, then takes the longest quiet gap (`QuietGaps`, at least 0.15 s) reaching into the window, or the gap closest to the window, or the pause point. `Player.easyResume(from:)` calls both and seeks. It sets `wentFurtherBackAt` (for Cassy's toast) only for a window other than `short` that went back more than 6 s.

## Goals / Non-Goals

**Goals:** every resume lands in a silence before the pause point; after a pause under 5 minutes, and always with the switch off, as little as possible plays again; the longer windows don't change.

**Non-Goals:** a smarter word finder (speech recognition or syllable detection); a silence shorter than 0.15 s; changing the toast.

## Decisions

- **One rule for every step: a silence that starts before the pause point.** `resumePoint` returns a point inside a quiet run (`QuietGaps`, at least 0.15 s) that starts before `pausedAt`, and the point itself is before `pausedAt`. The time away only sets which silence: the short step or a window.
- **A short step, `nearest`, under 5 minutes and always with the switch off.** `window(isOn:away:)` returns a step: `.nearest` or `.window(Window)` with today's three windows from 5 minutes on. Under `.nearest`, `resumePoint` takes the latest silence that starts before the pause point, including the one the pause fell in. It resumes at that silence's middle, or for the silence the pause fell in, at the middle of its part before the pause. So a pause in a silence plays no words again, and a pause mid-word plays only the cut word back to its pause, unless words ran together. Alternative: a 0.8 s window that falls back to the pause point. Rejected because the listener ruled that a resume never cuts a word.
- **No silence: the quietest moment.** When no quiet run qualifies in the audio read (24 s before the pause), the point is the middle of the quietest 0.15 s in the window, or in the last 2 s before the pause point for `.nearest`. Today this case stays at the pause point, which can cut a word. 2 s is enough to hold the end of the last word at any normal speed. Alternative: lower the quiet threshold step by step. Rejected because it's more code and still needs a last fallback.
- **No audio: the pause point.** With no readings there is nothing to judge, so it stays at the pause point. The spec names this as the only exception.
- **The toast needs no change.** It fires only for a window other than the short one that went back more than 6 s. `.nearest` is not such a window.
- **Player tests that resume at once now get `.nearest`.** Tests that expect the 2 to 6 s window move the test clock 10 minutes before `resume()`, as `resumed(after:)` already does. Tests about seeks, skips and second pauses stay as they are.

## Risks / Trade-offs

- [Words run together with no 0.15 s silence, so the short step goes back two or three words] → Accepted: the listener ruled that a cut word is worse than an extra word. The device check listens for it after a short call.
- [Pauses of 4 and 6 minutes resume very differently] → Accepted: one clear line is simpler to explain in the footer than a gradual step.
- [The quietest moment under music may still sit on a soft syllable] → It's the best point the audio offers, and better than the pause point it replaces.

## Migration Plan

No data changes. The switch keeps its value; off now means the latest silence before the pause instead of 2 to 6 s.
