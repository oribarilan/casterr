import Foundation
import Testing

@testable import CasterrCore

/// Readings every 10 ms from `start` to `end` at `level`, with `quiet` stretches at `quietLevel`.
func speech(
    from start: TimeInterval, to end: TimeInterval, level: Float = 0.3,
    quiet: [ClosedRange<TimeInterval>] = [], quietLevel: Float = 0.005
) -> [Loudness] {
    stride(from: 0, to: Int(((end - start) / Loudness.slice).rounded()), by: 1).map { index in
        let time = start + Double(index) * Loudness.slice
        let isQuiet = quiet.contains { $0.contains(time + 0.0001) }
        return Loudness(time: time, level: isQuiet ? quietLevel : level)
    }
}

struct EasyResumeWindowTests {
    static let cases: [(TimeInterval, EasyResume.Step)] = [
        (60, .nearest), (299, .nearest), (300, .window(EasyResume.short)), (600, .window(EasyResume.short)),
        (3599, .window(EasyResume.short)), (3600, .window(EasyResume.middle)), (3 * 3600, .window(EasyResume.middle)),
        (8 * 3600 - 1, .window(EasyResume.middle)), (8 * 3600, .window(EasyResume.long)),
        (10 * 3600, .window(EasyResume.long)),
    ]

    @Test(arguments: cases)
    func onGoesFurtherTheLongerAway(away: TimeInterval, step: EasyResume.Step) {
        #expect(EasyResume.step(isOn: true, away: away) == step)
    }

    @Test(arguments: [60, 600, 3600, 3 * 3600, 10 * 3600] as [TimeInterval])
    func offAlwaysTakesTheNearestSilence(away: TimeInterval) {
        #expect(EasyResume.step(isOn: false, away: away) == .nearest)
    }

    @Test func theWindows() {
        #expect(EasyResume.short == EasyResume.Window(nearest: 2, farthest: 6))
        #expect(EasyResume.middle == EasyResume.Window(nearest: 5, farthest: 12))
        #expect(EasyResume.long == EasyResume.Window(nearest: 8, farthest: 20))
    }
}

/// The pause point is 23:10 (1390) unless a test says otherwise.
struct EasyResumeTests {
    let pausedAt: TimeInterval = 1390

    private func point(_ readings: [Loudness], _ window: EasyResume.Window = EasyResume.short) -> TimeInterval {
        EasyResume.resumePoint(pausedAt: pausedAt, readings: readings, step: .window(window))
    }

    @Test func resumesInTheMiddleOfAGap() {
        #expect(abs(point(speech(from: 1376, to: 1390, quiet: [1386.9...1387.09])) - 1387) < 0.011)
    }

    @Test func theLongestGapWins() {
        let readings = speech(from: 1376, to: 1390, quiet: [1384.7...1385.29, 1387.3...1387.49])
        #expect(abs(point(readings) - 1385) < 0.011)
    }

    @Test func theLaterOfTwoEqualGapsWins() {
        let readings = speech(from: 1376, to: 1390, quiet: [1385.35...1385.64, 1387.25...1387.54])
        #expect(abs(point(readings) - 1387.4) < 0.011)
    }

    @Test func withNoGapInTheWindowTheClosestGapWins() {
        let readings = speech(from: 1376, to: 1390, quiet: [1380.9...1381.09, 1389.1...1389.29])
        #expect(abs(point(readings) - 1389.2) < 0.011)
    }

    @Test func noSilenceResumesAtTheQuietestMomentInTheWindow() {
        // Music under the voices: the dip at 23:06 isn't quiet enough to be a silence.
        let readings = speech(from: 1376, to: 1390, quiet: [1386.0...1386.149], quietLevel: 0.2)
        #expect(abs(point(readings) - 1386.075) < 0.011)
    }

    @Test func noReadingsResumesAtThePausePoint() {
        #expect(point([]) == pausedAt)
    }

    @Test func aGapTooShortDoesNotCount() {
        // If it counted, it would win, being inside the window.
        #expect(abs(point(speech(from: 1376, to: 1390, quiet: [1386.0...1386.12, 1389.1...1389.29])) - 1389.2) < 0.011)
    }

