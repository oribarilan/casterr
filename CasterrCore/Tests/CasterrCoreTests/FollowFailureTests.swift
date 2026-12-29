import Foundation
import Testing

@testable import CasterrCore

private final class FailureStub: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        let code: URLError.Code =
            switch request.url!.lastPathComponent {
            case "offline.xml": .notConnectedToInternet
            case "lost.xml": .networkConnectionLost
            case "plain-http.xml": .appTransportSecurityRequiresSecureConnection
            case "bad-certificate.xml": .serverCertificateUntrusted
            default: .cannotFindHost
            }
        client?.urlProtocol(self, didFailWithError: URLError(code))
    }
}

private func makeService(_ failures: FollowFailures) throws -> FeedService {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [FailureStub.self]
    return FeedService(
        library: try Library.open(inMemory: true), fetcher: FeedFetcher(session: URLSession(configuration: config)),
        failures: failures)
}

struct FollowFailureTests {
    @Test(arguments: [
        ("offline.xml", SubscribeError.offline), ("lost.xml", .offline), ("plain-http.xml", .unreachable),
        ("bad-certificate.xml", .unreachable), ("no-host.xml", .unreachable),
    ])
    func offlineOnlyWithoutAConnection(file: String, expected: SubscribeError) async throws {
        let service = try makeService(.scratch())
        await #expect(throws: expected) {
            try await service.subscribe(to: URL(string: "http://example.com/\(file)")!)
        }
    }

    @Test func aFailedFollowIsRecordedWithItsKindAndCode() async throws {
        let failures = FollowFailures.scratch()
        let service = try makeService(failures)
        _ = try? await service.subscribe(to: URL(string: "http://example.com/plain-http.xml")!)
        #expect(failures.recent.map(\.kind) == [.unreachable])
        #expect(failures.recent.map(\.code) == [-1022])
    }

    @Test func aFailedRefreshIsNotAFailedFollow() async throws {
        let failures = FollowFailures.scratch()
        let service = try makeService(failures)
        _ = try await service.refreshAll()
        _ = try? await service.preview(URL(string: "https://example.com/offline.xml")!)
        #expect(failures.recent.isEmpty)
    }

    @Test func failuresOlderThan30DaysAreDropped() {
        let clock = TestClock()
        let failures = FollowFailures.scratch(now: { clock.now })
        failures.record(.unreachable, code: 404)
        clock.advance(days: 29)
        #expect(failures.recent.count == 1)
        clock.advance(days: 2)
        #expect(failures.recent.isEmpty)
    }

    @Test func atMost50AreKept() {
        let failures = FollowFailures.scratch()
        for code in 1...51 { failures.record(.unreachable, code: code) }
        #expect(failures.recent.count == 50)
        #expect(failures.recent.first?.code == 2)
    }

    @Test func eachErrorSaysWhy() {
        #expect(SubscribeError.offline.localizedDescription == "You're offline. Connect and try again.")
        #expect(
            SubscribeError.unreachable.localizedDescription
                == "Couldn't reach the show's feed. Check your connection, or try again later.")
        #expect(SubscribeError.notAPodcast.localizedDescription == "That feed isn't a podcast Casterr can read.")
        #expect(SubscribeError.invalidURL.localizedDescription == "That isn't a web address.")
    }

    @Test func reportABugOnlyWhenTheCauseIsntTheListener() {
        #expect(SubscribeError.unreachable.offersReport)
        #expect(SubscribeError.notAPodcast.offersReport)
        #expect(!SubscribeError.offline.offersReport)
        #expect(!SubscribeError.invalidURL.offersReport)
    }
}
