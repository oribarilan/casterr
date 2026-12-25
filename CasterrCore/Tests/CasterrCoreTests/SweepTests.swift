import Foundation
import Synchronization
import Testing

@testable import CasterrCore

// MARK: Shared scaffolding

private let sweepShow = ShowKey(feedURL: URL(string: "https://sweep.example.com/feed")!)!

private func sweepEpisode(_ n: Int, of show: ShowKey = sweepShow) -> EpisodeKey {
    EpisodeKey(show: show, guid: "ep\(n)", audioURL: URL(string: "https://cdn.example.com/\(n).mp3")!)
}

private func sweepFeed(_ numbers: ClosedRange<Int>) -> ParsedShow {
    ParsedShow(
        title: "Show",
        episodes: numbers.map { n in
            ParsedEpisode(
                guid: "ep\(n)", title: "Episode \(n)", audioURL: URL(string: "https://cdn.example.com/\(n).mp3")!,
                publishDate: Date(timeIntervalSince1970: 1_700_000_000 + Double(n) * 86_400))
        })
}

private func day(_ n: Double) -> @Sendable () -> Date {
    { Date(timeIntervalSince1970: 1_800_000_000 + n * 86_400) }
}

/// An engine that can hold a file read open.
@MainActor
final class SweepEngine: AudioEngine {
    var onTime: ((TimeInterval, TimeInterval?) -> Void)?
    var onEnd: (() -> Void)?
    var onFailure: ((any Error) -> Void)?
    var onChapters: ((URL, [Chapter]) -> Void)?
    var onWaiting: ((Bool) -> Void)?

    private(set) var loaded: (url: URL, position: TimeInterval)?
    private(set) var loadCount = 0
    /// The latest seek since the latest load.
    private(set) var seekedTo: TimeInterval?
    var heard: [Loudness] = []
    var inFile: [Loudness] = []
    var holdFileRead = false
    private(set) var fileReadStarted = false
    private var fileRead: CheckedContinuation<Void, Never>?

    func load(_ url: URL, at position: TimeInterval) {
        loaded = (url, position)
        loadCount += 1
        seekedTo = nil
    }
    func play(rate: Double) {}
    func pause() {}
    func seek(to position: TimeInterval, exact: Bool) { seekedTo = position }
    func loudness(from start: TimeInterval, to end: TimeInterval) -> [Loudness] {
        heard.filter { $0.time >= start && $0.time < end }
    }
    func loudness(ofFile file: URL, from start: TimeInterval, to end: TimeInterval) async -> [Loudness] {
        fileReadStarted = true
        if holdFileRead { await withCheckedContinuation { fileRead = $0 } }
        return inFile.filter { $0.time >= start && $0.time < end }
    }
    func releaseFileRead() {
        fileRead?.resume()
        fileRead = nil
    }
    func setVoiceBoost(_ isOn: Bool) {}
}

@MainActor
private func sweepPlayer(
    feedXML: String, localFile: @escaping (EpisodeKey, URL) -> URL? = { _, _ in nil }, clock: TestClock = TestClock()
) async throws -> (Library, Player, SweepEngine, [EpisodeInfo]) {
    let library = try Library.open(inMemory: true)
    try await library.addSubscription(sweepShow, feedURL: URL(string: sweepShow.rawValue)!)
    try await library.saveFeed(try FeedParser.parse(Data(feedXML.utf8)), for: sweepShow)
    let engine = SweepEngine()
    let player = Player(
        library: library, engine: engine, localFile: localFile,
        pauses: PauseMemory(defaults: UserDefaults(suiteName: "Sweep-\(UUID().uuidString)")!),
        now: { [clock] in clock.now })
    return (library, player, engine, try await library.episodes(of: sweepShow))
}

private func rss(_ items: String, extra: String = "") -> String {
    """
    <?xml version="1.0" encoding="UTF-8"?>
    <rss version="2.0" xmlns:itunes="http://www.itunes.com/dtds/podcast-1.0.dtd"><channel><title>Sweep</title>\(extra)
    \(items)
    </channel></rss>
    """
}

