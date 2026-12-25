import Foundation

/// The message and link that Share Episode, a clip, and Share Show send. The link is built from the show's
/// Apple Podcasts ID and never from an address in the feed, because a private feed's addresses can hold the
/// listener's key. Without an ID there is no link.
public enum ShareText {
    public static func episode(_ episode: EpisodeInfo, show: ShowInfo?) -> (text: String, url: URL?) {
        self.episode(episode, showTitle: show?.title, appleID: show?.appleID)
    }

    /// "Episode – Show", with the episode's Podlink link, which lets the reader pick a podcast app.
    /// Podlink takes the GUID in URL-safe base64 with no padding; an episode with no GUID links to the show.
    public static func episode(_ episode: EpisodeInfo, showTitle: String?, appleID: String?) -> (
        text: String, url: URL?
    ) {
        let text = showTitle.map { "\(episode.title) – \($0)" } ?? episode.title
        guard let show = appleID.flatMap(podlink) else { return (text, nil) }
        let link = episode.key.guid.map { "\(show)/episode/\(base64URL($0))" } ?? show
        return (text, URL(string: link))
    }

    private static func base64URL(_ text: String) -> String {
        Data(text.utf8).base64EncodedString()
            .replacing("+", with: "-").replacing("/", with: "_").replacing("=", with: "")
    }

    /// The show's title, with its Podlink page.
    public static func show(_ show: ShowInfo) -> (text: String, url: URL?) {
        (show.title, show.appleID.flatMap(podlink).flatMap(URL.init(string:)))
    }

    private static func podlink(_ appleID: String) -> String? {
        appleID.isEmpty || !appleID.allSatisfy({ $0.isASCII && $0.isNumber }) ? nil : "https://pod.link/\(appleID)"
    }
}
