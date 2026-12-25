import Foundation
import SwiftData

/// A show with no Apple Podcasts ID yet, and the feeds that count as its own in Apple's directory.
public struct ShowWithoutAppleID: Equatable, Sendable {
    public var key: ShowKey
    public var title: String
    /// The show's key, and its current feed address when the feed has moved.
    public var feeds: Set<ShowKey>
}

extension Library {
    /// Shows with no Apple Podcasts ID that weren't looked up since `date`, at most `limit` of them. Not Shared
    /// with Casterr.
    public func showsWithoutAppleID(lookedUpBefore date: Date, limit: Int? = nil) throws -> [ShowWithoutAppleID] {
        let shared = ShowKey.shared.rawValue
        var descriptor = FetchDescriptor<ShowRecord>(
            predicate: #Predicate {
                $0.appleID == nil && $0.key != shared && $0.title != ""
                    && ($0.appleLookupAt == nil || $0.appleLookupAt! < date)
            })
        descriptor.fetchLimit = limit
        return try modelContext.fetch(descriptor).map { record in
            let key = ShowKey(rawValue: record.key)
            let current = (try subscription(key)?.feedURL ?? record.feedURL).flatMap(ShowKey.init(feedURL:))
            return ShowWithoutAppleID(key: key, title: record.title, feeds: Set([key] + [current].compactMap(\.self)))
        }
    }

    /// Keeps what a lookup found: the ID, or nil when Apple doesn't list the show with this feed.
    public func setAppleID(_ id: String?, for showKey: ShowKey, at date: Date) throws {
        guard let record = try showRecord(showKey) else { return }
        record.appleID = id
        record.appleLookupAt = date
        try modelContext.save()
    }
}
