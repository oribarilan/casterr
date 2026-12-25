import Foundation
import Observation
import os

/// The audio path. The app uses an AVPlayer implementation; tests use a fake.
@MainActor
public protocol AudioEngine: AnyObject {
    /// Called with (position, duration) as playback advances.
    var onTime: ((TimeInterval, TimeInterval?) -> Void)? { get set }
    var onEnd: (() -> Void)? { get set }
    var onFailure: ((any Error) -> Void)? { get set }
    /// Called with the loaded URL and the chapters embedded in its audio file, when it has any.
    var onChapters: ((URL, [Chapter]) -> Void)? { get set }
    /// Called with true while the engine is told to play but waits for audio data, as a stream does at its start or
    /// in a stall, and with false once audio flows or it pauses.
    var onWaiting: ((Bool) -> Void)? { get set }

    func load(_ url: URL, at position: TimeInterval)
    func play(rate: Double)
    func pause()
    /// `exact` lands on the target itself, slower on long streams; otherwise the engine may land nearby.
    func seek(to position: TimeInterval, exact: Bool)
    /// What the engine heard between two media times, oldest first. Empty when it has nothing.
    func loudness(from start: TimeInterval, to end: TimeInterval) -> [Loudness]
    /// The loudness of a stretch of a downloaded file, read from the file. Empty when it can't be read.
    func loudness(ofFile file: URL, from start: TimeInterval, to end: TimeInterval) async -> [Loudness]
    /// Evens out loud and quiet voices from now on, including in episodes loaded later.
    func setVoiceBoost(_ isOn: Bool)
}

public enum SleepTimer: Equatable, Sendable {
    case duration(Duration)
    /// Pauses when the next chapter starts, or at the episode's end in the last chapter.
    case endOfChapter
    case endOfEpisode
}

/// Plays Queue item 1, saves progress, applies the played rule, and runs the sleep timer.
@MainActor @Observable
public final class Player {
    public static let skipForwardSeconds: TimeInterval = 30
    public static let skipBackSeconds: TimeInterval = 15
    static let progressSaveInterval: TimeInterval = 5

    public private(set) var episode: EpisodeInfo?
    public private(set) var show: ShowInfo?
    public private(set) var isPlaying = false
    /// The engine waits for audio data. Read `isLoading`, which also needs a play.
    private var isWaiting = false
    /// Play was pressed, but no audio flows yet: a stream starting or stalled.
    public var isLoading: Bool { isPlaying && isWaiting }
    public private(set) var position: TimeInterval = 0
    public private(set) var duration: TimeInterval?
    public private(set) var speed: PlaybackSpeed = .normal
    /// From the audio file, or else from the show notes. Empty when the episode has none.
    public private(set) var chapters: [Chapter] = []
    public private(set) var voiceBoost = false
    public private(set) var sleepTimer: SleepTimer?
    /// When a duration timer pauses playback. Nil with no timer or the end-of-episode timer.
    public private(set) var sleepTimerEndsAt: Date?
    public private(set) var errorMessage: String?
    /// When the last Queue episode played to its end with nothing after it. Not set when the
    /// end-of-episode sleep timer stopped playback.
    public private(set) var queueRanOutAt: Date?
    /// When Easy Resume last went back further than after a quick break, because the listener was away a while.
    public private(set) var wentFurtherBackAt: Date?

    private let library: Library
    private let engine: any AudioEngine
    private let sleep: @Sendable (Duration) async throws -> Void
    private let localFile: (EpisodeKey, URL) -> URL?
    private let pauses: PauseMemory
    private let now: () -> Date
    private static let log = Logger(subsystem: "sh.oribi.Casterr", category: "easy-resume")
    private var lastSavedPosition: TimeInterval = 0
    /// What the engine loaded: the downloaded file, or else the stream.
    public private(set) var loadedURL: URL?
    private var sleepTask: Task<Void, Never>?
    /// Where the chapter timer pauses: the next chapter's start. Nil in the last chapter, which ends with the episode.
    private var chapterTimerEnd: TimeInterval?
    /// Where and when playing audio paused, kept for Easy Resume, and in `pauses` so it outlives the app. Set only by
    /// a pause of playing audio, so a second pause changes nothing and a late time report can't move it; a seek,
    /// another episode, or the next play clears it.
    @ObservationIgnored private var lastPause: PauseMemory.Pause? {
        didSet {
            if let lastPause { pauses.remember(lastPause) } else if oldValue != nil { pauses.forget() }
        }
    }
    /// Counts seeks, so Easy Resume doesn't undo one made while it read the file.
    @ObservationIgnored private var seeks = 0
    /// The loaded audio failed. A failed item never plays again, so the next play loads the audio again.
    private var audioFailed = false

