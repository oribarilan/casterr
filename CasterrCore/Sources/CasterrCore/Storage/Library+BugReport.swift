import Foundation
import SwiftData

extension Library {
    /// The settings, counts and feed error kinds for Report a Bug. No titles or addresses leave this call.
    public func bugReportDetails() throws -> BugReport.Details {
        let subscriptions = try subscriptions()
        let buttons = try buttonActions()
        return BugReport.Details(
            removeAfter: try globalExpiry(), keepDownloaded: try downloadCount(), speed: try globalSpeed(),
            voiceBoost: try globalVoiceBoost(), easyResume: try easyResume(), doublePress: buttons.double,
            triplePress: buttons.triple,
            shows: subscriptions.count, starred: subscriptions.filter(\.starred).count,
            queue: try playableQueue().count, inbox: try inbox().count, bookmarks: try bookmarks().count,
            feedErrors: try feedErrorKinds(of: subscriptions.map(\.showKey.rawValue)))
    }

    /// How many of the followed shows failed their last refresh, by kind.
    private func feedErrorKinds(of keys: [String]) throws -> [BugReport.FeedErrorKind: Int] {
        var descriptor = FetchDescriptor<ShowRecord>(
            predicate: #Predicate { keys.contains($0.key) && $0.lastRefreshError != nil })
        descriptor.propertiesToFetch = [\.lastRefreshError]
        let kinds = try modelContext.fetch(descriptor).compactMap(\.lastRefreshError).map(
            BugReport.FeedErrorKind.init(saved:))
        return Dictionary(kinds.map { ($0, 1) }, uniquingKeysWith: +)
    }
}
