import Foundation
import Testing

@testable import CasterrCore

@MainActor
struct EasyResumePlayerTests {
    /// Plays episode 0 to 23:10 with a quiet gap at about 23:07, then pauses.
    private func pausedAfterAGap() async throws -> Harness {
        let h = try await Harness()
        try await h.player.play(h.episodes[0].key)
        h.engine.heard = speech(from: 1382, to: 1390, quiet: [1386.9...1387.09])
        h.engine.onTime?(1390, 3000)
        try await h.player.pause()
        return h
    }

    @Test func resumeStartsAtTheGap() async throws {
        let h = try await pausedAfterAGap()
        try await h.player.resume()
        #expect(abs((h.engine.seekedTo ?? 0) - 1387) < 0.011)
        #expect(h.player.isPlaying)
    }

    @Test func resumeWithNoAudioStaysPut() async throws {
        let h = try await Harness()
        try await h.player.play(h.episodes[0].key)
        h.engine.heard = []
        h.engine.onTime?(1390, 3000)
        try await h.player.pause()
        try await h.player.resume()
        #expect(h.engine.seekedTo == nil)
    }

    @Test func seekWhilePausedTurnsItOff() async throws {
        let h = try await pausedAfterAGap()
        h.player.seek(to: 1800)
        try await h.player.resume()
        #expect(h.engine.seekedTo == 1800)
    }

    @Test func skipWhilePausedTurnsItOff() async throws {
        let h = try await pausedAfterAGap()
        h.player.skipBack()
        try await h.player.resume()
        #expect(h.engine.seekedTo == 1375)
    }

    @Test func itAppliesOnlyToTheNextResume() async throws {
        let h = try await pausedAfterAGap()
        try await h.player.resume()
        h.engine.heard = speech(from: 1387, to: 1395, quiet: [1391.4...1391.6])
        h.engine.onTime?(1395, 3000)
        try await h.player.resume()
        #expect(abs((h.engine.seekedTo ?? 0) - 1387) < 0.011)
    }

    @Test func anotherEpisodeStartsAtItsSavedPosition() async throws {
        let h = try await pausedAfterAGap()
        try await h.library.setProgress(h.episodes[1].key, to: 600)
        try await h.player.play(h.episodes[1].key)
        #expect(h.engine.loaded?.position == 600)
        #expect(h.engine.seekedTo == nil)
    }

    @Test func sleepTimerPauseGetsIt() async throws {
        let h = try await Harness(sleep: { _ in })
        try await h.player.play(h.episodes[0].key)
        h.engine.heard = speech(from: 1382, to: 1390, quiet: [1386.9...1387.09])
        h.engine.onTime?(1390, 3000)
        h.player.setSleepTimer(.duration(.seconds(60)))
        await h.settle()
        #expect(!h.player.isPlaying)
        try await h.player.resume()
        #expect(abs((h.engine.seekedTo ?? 0) - 1387) < 0.011)
    }

    // MARK: Edge cases from the "it doesn't go back, or goes forward" report

    @Test func aSecondPauseAfterASeekWhilePausedKeepsItOff() async throws {
        // Headphones unplugged, the clip preview, or an interruption call pause() again while already paused.
        let h = try await pausedAfterAGap()
        h.engine.heard += speech(from: 1792, to: 1800, quiet: [1796.9...1797.09])
        h.player.seek(to: 1800)
        try await h.player.pause()
        try await h.player.resume()
        #expect(h.engine.seekedTo == 1800, "resumed at \(h.engine.seekedTo ?? -1) after a seek to 1800")
    }

