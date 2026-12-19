import SwiftUI

/// A one-time, just-in-time tip in Cassy's sticker style, pointing at a control.
///
/// Mark the control with `.cassyTipTarget(_:)`, host tips on the screen with `.cassyTips(_:)`,
/// and create the tip with `CassyTip.once(_:target:text:)` at the moment the listener needs it.
/// The tip closes with its ✕ or a tap anywhere else, and never shows again. A tap on the target also
/// reaches the control.
struct CassyTip: Equatable {
    /// Names the tip, so it shows once per install.
    let id: String
    /// The `cassyTipTarget` it points at.
    let target: String
    let text: String
    /// A bold first line, for a tip that asks something.
    var title: String?
    /// A question's two answers, in place of the ✕.
    var buttons: Buttons?

    /// Two answers. A tap outside the tip counts as the second.
    struct Buttons {
        let yes: String
        let no: String
        /// Hears true for `yes`.
        let answer: (Bool) -> Void
    }

    /// The tip, if it hasn't been shown before. Creating it counts as showing it.
    static func once(
        _ id: String, target: String, text: String, title: String? = nil, buttons: Buttons? = nil
    ) -> CassyTip? {
        guard !hasShown(id) else { return nil }
        markShown(id)
        return CassyTip(id: id, target: target, text: text, title: title, buttons: buttons)
    }

    static func == (a: CassyTip, b: CassyTip) -> Bool {
        a.id == b.id && a.target == b.target && a.text == b.text && a.title == b.title
    }

    static func hasShown(_ id: String) -> Bool {
        UserDefaults.standard.bool(forKey: key(id))
    }

    /// For when the listener already did what the tip would teach.
    static func markShown(_ id: String) {
        UserDefaults.standard.set(true, forKey: key(id))
    }

    private static func key(_ id: String) -> String { "hasSeenTip.\(id)" }
}

/// Where each tip target sits on screen, keyed by target name.
private struct CassyTipAnchors: PreferenceKey {
    static let defaultValue: [String: Anchor<CGRect>] = [:]
    static func reduce(value: inout [String: Anchor<CGRect>], nextValue: () -> [String: Anchor<CGRect>]) {
        value.merge(nextValue()) { _, new in new }
    }
}

/// The showing tip's target, and how a tap on it closes the tip.
private struct CassyTipTap {
    let target: String
    let close: () -> Void
}

extension EnvironmentValues {
    @Entry fileprivate var cassyTipTap: CassyTipTap?
}

extension View {
    /// Makes this view a place a tip can point at.
    func cassyTipTarget(_ name: String) -> some View {
        modifier(CassyTipTarget(name: name))
    }

    /// Shows `tip` over this view, pointing at its target while the target is on screen.
    func cassyTips(_ tip: Binding<CassyTip?>) -> some View {
        environment(
            \.cassyTipTap,
            tip.wrappedValue.map { current in
                CassyTipTap(target: current.target) { close(tip, current, yes: false) }
            }
        )
        .overlayPreferenceValue(CassyTipAnchors.self) { anchors in
            GeometryReader { proxy in
                if let current = tip.wrappedValue, let anchor = anchors[current.target] {
                    CassyTipLayer(tip: current, target: proxy[anchor], area: proxy.size) { yes in
                        close(tip, current, yes: yes)
                    }
                }
            }
        }
    }
}

/// Closes `current`, unless the control's own action already put another tip in its place.
@MainActor
private func close(_ tip: Binding<CassyTip?>, _ current: CassyTip, yes: Bool) {
    if tip.wrappedValue == current { withAnimation(.easeOut(duration: 0.15)) { tip.wrappedValue = nil } }
    current.buttons?.answer(yes)
}

/// Reports a target's place, and closes the tip that points at it when the listener taps it.
private struct CassyTipTarget: ViewModifier {
    let name: String
    @Environment(\.cassyTipTap) private var tap

    func body(content: Content) -> some View {
        content
            .anchorPreference(key: CassyTipAnchors.self, value: .bounds) { [name: $0] }
            .simultaneousGesture(
                TapGesture().onEnded { tap?.close() }, including: tap?.target == name ? .all : .subviews)
    }
}

/// Catches taps anywhere to close the tip, and places the bubble under its target, or above it near the bottom.
private struct CassyTipLayer: View {
    let tip: CassyTip
    let target: CGRect
    let area: CGSize
    /// Hears true only for a question's first answer.
    let close: (Bool) -> Void

    private let margin: CGFloat = 12

    var body: some View {
        let width: CGFloat = tip.buttons == nil ? 250 : 290
        let below = target.maxY + (tip.buttons == nil ? 120 : 200) < area.height
        let x = min(max(target.midX - width / 2, margin), area.width - width - margin)
        ZStack(alignment: .topLeading) {
            // The hole lets a tap on the target reach the control.
            Color.clear
                .contentShape(Outside(hole: target), eoFill: true)
                .onTapGesture { close(false) }
                .accessibilityHidden(true)
            CassyTipBubble(tip: tip, tailX: target.midX - x, tailOnTop: below, close: close)
                .frame(width: width)
                .fixedSize(horizontal: false, vertical: true)
                .alignmentGuide(.leading) { _ in -x }
                .alignmentGuide(.top) { d in below ? -(target.maxY + 4) : -(target.minY - 4 - d.height) }
        }
        .transition(.opacity)
    }
}

/// The whole area except `hole`, with an even-odd fill.
private struct Outside: Shape {
    let hole: CGRect

