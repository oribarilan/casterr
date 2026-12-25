import Foundation
import SwiftData

extension Library {
    // MARK: Subscriptions

    /// Returns false, and changes nothing, when the show is already followed.
    /// Call after saving the feed, so the first triage places the show's newest episode.
    /// Without saved episodes, the first triage places nothing.
    @discardableResult
    public func addSubscription(_ showKey: ShowKey, feedURL: URL) throws -> Bool {
        guard try subscription(showKey) == nil else { return false }
        let record = Subscription(showKey: showKey.rawValue, feedURL: feedURL)
        let dates = try episodeRecords(of: showKey).compactMap(\.publishDate)
        if let newest = dates.max() {
            record.triageAfter = dates.filter { $0 < newest }.max() ?? .distantPast
        }
        // The speed and voice boost the listener gave the show before following it come along.
        if let show = try showRecord(showKey) {
            record.speedOverride = show.speedOverride
            record.voiceBoostOverride = show.voiceBoostOverride
            show.speedOverride = nil
            show.voiceBoostOverride = nil
        }
        modelContext.insert(record)
        try modelContext.save()
        return true
    }

    public func subscriptions() throws -> [SubscriptionInfo] {
        try modelContext.fetch(FetchDescriptor<Subscription>(sortBy: [SortDescriptor(\.subscribedAt)]))
            .compactMap { record in
                guard let feedURL = record.feedURL else { return nil }
                return SubscriptionInfo(
                    showKey: ShowKey(rawValue: record.showKey),
                    feedURL: feedURL,
                    speedOverride: record.speedOverride.map(PlaybackSpeed.init),
                    level: TriageLevel(rawValue: record.level) ?? .inbox,
                    expiryOverride: record.expiryDaysOverride.map(InboxExpiry.init(storedDays:)),
                    starred: record.starred,
                    playInOrder: record.playInOrder
                )
            }
    }

    public func isSubscribed(_ showKey: ShowKey) throws -> Bool {
        try subscription(showKey) != nil
    }

    /// The followed show whose feed is at this address. A show keeps its key when its feed moves, so after a move
    /// only its subscription knows the new address.
    public func followedShow(at feedURL: URL) throws -> ShowKey? {
        guard let key = ShowKey(feedURL: feedURL) else { return nil }
        if try subscription(key) != nil { return key }
        return try subscriptions().first { ShowKey(feedURL: $0.feedURL) == key }?.showKey
    }

    /// Its Inbox episodes move to the archive. Queued episodes of the show stay in the Queue, unless `removingQueued`:
    /// then they move to the archive too, apart from `playing`, which keeps its place.
    /// The show's record keeps the feed address, so its page can still offer Follow, and the show's own speed and
    /// voice boost, for the episodes that stay queued.
    public func removeSubscription(
        _ showKey: ShowKey, removingQueued: Bool = false, keeping playing: EpisodeKey? = nil
    ) throws {
        guard let record = try subscription(showKey) else { return }
        if let show = try showRecord(showKey) {
            if let feedURL = record.feedURL { show.feedURL = feedURL }
            show.speedOverride = record.speedOverride
            show.voiceBoostOverride = record.voiceBoostOverride
        }
        modelContext.delete(record)
        let places: [Place] = removingQueued ? [.inbox, .queue] : [.inbox]
        for place in places {
            for state in try states(in: place)
            where EpisodeKey(rawValue: state.episodeKey).belongs(to: showKey) && state.episodeKey != playing?.rawValue {
                try relocate(state, to: .archive(.unsubscribed), reason: .listener)
            }
        }
        try modelContext.save()
    }

    /// The show's episodes in the playable Queue, in play order.
    public func queuedKeys(of showKey: ShowKey) throws -> [EpisodeKey] {
        try playableQueue().filter { $0.belongs(to: showKey) }
    }

    /// Follows a feed move. The show key never changes.
    public func updateFeedURL(_ showKey: ShowKey, to url: URL) throws {
        try subscription(showKey)?.feedURL = url
        try modelContext.save()
    }

    /// Nil when the show follows the global speed. A show the listener doesn't follow keeps its own speed in its
    /// record, on this device only.
    public func speedOverride(_ showKey: ShowKey) throws -> PlaybackSpeed? {
        let stored =
            if let subscription = try subscription(showKey) { subscription.speedOverride } else {
                try showRecord(showKey)?.speedOverride
            }
        return stored.map(PlaybackSpeed.init)
    }

    public func setSpeedOverride(_ showKey: ShowKey, to speed: PlaybackSpeed?) throws {
        if let subscription = try subscription(showKey) {
            subscription.speedOverride = speed?.value
        } else {
            try showRecord(showKey)?.speedOverride = speed?.value
        }
        try modelContext.save()
    }

    /// Nil when the show follows the global voice boost setting. Kept like the speed.
    public func voiceBoostOverride(_ showKey: ShowKey) throws -> Bool? {
        if let subscription = try subscription(showKey) { return subscription.voiceBoostOverride }
        return try showRecord(showKey)?.voiceBoostOverride
    }

    public func setVoiceBoostOverride(_ showKey: ShowKey, to isOn: Bool?) throws {
        if let subscription = try subscription(showKey) {
            subscription.voiceBoostOverride = isOn
        } else {
            try showRecord(showKey)?.voiceBoostOverride = isOn
        }
        try modelContext.save()
    }

    public func setLevel(_ showKey: ShowKey, to level: TriageLevel) throws {
        try subscription(showKey)?.level = level.rawValue
        try modelContext.save()
    }

    /// Starring a show whose new episodes go to the Inbox sends them to the Queue; other levels stay.
    /// Unstarring removes only the star.
    public func setStarred(_ showKey: ShowKey, _ starred: Bool) throws {
        guard let subscription = try subscription(showKey) else { return }
        subscription.starred = starred
        if starred, subscription.level == TriageLevel.inbox.rawValue {
            subscription.level = TriageLevel.autoQueue.rawValue
        }
        try modelContext.save()
    }

    public func setPlayInOrder(_ showKey: ShowKey, _ isOn: Bool) throws {
        try subscription(showKey)?.playInOrder = isOn
        try modelContext.save()
    }

    /// Nil follows the global setting.
    public func setExpiryOverride(_ showKey: ShowKey, to expiry: InboxExpiry?) throws {
        try subscription(showKey)?.expiryDaysOverride = expiry?.storedDays
        try modelContext.save()
    }
}
