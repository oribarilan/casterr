import Foundation
import Testing

@testable import CasterrCore

struct EpisodeLinkTests {
    private let podlink = "https://pod.link/617416468/episode/NzE4"
    private let apple = "https://podcasts.apple.com/us/podcast/two-hot-streaks/id617416468?i=1000801592580"

    @Test func findsTheLinkInAMessageFromCasterr() {
        let message = "718: The Warp Zone – Accidental Tech Podcast\n\(podlink)"
        #expect(EpisodeLink.first(in: message)?.absoluteString == podlink)
    }

    @Test func findsAnApplePodcastsLinkInASentence() {
        #expect(EpisodeLink.first(in: "Listen to this one (\(apple)), it's great.")?.absoluteString == apple)
    }

    @Test func findsTheLinkInAHebrewMessage() {
        #expect(EpisodeLink.first(in: "שווה להקשיב: \(podlink).")?.absoluteString == podlink)
    }

    @Test func skipsLinksThatAreNotEpisodes() {
        let message = "https://example.com/news then https://pod.link/617416468 then \(podlink) and \(apple)"
        #expect(EpisodeLink.first(in: message)?.absoluteString == podlink)
    }

    @Test func textWithNoEpisodeLinkHasNone() {
        #expect(EpisodeLink.first(in: "See you at eight") == nil)
        #expect(EpisodeLink.first(in: "https://example.com/news") == nil)
        #expect(EpisodeLink.first(in: "") == nil)
    }

    /// Base64 for links can end in a hyphen or an underscore, which could pass for punctuation.
    @Test(arguments: ["ab?", "ab>"]) func keepsTheWholeEpisodePart(guid: String) throws {
        let part = Data(guid.utf8).base64EncodedString().replacing("+", with: "-").replacing("/", with: "_")
        let found = try #require(EpisodeLink.first(in: "Episode – Show https://pod.link/617416468/episode/\(part)"))
        #expect(PodlinkLink(found)?.matches(guid: guid) == true)
    }

    @Test func findsTheLinkInATextThatTheShareSheetArchived() throws {
        let sent = try NSKeyedArchiver.archivedData(
            withRootObject: "Episode – Show \(podlink)" as NSString, requiringSecureCoding: true)
        #expect(EpisodeLink.first(inArchivedText: sent)?.absoluteString == podlink)
    }

    @Test func anArchiveOfAnythingElseHasNoLink() throws {
        let sent = try NSKeyedArchiver.archivedData(withRootObject: [podlink] as NSArray, requiringSecureCoding: true)
        #expect(EpisodeLink.first(inArchivedText: sent) == nil)
        #expect(EpisodeLink.first(inArchivedText: Data(podlink.utf8)) == nil)
    }
}
