import Foundation

public enum SubscribeError: Error, Equatable {
    /// Not an http or https URL.
    case invalidURL
    /// The URL doesn't return a parsable feed with audio episodes.
    case notAPodcast
    /// The server answered with an error status, or the request failed while the phone was online.
    case unreachable
    /// The phone has no connection.
    case offline

    /// Whether a failed follow offers Report a Bug. Not for the listener's connection or a mistyped address.
    public var offersReport: Bool {
        switch self {
        case .notAPodcast, .unreachable: true
        case .invalidURL, .offline: false
        }
    }
}

extension SubscribeError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .invalidURL: "That isn't a web address."
        case .notAPodcast: "That feed isn't a podcast Casterr can read."
        case .unreachable: "Couldn't reach the show's feed. Check your connection, or try again later."
        case .offline: "You're offline. Connect and try again."
        }
    }
}

/// A failed fetch or parse: what it means for a follow, and the `URLError` code or HTTP status when there is one.
struct FetchFailure: Error {
    let error: SubscribeError
    let code: Int?

    /// The codes that mean the phone has no connection. Any other network error, such as iOS refusing plain http
    /// (-1022) or a certificate it doesn't trust, means the feed couldn't be reached.
    static let offlineCodes: Set<URLError.Code> = [
        .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed, .internationalRoamingOff,
    ]
}

public enum SubscribeOutcome: Equatable, Sendable {
    case subscribed(ShowKey)
    case alreadySubscribed(ShowKey)

    /// The followed show. After a feed moved, it isn't the key of the address that was asked for.
    public var showKey: ShowKey {
        switch self {
        case .subscribed(let key), .alreadySubscribed(let key): key
        }
    }
}

public struct OPMLImportReport: Equatable, Sendable, Identifiable {
    public struct Failure: Equatable, Sendable {
        public var title: String?
        public var url: String?
        public var reason: String
    }

    public var subscribed: [ShowKey] = []
    public var alreadySubscribed: [ShowKey] = []
    public var failures: [Failure] = []

    /// Tells one report from another, so the app can show it in a sheet.
    public var id: String { "\(subscribed.count)|\(alreadySubscribed.count)|\(failures.count)" }
}

/// Subscribing, importing, refreshing and unsubscribing: the feed side of `Library`.
public struct FeedService: Sendable {
    static let maxConcurrentFetches = 6
    /// Apple's search allows about 20 calls a minute.
    static let appleLookupRetry: TimeInterval = 7 * 24 * 60 * 60

    let library: Library
    let fetcher: FeedFetcher
    let failures: FollowFailures

    public init(library: Library, fetcher: FeedFetcher = FeedFetcher(), failures: FollowFailures = FollowFailures()) {
        self.library = library
        self.fetcher = fetcher
        self.failures = failures
    }

    /// Fetches and parses the feed before subscribing at `level`, then places the newest episode by that level.
    public func subscribe(to url: URL, level: TriageLevel = .inbox) async throws -> SubscribeOutcome {
        guard let key = ShowKey(feedURL: url) else { throw SubscribeError.invalidURL }
        if let followed = try await library.followedShow(at: url) { return .alreadySubscribed(followed) }

        let feed: ParsedShow
        do {
            feed = try await load(url)
        } catch {
            failures.record(BugReport.FeedErrorKind(saved: Self.describe(error.error)), code: error.code)
            throw error.error
        }
        try await library.saveFeed(feed, for: key)
        guard try await library.addSubscription(key, feedURL: url) else { return .alreadySubscribed(key) }
        if level != .inbox { try await library.setLevel(key, to: level) }
        try await library.triage(key)
        return .subscribed(key)
    }

    /// Fetches and saves a show's feed without following it, so its page can list the episodes.
    public func preview(_ url: URL) async throws -> ShowKey {
        guard let key = ShowKey(feedURL: url) else { throw SubscribeError.invalidURL }
        let feed = try await fetchAndParse(url)
        try await library.saveFeed(feed, for: key)
        if try await !library.isSubscribed(key) { try await library.setFeedURL(url, for: key) }
        return key
    }

