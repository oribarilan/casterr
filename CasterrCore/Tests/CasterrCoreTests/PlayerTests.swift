import Foundation
import Testing

@testable import CasterrCore

/// Shared with the other player tests.
@MainActor
final class FakeEngine: AudioEngine {
    var onTime: ((TimeInterval, TimeInterval?) -> Void)?
    var onEnd: (() -> Void)?
    var onFailure: ((any Error) -> Void)?
    var onChapters: ((URL, [Chapter]) -> Void)?
    var onWaiting: ((Bool) -> Void)?

    private(set) var loaded: (url: URL, position: TimeInterval)?
    private(set) var loads = 0
    private(set) var rate: Double?
    private(set) var seekedTo: TimeInterval?
    var heard: [Loudness] = []
    private(set) var voiceBoost = false
    /// When set, `pause()` reports this time, as the app's engine reports `currentTime()` on pause.
    var timeOnPause: TimeInterval?

    func load(_ url: URL, at position: TimeInterval) {
        loaded = (url, position)
        loads += 1
    }
    func play(rate: Double) { self.rate = rate }
    func pause() {
        rate = nil
        if let timeOnPause { onTime?(timeOnPause, 3000) }
    }
    func seek(to position: TimeInterval, exact: Bool) { seekedTo = position }
    func loudness(from start: TimeInterval, to end: TimeInterval) -> [Loudness] {
        heard.filter { $0.time >= start && $0.time < end }
    }
    func setVoiceBoost(_ isOn: Bool) { voiceBoost = isOn }
}

private let show = ShowKey(feedURL: URL(string: "https://example.com/feed")!)!

@MainActor
struct Harness {
    let library: Library
    let engine = FakeEngine()
    let player: Player
    let episodes: [EpisodeInfo]

    init(
        sleep: @escaping @Sendable (Duration) async throws -> Void = { _ in },
        localFile: @escaping (EpisodeKey, URL) -> URL? = { _, _ in nil }
    ) async throws {
        library = try Library.open(inMemory: true)
        try await library.addSubscription(show, feedURL: URL(string: "https://example.com/feed")!)
        try await library.saveFeed(try FeedParser.parse(fixture("podcast.xml")), for: show)
        episodes = try await library.episodes(of: show)
        player = Player(library: library, engine: engine, sleep: sleep, localFile: localFile)
    }

    /// Waits for work the player starts on its own (engine callbacks spawn tasks).
    func settle() async {
        // Each round trip lets the player's next library call finish.
        for _ in 0..<20 {
            await Task.yield()
            _ = try? await library.queue()
        }
    }
}

@MainActor
struct PlayerTests {
    @Test func playMovesToTopAndStartsFromSavedPosition() async throws {
        let h = try await Harness()
        try await h.library.addToQueue(h.episodes[0].key)
        try await h.library.setProgress(h.episodes[1].key, to: 1390)

        try await h.player.play(h.episodes[1].key)

        #expect(try await h.library.queue() == [h.episodes[1].key, h.episodes[0].key])
        #expect(h.engine.loaded?.url == h.episodes[1].audioURL)
        #expect(h.engine.loaded?.position == 1390)
        #expect(h.player.isPlaying)
    }

    /// A stream that waits for data is loading, not playing, until the engine says audio flows. Pausing ends it.
    @Test func loadingWhileTheEngineWaitsForAudio() async throws {
        let h = try await Harness()
        try await h.player.play(h.episodes[0].key)
        h.engine.onWaiting?(true)
        #expect(h.player.isLoading)
        h.engine.onWaiting?(false)
        #expect(!h.player.isLoading)
        #expect(h.player.isPlaying)

        h.engine.onWaiting?(true)
        try await h.player.pause()
        #expect(!h.player.isLoading)
    }

    @Test func downloadedEpisodePlaysFromItsFile() async throws {
        let file = URL(filePath: "/tmp/downloaded.mp3")
        let h = try await Harness(localFile: { key, _ in key.rawValue.hasSuffix("tape-hiss-3") ? file : nil })
        try await h.player.play(h.episodes[0].key)
        #expect(h.engine.loaded?.url == file)
        try await h.player.play(h.episodes[1].key)
        #expect(h.engine.loaded?.url == h.episodes[1].audioURL)
    }

