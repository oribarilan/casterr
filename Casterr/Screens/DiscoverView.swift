import CasterrCore
import SwiftUI

/// Top shows, or search results while there is a query. Follow starts a show at Inbox; Star follows it starred,
/// with new episodes going to the Queue.
/// One Cassy at a time: big while loading or failing, otherwise in the card above the list.
struct DiscoverView: View {
    @Environment(AppModel.self) private var model
    let query: String
    /// In onboarding, the cheer also points at Done.
    var inOnboarding = false
    /// The one-time tip on a star: after the first follow with +, or Cassy's question on the first star. The screen
    /// that shows the list owns it, so the list can stay until the tip closes.
    @Binding var tip: CassyTip?

    @State private var results: [DirectoryShow] = []
    /// The shows you follow, and whether each is starred.
    @State private var followed: [ShowKey: Bool] = [:]
    /// A followed show whose feed moved keeps its key, and Apple lists it at the new address: that address's key,
    /// to the key the show is saved under.
    @State private var moved: [ShowKey: ShowKey] = [:]
    /// Each show's newest save, which runs after the ones before it, and how many are still running.
    /// A tap is never dropped: each waits its turn, and the row shows the latest choice until the last one lands.
    @State private var lastSave: [ShowKey: Task<Void, Never>] = [:]
    @State private var savesRunning: [ShowKey: Int] = [:]
    /// Choices shown before their save lands: true or false for starred, nil for not followed.
    /// A reload while a save is still running keeps them, so nothing flickers back.
    @State private var pending: [ShowKey: Bool?] = [:]
    /// Counts the taps that starred or followed each row, keyed "star.<id>" or "follow.<id>"; a new count spins the icon.
    @State private var spins: [String: Int] = [:]
    @State private var message: String?
    /// The last follow or star that failed, shown above the results with Report a Bug.
    @State private var followFailure: (any Error)?
    @State private var loading = false
    @State private var topShowsFailed = false
    @State private var attempt = 0
    /// After the first load. Before it, a search came with Find Shows opening, so there's no typing to wait for.
    @State private var loadedOnce = false
    /// The other chart (region or United States) is fetched once per visit, so switching is instant.
    @State private var fetchedOtherChart = false
    /// "us" once the listener picks the United States chart; empty follows the phone's region. Kept on this device.
    @AppStorage("chartCountry") private var chosenCountry = ""
    /// Shows already starred when this visit began. Only a star given during the visit makes Cassy cheer.
    @State private var starredBefore: Set<ShowKey>?

    /// What the rows show: the saved follows, with any choice still saving on top.
    private var shown: [ShowKey: Bool] {
        var shown = followed
        for (key, choice) in pending { shown[key] = choice }
        return shown
    }

    private var anyStarred: Bool { shown.values.contains(true) }
    private var starred: Bool {
        shown.contains { $0.value && starredBefore?.contains($0.key) == false }
    }

    /// A search that hasn't answered yet and has nothing listed: placeholder rows stand in for its results.
    /// Also before the first load starts, so Find Shows opened with words never shows an empty list.
    private var searchPending: Bool {
        !query.trimmingCharacters(in: .whitespaces).isEmpty && results.isEmpty && message == nil
    }