    /// Plays next the episode an Apple Podcasts link pointed to: the one the listener already has with the same GUID,
    /// or else the one in its feed, saved without subscribing. Nil when the feed doesn't have it; nothing changes then.
    public func playNext(_ found: DirectoryEpisode) async throws -> EpisodeKey? {
        if let guid = found.guid, let existing = try await library.episodeKey(withGUID: guid) {
            try await library.playNextByListener(existing)
            return existing
        }
        guard let showKey = ShowKey(feedURL: found.feedURL) else { return nil }
        let feed = try await fetchAndParse(found.feedURL)
        guard
            let episode = feed.episodes.first(where: { found.guid != nil && $0.guid == found.guid })
                ?? feed.episodes.first(where: { found.audioURL != nil && $0.audioURL == found.audioURL })
        else { return nil }
        try await library.saveFeed(feed, for: showKey)
        if try await !library.isSubscribed(showKey) { try await library.setFeedURL(found.feedURL, for: showKey) }
        let key = EpisodeKey(show: showKey, guid: episode.guid, audioURL: episode.audioURL)
        try await library.playNextByListener(key)
        return key
    }

    /// Subscribes to every feed in the file. One bad feed doesn't stop the others.
    public func importOPML(_ data: Data) async throws -> OPMLImportReport {
        let opml = try OPMLParser.parse(data)
        var report = OPMLImportReport()
        report.failures = opml.invalidEntries.map { entry in
            let address: String? = if case .invalidURL(let address) = entry.reason { address } else { nil }
            return .init(title: entry.title, url: address, reason: Self.describe(entry.reason))
        }

        let results = await forEach(opml.feeds) { feed -> (OPMLFeed, Result<SubscribeOutcome, any Error>) in
            do {
                return (feed, .success(try await subscribe(to: feed.url)))
            } catch {
                return (feed, .failure(error))
            }
        }
        for (feed, result) in results {
            switch result {
            case .success(.subscribed(let key)): report.subscribed.append(key)
            case .success(.alreadySubscribed(let key)): report.alreadySubscribed.append(key)
            case .failure(let error):
                report.failures.append(
                    .init(title: feed.title, url: feed.url.absoluteString, reason: Self.describe(error)))
            }
        }
        return report
    }

    /// Follows the shows chosen in the Apple Podcasts import list, several at a time. A starred show follows at
    /// Auto-queue and gets its star, as it does from Find Shows. One show that fails doesn't stop the others.
    public func importShows(_ shows: [DirectoryShow], starring starred: Set<String>) async -> OPMLImportReport {
        let results = await forEach(shows) { show -> (DirectoryShow, Result<SubscribeOutcome, any Error>) in
            let star = starred.contains(show.id)
            do {
                let outcome = try await subscribe(to: show.feedURL, level: star ? .autoQueue : .inbox)
                if star { try await library.setStarred(outcome.showKey, true) }
                return (show, .success(outcome))
            } catch {
                return (show, .failure(error))
            }
        }
        var report = OPMLImportReport()
        // In the list's order, not the order the feeds answered.
        let order = Dictionary(shows.enumerated().map { ($1.id, $0) }, uniquingKeysWith: { first, _ in first })
        for (show, result) in results.sorted(by: { order[$0.0.id, default: 0] < order[$1.0.id, default: 0] }) {
            switch result {
            case .success(.subscribed(let key)): report.subscribed.append(key)
            case .success(.alreadySubscribed(let key)): report.alreadySubscribed.append(key)
            case .failure(let error):
                report.failures.append(
                    .init(title: show.title, url: show.feedURL.absoluteString, reason: Self.describe(error)))
            }
        }
        return report
    }

    /// Refreshes every subscribed feed and triages its new episodes, then expires the Inbox.
    /// A failing feed records its error and doesn't stop the others. Returns what moved.
    /// `progress` hears how many shows are checked out of how many, starting at 0.
    @discardableResult
    public func refreshAll(
        progress: @escaping @Sendable (_ done: Int, _ total: Int) -> Void = { _, _ in }
    ) async throws -> RefreshSummary {
        let subscriptions = try await library.subscriptions()
        progress(0, subscriptions.count)
        let fetched = await forEach(
            subscriptions,
            onEach: { progress($0, subscriptions.count) },
            { subscription in await fetch(subscription) }
        )
        // After every feed has answered, so the order of new episodes doesn't depend on which answered first.
        var summary = try await library.triage(fetched.compactMap(\.self))
        summary.expired = try await library.expireInbox()
        return summary
    }