    func path(in rect: CGRect) -> Path {
        var path = Path(rect)
        path.addRect(hole)
        return path
    }
}

/// The sticker bubble: cream fill, dark outline, hard orange shadow, a tail, and a ✕ in faded ink, readable in dark mode too.
private struct CassyTipBubble: View {
    let tip: CassyTip
    let tailX: CGFloat
    let tailOnTop: Bool
    let close: (Bool) -> Void

    var body: some View {
        let shape = TipShape(tailX: tailX, tailOnTop: tailOnTop)
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 3) {
                    if let title = tip.title {
                        Text(title).font(.subheadline.weight(.bold))
                    }
                    Text(tip.text)
                        .font(tip.title == nil ? .subheadline.weight(.semibold) : .subheadline)
                }
                .foregroundStyle(Color.onTangerine)
                .frame(maxWidth: .infinity, alignment: .leading)
                if tip.buttons == nil {
                    Button("Dismiss tip", systemImage: "xmark") { close(false) }
                        .labelStyle(.iconOnly)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(Color.onTangerine.opacity(0.6))
                        .frame(width: 22, height: 22)
                        .background(Color.onTangerine.opacity(0.1), in: .circle)
                        .buttonStyle(.plain)
                }
            }
            if let buttons = tip.buttons {
                HStack(spacing: 8) {
                    Button {
                        close(true)
                    } label: {
                        Text(buttons.yes).frame(maxWidth: .infinity, minHeight: 34)
                    }
                    .foregroundStyle(Color.onTangerine)
                    .background(Color.tangerine, in: .capsule)
                    Button {
                        close(false)
                    } label: {
                        Text(buttons.no).frame(maxWidth: .infinity, minHeight: 34)
                    }
                    .foregroundStyle(Color.onTangerine)
                    .background(Color.onTangerine.opacity(0.08), in: .capsule)
                }
                .font(.subheadline.weight(.semibold))
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, tailOnTop ? TipShape.tail + 10 : 10)
        .padding(.bottom, tailOnTop ? 10 : TipShape.tail + 10)
        .background {
            shape.fill(Color.cassyOrange).offset(x: 3, y: 3)
            shape.fill(Color.cassyCream)
            shape.stroke(Color.onTangerine, lineWidth: 2)
        }
        .accessibilityElement(children: .contain)
    }
}

/// A rounded rectangle with a small tail on its top or bottom edge, at `tailX`.
private struct TipShape: Shape {
    static let tail: CGFloat = 9
    let tailX: CGFloat
    let tailOnTop: Bool

    func path(in rect: CGRect) -> Path {
        let r: CGFloat = 14
        let t = Self.tail
        let half: CGFloat = 8
        let body = CGRect(x: rect.minX, y: rect.minY + (tailOnTop ? t : 0), width: rect.width, height: rect.height - t)
        let tx = min(max(tailX, body.minX + r + half), body.maxX - r - half)
        return Path { p in
            p.move(to: CGPoint(x: body.minX + r, y: body.minY))
            if tailOnTop {
                p.addLine(to: CGPoint(x: tx - half, y: body.minY))
                p.addLine(to: CGPoint(x: tx, y: body.minY - t))
                p.addLine(to: CGPoint(x: tx + half, y: body.minY))
            }
            p.addLine(to: CGPoint(x: body.maxX - r, y: body.minY))
            p.addArc(
                tangent1End: CGPoint(x: body.maxX, y: body.minY), tangent2End: CGPoint(x: body.maxX, y: body.minY + r),
                radius: r)
            p.addLine(to: CGPoint(x: body.maxX, y: body.maxY - r))
            p.addArc(
                tangent1End: CGPoint(x: body.maxX, y: body.maxY), tangent2End: CGPoint(x: body.maxX - r, y: body.maxY),
                radius: r)
            if !tailOnTop {
                p.addLine(to: CGPoint(x: tx + half, y: body.maxY))
                p.addLine(to: CGPoint(x: tx, y: body.maxY + t))
                p.addLine(to: CGPoint(x: tx - half, y: body.maxY))
            }
            p.addLine(to: CGPoint(x: body.minX + r, y: body.maxY))
            p.addArc(
                tangent1End: CGPoint(x: body.minX, y: body.maxY), tangent2End: CGPoint(x: body.minX, y: body.maxY - r),
                radius: r)
            p.addLine(to: CGPoint(x: body.minX, y: body.minY + r))
            p.addArc(
                tangent1End: CGPoint(x: body.minX, y: body.minY), tangent2End: CGPoint(x: body.minX + r, y: body.minY),
                radius: r)
            p.closeSubpath()
        }
    }
}

#if DEBUG
    /// A tip under a control at the top, and one above a control near the bottom.
    #Preview("Tips") {
        @Previewable @State var tip: CassyTip? = CassyTip(
            id: "preview", target: "top", text: "Swipe right to queue it, or left to remove it.")
        VStack {
            Button("Top control") {}.cassyTipTarget("top")
            Spacer()
            HStack {
                Button("Show the top tip") {
                    tip = CassyTip(id: "preview", target: "top", text: "Swipe right to queue it, or left to remove it.")
                }
                Button("Show the bottom tip") {
                    tip = CassyTip(
                        id: "preview", target: "bottom",
                        text: "Double press your AirPods to bookmark the moment. Triple press skips back 15.")
                }
            }
            .buttonStyle(.bordered)
            Spacer()
            Button("Bottom control") {}.cassyTipTarget("bottom")
        }
        .padding()
        .cassyTips($tip)
        .previewEnvironment()
    }
#endif
