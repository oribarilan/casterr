import CasterrCore
import SwiftUI
import UniformTypeIdentifiers

/// The shows you follow, a search of them, Find Shows, adding by URL, and OPML import and export.
/// When you follow nothing, it shows Find Shows instead, and its search covers the directory.
struct ShowsView: View {
    @Environment(AppModel.self) private var model
    @State private var shows: [Row] = []
    @State private var loaded = false
    @State private var query = ""
    /// Find Shows while it's open, with the words it starts with: the Shows tab's search, or none from the + menu.
    @State private var findingShows: FindShowsSearch?
    @State private var addingFeed = false
    @State private var importingOPML = false
    @State private var importReport: OPMLImportReport?
    @State private var importError: String?
    /// The show whose Unfollow, chosen from its tile's menu, waits for the listener to confirm.
    @State private var unfollowing: Row?
    @State private var tip: CassyTip?
    /// A tip on the Find Shows list that stands in for an empty Shows tab. The list stays until the tip closes, so
    /// the follow that fills the tab doesn't take the tip away.
    @State private var findShowsTip: CassyTip?
    /// How many of that show's episodes are queued, read when Unfollow is chosen.
    @State private var unfollowQueued = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Your shows that match the search: every word in the title or author.
    private var matching: [Row] {
        query.isEmpty ? shows : shows.filter { ShowSearch.matches(query, title: $0.title, author: $0.author) }
    }

    var body: some View {
        Group {
            if loaded && (shows.isEmpty || findShowsTip != nil) {
                DiscoverView(query: query, tip: $findShowsTip)
            } else if !query.isEmpty && matching.isEmpty {
                ContentUnavailableView {
                    Label("None of your shows match “\(query)”", systemImage: "magnifyingglass")
                } actions: {
                    Button("Search Podcasts") { findShows(query) }
                        .filledButton()
                        .buttonBorderShape(.capsule)
                }
            } else {
                ScrollView {
                    // Starred shows get their own section, except while searching or when none is starred. The
                    // same two grids in both cases, so the first star moves one tile instead of redrawing them all.
                    let starred = query.isEmpty ? matching.filter(\.starred) : []
                    section(starred.isEmpty ? nil : "Starred", starred)
                    section(
                        starred.isEmpty ? nil : "More Shows", query.isEmpty ? matching.filter { !$0.starred } : matching
                    )
                    if !query.isEmpty { searchPodcastsRow }
                }
                .background(Color(.systemGroupedBackground))
                .cassyTips($tip)
            }
        }
        .searchable(text: $query, prompt: "Search shows")
        .navigationTitle("Shows")
        .toolbar {
            Menu("Add", systemImage: "plus") {
                Button("Find Shows", systemImage: "magnifyingglass") { findShows("") }
                Button("Import from Apple Podcasts", systemImage: "antenna.radiowaves.left.and.right") {
                    model.applePodcastsImport = .steps
                }
                Divider()
                Button("Add by Feed Address", systemImage: "link") { addingFeed = true }
                Button("Import OPML File", systemImage: "square.and.arrow.down") { importingOPML = true }
                Divider()
                ShareLink(
                    item: OPMLExport(library: model.library),
                    preview: SharePreview("Casterr Shows")
                ) {
                    Label("Export OPML File", systemImage: "square.and.arrow.up")
                }
            }
        }
        .refreshable { await model.refresh() }
        .sheet(isPresented: $addingFeed) { AddFeedView() }
        .sheet(item: $findingShows) { FindShowsView(firstSearch: $0.words) { findingShows = nil } }
        .sheet(item: $importReport) { ImportReportView(report: $0) }
        .fileImporter(
            isPresented: $importingOPML, allowedContentTypes: [.xml, UTType(filenameExtension: "opml") ?? .xml]
        ) { result in
            Task { await importOPML(result) }
        }
        .alert("Import failed", isPresented: .constant(importError != nil), presenting: importError) { _ in
            Button("OK") { importError = nil }
        } message: {
            Text($0)
        }
        .reload(on: model.revision([.follows, .feeds])) { await load() }
    }

    /// Opens Find Shows, with the search already typed when it comes from the Shows tab's search.
    /// The sheet gets the words as its item, so its first opening can't use words from before.
    private func findShows(_ search: String) {
        findingShows = FindShowsSearch(words: search)
    }

