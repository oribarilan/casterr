import Foundation
import Testing

@testable import CasterrCore

/// A failed item never plays again, so play after a failure loads the audio again.
@MainActor
struct PlayerRetryTests {
    @Test func playAfterAFailedStartLoadsAgainAndPlays() async throws {
        let h = try await Harness()
        try await h.player.play(h.episodes[0].key)
        h.engine.onFailure?(URLError(.timedOut))
        #expect(h.engine.loads == 1 && !h.player.isPlaying)

        try await h.player.resume()

        #expect(h.engine.loads == 2)
        #expect(h.player.isPlaying && h.engine.rate != nil)
        #expect(h.player.errorMessage == nil)
    }

    @Test func playAfterADropInTheMiddleResumesWhereItStopped() async throws {
        let h = try await Harness()
        try await h.player.play(h.episodes[0].key)
        h.engine.onTime?(750, 3000)
        h.engine.onFailure?(URLError(.networkConnectionLost))

        try await h.player.resume()

        #expect(h.engine.loaded?.position == 750)
        #expect(h.player.isPlaying)
    }

    @Test func aPreloadedEpisodeThatFailedLoadsAgainOnPlay() async throws {
        let h = try await Harness()
        try await h.library.addToQueue(h.episodes[0].key)
        try await h.library.setProgress(h.episodes[0].key, to: 300)
        try await h.player.load(h.episodes[0].key)
        h.engine.onFailure?(URLError(.notConnectedToInternet))

        try await h.player.resume()

        #expect(h.engine.loads == 2 && h.engine.loaded?.position == 300)
        #expect(h.player.isPlaying)
    }

    @Test func pauseAndResumeWithoutAFailureDoesNotLoadAgain() async throws {
        let h = try await Harness()
        try await h.player.play(h.episodes[0].key)
        try await h.player.pause()
        try await h.player.resume()
        #expect(h.engine.loads == 1 && h.player.isPlaying)
    }

    @Test func aSecondFailureSetsTheMessageAgain() async throws {
        let h = try await Harness()
        try await h.player.play(h.episodes[0].key)
        h.engine.onFailure?(URLError(.timedOut))
        #expect(h.player.errorMessage != nil)
        try await h.player.resume()
        #expect(h.player.errorMessage == nil)
        h.engine.onFailure?(URLError(.timedOut))
        #expect(h.player.errorMessage != nil)
    }
}
