import Foundation

/// Where and when the listener last paused playing audio, kept on this iPhone so Easy Resume works after a relaunch.
/// A pause belongs to the iPhone it happened on, so it isn't synced.
public struct PauseMemory {
    public struct Pause: Codable, Equatable, Sendable {
        public let episodeKey: String
        public let position: TimeInterval
        public let at: Date
    }

    private let defaults: UserDefaults
    private static let key = "easyResume.pause"

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public var pause: Pause? {
        defaults.data(forKey: Self.key).flatMap { try? JSONDecoder().decode(Pause.self, from: $0) }
    }

    public func remember(_ pause: Pause) {
        defaults.set(try? JSONEncoder().encode(pause), forKey: Self.key)
    }

    public func forget() {
        defaults.removeObject(forKey: Self.key)
    }
}
