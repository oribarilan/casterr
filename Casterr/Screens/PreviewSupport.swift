#if DEBUG
    import CasterrCore
    import SwiftUI

    /// Sample data for `#Preview`s. Debug builds only.
    @MainActor
    enum PreviewData {
        /// An empty in-memory library and an idle player.
        static let model = try! AppModel(inMemory: true)
        static let show = ShowKey(feedURL: URL(string: "https://example.com/feed.xml")!)!
        static let art = ShowArt(title: "Planet Money", artworkURL: nil)

        static func episode(
            _ title: String = "How Warren Buffett actually got rich", minutes: Double = 32, daysAgo: Double = 1,
            summary: String? =
                "Warren Buffett is one of the richest people on Earth. We go back to the start, to a small textile mill in Massachusetts."
        ) -> EpisodeInfo {
            let audio = URL(string: "https://example.com/\(title.hashValue).mp3")!
            return EpisodeInfo(
                key: EpisodeKey(show: show, guid: title, audioURL: audio), showKey: show, title: title, audioURL: audio,
                publishDate: .now.addingTimeInterval(-daysAgo * 86_400), duration: minutes * 60, summary: summary)
        }

        static let longTitle =
            "The surprisingly long and winding story of how a tiny cassette factory in Ohio ended up shaping the entire podcast industry"
    }

    extension View {
        /// The model, player, tint and rounded type that `CasterrApp` gives every screen.
        func previewEnvironment() -> some View {
            tint(.tangerine)
                .fontDesign(.rounded)
                .environment(PreviewData.model)
                .environment(PreviewData.model.player)
        }
    }
#endif