private func item(_ guid: String, date: String, duration: String? = nil, notes: String = "") -> String {
    """
    <item><title>\(guid)</title><guid isPermaLink="false">\(guid)</guid><pubDate>\(date)</pubDate>
    \(duration.map { "<itunes:duration>\($0)</itunes:duration>" } ?? "")
    <description><![CDATA[\(notes)]]></description>
    <enclosure url="https://cdn.example.com/\(guid).mp3" length="1000" type="audio/mpeg"/></item>
    """
}

@MainActor
private func settle(_ library: Library) async {
    for _ in 0..<20 {
        await Task.yield()
        _ = try? await library.queue()
    }
}

// MARK: Sync: a move by the listener beats a refresh's placement

struct SweepFreshDeviceTests {
    @Test func aPlayedEpisodeStaysPlayedWhenItsStateArrivesAfterTheFirstRefresh() async throws {
        let library = try Library.open(inMemory: true)
        // The phone followed the show at episode 3. Its subscription (triage date: episode 2) reached this iPad.
        await library.useClock(day(0))
        try await library.saveFeed(sweepFeed(1...3), for: sweepShow)
        try await library.addSubscription(sweepShow, feedURL: URL(string: sweepShow.rawValue)!)
        // The iPad refreshes before the phone's episode states have arrived from iCloud.
        await library.useClock(day(30))
        try await library.saveFeed(sweepFeed(1...6), for: sweepShow)
        try await library.triage(sweepShow)
        // Then the phone's states arrive: the listener played episodes 3 to 6 weeks ago.
        await library.useClock(day(10))
        for n in 3...6 { try await library.insertStateForTesting(sweepEpisode(n), place: .archive(.played)) }
        try await library.mergeDuplicates()

        #expect(try await library.place(of: sweepEpisode(5)) == .archive(.played))
        #expect(try await library.inbox().isEmpty)
    }

    @Test func listeningBeforeTheMergeLandsOnTheRowThatTheMergeKeeps() async throws {
        let library = try Library.open(inMemory: true)
        await library.useClock(day(0))
        try await library.saveFeed(sweepFeed(1...3), for: sweepShow)
        try await library.addSubscription(sweepShow, feedURL: URL(string: sweepShow.rawValue)!)
        await library.useClock(day(30))
        try await library.saveFeed(sweepFeed(1...6), for: sweepShow)
        try await library.triage(sweepShow)
        // The phone's row arrives: the listener queued episode 5 before this iPad's refresh placed it.
        await library.useClock(day(10))
        try await library.insertStateForTesting(sweepEpisode(5), place: .queue, queuePosition: 1)

        #expect(try await library.place(of: sweepEpisode(5)) == .queue)
        try await library.setProgress(sweepEpisode(5), to: 90)
        try await library.mergeDuplicates()
        #expect(try await library.progress(of: sweepEpisode(5)) == 90)
    }
}

// MARK: Player: each episode keeps its own position through a switch

@MainActor
struct SweepPlayerSwitchTests {
    @Test func aTickFromThePlayingEpisodeDoesNotMoveTheNextOne() async throws {
        let (library, player, engine, episodes) = try await sweepPlayer(
            feedXML: rss(
                item("a", date: "Wed, 04 Nov 2026 10:00:00 GMT", duration: "3000")
                    + item("b", date: "Wed, 28 Oct 2026 10:00:00 GMT", duration: "3000")))
        let (a, b) = (episodes[0], episodes[1])
        try await player.play(a.key)
        engine.onTime?(1390, 3000)
        await settle(library)

        // A keeps playing while B is prepared, and reports its time between the player's library calls.
        let switching = Task { try await player.play(b.key) }
        while engine.loaded?.url != b.audioURL {
            engine.onTime?(1391, 3000)
            await Task.yield()
        }
        try await switching.value
        await settle(library)

        #expect(engine.loaded?.url == b.audioURL)
        #expect(engine.loaded?.position == 0)
        #expect(try await library.progress(of: b.key) == 0)
    }