    /// Looks up the Apple Podcasts ID of one show that has none, so that its links never hold a feed address. The
    /// ID is kept only when Apple lists the show with the same feed. A show that Apple doesn't list that way, such
    /// as a private feed, is asked about again after `appleLookupRetry`. Returns whether Apple lists the show, or
    /// nil when no show is waiting or the search failed. One show a call: Apple limits its search, so the caller
    /// waits between calls.
    public func findAppleID(directory: AppleDirectory = AppleDirectory(), now: Date = .now) async -> Bool? {
        let waiting = try? await library.showsWithoutAppleID(lookedUpBefore: now - Self.appleLookupRetry, limit: 1)
        guard let show = waiting?.first, let results = try? await directory.search(show.title) else { return nil }
        let match = results.first { ShowKey(feedURL: $0.feedURL).map(show.feeds.contains) ?? false }
        // A show that can't be marked would be asked about for ever.
        guard (try? await library.setAppleID(match?.id, for: show.key, at: now)) != nil else { return nil }
        return match != nil
    }

    /// Inbox episodes move to the archive, and queued ones too when `removingQueued`, apart from `playing`.
    /// The feed is no longer refreshed.
    public func unsubscribe(_ key: ShowKey, removingQueued: Bool = false, keeping playing: EpisodeKey? = nil)
        async throws
    {
        try await library.removeSubscription(key, removingQueued: removingQueued, keeping: playing)
    }

    /// Fetches and saves one followed show's feed. Returns its key, or nil when it failed.
    private func fetch(_ subscription: SubscriptionInfo) async -> ShowKey? {
        do {
            let feed = try await fetchAndParse(subscription.feedURL)
            try await library.saveFeed(feed, for: subscription.showKey)
            if let moved = feed.newFeedURL, moved != subscription.feedURL, ShowKey(feedURL: moved) != nil {
                try await library.updateFeedURL(subscription.showKey, to: moved)
            }
            return subscription.showKey
        } catch {
            try? await library.recordRefreshFailure(subscription.showKey, error: Self.describe(error))
            return nil
        }
    }

    /// Off the main thread: a big feed takes most of a second to parse, which would freeze the screen.
    @concurrent private func fetchAndParse(_ url: URL) async throws -> ParsedShow {
        do {
            return try await load(url)
        } catch {
            throw error.error
        }
    }

    /// Off the main thread, like `fetchAndParse`, keeping the code of a failure for the bug report.
    @concurrent private func load(_ url: URL) async throws(FetchFailure) -> ParsedShow {
        let data: Data
        do {
            data = try await fetcher.fetch(url)
        } catch {
            switch error {
            case .network(let error):
                let offline = FetchFailure.offlineCodes.contains(error.code)
                throw FetchFailure(error: offline ? .offline : .unreachable, code: error.code.rawValue)
            case .httpStatus(let status):
                throw FetchFailure(error: .unreachable, code: status)
            }
        }
        do {
            return try FeedParser.parse(data)
        } catch {
            throw FetchFailure(error: .notAPodcast, code: nil)
        }
    }

    /// Runs `work` for each item with at most `maxConcurrentFetches` at a time.
    /// `onEach` hears the number of items done after each one finishes.
    private func forEach<Item: Sendable, Output: Sendable>(
        _ items: [Item], onEach: (Int) -> Void = { _ in }, _ work: @escaping @Sendable (Item) async -> Output
    ) async -> [Output] {
        await withTaskGroup(of: Output.self) { group in
            var outputs: [Output] = []
            for (index, item) in items.enumerated() {
                if index >= Self.maxConcurrentFetches, let output = await group.next() {
                    outputs.append(output)
                    onEach(outputs.count)
                }
                group.addTask { await work(item) }
            }
            for await output in group {
                outputs.append(output)
                onEach(outputs.count)
            }
            return outputs
        }
    }

    static func describe(_ error: any Error) -> String {
        switch error {
        case SubscribeError.invalidURL: BugReport.FeedErrorKind.invalidURL.rawValue
        case SubscribeError.notAPodcast: BugReport.FeedErrorKind.notAPodcast.rawValue
        case SubscribeError.unreachable, SubscribeError.offline: BugReport.FeedErrorKind.unreachable.rawValue
        default: error.localizedDescription
        }
    }

    static func describe(_ reason: OPMLInvalidEntry.Reason) -> String {
        switch reason {
        case .missingURL: "No feed address"
        case .invalidURL: "Not a web address"
        }
    }
}
