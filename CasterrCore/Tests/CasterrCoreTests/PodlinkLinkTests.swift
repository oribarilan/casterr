import Foundation
import Testing

@testable import CasterrCore

/// `/lookup` serves the lookup fixture, `…/offline.xml` fails offline, `…/not-podcast.xml` serves that fixture,
/// and any other address serves `podcast.xml`. Show 55 is The Daily too, but only Israel's store lists it.
private final class PodlinkStub: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        let url = request.url!
        if url.lastPathComponent == "offline.xml" {
            client?.urlProtocol(self, didFailWithError: URLError(.notConnectedToInternet))
            return
        }
        let name =
            url.path() == "/lookup"
            ? "lookup.json" : url.lastPathComponent == "not-podcast.xml" ? "not-podcast.xml" : "podcast.xml"
        var body = try! fixture(name)
        let query = url.query() ?? ""
        if query.contains("id=55") {
            let listed = String(decoding: body, as: UTF8.self).replacing("1200361736", with: "55")
            body = Data((query.contains("country=il") ? listed : #"{"resultCount": 0, "results": []}"#).utf8)
        }
        let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: body)
        client?.urlProtocolDidFinishLoading(self)
    }
}

private func base64URL(_ text: String) -> String {
    Data(text.utf8).base64EncodedString()
        .replacing("+", with: "-").replacing("/", with: "_").replacing("=", with: "")
}

private func link(_ path: String) -> PodlinkLink? {
    PodlinkLink(URL(string: "https://pod.link/\(path)")!)
}

private func find(_ link: PodlinkLink?, feedLimit: Int = .max, country: String = "us") async throws
    -> DirectoryEpisode?
{
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [PodlinkStub.self]
    let session = URLSession(configuration: config)
    return try await #require(link).episode(
        directory: AppleDirectory(session: session), fetcher: FeedFetcher(session: session), feedLimit: feedLimit,
        country: country)
}

struct PodlinkLinkTests {
    private let feed = "https://example.com/show.xml"
    /// The Daily in the lookup fixture.
    private let daily = "1200361736"
    /// MD5 of "tape-hiss-2", Side B in the feed fixture.
    private let sideB = "57ceed4dd72a5c3ced04ff01548f3f28"

    @Test func readsAShowAsAFeedAddressOrAnAppleID() {
        #expect(link("\(base64URL(feed))/episode/NzE4")?.show == .feed(URL(string: feed)!))
        #expect(link("\(daily)/episode/NzE4")?.show == .appleID(daily))
    }

    @Test func aLinkThatCasterrMadeBeforeComesBack() throws {
        // Casterr 1.4 and earlier sent the feed address and the GUID, both in base64.
        let sent = URL(string: "https://pod.link/aHR0cHM6Ly9hdHAuZm0vcnNz/episode/NzE4")!
        let read = try #require(PodlinkLink(sent))
        #expect(read.show == .feed(URL(string: "https://atp.fm/rss")!))
        #expect(read.matches(guid: "718"))
        #expect(!read.matches(guid: "719"))
    }

    @Test(arguments: [
        "1200361736",  // a show, with no episode
        "1200361736/episode",
        "1200361736/clip/NzE4",
        "bm90IGEgZmVlZA/episode/NzE4",  // "not a feed"
        "ZmlsZTovLy9ldGMvcGFzc3dk/episode/NzE4",  // file:///etc/passwd
        "!!!/episode/NzE4",
        "1200361736/episode/!!!",  // neither base64 nor an MD5
        "١٢٣/episode/NzE4",  // digits, but not an Apple ID
    ])
    func refusesWhatIsNotAnEpisodeLink(path: String) {
        #expect(link(path) == nil)
    }

    @Test func refusesALinkThatIsTooLong() {
        #expect(link("1/episode/\(base64URL(String(repeating: "a", count: 1_000)))") != nil)
        #expect(link("1/episode/\(base64URL(String(repeating: "a", count: 2_000)))") == nil)
    }

    @Test func refusesOtherSites() {
        #expect(PodlinkLink(URL(string: "https://example.com/1200361736/episode/NzE4")!) == nil)
        #expect(PodlinkLink(URL(string: "https://pod.link.example.com/1200361736/episode/NzE4")!) == nil)
    }

