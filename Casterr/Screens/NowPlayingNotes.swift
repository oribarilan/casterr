import CasterrCore
import SwiftUI

/// An episode's show notes, ready to show.
struct ShowNotes {
    /// On one line, for the start of the notes under the show name.
    let firstLines: String
    /// With paragraphs and underlined links.
    let text: AttributedString
    let layoutDirection: LayoutDirection

    /// Off the main actor, because long notes take a moment. Nil without notes, and for a file in Shared with Casterr.
    @concurrent static func load(_ episode: EpisodeInfo) async -> ShowNotes? {
        guard episode.showKey != .shared, var text = episode.notes else { return nil }
        let words = String(text.characters).split(whereSeparator: \.isWhitespace)
        // Notes that start with a list start with its first item's words.
        let firstLines = words.drop { $0 == "\u{2022}" }.joined(separator: " ")
        for run in text.runs where run.link != nil {
            text[run.range].swiftUI.underlineStyle = .single
        }
        return ShowNotes(
            firstLines: firstLines, text: text,
            layoutDirection: firstLines.isMostlyRightToLeft ? .rightToLeft : .leftToRight)
    }
}

/// The start of the notes on two lines that fade into "more". A tap anywhere on them opens the notes.
struct FirstNotesLines: View {
    /// Nil while the notes load. The lines keep their place, so nothing moves when the notes arrive.
    let notes: ShowNotes?
    let open: () -> Void

    var body: some View {
        Button(action: open) {
            Text(notes?.firstLines ?? "")
                .lineLimit(2, reservesSpace: true)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .bottomTrailing) {
                    more.padding(.leading, 32).hidden()
                        .overlay {
                            LinearGradient(
                                stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.5)],
                                startPoint: .leading, endPoint: .trailing)
                        }
                        .blendMode(.destinationOut)
                }
                .compositingGroup()
                .overlay(alignment: .bottomTrailing) { more }
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.8))
                .padding(.vertical, 4)
                .frame(minHeight: 44)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(notes == nil)
        .environment(\.layoutDirection, notes?.layoutDirection ?? .leftToRight)
        .accessibilityLabel("Show notes")
        .accessibilityIdentifier("firstNotesLines")
    }

    private var more: some View {
        Text("more").fontWeight(.bold).foregroundStyle(.white).opacity(notes == nil ? 0 : 1)
    }
}

/// The full notes in place of the art. A tap on the text or the space under it closes them, and a tap on a link opens
/// the link.
struct NotesReader<ShowLine: View>: View {
    let notes: ShowNotes
    let title: String
    let artworkURL: URL?
    let showTitle: String
    @ViewBuilder let showLine: ShowLine
    let close: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                ArtworkView(url: artworkURL, title: showTitle, size: 56)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).fontWeight(.heavy).lineLimit(2)
                    showLine
                }
                .font(.subheadline)
                Spacer(minLength: 0)
            }
            // Clear of Share, which sits in the corner.
            .padding(.trailing, 56)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)

            GeometryReader { proxy in
                ScrollView {
                    Text(notes.text)
                        .multilineTextAlignment(.leading)
                        .foregroundStyle(.white.opacity(0.9))
                        .frame(maxWidth: .infinity, minHeight: proxy.size.height, alignment: .topLeading)
                        .contentShape(.rect)
                        .onTapGesture(perform: close)
                        .accessibilityIdentifier("showNotes")
                }
                .environment(\.layoutDirection, notes.layoutDirection)
            }

            Button(action: close) {
                Label("Close notes", systemImage: "chevron.down").roundControl()
            }
            .buttonStyle(.plain)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .accessibilityIdentifier("closeNotes")
        }
    }
}