    @Test func aLoadGivesWayToAnEpisodeThatStartsWhileItReads() async throws {
        let (library, player, engine, episodes) = try await sweepPlayer(
            feedXML: rss(item("a", date: "Wed, 04 Nov 2026 10:00:00 GMT", duration: "3000")))
        let a = episodes[0]
        // The next episode starts after one ends, and the bar under the tabs asks to load it paused meanwhile.
        let starting = Task { try await player.play(a.key) }
        for _ in 0..<3 { _ = try await library.queue() }
        try await player.load(a.key)
        try await starting.value
        await settle(library)

        #expect(engine.loadCount == 1)
        #expect(player.isPlaying)
    }
}

// MARK: A feed length of 0 is unknown

@MainActor
struct SweepZeroDurationTests {
    private let xml = rss(
        item(
            "zero", date: "Wed, 04 Nov 2026 10:00:00 GMT", duration: "0",
            notes: "<p>0:00 Intro</p><p>10:00 Main topic</p>")
            + item("other", date: "Wed, 28 Oct 2026 10:00:00 GMT", duration: "1800"))

    @Test func showNotesChaptersSurviveAZeroDuration() async throws {
        let (_, player, _, episodes) = try await sweepPlayer(feedXML: xml)
        #expect(episodes[0].duration == nil)
        try await player.play(episodes[0].key)
        #expect(player.chapters.map(\.start) == [0, 600])
    }

    @Test func aLoadedEpisodeWithAZeroDurationIsNotMarkedPlayed() async throws {
        let (library, player, _, episodes) = try await sweepPlayer(feedXML: xml)
        let (zero, other) = (episodes[0].key, episodes[1].key)
        try await library.addToQueue(zero)
        try await library.addToQueue(other)
        try await library.setProgress(zero, to: 1500)
        // The app opens with 25 minutes heard: it loads the episode paused, then the listener plays another one.
        try await player.load(zero)
        try await player.play(other)
        #expect(try await library.place(of: zero) == .queue)
    }
}

// MARK: A moved show is followed once

private final class SweepStub: URLProtocol {
    static let released = Mutex(false)

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        let url = request.url!
        let released = Self.released.withLock { $0 }
        let body: String
        var delay: TimeInterval = 0
        switch (url.host() ?? "", url.lastPathComponent) {
        case ("example.com", "old.xml"):
            body = rss(
                item("m1", date: "Wed, 04 Nov 2026 10:00:00 GMT"),
                extra: "<itunes:new-feed-url>https://new.example.com/moved.xml</itunes:new-feed-url>")
        case ("new.example.com", "moved.xml"):
            body = rss(item("m1", date: "Wed, 04 Nov 2026 10:00:00 GMT"))
        case ("a.example.com", _):
            delay = 0.3
            body = rss(
                (released ? item("a2", date: "Tue, 01 Dec 2026 06:00:00 GMT") : "")
                    + item("a1", date: "Tue, 24 Nov 2026 06:00:00 GMT"))
        case ("b.example.com", _):
            body = rss(
                (released ? item("b2", date: "Tue, 01 Dec 2026 07:00:00 GMT") : "")
                    + item("b1", date: "Tue, 24 Nov 2026 07:00:00 GMT"))
        default:
            body = rss(item("c1", date: "Tue, 24 Nov 2026 05:00:00 GMT"))
        }
        nonisolated(unsafe) let me = self
        let respond: @Sendable () -> Void = {
            let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)!
            me.client?.urlProtocol(me, didReceive: response, cacheStoragePolicy: .notAllowed)
            me.client?.urlProtocol(me, didLoad: Data(body.utf8))
            me.client?.urlProtocolDidFinishLoading(me)
        }
        if delay > 0 {
            DispatchQueue.global().asyncAfter(deadline: .now() + delay, execute: respond)
        } else {
            respond()
        }
    }
}

