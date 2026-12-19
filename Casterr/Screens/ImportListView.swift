import CasterrCore
import SwiftUI

/// The shows the shortcut sent, like Find Shows, with Follow already on. Choices stay here until Import.
struct ImportListView: View {
    @Environment(AppModel.self) private var model
    let list: ImportList
    let imported: () -> Void
    @State private var unfollowed: Set<String> = []
    @State private var starred: Set<String> = []
    /// Counts the taps on each row's star or follow button, keyed "star.<id>" or "follow.<id>", to spin the icon.
    @State private var spins: [String: Int] = [:]
    @State private var tip: CassyTip?

    private var chosen: [DirectoryShow] { list.toFollow.filter { !unfollowed.contains($0.id) } }

    var body: some View {
        List {
            if !list.toFollow.isEmpty {
                Section {
                    ForEach(list.toFollow, id: \.id) { row($0) }
                } header: {
                    Text("Unfollow any show you don't want, or star the ones you never miss.")
                }
            }
            if !list.following.isEmpty {
                Section("Already Following") {
                    ForEach(list.following, id: \.id) { fixedRow($0.title, author: $0.author, art: $0.artworkURL) }
                }
            }
            if !list.onlyOnApplePodcasts.isEmpty {
                Section {
                    ForEach(Array(list.onlyOnApplePodcasts.enumerated()), id: \.offset) { _, name in
                        fixedRow(name, author: nil, art: nil)
                    }
                } header: {
                    Text("Only on Apple Podcasts")
                } footer: {
                    Text("These shows have no public feed, so only Apple Podcasts can play them.")
                }
            }
        }
        .cassyTips($tip)
        .navigationTitle("Import Shows")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            Button {
                model.importAppleShows(chosen, starring: starred)
                imported()
            } label: {
                Text(chosen.count == 1 ? "Import 1 Show" : "Import \(chosen.count) Shows")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 34)
            }
            .filledButton()
            .buttonBorderShape(.capsule)
            .disabled(chosen.isEmpty)
            .padding()
            .accessibilityIdentifier("importShows")
        }
    }

    private func row(_ show: DirectoryShow) -> some View {
        let following = !unfollowed.contains(show.id)
        let isStarred = starred.contains(show.id)
        return HStack(spacing: 12) {
            ArtworkView(url: show.artworkURL, title: show.title, size: 48)
            titles(show.title, author: show.author)
            // Starring follows too; unfollowing drops the star, as in Find Shows.
            Button {
                if !isStarred { spins["star.\(show.id)", default: 0] += 1 }
                if !following { spins["follow.\(show.id)", default: 0] += 1 }
                withAnimation(.snappy) {
                    if isStarred { starred.remove(show.id) } else { starred.insert(show.id) }
                    unfollowed.remove(show.id)
                }
                tip = model.notifications.tip(starring: !isStarred, show: show.title, target: "star.\(show.id)")
            } label: {
                Label {
                    Text(isStarred ? "Unstar" : "Star")
                } icon: {
                    Image(systemName: isStarred ? "star.fill" : "star")
                        .spin(from: .degrees(-144), trigger: spins["star.\(show.id)", default: 0])
                }
            }
            .accessibilityIdentifier("starButton")
            .cassyTipTarget("star.\(show.id)")
            Button {
                if !following { spins["follow.\(show.id)", default: 0] += 1 }
                withAnimation(.snappy) {
                    if following {
                        unfollowed.insert(show.id)
                        starred.remove(show.id)
                    } else {
                        unfollowed.remove(show.id)
                    }
                }
            } label: {
                Label {
                    Text(following ? "Unfollow" : "Follow")
                } icon: {
                    Image(systemName: following ? "checkmark.circle.fill" : "plus.circle")
                        .spin(from: .degrees(-90), trigger: spins["follow.\(show.id)", default: 0])
                }
            }
            .accessibilityIdentifier("subscribeButton")
        }
        .labelStyle(.iconOnly)
        .buttonStyle(.borderless)
        .font(.title3)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("importRow")
    }

    /// A show already followed, or one with no feed: no buttons. Its section says why.
    private func fixedRow(_ title: String, author: String?, art: URL?) -> some View {
        HStack(spacing: 12) {
            ArtworkView(url: art, title: title, size: 48).opacity(0.6)
            titles(title, author: author).foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("fixedImportRow")
    }

    private func titles(_ title: String, author: String?) -> some View {
        VStack(alignment: .leading) {
            Text(title).lineLimit(2)
            if let author { Text(author).font(.caption).foregroundStyle(.secondary).lineLimit(1) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
