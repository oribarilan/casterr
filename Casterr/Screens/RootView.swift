import CasterrCore
import SwiftUI

struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(Player.self) private var player
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @State private var showingNowPlaying = false
    /// A show tapped in Now Playing, opened once the sheet has closed.
    @State private var showToOpen: ShowKey?
    @State private var showingOnboarding = false

    var body: some View {
        @Bindable var model = model
        // A tap on Queue always opens the Queue itself; Shows and Bookmarks keep the page the listener left.
        // iOS goes back to a tab's main page on a second tap. Only taps pass through this setter, so pages
        // the app opens by itself, such as the Inbox from the refresh message, stay open.
        TabView(
            selection: Binding(
                get: { model.tab },
                set: { tab in
                    if tab == .queue { model.queuePath = [] }
                    model.tab = tab
                })
        ) {
            Tab("Queue", systemImage: "list.bullet", value: AppTab.queue) {
                NavigationStack(path: $model.queuePath) { QueueView().routes() }
            }
            Tab("Shows", systemImage: "square.stack", value: AppTab.shows) {
                NavigationStack(path: $model.showsPath) { ShowsView().routes() }
            }
            Tab("Bookmarks", systemImage: "bookmark", value: AppTab.bookmarks) {
                NavigationStack(path: $model.bookmarksPath) { BookmarksView().routes() }
            }
        }
        .bookmarkToast()
        .cassyToast()
        // The bookmark toast opens its bookmark in the Bookmarks tab, from Now Playing too.
        .onChange(of: model.openingBookmark) { _, request in
            guard request != nil else { return }
            showingNowPlaying = false
            model.bookmarksPath = []
            model.tab = .bookmarks
        }
        .onChange(of: model.openingSettings) { _, section in
            guard let section else { return }
            showingNowPlaying = false
            model.tab = .queue
            model.queuePath = [.settings(section)]
            model.openingSettings = nil
        }
        .onChange(of: model.openingInbox) { _, opening in
            guard opening else { return }
            showingNowPlaying = false
            model.tab = .queue
            model.queuePath = [.inbox]
            model.openingInbox = false
        }
        // What's New is a sheet of its own, so Now Playing closes for it.
        .onChange(of: model.whatsNew != nil) { _, opening in
            if opening { showingNowPlaying = false }
        }
        // A tapped notification opens its show, from Now Playing too.
        .onChange(of: model.openingShow) { _, show in
            guard let show else { return }
            showingNowPlaying = false
            model.tab = .shows
            model.showsPath = [.show(show)]
            model.openingShow = nil
        }
        .tabViewBottomAccessory(isEnabled: player.episode != nil || model.upNext != nil) {
            if player.episode != nil {
                MiniPlayer { showingNowPlaying = true }
            } else if let upNext = model.upNext {
                UpNextBar(upNext: upNext)
            }
        }
        .sheet(isPresented: $showingNowPlaying, onDismiss: openTappedShow) {
            NowPlayingView { show in
                showToOpen = show
                showingNowPlaying = false
            }
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: Binding(get: { model.whatsNew != nil }, set: { if !$0 { model.whatsNew = nil } })) {
            WhatsNewView(releases: model.whatsNew ?? [])
        }
        .applePodcastsImport(active: !showingOnboarding && !showingNowPlaying)
        .sheet(item: $model.appleImportReport) { ImportReportView(report: $0) }
        // Here and not on the row: a row can leave its list while the video is made.
        .fileShareSheet($model.fileShare)
        // The shortcut can bring the listener back while Now Playing is open.
        .onChange(of: model.applePodcastsImport == nil) { _, closed in
            if !closed { showingNowPlaying = false }
        }
        .fullScreenCover(isPresented: $showingOnboarding) {
            OnboardingView {
                hasSeenOnboarding = true
                showingOnboarding = false
            }
            // Onboarding is over the tabs, so it presents the import itself, and Import ends it.
            .applePodcastsImport(active: true) {
                hasSeenOnboarding = true
                showingOnboarding = false
            }
        }
        .task {
            if !hasSeenOnboarding, (try? await model.library.subscriptions().isEmpty) == true {
                showingOnboarding = true
            }
            // After the launch settles, so the toast isn't lost under the first screen.
            try? await Task.sleep(for: .seconds(1))
            model.greetUpdate(hasSeenOnboarding: hasSeenOnboarding)
        }
    }

    private func openTappedShow() {
        guard let show = showToOpen else { return }
        showToOpen = nil
        model.tab = .shows
        model.showsPath = [.show(show)]
    }
}

