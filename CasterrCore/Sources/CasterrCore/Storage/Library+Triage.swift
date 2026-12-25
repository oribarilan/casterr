import Foundation
import SwiftData

extension Library {
    // MARK: Triage

    /// Places the show's new episodes by its level, oldest first. New means published after
    /// the subscription's triage date and never placed. Undated episodes are never new.
    /// The first triage of a subscription from before triage existed places nothing.
    @discardableResult
    public func triage(_ showKey: ShowKey) throws -> RefreshSummary {
        try triage([showKey])
    }

    /// Places the new episodes of all these shows, oldest first across them, so where they land in the Queue
    /// follows their release and not which feed answered first.
    @discardableResult
    public func triage(_ showKeys: [ShowKey]) throws -> RefreshSummary {
        var fresh: [(key: EpisodeKey, date: Date, destination: (place: Place, reason: MoveReason))] = []
        for showKey in showKeys {
            guard let subscription = try subscription(showKey) else { continue }
            let records = try episodeRecords(of: showKey)
            guard let after = subscription.triageAfter else {
                subscription.triageAfter = records.compactMap(\.publishDate).max() ?? clock()
                continue
            }
            let destination = (TriageLevel(rawValue: subscription.level) ?? .inbox).destination
            for record in records {
                guard let date = record.publishDate, date > after else { continue }
                fresh.append((EpisodeKey(rawValue: record.key), date, destination))
            }
        }
        var summary = RefreshSummary()
        for episode in fresh.sorted(by: { $0.date < $1.date }) where try state(episode.key) == nil {
            let destination = episode.destination
            try relocate(state(episode.key, creating: true)!, to: destination.place, reason: destination.reason)
            switch destination.place {
            case .inbox:
                summary.arrived += 1
                summary.placed.append(episode.key)
            case .queue:
                summary.queued += 1
                summary.placed.append(episode.key)
            case .archive: summary.skipped += 1
            }
        }
        try modelContext.save()
        return summary
    }

    // MARK: Rule cards

    /// Cards for Inbox-level shows whose card isn't hidden, in subscription order.
    public func ruleCards() throws -> [RuleCard] {
        let now = clock()
        let inbox = TriageLevel.inbox.rawValue
        let subscriptions = try modelContext.fetch(
            FetchDescriptor<Subscription>(
                predicate: #Predicate { $0.level == inbox }, sortBy: [SortDescriptor(\.subscribedAt)]))
        let records = try subscriptions.map { try episodeRecords(of: ShowKey(rawValue: $0.showKey)) }
        let keys = records.flatMap { $0.map(\.key) }
        let stateDescriptor = FetchDescriptor<EpisodeState>(predicate: #Predicate { keys.contains($0.episodeKey) })
        let states = Dictionary(grouping: try modelContext.fetch(stateDescriptor), by: \.episodeKey)
            .compactMapValues(keeper)
        var cards: [RuleCard] = []
        for (subscription, records) in zip(subscriptions, records) {
            let show = ShowKey(rawValue: subscription.showKey)
            var episodes: [RuleCard.Episode] = []
            for record in records {
                guard let published = record.publishDate else { continue }
                let state = states[record.key]
                episodes.append(
                    RuleCard.Episode(
                        published: published, firstPlayedAt: state?.firstPlayedAt,
                        place: try state.flatMap { try Place(storedPlace: $0.place, archiveReason: $0.archiveReason) }
                    ))
            }
            guard let kind = RuleCard.evaluate(episodes: episodes, now: now, thresholds: ruleThresholds) else {
                continue
            }
            let hiddenUntil =
                kind == .autoQueue ? subscription.autoQueueCardHiddenUntil : subscription.ignoredCardHiddenUntil
            if hiddenUntil.map({ $0 > now }) ?? false { continue }
            cards.append(RuleCard(show: show, kind: kind))
        }
        return cards
    }

    /// Not now hides the card for 30 days; never hides it for good.
    public func hideRuleCard(_ card: RuleCard, forever: Bool) throws {
        guard let subscription = try subscription(card.show) else { return }
        let until = forever ? Date.distantFuture : clock().addingTimeInterval(RuleCard.hideForNotNow)
        switch card.kind {
        case .autoQueue: subscription.autoQueueCardHiddenUntil = until
        case .ignored: subscription.ignoredCardHiddenUntil = until
        }
        try modelContext.save()
    }

    // MARK: Inbox

    /// Newest first.
    public func inbox() throws -> [EpisodeKey] {
        var dated: [(key: EpisodeKey, date: Date)] = []
        for state in try states(in: .inbox) {
            let key = EpisodeKey(rawValue: state.episodeKey)
            dated.append((key, try episodeRecord(key)?.publishDate ?? .distantPast))
        }
        return dated.sorted { $0.date > $1.date }.map(\.key)
    }

    public func inboxCount() throws -> Int {
        try states(in: .inbox).count
    }

    public func dismiss(_ key: EpisodeKey) throws {
        try relocate(state(key, creating: true)!, to: .archive(.dismissed), reason: .listener)
        try modelContext.save()
    }

    /// Whole days until each Inbox episode leaves, rounded up. Episodes whose period is never are left out.
    public func inboxDaysLeft() throws -> [EpisodeKey: Int] {
        let (now, entries) = try timedInbox()
        var left: [EpisodeKey: Int] = [:]
        for entry in entries {
            let remaining = Double(entry.days) * 86_400 - now.timeIntervalSince(entry.enteredAt)
            left[entry.key] = max(0, Int((remaining / 86_400).rounded(.up)))
        }
        return left
    }

    /// Moves Inbox episodes that waited their show's period, or the global one, to the archive.
    /// Returns how many expired.
    @discardableResult
    public func expireInbox() throws -> Int {
        let (now, entries) = try timedInbox()
        var expired = 0
        for entry in entries where InboxExpiry.days(entry.days).hasExpired(enteredAt: entry.enteredAt, now: now) {
            try relocate(entry.state, to: .archive(.expired), reason: .expired(days: entry.days))
            expired += 1
        }
        try modelContext.save()
        return expired
    }

    private typealias TimedEntry = (state: EpisodeState, key: EpisodeKey, days: Int, enteredAt: Date)

    /// The current time, and each Inbox episode whose period (its show's, or the global one) is a number of days.
    /// Episodes whose period is never, or with no move time, are left out.
    private func timedInbox() throws -> (now: Date, entries: [TimedEntry]) {
        let global = InboxExpiry(storedDays: try settings().expiryDays)
        let overrides = try modelContext.fetch(FetchDescriptor<Subscription>()).compactMap { record in
            record.expiryDaysOverride.map {
                (show: ShowKey(rawValue: record.showKey), expiry: InboxExpiry(storedDays: $0))
            }
        }
        let now = clock()
        let entries = try states(in: .inbox).compactMap { state -> TimedEntry? in
            let key = EpisodeKey(rawValue: state.episodeKey)
            let expiry = overrides.first { key.belongs(to: $0.show) }?.expiry ?? global
            guard case .days(let days) = expiry, let enteredAt = state.movedAt else { return nil }
            return (state: state, key: key, days: days, enteredAt: enteredAt)
        }
        return (now, entries)
    }
}