    @Test func quietIsJudgedAgainstTheStretch() {
        let loud = speech(from: 1376, to: 1390, level: 0.6, quiet: [1387.0...1387.2], quietLevel: 0.04)
        let soft = speech(from: 1376, to: 1390, level: 0.03, quiet: [1387.0...1387.2], quietLevel: 0.002)
        #expect(point(loud) != pausedAt)
        #expect(point(soft) != pausedAt)
    }

    @Test func missingReadingsBreakAGap() {
        let readings = speech(from: 1376, to: 1390, quiet: [1387.0...1387.3, 1389.1...1389.29])
            .filter { !(1387.1...1387.2).contains($0.time) }
        #expect(abs(point(readings) - 1389.2) < 0.011)
    }

    @Test func nearTheStartNeverGoesBeforeZero() {
        #expect(
            EasyResume.resumePoint(pausedAt: 1, readings: speech(from: 0, to: 1), step: .window(EasyResume.short)) == 1)
        let early = speech(from: 0, to: 4, quiet: [0.5...0.7])
        let point = EasyResume.resumePoint(pausedAt: 4, readings: early, step: .window(EasyResume.long))
        #expect(point >= 0 && abs(point - 0.6) < 0.011)
    }

    @Test func pauseInsideAGapGoesBackFromWhereTheSpeechStopped() {
        // The speaker stops at 23:07.4 and the listener pauses at 23:10, in the silence. The window is 23:01.4 to 23:05.4.
        let readings = speech(from: 1376, to: 1391, quiet: [1383.9...1384.09, 1387.4...1390.5])
        #expect(abs(point(readings) - 1384) < 0.011)
    }

    @Test func aGapAcrossTheNearEdgeCounts() {
        #expect(abs(point(speech(from: 1376, to: 1390, quiet: [1387.9...1388.09])) - 1388) < 0.011)
    }

    @Test func aGapThatStartsBeforeTheWindowResumesInsideIt() {
        let readings = speech(from: 1376, to: 1390, quiet: [1383.5...1384.09])
        let point = point(readings)
        #expect(point >= 1383.99 && point <= 1384.1, "resumed at \(point)")
    }

    @Test func aSlowSpeakersLongestGapWins() {
        // 1.6 s of the window is pauses, so the median is the quiet level.
        let readings = speech(from: 1376, to: 1390, quiet: [1384.2...1384.99, 1385.5...1386.49])
        #expect(abs(point(readings) - 1386) < 0.011)
    }

    @Test func eachWindowLooksInItsOwnStretch() {
        let readings = speech(
            from: 1366, to: 1390, quiet: [1374.3...1374.89, 1381.3...1381.69, 1386.3...1386.69])
        #expect(abs(point(readings, EasyResume.short) - 1386.5) < 0.011)
        #expect(abs(point(readings, EasyResume.middle) - 1381.5) < 0.011)
        #expect(abs(point(readings, EasyResume.long) - 1374.6) < 0.011)
    }

    @Test func digitalSilenceInAGapCounts() {
        let readings = speech(from: 1376, to: 1390, quiet: [1387.0...1387.19], quietLevel: 0)
        #expect(abs(point(readings) - 1387.1) < 0.011)
    }

    @Test func aGapOfExactlyTheShortestLengthCounts() {
        #expect(abs(point(speech(from: 1376, to: 1390, quiet: [1387.0...1387.149])) - 1387.075) < 0.011)
    }

    @Test func aGapOneSliceShorterDoesNotCount() {
        #expect(
            abs(point(speech(from: 1376, to: 1390, quiet: [1387.0...1387.139, 1389.1...1389.29])) - 1389.2) < 0.011)
    }

    @Test func stopsInsideWordsDoNotCount() {
        let stops = stride(from: 1376.2, to: 1389.9, by: 0.3).map { $0...($0 + 0.08) }
        // Only the stop that runs into the real gap at 23:09.1 forms a silence.
        #expect(abs(point(speech(from: 1376, to: 1390, quiet: stops + [1389.1...1389.29])) - 1389.2) < 0.011)
    }

    /// Readings spaced as the app's audio tap spaces them at `rate`: whole frames per slice.
    private func tapReadings(rate: Double, sampleRate: Double, quiet: ClosedRange<TimeInterval>) -> [Loudness] {
        let step = (sampleRate * Loudness.slice / rate).rounded() * rate / sampleRate
        return stride(from: 1376.0, to: 1390, by: step).map {
            Loudness(time: $0, level: quiet.contains($0) ? 0.005 : 0.3)
        }
    }

    @Test(arguments: [44_100.0, 48_000.0])
    func findsTheGapAtEverySpeed(sampleRate: Double) {
        for tenths in 10...20 {
            let rate = Double(tenths) / 10
            let point = point(tapReadings(rate: rate, sampleRate: sampleRate, quiet: 1387.0...1387.2))
            #expect(abs(point - 1387.1) < 0.02, "at \(rate)x and \(sampleRate) Hz it resumed at \(point)")
        }
    }

    @Test func neverResumesAfterThePausePoint() {
        var generator = SystemRandomNumberGenerator()
        let steps: [EasyResume.Step] = [
            .nearest, .window(EasyResume.short), .window(EasyResume.middle), .window(EasyResume.long),
        ]
        for step in steps {
            for _ in 0..<200 {
                let pause = Double.random(in: 0...30, using: &generator)
                let gaps = (0..<4).map { _ -> ClosedRange<TimeInterval> in
                    let start = Double.random(in: 0...30, using: &generator)
                    return start...(start + Double.random(in: 0.05...3, using: &generator))
                }
                let point = EasyResume.resumePoint(
                    pausedAt: pause, readings: speech(from: 0, to: 31, quiet: gaps), step: step)
                #expect(point == pause || (point >= 0 && point < pause), "paused at \(pause), resumed at \(point)")
            }
        }
    }
}

