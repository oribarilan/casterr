import CryptoKit
import Foundation

/// A Podlink episode link: `pod.link/<show>/episode/<episode>`. The show is its Apple Podcasts ID or its feed
/// address in base64; the episode is its GUID in base64 or the MD5 of its GUID. Casterr reads the link itself
/// and never asks Podlink.
public struct PodlinkLink: Equatable, Sendable {
    public enum Show: Equatable, Sendable {
        case appleID(String)
        case feed(URL)
    }

    public let show: Show
    /// The episode's GUID, when the link holds it in base64.
    let guid: String?
    /// The MD5 of the episode's GUID, when the episode part is 32 hex digits. A GUID's base64 can look like one
    /// too, so a link can have both.
    let md5: String?

    /// Longer than any real link. The link comes from a stranger, so its size has a limit.
    private static let longestLink = 2_048

    /// Nil for anything that isn't a Podlink link to one episode of a show Casterr could fetch.
    public init?(_ url: URL) {
        guard url.absoluteString.utf8.count <= Self.longestLink,
            let host = url.host()?.lowercased(), host == "pod.link" || host == "www.pod.link"
        else { return nil }
        let parts = url.path(percentEncoded: false).split(separator: "/").map(String.init)
        guard parts.count >= 3, parts[1] == "episode" else { return nil }
        if parts[0].allSatisfy({ $0.isASCII && $0.isNumber }) {
            show = .appleID(parts[0])
        } else if let feed = Self.text(fromBase64: parts[0]).flatMap(URL.init(string:)), ShowKey(feedURL: feed) != nil {
            // The address comes from a stranger's link: only http and https, as for any feed.
            show = .feed(feed)
        } else {
            return nil
        }
        // A GUID in standard base64 can hold a slash.
        let episode = parts[2...].joined(separator: "/")
        guid = Self.text(fromBase64: episode)
        md5 = episode.count == 32 && episode.allSatisfy(\.isHexDigit) ? episode.lowercased() : nil
        guard guid != nil || md5 != nil else { return nil }
    }

    /// Whether the link points to the episode with this GUID.
    func matches(guid: String) -> Bool {
        // `EpisodeKey` trims the GUID, and Casterr's own links are made from the key.
        let guid = guid.trimmingCharacters(in: .whitespacesAndNewlines)
        if self.guid == guid { return true }
        guard let md5 else { return false }
        return Insecure.MD5.hash(data: Data(guid.utf8)).map { String(format: "%02x", $0) }.joined() == md5
    }

    /// Text from base64 in either alphabet, with or without padding.
    private static func text(fromBase64 part: String) -> String? {
        var base64 = part.replacing("-", with: "+").replacing("_", with: "/")
        base64 += String(repeating: "=", count: (4 - base64.count % 4) % 4)
        return Data(base64Encoded: base64).flatMap { String(data: $0, encoding: .utf8) }
    }
}

public enum PodlinkError: Error, Equatable {
    /// Apple's lookup or the show's feed couldn't be reached.
    case unreachable
}

extension PodlinkLink {
    /// The biggest feed the share extension reads. Reading a feed takes about seven times its size in memory
    /// (62 MB for a 9 MB feed of 2,000 episodes), and iOS stops an extension at about 120 MB.
    public static let extensionFeedLimit = 8_000_000

    /// The linked episode, from the show's feed. Nil when Apple doesn't know the show, or the feed doesn't have
    /// the episode. Off the caller's thread: a big feed takes most of a second to parse.
    ///
    /// A feed over `feedLimit` bytes isn't read to its end. The episode then comes back with its GUID from the link
    /// and no title, for the app to find in the feed; a link that holds only the MD5 of the GUID isn't found.
    @concurrent public func episode(
        directory: AppleDirectory = AppleDirectory(), fetcher: FeedFetcher = FeedFetcher(), feedLimit: Int = .max,
        country: String = AppleDirectory.deviceCountry
    ) async throws(PodlinkError) -> DirectoryEpisode? {
        var feedURL: URL?
        switch show {
        case .feed(let url): feedURL = url
        case .appleID(let id):
            // The US store first, as for Apple Podcasts links, then the listener's own: Apple lists some shows
            // in a few countries only, and Casterr's links hold the ID that the sender's country gave.
            for store in country == "us" ? ["us"] : ["us", country] where feedURL == nil {
                guard let found = try? await directory.shows(ids: [id], country: store) else { throw .unreachable }
                feedURL = found[id]?.feedURL
            }
        }
        guard let feedURL else { return nil }
        let body: Data?
        do {
            body = try await fetcher.fetch(feedURL, upTo: feedLimit)
        } catch {
            throw .unreachable
        }
        guard let data = body else {
            return guid.map { DirectoryEpisode(title: "", feedURL: feedURL, guid: $0, audioURL: nil) }
        }
        guard let feed = try? FeedParser.parse(data),
            let episode = feed.episodes.first(where: { $0.guid.map(matches(guid:)) ?? false })
        else { return nil }
        return DirectoryEpisode(title: episode.title, feedURL: feedURL, guid: episode.guid, audioURL: episode.audioURL)
    }
}