    @Test func aLateTimeReportAfterThePauseKeepsThePausePoint() async throws {
        // A periodic time report queued before the pause arrives after the engine reported the exact pause point.
        let h = try await Harness()
        try await h.player.play(h.episodes[0].key)
        h.engine.heard = speech(from: 1382, to: 1390, quiet: [1387.15...1387.34])
        h.engine.onTime?(1389.1, 3000)
        h.engine.timeOnPause = 1390
        try await h.player.pause()
        h.engine.onTime?(1389.1, 3000)
        try await h.player.resume()
        #expect(abs((h.engine.seekedTo ?? 0) - 1387.25) < 0.011, "resumed at \(h.engine.seekedTo ?? -1)")
    }

    @Test func resumeRightAfterAPauseNeverMovesForward() async throws {
        let h = try await pausedAfterAGap()
        try await h.player.resume()
        try await h.player.pause()
        try await h.player.resume()
        #expect((h.engine.seekedTo ?? .infinity) <= 1387.01)
        #expect(h.player.position <= 1387.01)
    }

    @Test func pauseAndResumeStartedTogetherStillGoBack() async throws {
        let h = try await Harness()
        try await h.player.play(h.episodes[0].key)
        h.engine.heard = speech(from: 1382, to: 1390, quiet: [1386.9...1387.09])
        h.engine.onTime?(1390, 3000)
        let pausing = Task { try await h.player.pause() }
        let resuming = Task { try await h.player.resume() }
        try await pausing.value
        try await resuming.value
        #expect(abs((h.engine.seekedTo ?? 0) - 1387) < 0.011)
    }
}

/// The window by time since the pause, the switch, the pause kept across a relaunch, and the file read.
@MainActor
struct EasyResumeAfterABreakTests {
    /// Gaps at about 23:07 (short window), 23:01.5 (middle) and 22:54.6 (long), with the pause at 23:10.
    static let threeGaps = speech(
        from: 1366, to: 1390, quiet: [1374.3...1374.89, 1381.3...1381.69, 1386.3...1386.69])

    private func paused(_ h: Harness, heard: [Loudness] = threeGaps) async throws {
        try await h.player.play(h.episodes[0].key)
        h.engine.heard = heard
        h.engine.onTime?(1390, 3000)
        try await h.player.pause()
    }

    private func resumed(
        after hours: Double, switchOn: Bool = true, heard: [Loudness] = threeGaps
    ) async throws -> Harness {
        let h = try await Harness()
        try await h.library.setEasyResume(switchOn)
        try await paused(h, heard: heard)
        h.clock.advance(days: hours / 24)
        try await h.player.resume()
        return h
    }

    @Test func aQuickBreakUsesTheShortWindow() async throws {
        let h = try await resumed(after: 10.0 / 60)
        #expect(abs((h.engine.seekedTo ?? 0) - 1386.5) < 0.011)
        #expect(h.player.wentFurtherBackAt == nil)
    }

    @Test func aFewHoursUseTheMiddleWindow() async throws {
        let h = try await resumed(after: 3)
        #expect(abs((h.engine.seekedTo ?? 0) - 1381.5) < 0.011)
        #expect(h.player.wentFurtherBackAt == h.clock.now)
    }

    @Test func aNightUsesTheLongWindow() async throws {
        let h = try await resumed(after: 10)
        #expect(abs((h.engine.seekedTo ?? 0) - 1374.6) < 0.011)
        #expect(h.player.wentFurtherBackAt == h.clock.now)
    }

    /// The three gaps plus a short one at about 23:09.4, the latest silence before the pause.
    static let fourGaps = speech(
        from: 1366, to: 1390,
        quiet: [1374.3...1374.89, 1381.3...1381.69, 1386.3...1386.69, 1389.3...1389.49])

    @Test func aShortCallGoesBackToTheLatestSilence() async throws {
        let h = try await resumed(after: 1.0 / 60, heard: Self.fourGaps)
        #expect(abs((h.engine.seekedTo ?? 0) - 1389.4) < 0.011)
        #expect(h.player.wentFurtherBackAt == nil)
    }

    @Test func fiveMinutesUsesTheShortWindow() async throws {
        let h = try await resumed(after: 5.0 / 60, heard: Self.fourGaps)
        #expect(abs((h.engine.seekedTo ?? 0) - 1386.5) < 0.011)
    }