    @Test func playsAtTheEffectiveSpeed() async throws {
        let h = try await Harness()
        try await h.library.setGlobalSpeed(PlaybackSpeed(1.5))
        try await h.player.play(h.episodes[0].key)
        #expect(h.engine.rate == 1.5)
    }

    /// Adds an episode whose show notes list two chapters, and returns it.
    private func episodeWithNoteChapters(_ h: Harness) async throws -> EpisodeInfo {
        var feed = try FeedParser.parse(fixture("podcast.xml"))
        feed.episodes.append(
            ParsedEpisode(
                guid: "chapters-1", title: "With chapters", audioURL: URL(string: "https://example.com/ch.mp3")!,
                duration: 3600, description: "<p>0:00 Intro</p><p>10:00 Main topic</p>"))
        try await h.library.saveFeed(feed, for: show)
        return try #require(try await h.library.episodes(of: show).first { $0.title == "With chapters" })
    }

    @Test func showNotesChaptersWhenAnEpisodeStarts() async throws {
        let h = try await Harness()
        let episode = try await episodeWithNoteChapters(h)
        try await h.player.play(episode.key)
        #expect(h.player.chapters.map(\.title) == ["Intro", "Main topic"])
        h.engine.onTime?(300, 3600)
        #expect(h.player.currentChapter?.title == "Intro")
        h.engine.onTime?(700, 3600)
        #expect(h.player.currentChapter?.title == "Main topic")
    }

    @Test func fileChaptersWin() async throws {
        let h = try await Harness()
        let episode = try await episodeWithNoteChapters(h)
        try await h.player.play(episode.key)
        h.engine.onChapters?(
            episode.audioURL, [Chapter(start: 0, title: "File A"), Chapter(start: 60, title: "File B")])
        #expect(h.player.chapters.map(\.title) == ["File A", "File B"])
    }

    @Test func chaptersFromAPreviousEpisodeAreIgnored() async throws {
        let h = try await Harness()
        try await h.player.play(h.episodes[0].key)
        try await h.player.play(h.episodes[1].key)
        h.engine.onChapters?(
            h.episodes[0].audioURL, [Chapter(start: 0, title: "Old A"), Chapter(start: 60, title: "Old B")])
        #expect(h.player.chapters.isEmpty)
        #expect(h.player.currentChapter == nil)
    }

    @Test func jumpKeepsPlayingOrPaused() async throws {
        let h = try await Harness()
        let episode = try await episodeWithNoteChapters(h)
        try await h.player.play(episode.key)
        h.player.jump(to: h.player.chapters[1])
        #expect(h.engine.seekedTo == 600 && h.player.isPlaying)
        try await h.player.pause()
        h.player.jump(to: h.player.chapters[0])
        #expect(h.engine.seekedTo == 0 && !h.player.isPlaying)
    }

    @Test func resumeStartsTheFirstEpisodeThisDeviceHas() async throws {
        let h = try await Harness()
        try await h.library.addToQueue(EpisodeKey(rawValue: "casterr:shared|guid:shared-1"))
        try await h.library.addToQueue(h.episodes[2].key)
        try await h.player.resume()
        #expect(h.player.episode?.key == h.episodes[2].key)
        #expect(h.engine.loaded?.url == h.episodes[2].audioURL)
    }

    @Test func unloadStopsOnlyTheLoadedEpisode() async throws {
        let h = try await Harness()
        try await h.player.play(h.episodes[0].key)
        h.player.unload(h.episodes[1].key)
        #expect(h.player.isPlaying && h.player.episode?.key == h.episodes[0].key)
        h.player.unload(h.episodes[0].key)
        #expect(!h.player.isPlaying && h.player.episode == nil && h.engine.rate == nil)
    }

    @Test func newEpisodeGetsItsShowsVoiceBoost() async throws {
        let h = try await Harness()
        try await h.library.setGlobalVoiceBoost(true)
        try await h.player.play(h.episodes[0].key)
        #expect(h.player.voiceBoost && h.engine.voiceBoost)
    }

    @Test func voiceBoostChangeReachesThePlayingEpisode() async throws {
        let h = try await Harness()
        try await h.player.play(h.episodes[0].key)
        #expect(!h.engine.voiceBoost)
        try await h.library.setVoiceBoostOverride(show, to: true)
        try await h.player.reloadVoiceBoost()
        #expect(h.player.voiceBoost && h.engine.voiceBoost)
        #expect(h.player.isPlaying)
    }