    public init(
        library: Library,
        engine: any AudioEngine,
        sleep: @escaping @Sendable (Duration) async throws -> Void = { try await Task.sleep(for: $0) },
        localFile: @escaping (EpisodeKey, URL) -> URL? = { _, _ in nil },
        pauses: PauseMemory = PauseMemory(),
        now: @escaping () -> Date = { .now }
    ) {
        self.library = library
        self.engine = engine
        self.sleep = sleep
        self.localFile = localFile
        self.pauses = pauses
        self.now = now
        engine.onTime = { [weak self] position, duration in self?.timeChanged(position, duration) }
        engine.onEnd = { [weak self] in Task { await self?.episodeEnded() } }
        engine.onFailure = { [weak self] error in self?.failed(error) }
        engine.onWaiting = { [weak self] waiting in self?.isWaiting = waiting }
        engine.onChapters = { [weak self] url, chapters in
            guard let self, url == self.loadedURL, !chapters.isEmpty else { return }
            self.chapters = chapters
            self.anchorChapterTimer()
        }
    }

    // MARK: Commands

    /// Moves the episode to the top of the Queue and plays it from its saved position.
    /// Leaving another episode with less than a minute to go marks that one played.
    public func play(_ key: EpisodeKey) async throws {
        try await saveProgress()
        if let left = episode, left.key != key, PlayedRule.isPlayed(position: position, duration: duration) {
            try await library.markPlayed(left.key)
        }
        try await library.moveToTop(key)
        try await start(key)
    }

    /// Loads the episode paused at its saved position, as the listener left it, without playing it. Loading isn't
    /// a play: the first press of play is. Easy Resume applies only if the listener paused this episode here, at
    /// this position, before the app closed. An episode that starts while this one is read stays.
    public func load(_ key: EpisodeKey) async throws {
        let kept = pauses.pause
        guard try await prepare(key, givingWay: true) else { return }
        isPlaying = false
        if let kept, kept.episodeKey == key.rawValue, abs(kept.position - position) < 1 { lastPause = kept }
    }

    /// Resumes, or starts Queue item 1 when nothing is loaded.
    public func resume() async throws {
        if let episode {
            if audioFailed {
                try await saveProgress()
                guard try await prepare(episode.key) else { return }
            }
            try await library.recordPlayStart(episode.key)
            if let pause = lastPause {
                lastPause = nil
                // Play shows as pressed at once, while Easy Resume may read the file.
                isPlaying = true
                await easyResume(from: pause)
                guard isPlaying, self.episode?.key == episode.key else { return }
            }
            engine.play(rate: speed.value)
            isPlaying = true
        } else if let first = try await library.playableQueue().first {
            try await start(first)
        }
    }

    public func pause() async throws {
        let wasPlaying = isPlaying
        engine.pause()
        isPlaying = false
        if wasPlaying, let episode {
            lastPause = PauseMemory.Pause(episodeKey: episode.key.rawValue, position: position, at: now())
        }
        try await saveProgress()
    }

    public func togglePlayPause() async throws {
        if isPlaying { try await pause() } else { try await resume() }
    }

    public var chapterProgress: ChapterProgress {
        ChapterProgress(chapters: chapters, position: position, duration: duration)
    }

    public var currentChapter: Chapter? {
        chapterProgress.current.map { chapters[$0] }
    }

    /// How much of the episode has been heard, 0 to 1. Nil while the length is unknown.
    public var fractionHeard: Double? {
        duration.flatMap { $0 > 0 ? min(max(position / $0, 0), 1) : nil }
    }

    /// Whole minutes left in the episode, rounded up and at least 1. Nil while the length is unknown.
    public var minutesLeft: Int? {
        duration.map { max(1, Int((($0 - position) / 60).rounded(.up))) }
    }

