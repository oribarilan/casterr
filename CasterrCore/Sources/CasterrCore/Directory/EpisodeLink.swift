import Foundation

/// Finds the episode link in a shared message. Some apps, such as WhatsApp, share a message as text even when it
/// holds a link.
public enum EpisodeLink {
    /// Longer than any real message. The text can come from a stranger, so the search has a limit.
    private static let longestText = 20_000

    /// The first link in the text that Casterr can take: an Apple Podcasts or a Podlink episode link.
    public static func first(in text: String) -> URL? {
        let text = String(text.prefix(longestText))
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else {
            return nil
        }
        return detector.matches(in: text, range: NSRange(text.startIndex..., in: text)).lazy.compactMap(\.url)
            .first { ApplePodcastsLink($0) != nil || PodlinkLink($0) != nil }
    }

    /// The same for a text that the share sheet wrapped: iOS sends an app's plain string to an extension as a keyed
    /// archive, which `NSItemProvider` can't load as a `String`. Nothing but a string is read from it.
    public static func first(inArchivedText data: Data) -> URL? {
        let text = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSString.self, from: data)
        return text.flatMap { first(in: $0 as String) }
    }
}