    @Test func anotherShowsEpisodeGetsItsOwnVoiceBoost() async throws {
        let h = try await Harness()
        let other = ShowKey(feedURL: URL(string: "https://example.com/other")!)!
        try await h.library.addSubscription(other, feedURL: URL(string: "https://example.com/other")!)
        try await h.library.saveFeed(try FeedParser.parse(fixture("podcast.xml")), for: other)
        let otherEpisode = try #require(try await h.library.episodes(of: other).first)
        try await h.library.setVoiceBoostOverride(show, to: true)

        try await h.player.play(h.episodes[0].key)
        #expect(h.engine.voiceBoost)
        try await h.player.play(otherEpisode.key)
        #expect(!h.player.voiceBoost && !h.engine.voiceBoost)
    }

    @Test func pauseSavesProgress() async throws {
        let h = try await Harness()
        try await h.player.play(h.episodes[0].key)
        h.engine.onTime?(1390, 3000)
        try await h.player.pause()
        #expect(try await h.library.progress(of: h.episodes[0].key) == 1390)
        #expect(!h.player.isPlaying)
    }

    @Test func progressIsSavedEveryFewSeconds() async throws {
        let h = try await Harness()
        try await h.player.play(h.episodes[0].key)
        h.engine.onTime?(2, 3000)
        h.engine.onTime?(6, 3000)
        await h.settle()
        #expect(try await h.library.progress(of: h.episodes[0].key) == 6)
    }

    @Test func endingArchivesAndStartsTheNextEpisode() async throws {
        let h = try await Harness()
        try await h.library.addToQueue(h.episodes[0].key)
        try await h.library.addToQueue(h.episodes[1].key)
        try await h.player.resume()

        h.engine.onEnd?()
        await h.settle()

        #expect(try await h.library.place(of: h.episodes[0].key) == .archive(.played))
        #expect(try await h.library.queue() == [h.episodes[1].key])
        #expect(h.player.episode?.key == h.episodes[1].key)
        #expect(h.engine.loaded?.url == h.episodes[1].audioURL)
    }

    @Test func startingPlaybackRecordsTheFirstStartOnce() async throws {
        let h = try await Harness()
        try await h.library.addToQueue(h.episodes[0].key)
        try await h.library.addToQueue(h.episodes[1].key)
        #expect(try await h.library.firstPlayedAt(of: h.episodes[0].key) == nil)

        try await h.player.resume()
        let first = try #require(try await h.library.firstPlayedAt(of: h.episodes[0].key))
        h.engine.onEnd?()
        await h.settle()
        #expect(try await h.library.firstPlayedAt(of: h.episodes[1].key) != nil)

        try await h.player.play(h.episodes[0].key)
        #expect(try await h.library.firstPlayedAt(of: h.episodes[0].key) == first)
    }

    @Test func lastEpisodeEndingMarksTheQueueRunOut() async throws {
        let h = try await Harness()
        try await h.library.addToQueue(h.episodes[0].key)
        try await h.player.resume()
        #expect(h.player.queueRanOutAt == nil)
        h.engine.onEnd?()
        await h.settle()
        #expect(h.player.queueRanOutAt != nil)
    }

    @Test func endOfEpisodeTimerDoesNotMarkTheQueueRunOut() async throws {
        let h = try await Harness()
        try await h.library.addToQueue(h.episodes[0].key)
        try await h.player.resume()
        h.player.setSleepTimer(.endOfEpisode)
        h.engine.onEnd?()
        await h.settle()
        #expect(h.player.queueRanOutAt == nil)
    }

    @Test func skipForwardAndBack() async throws {
        let h = try await Harness()
        try await h.player.play(h.episodes[0].key)
        h.engine.onTime?(100, 3000)
        h.player.skipForward()
        #expect(h.engine.seekedTo == 130)
        h.player.skipBack()
        #expect(h.engine.seekedTo == 115)
    }

    @Test func skipBackNearTheStartGoesToTheStart() async throws {
        let h = try await Harness()
        try await h.player.play(h.episodes[0].key)
        h.engine.onTime?(10, 3000)
        h.player.skipBack()
        #expect(h.engine.seekedTo == 0)
    }