    /// Stops and forgets the episode if it's the one loaded, for when it's deleted. Nothing else starts.
    public func unload(_ key: EpisodeKey) {
        guard episode?.key == key else { return }
        engine.pause()
        isPlaying = false
        lastPause = nil
        episode = nil
        show = nil
        chapters = []
        position = 0
        duration = nil
        loadedURL = nil
    }

    /// Moves to the chapter's start, exactly (a quick seek can land seconds into it), and keeps playing or paused.
    public func jump(to chapter: Chapter) {
        seek(to: chapter.start, exact: true)
    }

    public func skipForward() { seek(to: position + Self.skipForwardSeconds) }
    public func skipBack() { seek(to: position - Self.skipBackSeconds) }

    public func seek(to target: TimeInterval, exact: Bool = false) {
        let upper = duration ?? .greatestFiniteMagnitude
        position = min(max(target, 0), upper)
        lastPause = nil
        seeks += 1
        engine.seek(to: position, exact: exact)
        // After a seek, "this chapter" is the one playback landed in.
        anchorChapterTimer()
    }

    /// Moves back to a silence before the pause, further back the longer the listener was away. The audio comes from
    /// what the engine heard, or else from the downloaded file; a stream the engine no longer holds stays put.
    private func easyResume(from pause: PauseMemory.Pause) async {
        let seeksBefore = seeks
        let away = now().timeIntervalSince(pause.at)
        let step = EasyResume.step(isOn: (try? await library.easyResume()) ?? true, away: away)
        let start = max(0, pause.position - EasyResume.lookBack)
        var readings = engine.loudness(from: start, to: pause.position)
        var source = "memory"
        if (readings.first?.time ?? .infinity) > start + 1 {
            if let file = loadedURL, file.isFileURL {
                readings = await engine.loudness(ofFile: file, from: start, to: pause.position)
                source = "the file"
            } else {
                source = readings.isEmpty ? "nowhere" : "memory, in part"
            }
        }
        let point = EasyResume.resumePoint(pausedAt: pause.position, readings: readings, step: step)
        if away >= 60 * 60 {
            Self.log.info(
                "Easy Resume after \(Int(away / 60)) min: \(readings.count) readings from \(source, privacy: .public), back \(pause.position - point, format: .fixed(precision: 1)) s"
            )
        }
        // Another episode may have started while the file was read.
        guard isPlaying, seeks == seeksBefore, episode?.key.rawValue == pause.episodeKey else { return }
        if point != pause.position { seek(to: point, exact: true) }
        if case .window(let window) = step, window != EasyResume.short,
            pause.position - point > EasyResume.short.farthest
        {
            wentFurtherBackAt = now()
        }
    }

    /// How loud the audio is over the last quarter second, and over the same quarter second a tenth of a second
    /// earlier, each 0 to 1 against the loudest moment of the last 3 seconds. Quarter seconds follow words rather
    /// than every syllable; the slight lag makes the mini player's two bars ripple instead of moving as one.
    /// Both are 0 while paused.
    public func levels() -> (now: Double, before: Double) {
        guard isPlaying else { return (0, 0) }
        let readings = engine.loudness(from: position - 5, to: position + 5)
        guard let latest = readings.last?.time,
            let peak = readings.filter({ $0.time > latest - 3 }).map(\.level).max(), peak > 0
        else { return (0, 0) }
        func mean(_ from: TimeInterval, _ to: TimeInterval) -> Double {
            let slice = readings.filter { $0.time > latest - from && $0.time <= latest - to }.map(\.level)
            return slice.isEmpty ? 0 : Double(min(1, slice.reduce(0, +) / Float(slice.count) / peak))
        }
        return (mean(0.25, -1), mean(0.35, 0.1))
    }

    private func setSpeed(_ newSpeed: PlaybackSpeed) {
        speed = newSpeed
        if isPlaying { engine.play(rate: speed.value) }
    }

    /// Re-reads the effective speed after the global speed or a show override changed.
    public func reloadSpeed() async throws {
        guard let episode else { return }
        setSpeed(try await library.effectiveSpeed(for: episode.showKey))
    }

    /// Re-reads the effective voice boost after the global setting or a show's choice changed.
    public func reloadVoiceBoost() async throws {
        guard let episode else { return }
        setVoiceBoost(try await library.effectiveVoiceBoost(for: episode.showKey))
    }

    private func setVoiceBoost(_ isOn: Bool) {
        voiceBoost = isOn
        engine.setVoiceBoost(isOn)
    }

