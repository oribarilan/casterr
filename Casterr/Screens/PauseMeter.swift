import CasterrCore
import SwiftUI

/// The pause icon's two bars, each filling with tangerine from the bottom as loud as the voice is now (left) and a
/// tenth of a second ago (right). The mini player and Now Playing's pause button share it. With Reduce Motion it's
/// the plain pause icon. While a stream waits for audio, a spinner stands in for the bars.
struct PauseMeter: View {
    /// The bars' height; their width and the gap scale with it, in a pause icon's proportions.
    var height: CGFloat = 19
    /// The bars' color under the fill.
    var base = Color(.label)

    @Environment(Player.self) private var player

    var body: some View {
        PauseMeterFace(height: height, base: base, loading: player.isLoading, levels: player.levels)
    }
}

/// The meter's look, fed by the player, or by made-up levels in a preview.
struct PauseMeterFace: View {
    var height: CGFloat = 19
    var base = Color(.label)
    var loading = false
    /// How loud the voice is now and a tenth of a second ago, from 0 to 1.
    let levels: () -> (now: Double, before: Double)

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if loading {
            ProgressView()
                .tint(base)
                .frame(width: height * 1.2, height: height)
                .accessibilityHidden(true)
        } else {
            meter
        }
    }

    private var meter: some View {
        // About ten updates a second, each easing out (fast start, slow finish), so the fill glides with the voice.
        TimelineView(.animation(minimumInterval: 0.1, paused: reduceMotion)) { _ in
            let levels = reduceMotion ? (now: 0.0, before: 0.0) : levels()
            HStack(spacing: height * 0.26) {
                bar(levels.now)
                bar(levels.before)
            }
        }
        .accessibilityHidden(true)
    }

    private func bar(_ level: Double) -> some View {
        let corner = height * 0.1
        return RoundedRectangle(cornerRadius: corner)
            .fill(base)
            .overlay(alignment: .bottom) {
                Rectangle().fill(Color.tangerine).frame(height: height * level)
                    .animation(.easeOut(duration: 0.25), value: level)
            }
            .clipShape(.rect(cornerRadius: corner))
            .frame(width: height * 0.32, height: height)
    }
}

#if DEBUG
    /// A voice that rises and falls, with a tenth of a second between the bars.
    private func speaking() -> (now: Double, before: Double) {
        func level(_ t: Double) -> Double { max(0, sin(t * 3.1) * 0.5 + sin(t * 7.3) * 0.3 + 0.2) }
        let t = Date.now.timeIntervalSinceReferenceDate
        return (level(t), level(t - 0.1))
    }

    #Preview("Mini player and Now Playing") {
        HStack(spacing: 40) {
            PauseMeterFace(levels: speaking)
            Circle().fill(.white).frame(width: 64, height: 64)
                .overlay { PauseMeterFace(height: 24, base: Color(white: 0.12), levels: speaking) }
        }
        .padding(40)
        .background(Color(white: 0.3))
    }

    #Preview("Loading, silent and full") {
        HStack(spacing: 40) {
            PauseMeterFace(loading: true) { (0, 0) }
            PauseMeterFace { (0, 0) }
            PauseMeterFace { (1, 1) }
            PauseMeterFace { (1, 0.2) }
        }
        .padding(40)
    }
#endif
