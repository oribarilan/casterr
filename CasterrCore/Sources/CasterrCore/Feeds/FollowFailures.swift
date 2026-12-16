import Foundation

/// The follows that failed in the last 30 days, kept on this iPhone for the bug report: each one's kind of error, its
/// code, and when. No show and no address, so nothing personal is kept. Not synced: a failure belongs to its iPhone.
public struct FollowFailures: Sendable {
    public struct Failure: Codable, Equatable, Sendable {
        public let kind: BugReport.FeedErrorKind
        /// The `URLError` code or the HTTP status, when there is one.
        public let code: Int?
        public let at: Date
    }

    static let key = "followFailures"
    static let kept: TimeInterval = 30 * 86_400
    static let most = 50

    private nonisolated(unsafe) let defaults: UserDefaults
    private let now: @Sendable () -> Date

    public init(defaults: UserDefaults = .standard, now: @escaping @Sendable () -> Date = { .now }) {
        self.defaults = defaults
        self.now = now
    }

    /// The failures of the last 30 days, oldest first.
    public var recent: [Failure] {
        let stored = defaults.data(forKey: Self.key).flatMap { try? JSONDecoder().decode([Failure].self, from: $0) }
        return (stored ?? []).filter { now().timeIntervalSince($0.at) < Self.kept }
    }

    public func record(_ kind: BugReport.FeedErrorKind, code: Int?) {
        let failures = (recent + [Failure(kind: kind, code: code, at: now())]).suffix(Self.most)
        defaults.set(try? JSONEncoder().encode(Array(failures)), forKey: Self.key)
    }

    public func forget() {
        defaults.removeObject(forKey: Self.key)
    }
}