    @Test func offAlwaysTakesTheLatestSilence() async throws {
        let h = try await resumed(after: 10, switchOn: false, heard: Self.fourGaps)
        #expect(abs((h.engine.seekedTo ?? 0) - 1389.4) < 0.011)
        #expect(h.player.wentFurtherBackAt == nil)
    }

    @Test func noReportWhenTheLongerWindowStillLandsClose() async throws {
        // After 3 hours with only one gap, 2.9 s back, it goes back no further than a quick break would.
        let h = try await Harness()
        try await paused(h, heard: speech(from: 1366, to: 1390, quiet: [1386.9...1387.29]))
        h.clock.advance(days: 3.0 / 24)
        try await h.player.resume()
        #expect(abs((h.engine.seekedTo ?? 0) - 1387.1) < 0.011)
        #expect(h.player.wentFurtherBackAt == nil)
    }

    @Test func thePauseIsKeptAcrossARelaunch() async throws {
        let file = URL(filePath: "/tmp/downloaded.mp3")
        let h = try await Harness(localFile: { _, _ in file })
        try await paused(h)
        h.clock.advance(days: 10.0 / 24)
        let (player, engine) = h.relaunched(localFile: { _, _ in file })
        engine.inFile = Self.threeGaps
        try await player.load(h.episodes[0].key)
        try await player.resume()
        #expect(engine.fileReads == 1)
        #expect(abs((engine.seekedTo ?? 0) - 1374.6) < 0.011)
    }

    @Test func memoryIsUsedWhenItReachesFarEnough() async throws {
        let file = URL(filePath: "/tmp/downloaded.mp3")
        let h = try await Harness(localFile: { _, _ in file })
        try await paused(h)
        h.clock.advance(days: 10.0 / 24)
        try await h.player.resume()
        #expect(h.engine.fileReads == 0)
        #expect(abs((h.engine.seekedTo ?? 0) - 1374.6) < 0.011)
    }

    @Test func aStreamAfterARelaunchResumesAtThePausePoint() async throws {
        let h = try await Harness()
        try await paused(h)
        h.clock.advance(days: 10.0 / 24)
        let (player, engine) = h.relaunched()
        try await player.load(h.episodes[0].key)
        try await player.resume()
        #expect(engine.fileReads == 0)
        #expect(engine.seekedTo == nil)
        #expect(player.isPlaying)
    }

    @Test func aPauseOnAnotherEpisodeIsIgnored() async throws {
        let file = URL(filePath: "/tmp/downloaded.mp3")
        let h = try await Harness(localFile: { _, _ in file })
        try await paused(h)
        try await h.library.setProgress(h.episodes[1].key, to: 1390)
        let (player, engine) = h.relaunched(localFile: { _, _ in file })
        engine.inFile = Self.threeGaps
        try await player.load(h.episodes[1].key)
        try await player.resume()
        #expect(engine.fileReads == 0)
        #expect(engine.seekedTo == nil)
    }

    @Test func aPositionThatMovedOnAnotherDeviceIsIgnored() async throws {
        let file = URL(filePath: "/tmp/downloaded.mp3")
        let h = try await Harness(localFile: { _, _ in file })
        try await paused(h)
        try await h.library.setProgress(h.episodes[0].key, to: 1800)
        let (player, engine) = h.relaunched(localFile: { _, _ in file })
        engine.inFile = Self.threeGaps + speech(from: 1776, to: 1800, quiet: [1796.9...1797.09])
        try await player.load(h.episodes[0].key)
        try await player.resume()
        #expect(engine.fileReads == 0)
        #expect(engine.seekedTo == nil)
    }

    @Test func playingForgetsThePause() async throws {
        let h = try await Harness()
        try await paused(h)
        try await h.player.resume()
        #expect(h.pauses.pause == nil)
    }
}
