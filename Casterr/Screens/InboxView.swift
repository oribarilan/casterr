import CasterrCore
import SwiftUI

/// New episodes waiting for a decision, newest first.
struct InboxView: View {
    @Environment(AppModel.self) private var model
    @State private var items: [EpisodeInfo] = []
    @State private var cards: [(card: RuleCard, title: String)] = []
    @State private var moves: [EpisodeKey: LastMove] = [:]
    @State private var art: [ShowKey: ShowArt] = [:]
    @State private var expiry: InboxExpiry = .standard
    @State private var daysLeft: [EpisodeKey: Int] = [:]
    @State private var progress: [EpisodeKey: TimeInterval] = [:]
    @State private var starredShows: Set<ShowKey> = []
    /// The row whose action line is open.
    @State private var openRow: EpisodeKey?
    /// The one-time tip that teaches the swipes, on the first row.
    @State private var tip: CassyTip?
    @State private var loaded = false
    /// Episodes swiped off the card, hidden until the save lands so the next one takes the card at once.
    @State private var swiped: Set<EpisodeKey> = []
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var shown: [EpisodeInfo] { items.filter { !swiped.contains($0.key) } }

    var body: some View {
        List {
            if !cards.isEmpty {
                Section("Suggestions") {
                    ForEach(cards, id: \.card.show) { RuleCardRow(card: $0.card, title: $0.title) }
                }
            }
            Section {
                // The card's id differs from the rows' ids. With the same id, the List moved the next episode up as
                // a plain row, then swapped in the card without animation. Now the new card fades in.
                ForEach(shown.prefix(1), id: \.key.rawValue) { episode in
                    row(
                        episode,
                        card: CardSwipe(
                            queue: { swipe(episode, queue: true) },
                            remove: { swipe(episode, queue: false) },
                            more: shown.count > 1)
                    )
                    .listRowBackground(Color.clear)
                    // Room for the card's shadow and the turned card behind it, which the row would cut off.
                    .listRowInsets(EdgeInsets(top: 14, leading: 0, bottom: shown.count > 1 ? 30 : 18, trailing: 0))
                    .listRowSeparator(.hidden)
                }
            } footer: {
                if shown.count == 1 { expiryLine }
            }
            if shown.count > 1 {
                Section {
                    ForEach(shown.dropFirst(), id: \.key) { episode in
                        row(episode)
                            .swipeActions(edge: .leading) {
                                Button("Add to Queue", systemImage: "text.badge.plus") {
                                    swipe(episode, queue: true)
                                }
                                .tint(.accentColor)
                            }
                            .swipeActions(edge: .trailing) {
                                Button("Remove", systemImage: "minus.circle", role: .destructive) {
                                    swipe(episode, queue: false)
                                }
                            }
                    }
                } header: {
                    Text("Also new · \(shown.count - 1)")
                } footer: {
                    expiryLine
                }
            }
        }
        .overlay {
            if loaded && shown.isEmpty && cards.isEmpty {
                CassyEmptyState(
                    job: .success, title: "Inbox zero!", message: "Everything's sorted. Go stretch your legs."
                ) {}
            }
        }
        .cassyTips($tip)
        .keepsRowSwipes()
        .navigationTitle("Inbox")
        .refreshable { await model.refresh() }
        .reload(on: model.revision([.episodes, .feeds, .follows, .settings])) { await load() }
    }

    /// Says how long episodes wait here; the days open Settings at the Inbox section.
    private var expiryLine: some View {
        Button {
            model.queuePath.append(.settings(.inbox))
        } label: {
            switch expiry {
            case .never:
                Text(
                    "Unplayed episodes stay in your Inbox until you remove them. \(Text("Change ›").foregroundStyle(Color.tangerineText))"
                )
            case .days:
                Text(
                    "Unplayed episodes are removed after \(Text("\(expiry.title) ›").foregroundStyle(Color.tangerineText))"
                )
            }
        }
        .buttonStyle(.plain)
        .font(.footnote)
        .foregroundStyle(.secondary)
        .accessibilityIdentifier("inboxExpiryLine")
    }

    /// Quiet until the last 3 days, then "removed in 2 days".
    private func countdown(_ days: Int?) -> String? {
        guard let days, days <= 3 else { return nil }
        switch days {
        case ...0: return "removed soon"
        case 1: return "removed tomorrow"
        default: return "removed in \(days) days"
        }
    }

    /// The newest episode on its card, which swipes itself, or a row that the caller gives the List's swipes.
    private func row(_ episode: EpisodeInfo, card: CardSwipe? = nil) -> some View {
        EpisodeRow(
            episode: episode, identifier: card == nil ? "inboxItem" : "inboxCard", move: moves[episode.key],
            starred: starredShows.contains(episode.showKey),
            download: model.downloadState(episode), progress: progress[episode.key] ?? 0,
            art: art[episode.showKey], metaNote: countdown(daysLeft[episode.key]),
            isOpen: openRow == episode.key,
            toggle: { openRow = openRow == episode.key ? nil : episode.key },
            actions: actions(episode), card: card
        )
        .cassyTipTarget("inboxRow.\(episode.key.rawValue)")
    }