    var body: some View {
        Group {
            // Only before the first answer: after "No shows found.", that line stays while the next search runs,
            // instead of the list giving way to Cassy on each letter typed. A search shows placeholder rows instead.
            if loading && results.isEmpty && message == nil && !searchPending {
                VStack(spacing: 10) {
                    CassyView(job: .loading, size: 150)
                    Text("Flipping through the shelves…").foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if topShowsFailed && query.isEmpty {
                CassyEmptyState(
                    job: .error, title: "I couldn't load the top shows.",
                    message: "Search still works. Try a show you love."
                ) {
                    Button("Try Again") { attempt += 1 }
                        .filledButton()
                        .buttonBorderShape(.capsule)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    if (starred && inOnboarding) || query.isEmpty {
                        Section { cassyCard }
                    }
                    if inOnboarding && query.isEmpty && shown.isEmpty { Section { applePodcastsRow } }
                    if let followFailure { FollowFailureMessage(error: followFailure) }
                    Section {
                        if let message {
                            Text(message).foregroundStyle(.secondary)
                        }
                        ForEach(results, id: \.id) { show in
                            row(show)
                        }
                        if searchPending {
                            ForEach(0..<6, id: \.self) { _ in placeholderRow }
                        }
                    } header: {
                        if query.isEmpty { popularHeading } else { Text("Results") }
                    }
                }
                .cassyTips($tip)
            }
        }
        .task(id: "\(query)|\(attempt)|\(country)") { await loadResults() }
        .reload(on: model.revision(.follows)) { await loadLevels() }
    }

    /// Shaped like a directory row: art, then the title and author lines.
    private var placeholderRow: some View {
        HStack(spacing: 12) {
            Shimmer().frame(width: 48, height: 48).clipShape(.rect(cornerRadius: 48 * 0.23))
            VStack(alignment: .leading, spacing: 7) {
                PlaceholderBar(height: 15)
                PlaceholderBar(width: 90, height: 10)
            }
        }
        .accessibilityHidden(true)
    }

    /// The chart and search country: the listener's pick, or the phone's region.
    private var country: String { chosenCountry.isEmpty ? AppleDirectory.deviceCountry : chosenCountry }

    /// "Popular now · Israel". Outside the United States it's a menu to switch to the United States chart and back.
    @ViewBuilder private var popularHeading: some View {
        let name = Locale.current.region.flatMap { _ in
            Locale.current.localizedString(forRegionCode: country.uppercased())
        }
        let title = name.map { "Popular now · \($0)" } ?? "Popular now"
        if let region = Locale.current.region?.identifier, region != "US",
            let regionName = Locale.current.localizedString(forRegionCode: region),
            let us = Locale.current.localizedString(forRegionCode: "US")
        {
            Menu {
                Picker("Chart", selection: $chosenCountry) {
                    Text(regionName).tag("")
                    Text(us).tag("us")
                }
            } label: {
                HStack(spacing: 4) {
                    // The country is in the accent color, like the chevron, so it reads as tappable.
                    if let name {
                        Text("Popular now · \(Text(name).foregroundStyle(Color.tangerine))")
                            .foregroundStyle(Color(.secondaryLabel))
                    } else {
                        Text(title).foregroundStyle(Color(.secondaryLabel))
                    }
                    Image(systemName: "chevron.down").font(.caption.weight(.semibold))
                }
            }
            .accessibilityIdentifier("chartCountry")
        } else {
            Text(title)
        }
    }

    /// Cassy's card: an invitation to add shows, or a cheer once a show is starred.
    private var cassyCard: some View {
        HStack(spacing: 12) {
            CassyView(job: starred ? .success : .idle, size: 56)
            VStack(alignment: .leading, spacing: 2) {
                Text(starred ? "Nice pick!" : "Let's add some shows!")
                    .font(.subheadline.weight(.heavy))
                Text(
                    starred
                        ? (inOnboarding
                            ? "I'll queue its new episodes. Keep going, or tap Done." : "I'll queue its new episodes.")
                        : "Tap + to follow one, or search for a show you love."
                )
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
        .animation(.spring, value: starred)
    }

    /// Onboarding only, until a show is followed: the way in for listeners coming from Apple Podcasts.
    private var applePodcastsRow: some View {
        Button {
            model.applePodcastsImport = .steps
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "antenna.radiowaves.left.and.right")
                    .font(.title2)
                    .foregroundStyle(Color.tangerine)
                    .frame(width: 48)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Coming from Apple Podcasts?").font(.subheadline.weight(.heavy))
                    Text("Bring your shows.").font(.caption).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.forward").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
            }
            .contentShape(.rect)
        }
        .foregroundStyle(.primary)
        .accessibilityIdentifier("applePodcastsRow")
    }

    private func row(_ show: DirectoryShow) -> some View {
        let key = ShowKey(feedURL: show.feedURL)
        /// Nil when not followed.
        let isStarred = key.flatMap { shown[$0] }
        return HStack(spacing: 12) {
            // The art and title open the show's page; the star and + act in place.
            NavigationLink(value: Route.directoryShow(show)) {
                HStack(spacing: 12) {
                    ArtworkView(url: show.artworkURL, title: show.title, size: 48)
                    VStack(alignment: .leading) {
                        Text(show.title).lineLimit(2)
                        if let author = show.author {
                            Text(author).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .contentShape(.rect)
            }
            .foregroundStyle(.primary)
            .accessibilityIdentifier("directoryShow")
            Button {
                // Starring before the tip shows means the listener already knows the star.
                CassyTip.markShown("star")
                tip = nil
                if isStarred != true { spins["star.\(show.id)", default: 0] += 1 }
                if isStarred == nil { spins["follow.\(show.id)", default: 0] += 1 }
                act(
                    show, showing: isStarred != true,
                    touching: isStarred == nil ? DataArea.following : .follows
                ) { try await star(show, starred: isStarred) }
                // Replaces the starring tip, if it's showing.
                tip = model.notifications.tip(
                    starring: isStarred != true, show: show.title, target: "star.\(show.id)")
            } label: {
                Label {
                    Text(isStarred == true ? "Unstar" : "Star")
                } icon: {
                    Image(systemName: isStarred == true ? "star.fill" : "star")
                        .spin(from: .degrees(-144), trigger: spins["star.\(show.id)", default: 0])
                }
            }
            .accessibilityIdentifier("starButton")
            .cassyTipTarget("star.\(show.id)")
            Button {
                if isStarred == nil { spins["follow.\(show.id)", default: 0] += 1 }
                act(show, showing: isStarred == nil ? false : nil, touching: .following) {
                    try await toggleSubscription(show, following: isStarred != nil)
                    // The first follow with + teaches the star, once.
                    if isStarred == nil, !anyStarred {
                        tip = CassyTip.once(
                            "star", target: "star.\(show.id)",
                            text: "Never miss this one? Star it and I'll queue its new episodes.")
                    }
                }
            } label: {
                Label {
                    Text(isStarred == nil ? "Follow" : "Unfollow")
                } icon: {
                    Image(systemName: isStarred == nil ? "plus.circle" : "checkmark.circle.fill")
                        .spin(from: .degrees(-90), trigger: spins["follow.\(show.id)", default: 0])
                }
            }
            .accessibilityIdentifier("subscribeButton")
        }
        .labelStyle(.iconOnly)
        .buttonStyle(.borderless)
        .font(.title3)
    }

    /// Shows the choice at once, saves it, then lets the saved state take over. A failed save goes back.
    private func act(
        _ show: DirectoryShow, showing choice: Bool?, touching areas: DataArea,
        _ work: @escaping () async throws -> Void
    ) {
        guard let key = ShowKey(feedURL: show.feedURL) else { return }
        withAnimation(.snappy) {
            pending[key] = .some(choice)
            followFailure = nil
        }
        let previous = lastSave[key]
        savesRunning[key, default: 0] += 1
        lastSave[key] = Task {
            await previous?.value
            if let error = await model.change(areas, work) { withAnimation(.snappy) { followFailure = error } }
            savesRunning[key, default: 1] -= 1
            guard savesRunning[key] == 0 else { return }
            await loadLevels()
            // A tap during the load keeps its choice on screen.
            guard savesRunning[key] == 0 else { return }
            withAnimation(.snappy) { pending[key] = nil }
        }
    }

    /// Starring a show you don't follow follows it at Auto-queue, so its newest episode goes to the Queue.
    /// Unstarring removes only the star.
    private func star(_ show: DirectoryShow, starred: Bool?) async throws {
        guard let key = ShowKey(feedURL: show.feedURL) else { return }
        if starred == nil { _ = try await model.feeds.subscribe(to: show.feedURL, level: .autoQueue) }
        try await model.library.setStarred(moved[key] ?? key, starred != true)
    }

    private func toggleSubscription(_ show: DirectoryShow, following: Bool) async throws {
        guard let key = ShowKey(feedURL: show.feedURL) else { return }
        if !following {
            _ = try await model.feeds.subscribe(to: show.feedURL)
        } else {
            try await model.feeds.unsubscribe(moved[key] ?? key)
        }
    }

    private func loadResults() async {
        let term = query.trimmingCharacters(in: .whitespaces)
        let first = !loadedOnce
        loadedOnce = true
        if term.isEmpty {
            // The saved list shows at once; with none, the loading Cassy shows until the chart arrives.
            results = model.savedCharts.shows(for: country) ?? []
            topShowsFailed = false
            message = nil
        }
        loading = true
        defer { loading = false }
        do {
            if term.isEmpty {
                results = try await chart(country)
                await fetchOtherChart()
            } else {
                // Wait for typing to pause: the search API allows about 20 calls a minute.
                if !first { try await Task.sleep(for: .milliseconds(400)) }
                results = try await model.directory.search(term, country: country)
            }
            message = results.isEmpty && !term.isEmpty ? "No shows found." : nil
        } catch is CancellationError {
        } catch {
            // A saved list stays when the fresh chart fails.
            if term.isEmpty {
                topShowsFailed = results.isEmpty
            } else {
                message = "I couldn't search right now. Try again in a moment."
            }
        }
    }

    /// Fetches a chart, saves it, and keeps its art.
    private func chart(_ country: String) async throws -> [DirectoryShow] {
        let shows = try await model.directory.topShows(country: country)
        model.savedCharts.save(shows, for: country)
        ArtCache.keep(shows.compactMap(\.artworkURL))
        return shows
    }

    private func fetchOtherChart() async {
        let other = country == "us" ? AppleDirectory.deviceCountry : "us"
        guard !fetchedOtherChart, other != country else { return }
        fetchedOtherChart = true
        _ = try? await chart(other)
    }

    private func loadLevels() async {
        let subscriptions = (try? await model.library.subscriptions()) ?? []
        var levels: [ShowKey: Bool] = [:]
        var movedKeys: [ShowKey: ShowKey] = [:]
        for subscription in subscriptions {
            levels[subscription.showKey] = subscription.starred
            if let now = ShowKey(feedURL: subscription.feedURL), now != subscription.showKey {
                levels[now] = subscription.starred
                movedKeys[now] = subscription.showKey
            }
        }
        followed = levels
        moved = movedKeys
        if starredBefore == nil {
            starredBefore = Set(followed.filter(\.value).keys)
        }
    }
}

/// First launch: the welcome screen, then Find Shows.
struct OnboardingView: View {
    let close: () -> Void
    @State private var welcomed = false

    var body: some View {
        if welcomed {
            FindShowsView(inOnboarding: true, close: close)
        } else {
            WelcomeView { withAnimation { welcomed = true } }
        }
    }
}

/// Top shows and search with a large title. Onboarding closes it with Skip until a show is followed, then Done;
/// the Shows tab's + menu, and its search, open it as a sheet closed with Done.
struct FindShowsView: View {
    @Environment(AppModel.self) private var model
    let inOnboarding: Bool
    let close: () -> Void
    @State private var query: String
    @State private var following = false
    @State private var tip: CassyTip?

    /// `firstSearch` starts the search field with the words from the Shows tab's search.
    init(firstSearch: String = "", inOnboarding: Bool = false, close: @escaping () -> Void) {
        self.inOnboarding = inOnboarding
        self.close = close
        _query = State(initialValue: firstSearch)
    }

    var body: some View {
        NavigationStack {
            DiscoverView(query: query, inOnboarding: inOnboarding, tip: $tip)
                .routes()
                .searchable(
                    text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search podcasts"
                )
                .navigationTitle("Find Shows")
                .navigationBarTitleDisplayMode(.large)
                .toolbar {
                    Button(following || !inOnboarding ? "Done" : "Skip", action: close)
                }
                .reload(on: model.revision(.follows)) {
                    following = !((try? await model.library.subscriptions().isEmpty) ?? true)
                }
        }
    }
}
