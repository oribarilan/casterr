import Foundation

/// What the Casterr shortcut sends: the shows in the listener's Apple Podcasts library, in its order.
/// The text comes from any shortcut, so everything in it is checked.
public struct ApplePodcastsLibrary: Equatable, Sendable {
    public struct Show: Equatable, Sendable {
        public var name: String
        /// Empty or not http(s) in the payload: nil.
        public var feedURL: URL?
        /// Digits only, or nil.
        public var appleID: String?
    }

    /// The shortcut's version, so the phone check can tell an old copy.
    public var version: Int
    /// How many shows the shortcut read, before any were dropped as repeats.
    public var count: Int
    /// Each show once: a repeated feed or Apple ID keeps the first.
    public var shows: [Show]

    public struct Unreadable: Error, Equatable {}

    public init(json: String) throws(Unreadable) {
        guard let payload = try? JSONDecoder().decode(Payload.self, from: Data(json.utf8)) else { throw Unreadable() }
        version = payload.version
        count = payload.count
        var feeds: Set<ShowKey> = []
        var ids: Set<String> = []
        shows = payload.shows.compactMap { entry in
            let name = entry.name.trimmingCharacters(in: .whitespacesAndNewlines)
            let feed = entry.feed.flatMap { URL(string: $0.trimmingCharacters(in: .whitespaces)) }
                .flatMap { ShowKey(feedURL: $0) != nil ? $0 : nil }
            let id = entry.id.flatMap {
                !$0.isEmpty && $0.allSatisfy(\.isASCII) && $0.allSatisfy(\.isNumber) ? $0 : nil
            }
            guard !name.isEmpty || feed != nil else { return nil }
            if let key = feed.flatMap(ShowKey.init(feedURL:)), !feeds.insert(key).inserted { return nil }
            if let id, !ids.insert(id).inserted { return nil }
            return Show(name: name, feedURL: feed, appleID: id)
        }
    }

    private struct Payload: Decodable {
        struct Entry: Decodable {
            var name: String
            var feed: String?
            var id: String?

            enum CodingKeys: CodingKey { case name, feed, id }

            /// Shortcuts may send the ID as a number, and a missing value as an empty string.
            init(from decoder: any Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)
                name = (try? container.decode(String.self, forKey: .name)) ?? ""
                feed = try? container.decode(String.self, forKey: .feed)
                id =
                    (try? container.decode(String.self, forKey: .id))
                    ?? (try? container.decode(Int.self, forKey: .id)).map(String.init)
            }
        }

        var version: Int
        var count: Int
        var shows: [Entry]
    }
}

/// The import list: shows to follow, and those that can't be changed there.
public struct ImportList: Equatable, Sendable {
    /// In the library's order. The shortcut's name and feed; art and author from Apple's lookup.
    public var toFollow: [DirectoryShow] = []
    public var following: [DirectoryShow] = []
    /// Names of shows with no public feed.
    public var onlyOnApplePodcasts: [String] = []
}

extension AppleDirectory {
    /// Shows by Apple ID, from batched lookups. IDs Apple doesn't know, or without a feed, are left out.
    public func shows(ids: [String], country: String = deviceCountry) async throws(DirectoryError) -> [String:
        DirectoryShow]
    {
        var found: [String: DirectoryShow] = [:]
        // Apple's lookup takes up to about 200 IDs at a time.
        for start in stride(from: 0, to: ids.count, by: 150) {
            var lookup = URLComponents(string: "https://itunes.apple.com/lookup")!
            lookup.queryItems = [
                URLQueryItem(name: "id", value: ids[start..<min(start + 150, ids.count)].joined(separator: ",")),
                URLQueryItem(name: "entity", value: "podcast"),
                URLQueryItem(name: "country", value: country),
            ]
            let results: ITunesResults = try await get(lookup.url!)
            for show in results.shows where found[show.id] == nil { found[show.id] = show }
        }
        return found
    }

    /// The import list for a library. Without Apple's lookup (offline), shows keep the shortcut's feed and name.
    public func importList(for library: ApplePodcastsLibrary, followed: Set<ShowKey>, country: String = deviceCountry)
        async -> ImportList
    {
        let found = (try? await shows(ids: library.shows.compactMap(\.appleID), country: country)) ?? [:]
        var list = ImportList()
        var seen: Set<ShowKey> = []
        for show in library.shows {
            let apple = show.appleID.flatMap { found[$0] }
            // The shortcut's feed is the one the listener's Apple Podcasts uses.
            guard let feed = show.feedURL ?? apple?.feedURL, let key = ShowKey(feedURL: feed) else {
                list.onlyOnApplePodcasts.append(show.name.isEmpty ? apple?.title ?? "" : show.name)
                continue
            }
            guard seen.insert(key).inserted else { continue }
            let row = DirectoryShow(
                id: show.appleID ?? feed.absoluteString,
                title: show.name.isEmpty ? apple?.title ?? feed.host() ?? "" : show.name,
                author: apple?.author, artworkURL: apple?.artworkURL, feedURL: feed)
            if followed.contains(key) { list.following.append(row) } else { list.toFollow.append(row) }
        }
        return list
    }
}
