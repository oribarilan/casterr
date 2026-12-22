import Foundation
import Testing

@testable import CasterrCore

private let showA = ShowKey(feedURL: URL(string: "https://a.example.com/feed")!)!
private let showB = ShowKey(feedURL: URL(string: "https://b.example.com/feed")!)!
private let showC = ShowKey(feedURL: URL(string: "https://c.example.com/feed")!)!

/// Episode `n` of a show, published `n` days after a fixed date.
private func episode(_ n: Int, of show: ShowKey = showA) -> EpisodeKey {
    EpisodeKey(show: show, guid: "ep\(n)", audioURL: URL(string: "https://cdn.example.com/\(n).mp3")!)
}

private func feed(_ numbers: ClosedRange<Int>) -> ParsedShow {
    ParsedShow(
        title: "Show",
        episodes: numbers.map { n in
            ParsedEpisode(
                guid: "ep\(n)", title: "Episode \(n)", audioURL: URL(string: "https://cdn.example.com/\(n).mp3")!,
                publishDate: Date(timeIntervalSince1970: 1_700_000_000 + Double(n) * 86_400)
            )
        })
}

/// A library subscribed to `show`, whose feed holds episodes 1 to `count`, as `FeedService.subscribe` leaves it.
private func subscribed(
    to shows: [ShowKey] = [showA], episodes count: Int = 3, clock: TestClock = TestClock()
) async throws -> Library {
    let library = try Library.open(inMemory: true)
    await library.useClock { clock.now }
    // These tests are about the mechanics, so they pin a 7-day period rather than the default.
    try await library.setGlobalExpiry(.days(7))
    for show in shows {
        try await library.saveFeed(feed(1...count), for: show)
        try await library.addSubscription(show, feedURL: URL(string: show.rawValue)!)
        try await library.triage(show)
    }
    return library
}

/// The show publishes episode `n` and the app refreshes.
private func release(_ n: Int, of show: ShowKey = showA, in library: Library) async throws {
    try await library.saveFeed(feed(1...n), for: show)
    try await library.triage(show)
}

struct SubscribeTriageTests {
    @Test func subscribingPutsOnlyTheNewestEpisodeInTheInbox() async throws {
        let library = try await subscribed(episodes: 200)
        #expect(try await library.inbox() == [episode(200)])
        #expect(try await library.place(of: episode(199)) == nil)
        #expect(try await library.episodes(of: showA).count == 200)
        #expect(try await library.subscriptions().first?.level == .inbox)
    }

    @Test func subscriptionFromBeforeTriagePlacesNothingOnItsFirstRefresh() async throws {
        let library = try Library.open(inMemory: true)
        try await library.addSubscription(showA, feedURL: URL(string: showA.rawValue)!)
        try await release(5, in: library)
        #expect(try await library.inbox().isEmpty)
        try await release(6, in: library)
        #expect(try await library.inbox() == [episode(6)])
    }
}

struct NewEpisodeTriageTests {
    @Test func autoQueueAppendsToTheQueue() async throws {
        let library = try await subscribed()
        try await library.addToQueue(episode(1))
        try await library.setLevel(showA, to: .autoQueue)
        try await release(4, in: library)
        #expect(try await library.queue() == [episode(1), episode(4)])
        #expect(try await library.lastMove(of: episode(4)) == LastMove(reason: .autoQueued))
    }

    @Test func inboxLevelPutsItInTheInbox() async throws {
        let library = try await subscribed()
        try await release(4, in: library)
        #expect(try await library.inbox() == [episode(4), episode(3)])
        #expect(try await library.lastMove(of: episode(4)) == LastMove(reason: .arrived))
    }

    @Test func skipArchivesIt() async throws {
        let library = try await subscribed()
        try await library.setLevel(showA, to: .skip)
        try await release(4, in: library)
        #expect(try await library.place(of: episode(4)) == .archive(.skipped))
    }

    @Test func severalNewEpisodesArePlacedOldestFirst() async throws {
        let library = try await subscribed()
        try await library.setLevel(showA, to: .autoQueue)
        try await release(6, in: library)
        #expect(try await library.queue() == [episode(4), episode(5), episode(6)])
    }