    @Test func matchesAGUIDInEitherBase64AlphabetWithOrWithoutPadding() throws {
        // "~~~" is "fn5+" in standard base64 and "fn5-" in the URL-safe one; "71" is "NzE=".
        #expect(try #require(link("1/episode/fn5-")).matches(guid: "~~~"))
        #expect(try #require(link("1/episode/fn5+")).matches(guid: "~~~"))
        #expect(try #require(link("1/episode/NzE")).matches(guid: "71"))
        #expect(try #require(link("1/episode/NzE%3D")).matches(guid: "71"))
    }

    @Test func matchesAGUIDWithASlashInStandardBase64() throws {
        // "a??b" is "YT8/Yg==" in standard base64.
        #expect(try #require(link("1/episode/YT8/Yg")).matches(guid: "a??b"))
    }

    @Test func matchesTheMD5OfAGUID() throws {
        #expect(try #require(link("1/episode/\(sideB)")).matches(guid: "tape-hiss-2"))
        #expect(try #require(link("1/episode/\(sideB.uppercased())")).matches(guid: " tape-hiss-2\n"))
        #expect(try #require(link("1/episode/\(sideB)")).matches(guid: "tape-hiss-1") == false)
    }

    @Test func findsTheEpisodeInTheLinksFeed() async throws {
        let episode = try await find(link("\(base64URL(feed))/episode/\(base64URL("tape-hiss-2"))"))
        #expect(episode?.title == "Side B")
        #expect(episode?.feedURL == URL(string: feed))
        #expect(episode?.guid == "tape-hiss-2")
    }

    @Test func findsTheFeedOfAnAppleIDThroughApple() async throws {
        let episode = try await find(link("\(daily)/episode/\(sideB)"))
        #expect(episode?.title == "Side B")
        #expect(episode?.feedURL == URL(string: "https://feeds.simplecast.com/Sl5CSM3S"))
    }

    @Test func aShowOnlyTheListenersStoreListsIsFound() async throws {
        #expect(try await find(link("55/episode/\(sideB)"), country: "il")?.title == "Side B")
        #expect(try await find(link("55/episode/\(sideB)"), country: "us") == nil)
    }

    @Test func aFeedAtTheLimitIsRead() async throws {
        let size = try fixture("podcast.xml").count
        let side = link("\(base64URL(feed))/episode/\(base64URL("tape-hiss-2"))")
        #expect(try await find(side, feedLimit: size)?.title == "Side B")
        #expect(try await find(side, feedLimit: size - 1)?.title == "")
    }

    @Test func anEpisodeThatIsNotInTheFeedIsNotFound() async throws {
        #expect(try await find(link("\(base64URL(feed))/episode/\(base64URL("tape-hiss-9"))")) == nil)
    }

    @Test func aShowAppleDoesNotKnowIsNotFound() async throws {
        #expect(try await find(link("42/episode/\(sideB)")) == nil)
    }

    @Test func anAddressThatIsNotAPodcastIsNotFound() async throws {
        #expect(try await find(link("\(base64URL("https://example.com/not-podcast.xml"))/episode/NzE4")) == nil)
    }

    @Test func aFeedOverTheLimitIsNotReadAndKeepsTheGUIDFromTheLink() async throws {
        // Not even an episode that isn't in the feed is refused: the app looks for it later.
        let episode = try await find(link("\(base64URL(feed))/episode/\(base64URL("tape-hiss-9"))"), feedLimit: 100)
        #expect(episode == DirectoryEpisode(title: "", feedURL: URL(string: feed)!, guid: "tape-hiss-9", audioURL: nil))
    }

    @Test func aFeedOverTheLimitCannotMatchAnMD5() async throws {
        // 32 hex digits are also valid base64, but not text.
        #expect(try await find(link("\(base64URL(feed))/episode/\(sideB)"), feedLimit: 100) == nil)
    }

    @Test func aFeedThatCannotBeReachedSaysSo() async throws {
        let offline = link("\(base64URL("https://example.com/offline.xml"))/episode/NzE4")
        await #expect(throws: PodlinkError.unreachable) { try await find(offline) }
    }
}
