import Foundation
import Testing

@testable import CasterrCore

/// Serves the search fixture, where Planet Money (290783428) has the feed `feeds.npr.org/510289/podcast.xml`.
/// A search for "Down" fails.
private final class SearchStub: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        let url = request.url!
        let down = url.query()?.contains("term=Down") == true
        let response = HTTPURLResponse(url: url, statusCode: down ? 403 : 200, httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: down ? Data() : try! fixture("search.json"))
        client?.urlProtocolDidFinishLoading(self)
    }
}

private let planetMoney = URL(string: "https://feeds.npr.org/510289/podcast.xml")!
private let day: TimeInterval = 24 * 60 * 60

private func show(_ title: String) -> ParsedShow {
    ParsedShow(title: title, episodes: [])
}

struct AppleIDTests {
    private let library: Library
    private let service: FeedService
    private let directory: AppleDirectory
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    init() throws {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [SearchStub.self]
        library = try Library.open(inMemory: true)
        service = FeedService(library: library, failures: .scratch())
        directory = AppleDirectory(session: URLSession(configuration: config))
    }

    private func save(_ title: String, at address: String) async throws -> ShowKey {
        let key = try #require(ShowKey(feedURL: URL(string: address)!))
        try await library.saveFeed(show(title), for: key)
        return key
    }

    @Test func aShowAppleListsWithTheSameFeedGetsItsID() async throws {
        let key = try await save("Planet Money", at: planetMoney.absoluteString)
        _ = await service.findAppleID(directory: directory, now: now)
        #expect(try await library.show(key)?.appleID == "290783428")
        #expect(try await library.showArt()[key]?.appleID == "290783428")
    }

    @Test func aPrivateFeedWithAPublicTwinGetsNoID() async throws {
        let key = try await save("Planet Money", at: "https://private.example.com/planet-money?token=SECRET")
        _ = await service.findAppleID(directory: directory, now: now)
        #expect(try await library.show(key)?.appleID == nil)
    }

    @Test func aFeedThatMovedMatchesByItsCurrentAddress() async throws {
        let key = try await save("Planet Money", at: "https://old.example.com/planet-money")
        _ = try await library.addSubscription(key, feedURL: URL(string: "https://old.example.com/planet-money")!)
        try await library.updateFeedURL(key, to: planetMoney)
        _ = await service.findAppleID(directory: directory, now: now)
        #expect(try await library.show(key)?.appleID == "290783428")
    }

    @Test func aShowWithNoMatchIsAskedAboutAgainAfterAWeek() async throws {
        let key = try await save("Planet Money", at: "https://private.example.com/planet-money")
        _ = await service.findAppleID(directory: directory, now: now)
        #expect(try await library.showsWithoutAppleID(lookedUpBefore: now + 6 * day - 7 * day).isEmpty)
        #expect(try await library.showsWithoutAppleID(lookedUpBefore: now + 8 * day - 7 * day).map(\.key) == [key])
    }

    @Test func aFailedSearchLeavesTheShowForTheNextPass() async throws {
        let key = try await save("Down", at: "https://example.com/down")
        #expect(await service.findAppleID(directory: directory, now: now) == nil)
        #expect(try await library.showsWithoutAppleID(lookedUpBefore: now).map(\.key) == [key])
    }

    @Test func eachCallAsksAboutOneShowUntilNoneIsWaiting() async throws {
        let listed = try await save("Planet Money", at: planetMoney.absoluteString)
        _ = try await save("Planet Money", at: "https://private.example.com/planet-money")
        let answers = [
            await service.findAppleID(directory: directory, now: now),
            await service.findAppleID(directory: directory, now: now),
        ]
        #expect(answers.sorted { $0 == true && $1 != true } == [true, false])
        #expect(try await library.show(listed)?.appleID == "290783428")
        #expect(await service.findAppleID(directory: directory, now: now) == nil)
    }

    @Test func aShowWithNoTitleIsNotLookedUp() async throws {
        _ = try await save("", at: "https://example.com/untitled")
        #expect(try await library.showsWithoutAppleID(lookedUpBefore: now).isEmpty)
    }

    @Test func sharedWithCasterrIsNeverLookedUp() async throws {
        try await library.addSharedEpisode(
            id: "1", title: "Voice memo", duration: 60, audioURL: SharedStore.audioURL(id: "1", fileExtension: "m4a"))
        #expect(try await library.showsWithoutAppleID(lookedUpBefore: now).isEmpty)
    }
}