    @Test func skipForwardNearTheEndGoesToTheEnd() async throws {
        let h = try await Harness()
        try await h.player.play(h.episodes[0].key)
        h.engine.onTime?(2990, 3000)
        h.player.skipForward()
        #expect(h.engine.seekedTo == 3000)
    }

    @Test func failingAudioShowsAMessageAndLeavesTheQueue() async throws {
        let h = try await Harness()
        try await h.player.play(h.episodes[0].key)
        h.engine.onFailure?(URLError(.badServerResponse))
        #expect(h.player.errorMessage == "This episode wouldn't play. Its audio may have moved.")
        #expect(!h.player.isPlaying)
        #expect(try await h.library.queue() == [h.episodes[0].key])
    }

    @Test func offlineShowsTheOfflineMessage() async throws {
        let h = try await Harness()
        try await h.player.play(h.episodes[0].key)
        h.engine.onFailure?(URLError(.notConnectedToInternet))
        #expect(h.player.errorMessage == "You're offline, and this one isn't downloaded yet.")
    }
}

@MainActor
struct SleepTimerTests {
    @Test func durationTimerPauses() async throws {
        let h = try await Harness(sleep: { _ in })
        try await h.player.play(h.episodes[0].key)
        h.player.setSleepTimer(.duration(.seconds(15 * 60)))
        await h.settle()
        #expect(!h.player.isPlaying)
        #expect(h.player.sleepTimer == nil)
    }

    @Test func cancelledTimerKeepsPlaying() async throws {
        // A timer that isn't cancelled fires at once.
        let h = try await Harness(sleep: { _ in try Task.checkCancellation() })
        try await h.player.play(h.episodes[0].key)
        h.player.setSleepTimer(.duration(.seconds(15 * 60)))
        h.player.setSleepTimer(nil)
        await h.settle()
        #expect(h.player.isPlaying)
        #expect(h.player.sleepTimerEndsAt == nil)
    }

    @Test func durationTimerKnowsWhenItEnds() async throws {
        let h = try await Harness(sleep: { try await Task.sleep(for: .seconds($0.components.seconds)) })
        try await h.player.play(h.episodes[0].key)
        h.player.setSleepTimer(.duration(.seconds(30 * 60)))
        let left = try #require(h.player.sleepTimerEndsAt).timeIntervalSinceNow
        #expect(abs(left - 30 * 60) < 5)
        h.player.setSleepTimer(.endOfEpisode)
        #expect(h.player.sleepTimerEndsAt == nil)
    }

    @Test func endOfEpisodePausesWithoutStartingTheNext() async throws {
        let h = try await Harness()
        try await h.library.addToQueue(h.episodes[0].key)
        try await h.library.addToQueue(h.episodes[1].key)
        try await h.player.resume()
        h.player.setSleepTimer(.endOfEpisode)

        h.engine.onEnd?()
        await h.settle()

        #expect(!h.player.isPlaying)
        #expect(h.engine.loaded?.url == h.episodes[0].audioURL)
        #expect(try await h.library.queue() == [h.episodes[1].key])
        #expect(h.player.sleepTimer == nil)

        try await h.player.resume()
        #expect(h.engine.loaded?.url == h.episodes[1].audioURL)
    }

    /// Plays the first episode with chapters at 0, 300 and 900 seconds, from `position`.
    private func playWithChapters(at position: TimeInterval) async throws -> Harness {
        let h = try await Harness()
        try await h.library.addToQueue(h.episodes[0].key)
        try await h.library.addToQueue(h.episodes[1].key)
        try await h.player.resume()
        let url = try #require(h.player.loadedURL)
        h.engine.onChapters?(
            url,
            [
                Chapter(start: 0, title: "Intro"), Chapter(start: 300, title: "News"),
                Chapter(start: 900, title: "Mail"),
            ])
        h.engine.onTime?(position, 1200)
        return h
    }

    @Test func chapterTimerPausesWhenTheNextChapterStarts() async throws {
        let h = try await playWithChapters(at: 120)
        h.player.setSleepTimer(.endOfChapter)
        h.engine.onTime?(299, 1200)
        await h.settle()
        #expect(h.player.isPlaying)
        h.engine.onTime?(300.2, 1200)
        await h.settle()
        #expect(!h.player.isPlaying)
        #expect(h.player.sleepTimer == nil)
    }