    /// The card has flown off or a row was swiped: the episode leaves at once, before its save lands, and the next
    /// episode takes the card.
    private func swipe(_ episode: EpisodeInfo, queue: Bool) {
        // Changed from a task, as on the show page: a change made in the gesture inserts the new card without its animation.
        Task {
            withAnimation(reduceMotion ? nil : .snappy) {
                swiped.insert(episode.key)
                if openRow == episode.key { openRow = nil }
            }
            await model.change(.episodes) {
                if queue {
                    try await model.library.addToQueue(episode.key)
                } else {
                    try await model.library.dismiss(episode.key)
                }
            }
        }
    }

    /// Play Next, Add to Queue, Share, Show, Remove. No Played: Remove covers "not for me", and the line fits six.
    private func actions(_ episode: EpisodeInfo) -> [RowAction] {
        [
            .playNext(episode.key, model), .addToQueue(episode.key, model), .share, .show(episode.showKey, model),
            .change("Remove", "minus.circle", destructive: true, model) { try await $0.dismiss(episode.key) },
        ]
    }

    private func load() async {
        let library = model.library
        let keys = (try? await library.inbox()) ?? []
        let loadedItems = await model.episodes(keys)
        let snapshots = (try? await library.snapshots(of: keys)) ?? [:]
        let loadedStarred = Set(((try? await library.subscriptions()) ?? []).filter(\.starred).map(\.showKey))
        let loadedArt = (try? await library.showArt()) ?? [:]
        let loadedExpiry = (try? await library.globalExpiry()) ?? .standard
        let loadedDaysLeft = (try? await library.inboxDaysLeft()) ?? [:]
        var loadedCards: [(card: RuleCard, title: String)] = []
        for card in (try? await library.ruleCards()) ?? [] {
            loadedCards.append((card, (try? await library.show(card.show))?.title ?? "This show"))
        }
        // A reload after a tap, such as Remove in a row's line, lands while the tap's animation still runs. Without
        // an animation of its own, the List would end that one at once and jump. The first load fills the page
        // without one.
        withAnimation(loaded && !reduceMotion ? .snappy : nil) {
            items = loadedItems
            swiped.formIntersection(keys)
            moves = snapshots.compactMapValues(\.move)
            progress = snapshots.compactMapValues { $0.progress > 0 ? $0.progress : nil }
            starredShows = loadedStarred
            art = loadedArt
            expiry = loadedExpiry
            daysLeft = loadedDaysLeft
            cards = loadedCards
            loaded = true
        }
        if tip == nil, let first = items.first {
            withAnimation(reduceMotion ? nil : .default) {
                tip = CassyTip.once(
                    "inboxCardSwipe", target: "inboxRow.\(first.key.rawValue)",
                    text: "Swipe right to queue an episode, or left to remove it.")
            }
        }
    }
}

/// A suggestion to change a show's level. Nothing changes without a tap. One button accepts;
/// the corner ✕ or a swipe left dismisses for 30 days; "…" holds Never ask and, for an ignored show, Unfollow.
private struct RuleCardRow: View {
    @Environment(AppModel.self) private var model
    let card: RuleCard
    let title: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            CassyView(job: .idle, size: 44)
            VStack(alignment: .leading, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    question.font(.subheadline.weight(.heavy))
                    Text(reason).font(.caption).foregroundStyle(.secondary)
                }
                .padding(.trailing, 24)
                HStack {
                    Button(card.kind == .autoQueue ? "Queue them" : "Skip them") { act(accept) }
                        .filledButton()
                        .controlSize(.small)
                    Spacer()
                    Menu {
                        if card.kind == .ignored {
                            Button("Unfollow", systemImage: "minus.circle", role: .destructive) {
                                act(touching: .following) { try await model.feeds.unsubscribe(card.show) }
                            }
                        }
                        Button("Never ask about this show", systemImage: "hand.raised") {
                            act { try await model.library.hideRuleCard(card, forever: true) }
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .frame(width: 30, height: 30)
                            .background(.quaternary, in: .circle)
                    }
                    .accessibilityLabel("More options")
                }
            }
        }
        .overlay(alignment: .topTrailing) {
            Button("Dismiss", systemImage: "xmark") { act(dismiss) }
                .labelStyle(.iconOnly)
                .font(.caption2.weight(.bold))
                .foregroundStyle(.secondary)
                .frame(width: 24, height: 24)
                .background(.quaternary, in: .circle)
        }
        .buttonStyle(.borderless)
        .padding(.vertical, 4)
        .swipeActions(edge: .trailing) {
            Button("Dismiss", systemImage: "xmark") { act(dismiss) }
                .tint(.gray)
        }
        .accessibilityIdentifier("ruleCard")
    }

    /// The show name stands out in accent text, darkened or lightened so it stays readable.
    private var question: Text {
        let name = Text(title).foregroundStyle(Color.tangerineText)
        return card.kind == .autoQueue
            ? Text("Queue new \(name) episodes for you?")
            : Text("Skip new \(name) episodes?")
    }

    private var reason: String {
        card.kind == .autoQueue ? "You play it the day it drops." : "Its recent episodes went unplayed."
    }

    private func accept() async throws {
        try await model.library.setLevel(card.show, to: card.kind == .autoQueue ? .autoQueue : .skip)
    }

    private func dismiss() async throws {
        try await model.library.hideRuleCard(card, forever: false)
    }

    /// A card sets the show's level or hides the card. Unfollow touches `.following`.
    private func act(touching areas: DataArea = [.follows, .episodes], _ work: @escaping () async throws -> Void) {
        Task { await model.change(areas, work) }
    }
}
