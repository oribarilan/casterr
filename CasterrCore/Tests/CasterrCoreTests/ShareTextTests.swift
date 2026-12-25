import Foundation
import Testing

@testable import CasterrCore

private let showKey = ShowKey(feedURL: URL(string: "https://atp.fm/rss")!)!
private let audio = URL(string: "https://cdn.atp.fm/718.mp3")!
private let atp = ShowInfo(key: showKey, title: "Accidental Tech Podcast", webPage: URL(string: "https://atp.fm"))

private func episode(webPage: URL? = URL(string: "https://atp.fm/718")) -> EpisodeInfo {
    EpisodeInfo(
        key: EpisodeKey(show: showKey, guid: "718", audioURL: audio), showKey: showKey,
        title: "718: The Warp Zone", audioURL: audio, webPage: webPage)
}

struct ShareTextTests {
    /// ATP in Apple's directory.
    private let appleID = "617416468"

    @Test func episodeSendsItsNamesAndItsPodlink() {
        let share = ShareText.episode(episode(), showTitle: "Accidental Tech Podcast", appleID: appleID)
        #expect(share.text == "718: The Warp Zone – Accidental Tech Podcast")
        #expect(share.url == URL(string: "https://pod.link/617416468/episode/NzE4"))
    }

    @Test func aGUIDThatNeedsPaddingIsSentWithout() {
        // "71" is "NzE=" in base64; Podlink's URL-safe form drops the padding.
        let key = EpisodeKey(show: showKey, guid: "71", audioURL: audio)
        let info = EpisodeInfo(key: key, showKey: showKey, title: "71", audioURL: audio)
        #expect(
            ShareText.episode(info, showTitle: nil, appleID: appleID).url
                == URL(string: "https://pod.link/617416468/episode/NzE"))
    }

    @Test func urlUnsafeCharactersBecomeDashAndUnderscore() throws {
        // "~~~" is "fn5+" in standard base64.
        let key = EpisodeKey(show: showKey, guid: "~~~", audioURL: audio)
        let info = EpisodeInfo(key: key, showKey: showKey, title: "x", audioURL: audio)
        let url = try #require(ShareText.episode(info, showTitle: nil, appleID: appleID).url)
        #expect(url.absoluteString.hasSuffix("/episode/fn5-"))
    }

    @Test func anEpisodeWithNoGUIDLinksToTheShow() {
        let key = EpisodeKey(show: showKey, guid: nil, audioURL: audio)
        let info = EpisodeInfo(key: key, showKey: showKey, title: "x", audioURL: audio)
        #expect(
            ShareText.episode(info, showTitle: nil, appleID: appleID).url == URL(string: "https://pod.link/617416468"))
    }

    @Test func withoutAnAppleIDItSendsOnlyTheText() {
        // Never the episode's page or audio: in a private feed, both can hold the listener's key.
        let share = ShareText.episode(episode(), showTitle: "Accidental Tech Podcast", appleID: nil)
        #expect(share.text == "718: The Warp Zone – Accidental Tech Podcast")
        #expect(share.url == nil)
        #expect(ShareText.show(atp).url == nil)
    }

    @Test func aPrivateFeedsAddressNeverLeavesInAShare() {
        var show = atp
        show.feedURL = URL(string: "https://private.example.com/rss?token=SECRET")
        show.webPage = URL(string: "https://private.example.com/home?token=SECRET")
        let secret = URL(string: "https://private.example.com/718.mp3?token=SECRET")!
        let info = EpisodeInfo(
            key: EpisodeKey(show: showKey, guid: "718", audioURL: secret), showKey: showKey, title: "718",
            audioURL: secret, webPage: URL(string: "https://private.example.com/718?token=SECRET"))
        for appleID in [nil, appleID] {
            show.appleID = appleID
            let sent = [ShareText.episode(info, show: show), ShareText.show(show)]
            for share in sent {
                #expect(!share.text.contains("SECRET"))
                #expect(share.url?.absoluteString.contains("SECRET") != true)
                #expect(share.url?.absoluteString.contains("private.example.com") != true)
            }
        }
    }

    @Test func anAppleIDThatIsNotANumberMakesNoLink() {
        #expect(ShareText.episode(episode(), showTitle: nil, appleID: "617/../x").url == nil)
        #expect(ShareText.episode(episode(), showTitle: nil, appleID: "").url == nil)
    }

    @Test func aLinkThatCasterrSendsReadsBackAsThatEpisode() throws {
        let sent = try #require(ShareText.episode(episode(), showTitle: nil, appleID: appleID).url)
        let read = try #require(PodlinkLink(sent))
        #expect(read.show == .appleID(appleID))
        #expect(read.matches(guid: "718"))
    }

    @Test func episodeWithoutAShowSendsItsTitleAlone() {
        #expect(ShareText.episode(episode(), showTitle: nil, appleID: appleID).text == "718: The Warp Zone")
    }

    @Test func theGUIDComesBackFromTheKey() {
        #expect(EpisodeKey(show: showKey, guid: " 718 ", audioURL: audio).guid == "718")
        #expect(EpisodeKey(show: showKey, guid: nil, audioURL: audio).guid == nil)
    }

    @Test func showSendsItsNameAndItsPodlink() {
        var show = atp
        show.appleID = appleID
        let share = ShareText.show(show)
        #expect(share.text == "Accidental Tech Podcast")
        #expect(share.url == URL(string: "https://pod.link/617416468"))
    }
}