    @Test func chapterTimerInTheLastChapterStopsAtTheEpisodeEnd() async throws {
        let h = try await playWithChapters(at: 1000)
        h.player.setSleepTimer(.endOfChapter)
        h.engine.onEnd?()
        await h.settle()
        #expect(!h.player.isPlaying)
        #expect(h.engine.loaded?.url == h.episodes[0].audioURL)
        #expect(try await h.library.queue() == [h.episodes[1].key])
        #expect(h.player.sleepTimer == nil)
    }

    @Test func chapterTimerFollowsASeekIntoAnotherChapter() async throws {
        let h = try await playWithChapters(at: 120)
        h.player.setSleepTimer(.endOfChapter)
        h.player.seek(to: 400)
        h.engine.onTime?(400.2, 1200)
        await h.settle()
        #expect(h.player.isPlaying, "paused at the old chapter's end after a seek past it")
        h.engine.onTime?(900.1, 1200)
        await h.settle()
        #expect(!h.player.isPlaying)
    }
}

@MainActor
struct BackABeatPlayerTests {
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

    @Test func resumeWithoutAGapStaysPut() async throws {
        let h = try await Harness()
        try await h.player.play(h.episodes[0].key)
        h.engine.heard = speech(from: 1382, to: 1390)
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

/// Loading an episode paused, as the app does at launch for the episode the listener was in the middle of.
@MainActor
struct LoadPausedTests {
    @Test func loadsAtTheSavedPositionWithoutPlaying() async throws {
        let h = try await Harness()
        let key = h.episodes[0].key
        try await h.library.setProgress(key, to: 600)
        try await h.player.load(key)
        #expect(h.player.episode?.key == key)
        #expect(h.player.isPlaying == false)
        #expect(h.player.position == 600)
        #expect(h.engine.loaded?.position == 600)
        #expect(h.engine.rate == nil)
    }

    @Test func loadingIsNotAPlay() async throws {
        let h = try await Harness()
        let key = h.episodes[0].key
        try await h.library.setProgress(key, to: 600)
        try await h.player.load(key)
        #expect(try await h.library.firstPlayedAt(of: key) == nil)
    }

    @Test func playAfterLoadingResumesWithoutGoingBack() async throws {
        let h = try await Harness()
        let key = h.episodes[0].key
        try await h.library.setProgress(key, to: 600)
        h.engine.heard = speech(from: 590, to: 600, quiet: [596.9...597.09])
        try await h.player.load(key)
        try await h.player.resume()
        #expect(h.player.isPlaying)
        #expect(h.engine.seekedTo == nil)
        #expect(try await h.library.firstPlayedAt(of: key) != nil)
    }

    @Test func switchingAwayNearTheEndMarksItPlayed() async throws {
        let h = try await Harness()
        try await h.player.play(h.episodes[0].key)
        h.engine.onTime?(2970, 3000)
        try await h.player.play(h.episodes[1].key)
        #expect(try await h.library.place(of: h.episodes[0].key) == .archive(.played))
        #expect(try await h.library.queue() == [h.episodes[1].key])
    }

    @Test func switchingAwayEarlierKeepsItQueued() async throws {
        let h = try await Harness()
        try await h.player.play(h.episodes[0].key)
        h.engine.onTime?(2880, 3000)
        try await h.player.play(h.episodes[1].key)
        #expect(try await h.library.queue() == [h.episodes[1].key, h.episodes[0].key])
    }
}

/// How loud it is right now, for the mini player's pause meter.
@MainActor
struct LevelTests {
    @Test func loudSpeechIsNearTheTopAndSilenceIsZero() async throws {
        let h = try await Harness()
        try await h.player.play(h.episodes[0].key)
        h.engine.onTime?(100, 3000)
        h.engine.heard = speech(from: 95, to: 100)
        #expect(h.player.levels().now > 0.6)
        h.engine.heard = speech(from: 95, to: 100, quiet: [99.6...99.99])
        #expect(h.player.levels().now < 0.2)
    }

    @Test func pausedOrSilentIsZero() async throws {
        let h = try await Harness()
        try await h.player.play(h.episodes[0].key)
        h.engine.onTime?(100, 3000)
        #expect(h.player.levels().now == 0)
        h.engine.heard = speech(from: 95, to: 100)
        try await h.player.pause()
        #expect(h.player.levels() == (0, 0))
    }
}