    /// Under your matches: the same words in Find Shows, which searches every podcast.
    private var searchPodcastsRow: some View {
        Button {
            findShows(query)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                Text("Search podcasts for “\(query)”")
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(14)
            .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 14))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .foregroundStyle(.tint)
        .padding([.horizontal, .bottom])
        .padding(.top, 8)
        .accessibilityIdentifier("searchPodcasts")
    }

    private func grid(_ rows: [Row]) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12, alignment: .top), count: 3), spacing: 16)
        {
            ForEach(rows, id: \.key) { show in
                NavigationLink(value: Route.show(show.key)) { ShowTile(show: show) }
                    .cassyTipTarget("tile.\(show.key.rawValue)")
                    .buttonStyle(.plain)
                    // Room around the lifted tile, so its corners don't cut off the title.
                    .contentShape(.contextMenuPreview, .rect(cornerRadius: 16).inset(by: -8))
                    .contextMenu {
                        // Files shared to Casterr aren't a followed show, so their tile has no menu.
                        if show.key != .shared { menu(show) }
                    }
                    // On the tile, so the question points at the show it's about.
                    .unfollowQuestion(
                        isPresented: Binding(
                            get: { unfollowing?.key == show.key }, set: { if !$0 { unfollowing = nil } }),
                        queued: unfollowQueued
                    ) { unfollow(show, removingQueued: $0) }
            }
        }
        .padding(.horizontal)
    }

    /// Star or Unstar, Share Show, and Unfollow, which asks first as on the show page.
    @ViewBuilder private func menu(_ show: Row) -> some View {
        Button(show.starred ? "Unstar" : "Star", systemImage: show.starred ? "star.slash" : "star") {
            setStarred(show, !show.starred)
        }
        if let info = show.info {
            ArtShareLink(share: ShareText.show(info), art: nil) {
                Label("Share Show", systemImage: "square.and.arrow.up")
            }
        }
        Button("Unfollow", systemImage: "minus.circle", role: .destructive) {
            Task {
                unfollowQueued = await model.queuedToRemove(of: show.key)
                unfollowing = show
            }
        }
    }

    /// Moves the tile at once, then saves. Starring sends an Inbox show's new episodes to the Queue.
    private func setStarred(_ show: Row, _ star: Bool) {
        withAnimation(.snappy) {
            if let index = shows.firstIndex(where: { $0.key == show.key }) { shows[index].starred = star }
        }
        Task { await model.change(.follows) { try await model.library.setStarred(show.key, star) } }
        // The menu has closed by now, so the question points at the tile.
        tip = model.notifications.tip(starring: star, show: show.title, target: "tile.\(show.key.rawValue)")
    }

    /// As on the show page: unfollows, and keeps the feed address so the show's page can follow it again.
    private func unfollow(_ show: Row, removingQueued: Bool) {
        unfollowing = nil
        withAnimation(.snappy) { shows.removeAll { $0.key == show.key } }
        Task {
            await model.change(.following) {
                try await model.unfollow(show.key, removingQueued: removingQueued)
            }
        }
    }

    /// A grid of tiles under a heading, or with no heading when `title` is nil.
    @ViewBuilder private func section(_ title: String?, _ rows: [Row]) -> some View {
        if !rows.isEmpty {
            if let title {
                Text(title)
                    .font(.title3.weight(.bold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .padding(.top, 8)
                    .accessibilityAddTraits(.isHeader)
            }
            grid(rows)
        }
    }

    private func load() async {
        let library = model.library
        let subscriptions = (try? await library.subscriptions()) ?? []
        var loaded: [Row] = []
        for subscription in subscriptions {
            let show = try? await library.show(subscription.showKey)
            loaded.append(
                Row(
                    key: subscription.showKey,
                    title: show?.title ?? subscription.feedURL.absoluteString,
                    author: show?.author, artworkURL: show?.artworkURL,
                    starred: subscription.starred,
                    failing: show?.lastRefreshError != nil, info: show, feedURL: subscription.feedURL))
        }
        loaded.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        // Files shared to Casterr follow the shows you subscribe to, once there's at least one.
        if let shared = try? await library.show(.shared), !((try? await library.episodes(of: .shared)) ?? []).isEmpty {
            loaded.append(
                Row(
                    key: .shared, title: shared.title, author: nil, artworkURL: shared.artworkURL,
                    starred: false, failing: false, info: nil, feedURL: nil))
        }
        // A reload after Star or Unfollow lands while the tile still moves. Without an animation of its own, it would
        // end that move at once. The first load fills the page without one.
        withAnimation(self.loaded && !reduceMotion ? .snappy : nil) {
            shows = loaded
            self.loaded = true
        }
    }

    private func importOPML(_ result: Result<URL, any Error>) async {
        do {
            let url = try result.get()
            let accessing = url.startAccessingSecurityScopedResource()
            defer { if accessing { url.stopAccessingSecurityScopedResource() } }
            let data = try Data(contentsOf: url)
            importReport = try await model.feeds.importOPML(data)
        } catch OPMLError.notOPML {
            importError = "That file isn't an OPML file."
        } catch {
            importError = error.localizedDescription
        }
        await model.change {}
    }
}

/// The subscriptions as an OPML file, written when shared.
private struct OPMLExport: Transferable {
    let library: Library

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .xml) { export in
            var feeds: [(title: String, url: URL)] = []
            for subscription in try await export.library.subscriptions() {
                let title = try await export.library.show(subscription.showKey)?.title
                feeds.append((title ?? subscription.feedURL.absoluteString, subscription.feedURL))
            }
            return OPMLWriter.write(feeds)
        }
        .suggestedFileName("Casterr Shows.opml")
    }
}