/// The nearest step, after a short break or with the switch off. The pause point is 23:10 (1390).
struct EasyResumeNearestTests {
    let pausedAt: TimeInterval = 1390

    private func point(_ readings: [Loudness]) -> TimeInterval {
        EasyResume.resumePoint(pausedAt: pausedAt, readings: readings, step: .nearest)
    }

    @Test func aPauseMidWordGoesBackToTheSilenceBeforeIt() {
        #expect(abs(point(speech(from: 1376, to: 1390, quiet: [1389.5...1389.69])) - 1389.6) < 0.011)
    }

    @Test func theLatestSilenceWinsOverALongerEarlierOne() {
        let readings = speech(from: 1376, to: 1390, quiet: [1389.15...1389.44, 1389.6...1389.749])
        #expect(abs(point(readings) - 1389.675) < 0.011)
    }

    @Test func wordsThatRunTogetherGoBackToTheSilenceBeforeThem() {
        #expect(abs(point(speech(from: 1376, to: 1390, quiet: [1387.9...1388.09])) - 1388) < 0.011)
    }

    @Test func aPauseInASilenceResumesInItBeforeThePause() {
        // The speaker stops at 23:07.4 and the listener pauses at 23:10, in the silence.
        let readings = speech(from: 1376, to: 1391, quiet: [1384.9...1385.09, 1387.4...1390.5])
        #expect(abs(point(readings) - 1388.7) < 0.011)
    }

    @Test func aPauseInAStopInsideAWordIsMidWord() {
        // The pause lands in a 0.05 s stop, too short to be a silence.
        let readings = speech(from: 1376, to: 1390, quiet: [1389.5...1389.69, 1389.95...1390.5])
        #expect(abs(point(readings) - 1389.6) < 0.011)
    }

    @Test func noSilenceResumesAtTheQuietestMomentInTheLastTwoSeconds() {
        let readings = speech(from: 1376, to: 1390, quiet: [1386.0...1386.149, 1389.0...1389.149], quietLevel: 0.2)
        #expect(abs(point(readings) - 1389.075) < 0.011)
    }

    @Test func noReadingsResumesAtThePausePoint() {
        #expect(point([]) == pausedAt)
    }
}
