import Foundation

/// The Report a Bug file. It's built only from versions, typed settings, counts, error kinds and allowlisted
/// freeze reports, never from a show, an episode or an address, so nothing personal can get in.
public struct BugReport: Sendable {
    /// What the library knows: settings, counts and feed errors.
    public struct Details: Sendable, Equatable {
        public var removeAfter: InboxExpiry
        public var keepDownloaded: Int
        public var speed: PlaybackSpeed
        public var voiceBoost: Bool
        public var easyResume: Bool
        public var doublePress: ButtonAction
        public var triplePress: ButtonAction
        public var shows: Int
        public var starred: Int
        public var queue: Int
        public var inbox: Int
        public var bookmarks: Int
        /// Shows whose last refresh failed, by kind.
        public var feedErrors: [FeedErrorKind: Int]
    }

    /// The kinds a refresh error is reported as. The message itself never goes in, because it could hold an address.
    public enum FeedErrorKind: String, CaseIterable, Codable, Sendable {
        case unreachable = "Couldn't reach the feed"
        case notAPodcast = "Not a podcast feed"
        case invalidURL = "Not a web address"
        case other = "Other"

        /// The kind of an error saved by `FeedService.describe(_:)`.
        init(saved: String) {
            self = Self.allCases.first { $0.rawValue == saved } ?? .other
        }
    }

    public var appVersion: String
    public var build: String
    public var osVersion: String
    /// The machine identifier, for example iPhone18,1.
    public var model: String
    public var details: Details
    public var downloads: Int
    /// Freeze and crash reports, each already passed through `allowlisted(_:)`.
    public var freezeReports: [Data]
    /// The follows that failed in the last 30 days: kinds and codes only.
    public var failedFollows: [FollowFailures.Failure]
    /// The "New episodes from starred shows" switch, which stays on the device.
    public var notifySwitch: Bool
    /// Whether iOS lets Casterr post notifications.
    public var notifyAllowed: Bool

    public init(
        appVersion: String, build: String, osVersion: String, model: String, details: Details, downloads: Int,
        freezeReports: [Data], failedFollows: [FollowFailures.Failure] = [], notifySwitch: Bool = false,
        notifyAllowed: Bool = false
    ) {
        self.appVersion = appVersion
        self.build = build
        self.osVersion = osVersion
        self.model = model
        self.details = details
        self.downloads = downloads
        self.freezeReports = freezeReports
        self.failedFollows = failedFollows
        self.notifySwitch = notifySwitch
        self.notifyAllowed = notifyAllowed
    }

    public var text: String {
        let removeAfter =
            switch details.removeAfter {
            case .days(let days): "\(days) days"
            case .never: "Never"
            }
        let errors = FeedErrorKind.allCases.compactMap { kind in
            details.feedErrors[kind].map { "\(kind.rawValue): \($0)" }
        }
        let freezes = freezeReports.map { String(decoding: $0, as: UTF8.self) }
        // "Couldn't reach the feed (-1022): 1", sorted by kind and code.
        let follows = Dictionary(
            failedFollows.map { ($0.kind.rawValue + ($0.code.map { " (\($0))" } ?? ""), 1) }, uniquingKeysWith: +
        )
        .sorted { $0.key < $1.key }
        .map { "\($0.key): \($0.value)" }
        return """
            Casterr bug report

            Versions
            Casterr \(appVersion) (\(build))
            iOS \(osVersion)
            \(model)

            Settings
            Remove unplayed episodes after: \(removeAfter)
            Keep downloaded: \(details.keepDownloaded)
            Default speed: \(details.speed.value.formatted(.number.precision(.fractionLength(1))))x
            Voice boost: \(details.voiceBoost ? "On" : "Off")
            Easy Resume: \(details.easyResume ? "On" : "Off")
            Double press: \(details.doublePress.title)
            Triple press: \(details.triplePress.title)
            New episodes from starred shows: \(notifySwitch ? "On" : "Off"), iOS \(notifyAllowed ? "allows" : "doesn't allow") notifications

            Counts
            Shows: \(details.shows), starred: \(details.starred)
            Queue: \(details.queue)
            Inbox: \(details.inbox)
            Bookmarks: \(details.bookmarks)
            Downloaded: \(downloads)

            Feed errors (shows whose last refresh failed)
            \(errors.isEmpty ? "None" : errors.joined(separator: "\n"))

            Failed follows (last 30 days)
            \(follows.isEmpty ? "None" : follows.joined(separator: "\n"))

            Freezes and crashes (last 30 days)
            \(freezes.isEmpty ? "None" : freezes.joined(separator: "\n\n"))

            """
    }

    // MARK: Freeze reports

    static let diagnosticKinds = [
        "hangDiagnostics", "crashDiagnostics", "cpuExceptionDiagnostics", "diskWriteExceptionDiagnostics",
        "appLaunchDiagnostics",
    ]
    static let keptMetadata: Set<String> = [
        "appVersion", "appBuildVersion", "osVersion", "deviceType", "platformArchitecture", "hangDuration",
        "exceptionType", "exceptionCode", "signal", "totalCPUTime", "totalSampledTime", "writesCaused",
        "launchDuration",
    ]

    /// Keeps only the time range, and per diagnostic its kind, allowlisted metadata, and call stacks of code
    /// addresses, from an iOS diagnostic payload (MetricKit's JSON). Everything else, such as the region format
    /// and any message text, is dropped. Nil when nothing is left.
    public static func allowlisted(_ payload: Data) -> Data? {
        guard let object = try? JSONSerialization.jsonObject(with: payload) as? [String: Any] else { return nil }
        var kept: [String: Any] = [:]
        for key in ["timeStampBegin", "timeStampEnd"] { kept[key] = object[key] }
        for kind in diagnosticKinds {
            guard let diagnostics = object[kind] as? [[String: Any]], !diagnostics.isEmpty else { continue }
            kept[kind] = diagnostics.map { diagnostic in
                var item: [String: Any] = [:]
                if let stacks = diagnostic["callStackTree"] { item["callStackTree"] = stacks }
                if let metadata = diagnostic["diagnosticMetaData"] as? [String: Any] {
                    item["diagnosticMetaData"] = metadata.filter { keptMetadata.contains($0.key) }
                }
                return item
            }
        }
        guard kept.keys.contains(where: diagnosticKinds.contains) else { return nil }
        return try? JSONSerialization.data(withJSONObject: kept, options: [.prettyPrinted, .sortedKeys])
    }
}
