import Foundation
import Testing

@testable import CasterrCore

private let feedURL = URL(string: "https://feeds.example.com/planet-money.xml")!
private let otherURL = URL(string: "https://feeds.example.com/indicator.xml")!

/// A library following two shows, with a queued episode, a bookmark with a note, and a failed refresh
/// whose message holds the feed address.
private func filledLibrary() async throws -> Library {
    let library = try Library.open(inMemory: true)
    for (url, title) in [(feedURL, "Planet Money"), (otherURL, "The Indicator")] {
        let show = ShowKey(feedURL: url)!
        let episode = ParsedEpisode(
            guid: "\(title)-1", title: "\(title) secret episode",
            audioURL: URL(string: "https://cdn.example.com/\(title).mp3")!,
            publishDate: Date(timeIntervalSince1970: 1_700_000_000))
        try await library.saveFeed(ParsedShow(title: title, episodes: [episode]), for: show)
        try await library.addSubscription(show, feedURL: url)
        try await library.triage(show)
        try await library.recordRefreshFailure(show, error: "Couldn't reach the feed")
    }
    let show = ShowKey(feedURL: feedURL)!
    let key = try #require(try await library.episodes(of: show).first?.key)
    try await library.addToQueue(key)
    let info = try #require(try await library.episode(key))
    let bookmark = try await library.addBookmark(info, showTitle: "Planet Money", at: 30)
    try await library.setNote("my private note", for: bookmark)
    try await library.recordRefreshFailure(show, error: "The server at feeds.example.com/planet-money.xml failed")
    return library
}

/// A MetricKit payload with fields that must go and fields that may stay.
private let payload = Data(
    """
    {
      "timeStampBegin": "2026-11-26 12:00:00",
      "timeStampEnd": "2026-11-26 12:59:00",
      "hangDiagnostics": [{
        "version": "1.0.0",
        "callStackTree": {"callStackPerThread": true, "callStacks": [{"threadAttributed": true,
          "callStackRootFrames": [{"binaryName": "Casterr", "binaryUUID": "ABC", "offsetIntoBinaryTextSegment": 123,
            "address": 4567, "sampleCount": 20}]}]},
        "diagnosticMetaData": {"appVersion": "0.9", "appBuildVersion": "42", "osVersion": "iPhone OS 27.1",
          "deviceType": "iPhone18,1", "hangDuration": "3.2 sec", "regionFormat": "IL", "pid": 812,
          "bundleIdentifier": "sh.oribi.Casterr", "terminationReason": "Planet Money froze"}
      }]
    }
    """.utf8)

private func report(_ details: BugReport.Details, freezes: [Data] = []) -> BugReport {
    BugReport(
        appVersion: "0.11", build: "42", osVersion: "27.1", model: "iPhone18,1", details: details, downloads: 1,
        freezeReports: freezes)
}

struct BugReportTests {
    @Test func nothingPersonalInTheReport() async throws {
        let library = try await filledLibrary()
        let details = try await library.bugReportDetails()
        let text = report(details, freezes: [try #require(BugReport.allowlisted(payload))]).text
        for personal in ["Planet Money", "Indicator", "secret episode", "my private note", "example.com", "IL\""] {
            #expect(!text.contains(personal), "the report holds \(personal)")
        }
        #expect(details.shows == 2 && details.queue == 1 && details.bookmarks == 1)
    }

    @Test func errorsByKind() async throws {
        let details = try await filledLibrary().bugReportDetails()
        #expect(details.feedErrors == [.unreachable: 1, .other: 1])
        #expect(report(details).text.contains("Couldn't reach the feed: 1\nOther: 1"))
    }

    @Test func failedFollowsByKindAndCode() async throws {
        let details = try await filledLibrary().bugReportDetails()
        let failures = FollowFailures.scratch()
        failures.record(.unreachable, code: -1022)
        failures.record(.notAPodcast, code: nil)
        let follows = BugReport(
            appVersion: "0.11", build: "42", osVersion: "27.1", model: "iPhone18,1", details: details, downloads: 1,
            freezeReports: [], failedFollows: failures.recent
        ).text
        #expect(
            follows.contains("Failed follows (last 30 days)\nCouldn't reach the feed (-1022): 1\nNot a podcast feed: 1")
        )
        #expect(report(details).text.contains("Failed follows (last 30 days)\nNone"))
    }

    @Test func saysWhetherEasyResumeIsOn() async throws {
        let library = try Library.open(inMemory: true)
        #expect(report(try await library.bugReportDetails()).text.contains("Easy Resume: On"))
        try await library.setEasyResume(false)
        #expect(report(try await library.bugReportDetails()).text.contains("Easy Resume: Off"))
    }

    @Test func freezeReportKeepsOnlyTheAllowlist() throws {
        let kept = try #require(BugReport.allowlisted(payload))
        let object = try #require(try JSONSerialization.jsonObject(with: kept) as? [String: Any])
        let hang = try #require((object["hangDiagnostics"] as? [[String: Any]])?.first)
        let metadata = try #require(hang["diagnosticMetaData"] as? [String: Any])
        #expect(Set(metadata.keys) == ["appVersion", "appBuildVersion", "osVersion", "deviceType", "hangDuration"])
        #expect(hang["callStackTree"] != nil)
        #expect(object["timeStampBegin"] as? String == "2026-11-26 12:00:00")
    }

    @Test func payloadWithoutDiagnosticsIsDropped() {
        #expect(BugReport.allowlisted(Data(#"{"timeStampBegin": "x"}"#.utf8)) == nil)
        #expect(BugReport.allowlisted(Data("not json".utf8)) == nil)
    }
}

struct FreezeReportsTests {
    private func store() -> FreezeReports {
        FreezeReports(folder: URL.temporaryDirectory.appending(path: "FreezeReports-\(UUID().uuidString)"))
    }

    @Test func aFreezeFromTheLastLaunchIsKept() throws {
        let reports = store()
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        try reports.save(payload, at: now)
        let kept = reports.recent(now: now)
        #expect(kept.count == 1)
        #expect(!String(decoding: kept[0], as: UTF8.self).contains("regionFormat"))
    }

    @Test func oldFreezeReportsAreDeleted() throws {
        let reports = store()
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        try reports.save(payload, at: now.addingTimeInterval(-31 * 86_400))
        try reports.save(payload, at: now.addingTimeInterval(-29 * 86_400))
        #expect(reports.recent(now: now).count == 1)
        #expect(try FileManager.default.contentsOfDirectory(atPath: reports.folder.path).count == 1)
    }
}

struct BugReportNotificationTests {
    @Test func listsTheSwitchAndWhatIOSAllows() async throws {
        let library = try Library.open(inMemory: true)
        let details = try await library.bugReportDetails()
        let base = { (on: Bool, allowed: Bool) in
            BugReport(
                appVersion: "1.3", build: "1", osVersion: "27.1", model: "iPhone18,1", details: details, downloads: 0,
                freezeReports: [], notifySwitch: on, notifyAllowed: allowed
            ).text
        }
        #expect(base(true, true).contains("New episodes from starred shows: On, iOS allows notifications"))
        #expect(base(false, false).contains("New episodes from starred shows: Off, iOS doesn't allow notifications"))
    }
}
