import Foundation
import Testing

@testable import CasterrCore

/// The listener takes the loaded episode out of the Queue: the player is done with it, as at its end.
@MainActor
struct PlayerLetGoTests {
    /// Two queued episodes, the first one playing.
    private func playingFirstOfTwo() async throws -> Harness {
        let h = try await Harness()
        try await h.library.addToQueue(h.episodes[0].key)
        try await h.library.addToQueue(h.episodes[1].key)
        try await h.player.resume()
        return h
    }

    @Test func playedWhilePlayingStartsTheNext() async throws {
        let h = try await playingFirstOfTwo()
        try await h.library.markPlayed(h.episodes[0].key)
        await h.player.letGoIfUnqueued()

        #expect(try await h.library.place(of: h.episodes[0].key) == .archive(.played))
        #expect(h.player.isPlaying && h.player.episode?.key == h.episodes[1].key)
        #expect(h.engine.loaded?.url == h.episodes[1].audioURL)
    }

    @Test func removedWhilePlayingKeepsItsProgressAndStartsTheNext() async throws {
        let h = try await playingFirstOfTwo()
        h.engine.onTime?(42, 3000)
        try await h.library.removeFromQueue(h.episodes[0].key)
        await h.player.letGoIfUnqueued()

        #expect(try await h.library.place(of: h.episodes[0].key) == .archive(.dismissed))
        #expect(try await h.library.progress(of: h.episodes[0].key) == 42)
        #expect(h.player.isPlaying && h.player.episode?.key == h.episodes[1].key)
    }

    @Test func removingTheLastOneStopsAndMarksTheQueueRunOut() async throws {
        let h = try await Harness()
        try await h.library.addToQueue(h.episodes[0].key)
        try await h.player.resume()
        try await h.library.removeFromQueue(h.episodes[0].key)
        await h.player.letGoIfUnqueued()

        #expect(!h.player.isPlaying && h.player.episode == nil && h.engine.rate == nil)
        #expect(h.player.queueRanOutAt != nil)
    }

    @Test func removedWhilePausedUnloadsAndStartsNothing() async throws {
        let h = try await playingFirstOfTwo()
        try await h.player.pause()
        try await h.library.removeFromQueue(h.episodes[0].key)
        await h.player.letGoIfUnqueued()

        #expect(!h.player.isPlaying && h.player.episode == nil && h.engine.rate == nil)
        #expect(h.engine.loaded?.url == h.episodes[0].audioURL)
        #expect(h.player.queueRanOutAt == nil)
    }

    @Test func endOfEpisodeTimerStopsAsAtTheEnd() async throws {
        let h = try await playingFirstOfTwo()
        h.player.setSleepTimer(.endOfEpisode)
        try await h.library.markPlayed(h.episodes[0].key)
        await h.player.letGoIfUnqueued()

        #expect(!h.player.isPlaying && h.player.episode == nil && h.engine.rate == nil)
        #expect(h.player.sleepTimer == nil)
        #expect(h.engine.loaded?.url == h.episodes[0].audioURL)
    }

    @Test func removingAnotherEpisodeKeepsPlaying() async throws {
        let h = try await playingFirstOfTwo()
        try await h.library.removeFromQueue(h.episodes[1].key)
        await h.player.letGoIfUnqueued()

        #expect(h.player.isPlaying && h.player.episode?.key == h.episodes[0].key)
    }
}