    /// Saves the current position. The app also calls this on interruption and when going to the background.
    public func saveProgress() async throws {
        guard let episode else { return }
        try await library.setProgress(episode.key, to: position)
        lastSavedPosition = position
    }

    public func setSleepTimer(_ timer: SleepTimer?) {
        sleepTask?.cancel()
        sleepTask = nil
        sleepTimer = timer
        sleepTimerEndsAt = nil
        anchorChapterTimer()
        guard case .duration(let length) = timer else { return }
        sleepTimerEndsAt = .now + TimeInterval(length.components.seconds)
        sleepTask = Task { [sleep] in
            do { try await sleep(length) } catch { return }
            try? await self.sleepTimerFired()
        }
    }

    private func anchorChapterTimer() {
        chapterTimerEnd = sleepTimer == .endOfChapter ? chapters.first { $0.start > position }?.start : nil
    }

    // MARK: Engine events

    private func start(_ key: EpisodeKey) async throws {
        guard try await prepare(key) else { return }
        try await library.recordPlayStart(key)
        engine.play(rate: speed.value)
        isPlaying = true
    }

    /// Loads the episode at its saved position with its show's speed, chapters, and voice boost, ready to play.
    @discardableResult
    private func prepare(_ key: EpisodeKey, givingWay: Bool = false) async throws -> Bool {
        let before = episode?.key
        guard let info = try await library.episode(key) else { return false }
        let show = try await library.show(info.showKey)
        let saved = try await library.progress(of: key)
        let speed = try await library.effectiveSpeed(for: info.showKey)
        let boost = try await library.effectiveVoiceBoost(for: info.showKey)
        // A load that only shows the paused episode must not replace one that started meanwhile.
        if givingWay, episode?.key != before { return false }
        // Nothing waits from here to the load: the episode that still plays reports its time once a second, and a
        // report in between would move this episode to that one's position.
        episode = info
        self.show = show
        errorMessage = nil
        audioFailed = false
        lastPause = nil
        position = saved
        lastSavedPosition = saved
        duration = info.duration
        self.speed = speed
        chapters = ShowNotesChapters.parse(info.summary ?? "", duration: info.duration)
        setVoiceBoost(boost)
        let url = localFile(info.key, info.audioURL) ?? info.audioURL
        loadedURL = url
        engine.load(url, at: position)
        return true
    }

    private func timeChanged(_ newPosition: TimeInterval, _ newDuration: TimeInterval?) {
        position = newPosition
        if let newDuration { duration = newDuration }
        if let end = chapterTimerEnd, position >= end {
            chapterTimerEnd = nil
            Task { try? await sleepTimerFired() }
        }
        if abs(position - lastSavedPosition) >= Self.progressSaveInterval {
            Task { try? await saveProgress() }
        }
    }

    func episodeEnded() async {
        guard let finished = episode else { return }
        isPlaying = false
        if let duration { position = duration }
        try? await saveProgress()
        // Reaching the end always counts as played, even when the duration was never known.
        try? await library.markPlayed(finished.key)
        episode = nil
        await handOver()
    }

    /// The listener took the loaded episode out of the Queue (Played, Remove, Unfollow), so it's done, as at its end:
    /// a playing one hands over to the next Queue episode, and a paused one unloads with nothing started.
    /// The app calls this after each change to episodes or follows.
    public func letGoIfUnqueued() async {
        guard let loaded = episode, (try? await library.place(of: loaded.key)) != .queue else { return }
        let wasPlaying = isPlaying
        try? await saveProgress()
        unload(loaded.key)
        if wasPlaying { await handOver() }
    }

    /// After an episode is done: an end-of-episode or end-of-chapter timer stops here, or else the next Queue
    /// episode starts.
    private func handOver() async {
        if sleepTimer == .endOfEpisode || sleepTimer == .endOfChapter {
            sleepTimer = nil
            return
        }
        if let next = try? await library.playableQueue().first {
            try? await start(next)
        } else {
            queueRanOutAt = .now
        }
    }

    private func sleepTimerFired() async throws {
        sleepTimer = nil
        sleepTimerEndsAt = nil
        sleepTask = nil
        try await pause()
    }

    private func failed(_ error: any Error) {
        isPlaying = false
        audioFailed = true
        errorMessage = PlaybackProblem(error).message
    }
}