private struct Row {
    let key: ShowKey
    let title: String
    let author: String?
    let artworkURL: URL?
    var starred: Bool
    let failing: Bool
    /// For Share Show in the tile's menu. Nil for files shared to Casterr.
    let info: ShowInfo?
    let feedURL: URL?
}

/// The words Find Shows opens with.
private struct FindShowsSearch: Identifiable {
    let words: String
    var id: String { words }
}

/// A show in the grid: artwork, title, and a badge for a failing feed. Starred shows sit in their own section.
private struct ShowTile: View {
    let show: Row

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            GeometryReader { geometry in
                ArtworkView(url: show.artworkURL, title: show.title, size: geometry.size.width)
                    .overlay(alignment: .topTrailing) {
                        if show.failing { badge("exclamationmark", .yellow, .black).padding(5) }
                    }
            }
            .aspectRatio(1, contentMode: .fit)
            Text(show.title)
                .font(.caption.weight(.semibold))
                .lineLimit(2)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([show.title, show.author].compactMap(\.self).joined(separator: ", "))
        .accessibilityValue(
            [show.starred ? "Starred" : nil, show.failing ? "Feed not answering" : nil].compactMap(\.self).joined(
                separator: ", ")
        )
        .accessibilityAddTraits(.isButton)
    }

    private func badge(_ symbol: String, _ fill: Color, _ ink: Color) -> some View {
        Image(systemName: symbol)
            .font(.caption2.weight(.bold))
            .foregroundStyle(ink)
            .frame(width: 22, height: 22)
            .background(fill, in: .circle)
            .shadow(radius: 2)
    }
}

struct ImportReportView: View {
    @Environment(\.dismiss) private var dismiss
    let report: OPMLImportReport

    var body: some View {
        NavigationStack {
            List {
                Section {
                    LabeledContent("Followed", value: "\(report.subscribed.count)")
                    LabeledContent("Already following", value: "\(report.alreadySubscribed.count)")
                }
                if !report.failures.isEmpty {
                    Section("Couldn't add") {
                        ForEach(Array(report.failures.enumerated()), id: \.offset) { _, failure in
                            VStack(alignment: .leading) {
                                Text(failure.title ?? failure.url ?? "Untitled")
                                Text(failure.reason).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Import")
            .toolbar { Button("Done") { dismiss() } }
        }
    }
}

private struct AddFeedView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var address = ""
    @State private var failure: (any Error)?
    @State private var working = false

    var body: some View {
        NavigationStack {
            Form {
                TextField("https://example.com/feed.xml", text: $address)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .accessibilityIdentifier("feedAddress")
                if let failure { FollowFailureMessage(error: failure) }
            }
            .navigationTitle("Add Show")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Follow") { Task { await subscribe() } }
                        .disabled(address.isEmpty || working)
                }
            }
        }
    }

    private func subscribe() async {
        guard let url = URL(string: address.trimmingCharacters(in: .whitespaces)) else {
            failure = SubscribeError.invalidURL
            return
        }
        working = true
        defer { working = false }
        do {
            _ = try await model.feeds.subscribe(to: url)
            await model.change([.follows, .feeds, .episodes]) {}
            dismiss()
        } catch {
            failure = error
        }
    }
}