    @Test func refetchingAfterACacheWipeTriagesNothingTwice() async throws {
        let library = try await subscribed()
        try await library.dismiss(episode(3))
        try await library.wipeFeedCache()
        try await release(3, in: library)
        #expect(try await library.inbox().isEmpty)
        #expect(try await library.place(of: episode(3)) == .archive(.dismissed))
    }

    @Test func episodeTheListenerAlreadyPlacedStaysPut() async throws {
        let library = try await subscribed()
        try await library.addToQueue(episode(4))
        try await release(4, in: library)
        #expect(try await library.place(of: episode(4)) == .queue)
        #expect(try await library.lastMove(of: episode(4))?.reason == .listener)
    }

    @Test func unsubscribedShowIsNotTriaged() async throws {
        let library = try await subscribed()
        try await library.removeSubscription(showA)
        try await release(4, in: library)
        #expect(try await library.place(of: episode(4)) == nil)
    }
}

struct PlayNextTests {
    @Test func releasesGoToTheTopNewestFirst() async throws {
        let library = try await subscribed(to: [showA, showB, showC])
        for n in 1...4 { try await library.addToQueue(episode(n, of: showC)) }
        try await library.setLevel(showA, to: .playNext)
        try await library.setLevel(showB, to: .playNext)
        try await release(4, of: showA, in: library)
        try await release(4, of: showB, in: library)
        #expect(
            try await library.queue() == [
                episode(1, of: showC), episode(4, of: showB), episode(4),
                episode(2, of: showC), episode(3, of: showC), episode(4, of: showC),
            ])
    }

    @Test func playInOrderStartsOnAndSaves() async throws {
        let library = try await subscribed()
        #expect(try await library.subscriptions().first?.playInOrder == true)
        try await library.setPlayInOrder(showA, false)
        #expect(try await library.subscriptions().first?.playInOrder == false)
    }

    @Test func playNextOnAQueuedEpisodeGoesRightAfterNowPlaying() async throws {
        let library = try await subscribed(to: [showA, showC])
        for key in [episode(1, of: showC), episode(1), episode(2), episode(2, of: showC)] {
            try await library.addToQueue(key)
        }
        try await library.playNextByListener(episode(2))
        #expect(
            try await library.queue() == [episode(1, of: showC), episode(2), episode(1), episode(2, of: showC)])
    }

    @Test func emptyQueueGetsTheEpisodeAsItsOnlyItem() async throws {
        let library = try await subscribed()
        try await library.setLevel(showA, to: .playNext)
        try await release(4, in: library)
        #expect(try await library.queue() == [episode(4)])
    }

    @Test func unsubscribeCanRemoveQueuedEpisodes() async throws {
        let library = try await subscribed(to: [showA, showB], episodes: 4)
        for key in [episode(1), episode(2, of: showB), episode(3), episode(4)] { try await library.addToQueue(key) }
        #expect(try await library.queuedKeys(of: showA) == [episode(1), episode(3), episode(4)])
        try await library.removeSubscription(showA, removingQueued: true)
        #expect(try await library.queue() == [episode(2, of: showB)])
        #expect(try await library.place(of: episode(3)) == .archive(.unsubscribed))
    }

    @Test func unsubscribeKeepsThePlayingEpisode() async throws {
        let library = try await subscribed(to: [showA, showB], episodes: 4)
        for key in [episode(1), episode(2, of: showB), episode(3)] { try await library.addToQueue(key) }
        try await library.removeSubscription(showA, removingQueued: true, keeping: episode(1))
        #expect(try await library.queue() == [episode(1), episode(2, of: showB)])
    }

    @Test func unsubscribeKeepsBookmarks() async throws {
        let library = try await subscribed(episodes: 4)
        try await library.addToQueue(episode(1))
        let info = try #require(try await library.episode(episode(1)))
        try await library.addBookmark(info, showTitle: "Show", at: 30)
        try await library.removeSubscription(showA, removingQueued: true)
        #expect(try await library.bookmarks().count == 1)
    }
}

struct InboxStoreTests {
    @Test func countsAndListsNewestFirst() async throws {
        let library = try await subscribed()
        try await release(5, in: library)
        #expect(try await library.inbox() == [episode(5), episode(4), episode(3)])
        #expect(try await library.inboxCount() == 3)
    }