private func sweepService() throws -> (FeedService, Library) {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [SweepStub.self]
    let library = try Library.open(inMemory: true)
    let failures = FollowFailures(defaults: UserDefaults(suiteName: UUID().uuidString)!)
    return (
        FeedService(
            library: library, fetcher: FeedFetcher(session: URLSession(configuration: config)), failures: failures),
        library
    )
}

@Suite(.serialized) struct SweepFeedServiceTests {
    @Test func followingTheNewAddressOfAMovedShowIsAlreadyFollowed() async throws {
        let (service, library) = try sweepService()
        let old = URL(string: "https://example.com/old.xml")!
        _ = try await service.subscribe(to: old)
        try await service.refreshAll()
        #expect(try await library.subscriptions().first?.feedURL == URL(string: "https://new.example.com/moved.xml"))

        // Apple's directory now lists the show at its new address, so Find Shows offers Follow.
        let outcome = try await service.subscribe(to: URL(string: "https://new.example.com/moved.xml")!)
        #expect(outcome == .alreadySubscribed(ShowKey(feedURL: old)!))
        #expect(try await library.subscriptions().count == 1)
    }

    @Test func importingAMovedShowWithAStarStarsTheFollowedShow() async throws {
        let (service, library) = try sweepService()
        _ = try await service.subscribe(to: URL(string: "https://example.com/old.xml")!)
        try await service.refreshAll()

        let listed = DirectoryShow(id: "1", title: "Sweep", feedURL: URL(string: "https://new.example.com/moved.xml")!)
        _ = await service.importShows([listed], starring: ["1"])
        #expect(try await library.subscriptions().map(\.starred) == [true])
    }

    // MARK: Play next releases of one refresh go in release order

    @Test func twoPlayNextReleasesInOneRefreshPutTheLaterReleaseHigher() async throws {
        SweepStub.released.withLock { $0 = false }
        let (service, library) = try sweepService()
        let showA = URL(string: "https://a.example.com/feed")!
        let showB = URL(string: "https://b.example.com/feed")!
        let showC = URL(string: "https://c.example.com/feed")!
        for url in [showC, showA, showB] { _ = try await service.subscribe(to: url) }
        let keyA = ShowKey(feedURL: showA)!
        let keyB = ShowKey(feedURL: showB)!
        let keyC = ShowKey(feedURL: showC)!
        func ep(_ guid: String, _ show: ShowKey) -> EpisodeKey {
            EpisodeKey(show: show, guid: guid, audioURL: URL(string: "https://cdn.example.com/\(guid).mp3")!)
        }
        try await library.addToQueue(ep("c1", keyC))
        try await library.setLevel(keyA, to: .playNext)
        try await library.setLevel(keyB, to: .playNext)

        // A releases at 6:00 and B at 7:00, before the morning's refresh. A's server answers more slowly.
        SweepStub.released.withLock { $0 = true }
        try await service.refreshAll()
        SweepStub.released.withLock { $0 = false }

        #expect(try await library.queue() == [ep("c1", keyC), ep("b2", keyB), ep("a2", keyA)])
    }
}

// MARK: Easy Resume leaves an episode that started meanwhile alone

@MainActor
struct SweepEasyResumeSwitchTests {
    @Test func easyResumeDoesNotSeekAnEpisodeStartedWhileItRead() async throws {
        let clock = TestClock()
        let file = URL(filePath: "/tmp/sweep-a.mp3")
        let xml = rss(
            item("a", date: "Wed, 04 Nov 2026 10:00:00 GMT", duration: "3000")
                + item("b", date: "Wed, 28 Oct 2026 10:00:00 GMT", duration: "3000"))
        var aKey: EpisodeKey?
        let (library, player, engine, episodes) = try await sweepPlayer(
            feedXML: xml, localFile: { key, _ in key == aKey ? file : nil }, clock: clock)
        let (a, b) = (episodes[0], episodes[1])
        aKey = a.key

        try await player.play(a.key)
        engine.onTime?(1390, 3000)
        try await player.pause()
        clock.advance(days: 10.0 / 1440)
        engine.inFile = speech(from: 1366, to: 1390, quiet: [1386.9...1387.09])
        engine.holdFileRead = true

        let resuming = Task { try await player.resume() }
        for _ in 0..<50 where !engine.fileReadStarted {
            await Task.yield()
            _ = try? await library.queue()
        }
        #expect(engine.fileReadStarted)
        // The listener taps another episode while Easy Resume reads the file.
        try await player.play(b.key)
        engine.releaseFileRead()
        try await resuming.value

        #expect(player.episode?.key == b.key)
        #expect(engine.seekedTo == nil)
        #expect(player.position == 0)
    }
}

