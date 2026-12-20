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

/// Easy Resume: after a pause, play again from a silence that starts before the pause point, never inside a word.
/// The time away sets how far back: the nearest silence after a short break, or the longest silence in a window that
/// goes further back the longer the listener was away.
public enum EasyResume {
    /// How far before where the speech stopped to look for a gap.
    public struct Window: Equatable, Sendable {
        public let nearest: TimeInterval
        public let farthest: TimeInterval
    }

    /// Which silence to resume in.
    public enum Step: Equatable, Sendable {
        /// The latest silence before the pause point, so as little as possible plays again.
        case nearest
        /// The longest silence reaching into the window.
        case window(Window)
    }

    /// From five minutes away.
    public static let short = Window(nearest: 2, farthest: 6)
    /// From an hour away.
    public static let middle = Window(nearest: 5, farthest: 12)
    /// From eight hours away.
    public static let long = Window(nearest: 8, farthest: 20)
    static let shortFrom: TimeInterval = 5 * 60
    static let middleFrom: TimeInterval = 60 * 60
    static let longFrom: TimeInterval = 8 * 60 * 60
    /// With no silence at all, the nearest step looks for the quietest moment this far back.
    static let nearestReach: TimeInterval = 2

    /// How much audio before the pause point to read: enough to find where the speech stopped when the pause
    /// fell inside a silence, and the longest window before that.
    public static let lookBack: TimeInterval = 24

    /// The step for a listener who was away for `away` seconds. With the switch off, always the nearest silence.
    public static func step(isOn: Bool, away: TimeInterval) -> Step {
        guard isOn, away >= shortFrom else { return .nearest }
        if away >= longFrom { return .window(long) }
        if away >= middleFrom { return .window(middle) }
        return .window(short)
    }

    /// Where to play again, always before `pausedAt`. Speech stopped at the pause point, or where the silence the
    /// pause fell in began. The nearest step resumes in the latest silence: the one the pause fell in, in its part
    /// before the pause, or the latest gap before it. A window takes the longest gap reaching into it, the later one
    /// on a tie, at its middle or the nearest point of it inside the window; with no gap in the window, the gap
    /// closest to it. With no gap at all, the quietest moment the step may use. With no readings, `pausedAt`.
    public static func resumePoint(pausedAt: TimeInterval, readings: [Loudness], step: Step) -> TimeInterval {
        let stretch = readings.filter { $0.time >= pausedAt - lookBack && $0.time < pausedAt }
        var runs = QuietGaps.runs(in: stretch)
        var speechStopped = pausedAt
        var pausedIn: QuietGaps.Run?
        if let last = runs.last, last.end >= pausedAt - QuietGaps.contiguity {
            speechStopped = last.start
            pausedIn = last
            runs.removeLast()
        }
        let gaps = runs.filter(QuietGaps.isGap)
        guard case .window(let window) = step else {
            if let pausedIn, QuietGaps.isGap(pausedIn) { return (pausedIn.start + pausedAt) / 2 }
            if let latest = gaps.last { return max(0, latest.middle) }
            return quietest(in: stretch, from: pausedAt - nearestReach, to: pausedAt) ?? pausedAt
        }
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
        if let closest = gaps.min(by: { distance($0) < distance($1) }) { return max(0, closest.middle) }
        return quietest(in: stretch, from: earliest, to: latest) ?? pausedAt
    }

    /// The middle of the quietest stretch of the shortest gap's length between `from` and `to`, for audio with no
    /// silence, such as music under the voices. Nil when the readings don't cover such a stretch.
    static func quietest(in readings: [Loudness], from: TimeInterval, to: TimeInterval) -> TimeInterval? {
        let span = readings.filter { $0.time >= max(0, from) && $0.time < to }
        let count = Int((QuietGaps.shortestGap / Loudness.slice).rounded())
        guard span.count >= count else { return nil }
        var sum = span.prefix(count).reduce(Float(0)) { $0 + $1.level }
        var best = (sum: sum, start: 0)
        for index in count..<span.count {
            sum += span[index].level - span[index - count].level
            if sum < best.sum { best = (sum, index - count + 1) }
        }
        return (span[best.start].time + span[best.start + count - 1].time + Loudness.slice) / 2
    }
}