enum AppTab: Hashable {
    case queue
    case shows
    case bookmarks
}

extension View {
    func routes() -> some View {
        navigationDestination(for: Route.self) { route in
            switch route {
            case .inbox: InboxView()
            case .show(let key): ShowView(showKey: key)
            case .directoryShow(let show):
                if let key = ShowKey(feedURL: show.feedURL) {
                    ShowView(showKey: key, feedURL: show.feedURL, preview: show)
                }
            case .settings(let focus): SettingsView(focus: focus)
            }
        }
    }
}

private struct MiniPlayer: View {
    /// How far iOS 27 insets the accessory's content above the glass bar's bottom edge, measured in the simulator.
    private static let barInset: CGFloat = 5.5
    @Environment(Player.self) private var player
    let open: () -> Void

    var body: some View {
        HStack {
            // The art and the empty space up to the play button open Now Playing too, not only the titles' text.
            Button(action: open) {
                HStack {
                    ArtworkView(url: player.show?.artworkURL, title: player.show?.title ?? "", size: 34)
                    VStack(alignment: .leading) {
                        Text(player.episode?.title ?? "").lineLimit(1)
                        Text(caption).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("miniPlayer")
            Button {
                Task { try? await player.togglePlayPause() }
            } label: {
                if player.isPlaying {
                    PauseMeter()
                } else {
                    Image(systemName: "play.fill").font(.title2)
                }
            }
            .frame(width: 30, height: 30)
            .accessibilityLabel(player.isPlaying ? "Pause" : "Play")
        }
        .padding(.horizontal)
        .overlay(alignment: .bottomLeading) {
            if let fraction = player.fractionHeard {
                GeometryReader { bar in
                    Rectangle().fill(Color.tangerine)
                        .frame(width: bar.size.width * fraction, height: 3)
                        .frame(maxHeight: .infinity, alignment: .bottom)
                }
                // iOS insets the content from the glass bar; reach its bottom edge. The bar clips the ends round.
                .padding(.bottom, -Self.barInset)
                .accessibilityHidden(true)
                .allowsHitTesting(false)
            }
        }
    }

    /// The show, then the minutes left once the length is known: "Planet Money · 23 min left".
    private var caption: String {
        let show = player.show?.title ?? ""
        return player.minutesLeft.map { "\(show.keepingOwnDirection) · \($0) min left" } ?? show
    }
}

/// The bar while nothing is loaded: the new episode the Queue would start, and a play button. A started episode is
/// loaded instead, so the mini player shows it.
private struct UpNextBar: View {
    @Environment(AppModel.self) private var model
    @Environment(Player.self) private var player
    let upNext: UpNext

    var body: some View {
        HStack {
            ArtworkView(url: upNext.artworkURL, title: upNext.showTitle, size: 34)
            Button {
                model.tab = .queue
                model.queuePath = []
            } label: {
                VStack(alignment: .leading, spacing: 1) {
                    Text(upNext.caption).font(.caption.weight(.bold)).foregroundStyle(.tint)
                    Text(upNext.episode.title).lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("upNextBar")
            Button("Play", systemImage: "play.fill") {
                Task { try? await player.resume() }
            }
            .labelStyle(.iconOnly)
            .font(.title2)
            .accessibilityIdentifier("upNextPlay")
        }
        .padding(.horizontal)
    }
}

enum Route: Hashable {
    case inbox
    case show(ShowKey)
    /// A show from Find Shows, with what the directory knows: its page fetches the feed without following it.
    case directoryShow(DirectoryShow)
    case settings(SettingsSection?)
}

extension TimeInterval {
    /// 1:02:03 or 2:03.
    var clock: String {
        let total = Int(max(self, 0))
        let (h, m, s) = (total / 3600, total % 3600 / 60, total % 60)
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%d:%02d", m, s)
    }
}

#if DEBUG
    #Preview("Up next bar") {
        VStack(spacing: 16) {
            UpNextBar(upNext: UpNext(episode: PreviewData.episode(), showTitle: "Planet Money", artworkURL: nil))
            UpNextBar(
                upNext: UpNext(
                    episode: PreviewData.episode(PreviewData.longTitle), showTitle: "Planet Money", artworkURL: nil))
            UpNextBar(upNext: UpNext(episode: PreviewData.episode("Hi"), showTitle: "Hi", artworkURL: nil))
        }
        .padding(.vertical, 10)
        .glassEffect(in: .capsule)
        .padding()
        .previewEnvironment()
    }
#endif