    @Test func queueingTakesItOutOfTheInboxToTheEnd() async throws {
        let library = try await subscribed()
        try await library.addToQueue(episode(1))
        try await library.addToQueue(episode(3))
        #expect(try await library.inbox().isEmpty)
        #expect(try await library.queue() == [episode(1), episode(3)])
    }

    @Test func listenerPlayNextGoesSecondWithNoLabel() async throws {
        let library = try await subscribed(episodes: 4)
        for n in 1...4 { try await library.addToQueue(episode(n)) }
        try await library.playNextByListener(episode(4))
        #expect(try await library.queue() == [episode(1), episode(4), episode(2), episode(3)])
        #expect(try await library.lastMove(of: episode(4)) == LastMove(reason: .listener))
    }

    @Test func dismissArchivesIt() async throws {
        let library = try await subscribed()
        try await library.dismiss(episode(3))
        #expect(try await library.place(of: episode(3)) == .archive(.dismissed))
        #expect(try await library.lastMove(of: episode(3)) == LastMove(reason: .listener))
    }

    @Test func unsubscribeArchivesInboxEpisodesAndKeepsQueuedOnes() async throws {
        let library = try await subscribed(to: [showA, showB])
        try await release(5, in: library)
        try await library.addToQueue(episode(4))
        try await library.removeSubscription(showA)
        #expect(try await library.inbox() == [episode(3, of: showB)])
        #expect(try await library.place(of: episode(5)) == .archive(.unsubscribed))
        #expect(try await library.queue() == [episode(4)])
    }
}

struct ExpiryStoreTests {
    @Test func defaultPeriodIs14Days() async throws {
        let library = try Library.open(inMemory: true)
        #expect(try await library.globalExpiry() == .days(14))
        #expect(InboxExpiry.choices == [.days(1), .days(3), .days(7), .days(14), .days(30), .never])
    }

    @Test func episodeExpiresAfterTheGlobalPeriod() async throws {
        let clock = TestClock()
        let library = try await subscribed(clock: clock)
        clock.advance(days: 8)
        try await library.expireInbox()
        #expect(try await library.place(of: episode(3)) == .archive(.expired))
        #expect(try await library.lastMove(of: episode(3))?.reason.label == "Removed after 7 days")
    }

    @Test func showOverrideWins() async throws {
        let clock = TestClock()
        let library = try await subscribed(to: [showA, showB], clock: clock)
        try await library.setExpiryOverride(showA, to: .days(14))
        clock.advance(days: 8)
        try await library.expireInbox()
        #expect(try await library.inbox() == [episode(3)])
        clock.advance(days: 6)
        try await library.expireInbox()
        #expect(try await library.lastMove(of: episode(3))?.reason == .expired(days: 14))
    }

    @Test func daysLeftCountDownAndSkipNever() async throws {
        let clock = TestClock()
        let library = try await subscribed(to: [showA, showB], clock: clock)
        try await library.setExpiryOverride(showB, to: .never)
        #expect(try await library.inboxDaysLeft() == [episode(3): 7])
        clock.advance(days: 4.5)
        #expect(try await library.inboxDaysLeft() == [episode(3): 3])
        clock.advance(days: 2.2)
        #expect(try await library.inboxDaysLeft() == [episode(3): 1])
    }

    @Test func neverKeepsInboxEpisodes() async throws {
        let clock = TestClock()
        let library = try await subscribed(clock: clock)
        try await library.setExpiryOverride(showA, to: .never)
        clock.advance(days: 365)
        try await library.expireInbox()
        #expect(try await library.inbox() == [episode(3)])
    }

    @Test func globalSettingChanges() async throws {
        let clock = TestClock()
        let library = try await subscribed(clock: clock)
        try await library.setGlobalExpiry(.days(3))
        clock.advance(days: 3)
        try await library.expireInbox()
        #expect(try await library.inbox().isEmpty)
    }

