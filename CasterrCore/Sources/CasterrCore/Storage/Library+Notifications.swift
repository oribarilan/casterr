import Foundation

/// What one notification for a new episode says.
public struct NewEpisodeAlert: Equatable, Sendable {
    /// The episode, so posting the same episode twice replaces the first notification.
    public var episode: EpisodeKey
    /// Groups the notifications of one show, and is what a tap opens.
    public var show: ShowKey
    /// "New from Planet Money".
    public var title: String
    /// The episode's title.
    public var body: String
}

extension Library {
    /// The notifications for `placed` episodes whose show is followed and starred, in the same order.
    public func newEpisodeAlerts(for placed: [EpisodeKey]) throws -> [NewEpisodeAlert] {
        guard !placed.isEmpty else { return [] }
        let starred = Set(try subscriptions().filter(\.starred).map(\.showKey))
        return try placed.compactMap { key in
            guard let episode = try episode(key), starred.contains(episode.showKey),
                let show = try show(episode.showKey)
            else { return nil }
            return NewEpisodeAlert(
                episode: key, show: episode.showKey, title: "New from \(show.title)", body: episode.title)
        }
    }
}
