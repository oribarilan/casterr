import Foundation

/// The loudness of one short slice of audio, at its media time.
public struct Loudness: Equatable, Sendable {
    /// Each reading covers this much audio.
    public static let slice: TimeInterval = 0.01

    public let time: TimeInterval
    /// Root mean square of the samples, 0 for silence.
    public let level: Float

    public init(time: TimeInterval, level: Float) {
        self.time = time
        self.level = level
    }
}

/// Easy Resume: after a pause, play again from the longest quiet gap in a window before where the speech stopped,
/// so the listener hears the end of the thought. The window goes further back the longer the listener was away.
public enum EasyResume {
    /// How far before where the speech stopped to look for a gap.
    public struct Window: Equatable, Sendable {
        public let nearest: TimeInterval
        public let farthest: TimeInterval
    }

    /// After a quick break, and always with the switch off.
    public static let short = Window(nearest: 2, farthest: 6)
    /// From an hour away.
    public static let middle = Window(nearest: 5, farthest: 12)
    /// From eight hours away.
    public static let long = Window(nearest: 8, farthest: 20)
    static let middleFrom: TimeInterval = 60 * 60
    static let longFrom: TimeInterval = 8 * 60 * 60

    /// How much audio before the pause point to read: enough to find where the speech stopped when the pause
    /// fell inside a silence, and the longest window before that.
    public static let lookBack: TimeInterval = 24

    /// The window for a listener who was away for `away` seconds.
    public static func window(isOn: Bool, away: TimeInterval) -> Window {
        guard isOn else { return short }
        if away >= longFrom { return long }
        if away >= middleFrom { return middle }
        return short
    }

    /// Where to play again. Speech stopped at the pause point, or where the quiet the pause fell in began; that quiet
    /// never counts. The longest gap reaching into the window wins, the later one on a tie, at its middle or the
    /// nearest point of it inside the window. With no gap in the window, the gap closest to it, at its middle.
    /// With no gap at all, `pausedAt`.
    public static func resumePoint(pausedAt: TimeInterval, readings: [Loudness], window: Window) -> TimeInterval {
        let stretch = readings.filter { $0.time >= pausedAt - lookBack && $0.time < pausedAt }
        var runs = QuietGaps.runs(in: stretch)
        var speechStopped = pausedAt
        if let last = runs.last, last.end >= pausedAt - QuietGaps.contiguity {
            speechStopped = last.start
            runs.removeLast()
        }
        let gaps = runs.filter(QuietGaps.isGap)
        let earliest = speechStopped - window.farthest
        let latest = speechStopped - window.nearest
        let inside = gaps.filter { $0.end > earliest && $0.start < latest }
        // Lengths in whole readings, so float noise doesn't break a tie.
        func slices(_ gap: QuietGaps.Run) -> Int { Int((gap.length / Loudness.slice).rounded()) }
        if let longest = inside.max(by: { (slices($0), $0.start) < (slices($1), $1.start) }) {
            return max(0, min(max(longest.middle, earliest), latest))
        }
        func distance(_ gap: QuietGaps.Run) -> TimeInterval {
            gap.end <= earliest ? earliest - gap.end : gap.start - latest
        }
        return gaps.min { distance($0) < distance($1) }.map { max(0, $0.middle) } ?? pausedAt
    }
}