    @Test func clearingTheOverrideFollowsTheGlobalSetting() async throws {
        let library = try await subscribed()
        try await library.setExpiryOverride(showA, to: .never)
        try await library.setExpiryOverride(showA, to: nil)
        #expect(try await library.subscriptions().first?.expiryOverride == nil)
    }
}

struct SnapshotTests {
    @Test func snapshotsMatchTheOneByOneReads() async throws {
        let library = try await subscribed()
        try await library.addToQueue(episode(1))
        try await library.setProgress(episode(1), to: 90)
        try await library.markPlayed(episode(2))
        let snapshots = try await library.snapshots(of: [episode(1), episode(2), episode(3)])
        #expect(
            snapshots[episode(1)] == EpisodeSnapshot(place: .queue, move: LastMove(reason: .listener), progress: 90))
        #expect(snapshots[episode(2)]?.place == .archive(.played))
        #expect(snapshots[episode(3)] == EpisodeSnapshot(place: .inbox, move: LastMove(reason: .arrived), progress: 0))
    }
}

struct MoveRecordTests {
    @Test func listenerActionsRecordListenerMoves() async throws {
        let clock = TestClock()
        let library = try await subscribed(clock: clock)
        try await library.addToQueue(episode(1))
        try await library.markPlayed(episode(2))
        for key in [episode(1), episode(2)] {
            #expect(try await library.lastMove(of: key) == LastMove(reason: .listener))
        }
    }

    @Test func untouchedEpisodeHasNoMove() async throws {
        let library = try await subscribed()
        #expect(try await library.lastMove(of: episode(1)) == nil)
    }
}

struct StarStoreTests {
    private func level(_ library: Library) async throws -> (TriageLevel, Bool)? {
        try await library.subscriptions().first.map { ($0.level, $0.starred) }
    }

    @Test func newSubscriptionIsNotStarred() async throws {
        let library = try await subscribed()
        #expect(try await level(library)! == (.inbox, false))
    }

    @Test func starringAnInboxShowQueuesItsNewEpisodes() async throws {
        let library = try await subscribed()
        try await library.setStarred(showA, true)
        #expect(try await level(library)! == (.autoQueue, true))
    }

    @Test(arguments: [TriageLevel.playNext, .skip])
    func starringKeepsOtherSettings(level start: TriageLevel) async throws {
        let library = try await subscribed()
        try await library.setLevel(showA, to: start)
        try await library.setStarred(showA, true)
        #expect(try await level(library)! == (start, true))
    }

    @Test func aStarredShowKeepsItsStarWhenTheSettingChanges() async throws {
        let library = try await subscribed()
        try await library.setStarred(showA, true)
        try await library.setLevel(showA, to: .inbox)
        #expect(try await level(library)! == (.inbox, true))
    }

    @Test func unstarringKeepsTheSetting() async throws {
        let library = try await subscribed()
        try await library.setStarred(showA, true)
        try await library.setStarred(showA, false)
        #expect(try await level(library)! == (.autoQueue, false))
    }
}

struct PlacedEpisodeTests {
    @Test func queuedAndInboxEpisodesAreReported() async throws {
        let library = try await subscribed(to: [showA, showB])
        try await library.setLevel(showA, to: .autoQueue)
        try await library.saveFeed(feed(1...5), for: showA)
        try await library.saveFeed(feed(1...4), for: showB)
        let a = try await library.triage(showA)
        let b = try await library.triage(showB)
        #expect(a.placed == [episode(4), episode(5)])
        #expect(b.placed == [episode(4, of: showB)])
        #expect((a + b).placed == [episode(4), episode(5), episode(4, of: showB)])
    }

    @Test func skippedEpisodesAreNotReported() async throws {
        let library = try await subscribed()
        try await library.setLevel(showA, to: .skip)
        try await library.saveFeed(feed(1...4), for: showA)
        let summary = try await library.triage(showA)
        #expect(summary.skipped == 1)
        #expect(summary.placed.isEmpty)
    }

    @Test func anUnchangedFeedReportsNothing() async throws {
        let library = try await subscribed(episodes: 200)
        #expect(try await library.triage(showA).placed.isEmpty)
    }