// MARK: A download survives a new file type

struct SweepDownloadTests {
    @Test func aDownloadedEpisodeWhoseAudioExtensionChangesIsFoundOrDownloadedAgain() throws {
        let folder = FileManager.default.temporaryDirectory.appending(
            path: UUID().uuidString, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let store = DownloadStore(folder: folder)
        let downloaded = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try Data("audio".utf8).write(to: downloaded)
        let key = sweepEpisode(1)
        try store.save(downloaded, for: key, audioURL: URL(string: "https://cdn.example.com/1.m4a")!)

        // A refresh keeps the GUID but the enclosure is now an MP3.
        let now = URL(string: "https://cdn.example.com/1.mp3")!
        let plan = DownloadPlan.make(queue: [key], keep: 3, files: store.stems(), running: [])
        #expect(store.localFile(for: key, audioURL: now) != nil || plan.start == [key])
    }
}

// MARK: A show the listener doesn't follow keeps its own speed and voice boost

struct SweepUnfollowedShowSettingsTests {
    @Test func aSharedFileKeepsItsOwnSpeedAndVoiceBoost() async throws {
        let library = try Library.open(inMemory: true)
        try await library.addSharedEpisode(
            id: "1", title: "Interview", duration: 600, audioURL: URL(string: "casterr-shared://1.m4a")!)

        try await library.setSpeedOverride(.shared, to: PlaybackSpeed(2.0))
        try await library.setVoiceBoostOverride(.shared, to: true)

        #expect(try await library.effectiveSpeed(for: .shared) == PlaybackSpeed(2.0))
        #expect(try await library.effectiveVoiceBoost(for: .shared))
    }

    @Test func aShowsOwnSpeedComesAlongWhenItIsFollowed() async throws {
        let library = try Library.open(inMemory: true)
        try await library.saveFeed(sweepFeed(1...2), for: sweepShow)
        try await library.setSpeedOverride(sweepShow, to: PlaybackSpeed(1.5))

        try await library.addSubscription(sweepShow, feedURL: URL(string: sweepShow.rawValue)!)

        #expect(try await library.subscriptions().first?.speedOverride == PlaybackSpeed(1.5))
        try await library.setSpeedOverride(sweepShow, to: nil)
        #expect(try await library.effectiveSpeed(for: sweepShow) == .normal)
    }

    @Test func aShowsOwnSpeedAndVoiceBoostStayWhenItIsUnfollowed() async throws {
        let library = try Library.open(inMemory: true)
        try await library.saveFeed(sweepFeed(1...2), for: sweepShow)
        try await library.addSubscription(sweepShow, feedURL: URL(string: sweepShow.rawValue)!)
        try await library.setSpeedOverride(sweepShow, to: PlaybackSpeed(1.5))
        try await library.setVoiceBoostOverride(sweepShow, to: true)

        try await library.removeSubscription(sweepShow)

        #expect(try await library.effectiveSpeed(for: sweepShow) == PlaybackSpeed(1.5))
        #expect(try await library.effectiveVoiceBoost(for: sweepShow))
    }

    @Test func aSharedFileIsTheListenersOwnMove() async throws {
        let library = try Library.open(inMemory: true)
        let key = try await library.addSharedEpisode(
            id: "1", title: "Interview", duration: 600, audioURL: URL(string: "casterr-shared://1.m4a")!)
        #expect(try await library.lastMove(of: key) == LastMove(reason: .listener))
    }
}