    @Test func aFirstTriageReportsNothing() async throws {
        let library = try Library.open(inMemory: true)
        try await library.addSubscription(showA, feedURL: URL(string: showA.rawValue)!)
        try await library.saveFeed(feed(1...5), for: showA)
        #expect(try await library.triage(showA).placed.isEmpty)
    }
}

struct NewEpisodeAlertTests {
    @Test func onlyStarredShowsGetAlerts() async throws {
        let library = try await subscribed(to: [showA, showB])
        try await library.setStarred(showA, true)
        try await library.saveFeed(feed(1...4), for: showA)
        try await library.saveFeed(feed(1...4), for: showB)
        let placed = try await library.triage(showA) + library.triage(showB)
        #expect(placed.placed.count == 2)
        let alerts = try await library.newEpisodeAlerts(for: placed.placed)
        #expect(
            alerts == [NewEpisodeAlert(episode: episode(4), show: showA, title: "New from Show", body: "Episode 4")])
    }

    @Test func nothingPlacedMeansNoAlerts() async throws {
        let library = try await subscribed()
        try await library.setStarred(showA, true)
        #expect(try await library.newEpisodeAlerts(for: []).isEmpty)
    }
}

/// The Queue spec's "Play in order": show A plays in order, and C's episodes stand in for other shows.
/// Episode n of a show is released n days after a fixed date.
struct PlayInOrderTests {
    private let c1 = episode(1, of: showC)
    private let c2 = episode(2, of: showC)

    private func queued(_ keys: [EpisodeKey], shows: [ShowKey] = [showA, showC]) async throws -> Library {
        let library = try await subscribed(to: shows)
        for key in keys { try await library.addToQueue(key) }
        return library
    }

    @Test func toTheTopUnderAnEarlierEpisode() async throws {
        let library = try await queued([c1, episode(1)])
        try await library.setLevel(showA, to: .playNext)
        try await release(4, in: library)
        #expect(try await library.queue() == [c1, episode(1), episode(4)])
    }

    @Test func toTheTopWithNoEarlierEpisode() async throws {
        let library = try await queued([c1, episode(1)], shows: [showA, showB, showC])
        try await library.setLevel(showB, to: .playNext)
        try await release(4, of: showB, in: library)
        #expect(try await library.queue() == [c1, episode(4, of: showB), episode(1)])
    }

    @Test func toTheBottomAboveALaterEpisode() async throws {
        let library = try await queued([c1, episode(2), episode(3), c2])
        try await library.addToQueue(episode(1))
        #expect(try await library.queue() == [c1, episode(1), episode(2), episode(3), c2])
    }

    @Test func playInOrderOff() async throws {
        let library = try await queued([c1, episode(3), c2])
        try await library.setLevel(showA, to: .playNext)
        try await library.setPlayInOrder(showA, false)
        try await release(4, in: library)
        #expect(try await library.queue() == [c1, episode(4), episode(3), c2])
    }

    @Test func orderMixedUpByDragging() async throws {
        let library = try await queued([c1, episode(1), episode(3)])
        try await library.move(episode(1), to: 2)
        try await library.addToQueue(episode(2))
        #expect(try await library.queue() == [c1, episode(3), episode(1), episode(2)])
    }

    @Test func neverAboveNowPlaying() async throws {
        let library = try await queued([episode(3), c1])
        try await library.addToQueue(episode(1))
        #expect(try await library.queue() == [episode(3), episode(1), c1])
    }

    @Test func switchingReordersNothing() async throws {
        let library = try await subscribed(to: [showA, showC])
        try await library.setPlayInOrder(showA, false)
        for key in [c1, episode(3), episode(1)] { try await library.addToQueue(key) }
        try await library.setPlayInOrder(showA, true)
        #expect(try await library.queue() == [c1, episode(3), episode(1)])
    }

    @Test(arguments: [true, false])
    func twoEpisodesInOneRefresh(playInOrder: Bool) async throws {
        let library = try await queued([c1, c2])
        try await library.setLevel(showA, to: .playNext)
        try await library.setPlayInOrder(showA, playInOrder)
        try await release(5, in: library)
        let expected = playInOrder ? [c1, episode(4), episode(5), c2] : [c1, episode(5), episode(4), c2]
        #expect(try await library.queue() == expected)
    }
}
