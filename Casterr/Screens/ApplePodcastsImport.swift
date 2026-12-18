import CasterrCore
import SwiftUI

/// Where the Import from Apple Podcasts sheet is. One sheet goes from the two steps to the list, so the list
/// can open in place when the shortcut brings the listener back.
enum ApplePodcastsImport: Equatable {
    case steps
    case lookingUp
    case list(ImportList)
    case unreadable
}

extension ApplePodcastsImport {
    /// The shortcut's name. Run finds it by this name, so the sheet asks the listener to keep it.
    static let shortcutName = "Send My Shows to Casterr"
    /// Whether the listener got the shortcut, as far as Casterr can tell.
    static let gotShortcutKey = "gotAppleShortcut"
    static let runLink = URL(string: "shortcuts://run-shortcut?name=Send%20My%20Shows%20to%20Casterr")!
    /// Made from Shortcuts on the developer's iPhone, from `shortcuts/make-shortcut.py`. A changed shortcut needs a new link.
    static let getLink = URL(string: "https://www.icloud.com/shortcuts/ac3308610b7042358057814f2280c3e4")!
}

extension AppModel {
    /// What the Import Shows action received. Opens the list for it, or says it can't be read.
    func receiveApplePodcastsLibrary(_ text: String) {
        #if DEBUG
            // The phone check copies this file back to the Mac.
            try? text.write(
                to: URL.documentsDirectory.appending(path: "last-apple-import.json"), atomically: true, encoding: .utf8)
        #endif
        guard let library = try? ApplePodcastsLibrary(json: text) else {
            applePodcastsImport = .unreadable
            return
        }
        // Shows from the shortcut prove it's added.
        UserDefaults.standard.set(true, forKey: ApplePodcastsImport.gotShortcutKey)
        applePodcastsImport = .lookingUp
        Task {
            let followed = Set(((try? await self.library.subscriptions()) ?? []).map(\.showKey))
            let list = await directory.importList(for: library, followed: followed)
            // Closed while looking up: stay closed.
            guard applePodcastsImport == .lookingUp else { return }
            applePodcastsImport = .list(list)
        }
    }

    /// Closes the list and opens the Shows tab at once; the shows follow in the background.
    func importAppleShows(_ shows: [DirectoryShow], starring starred: Set<String>) {
        applePodcastsImport = nil
        tab = .shows
        showsPath = []
        cassyToast = CassyMessage(job: .loading, text: "Following \(shows.count) shows…")
        Task {
            var report: OPMLImportReport?
            let feeds = feeds
            _ = await change(.following) { report = await feeds.importShows(shows, starring: starred) }
            guard let report else { return }
            if report.failures.isEmpty {
                cassyToast = CassyMessage(job: .success, text: "Your shows are here.")
            } else {
                cassyToast = nil
                appleImportReport = report
            }
        }
    }
}

extension View {
    /// Presents the Import from Apple Podcasts sheet while `active`: the main screens, or onboarding over them.
    /// `imported` runs after Import, so onboarding can close.
    func applePodcastsImport(active: Bool, imported: @escaping () -> Void = {}) -> some View {
        modifier(ApplePodcastsImportPresenter(active: active, imported: imported))
    }
}

private struct ApplePodcastsImportPresenter: ViewModifier {
    @Environment(AppModel.self) private var model
    let active: Bool
    let imported: () -> Void

    func body(content: Content) -> some View {
        content.sheet(
            isPresented: Binding(
                get: { active && model.applePodcastsImport != nil },
                set: { if !$0 { model.applePodcastsImport = nil } })
        ) {
            ApplePodcastsImportSheet(imported: imported)
        }
    }
}

private struct ApplePodcastsImportSheet: View {
    @Environment(AppModel.self) private var model
    let imported: () -> Void

    var body: some View {
        NavigationStack {
            Group {
                switch model.applePodcastsImport {
                case .list(let list): ImportListView(list: list, imported: imported)
                case .lookingUp:
                    VStack(spacing: 10) {
                        CassyView(job: .loading, size: 150)
                        Text("Looking up your shows…").foregroundStyle(.secondary)
                    }
                case .unreadable:
                    CassyEmptyState(
                        job: .error, title: "I couldn't read what the shortcut sent.",
                        message: "Run the Casterr shortcut, \(ApplePodcastsImport.shortcutName), to bring your shows."
                    ) {}
                case .steps, nil: ImportStepsView()
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", systemImage: "xmark") { model.applePodcastsImport = nil }
                }
            }
        }
    }
}

/// Your shows going over to Cassy, and one big button: Get the Shortcut the first time, then Run the Shortcut.
/// The other step stays a small link under it.
private struct ImportStepsView: View {
    @Environment(\.openURL) private var openURL
    @Environment(AppModel.self) private var model
    /// Set by Get the Shortcut, and by shows arriving from the shortcut. iOS can't tell whether a shortcut is added,
    /// so a listener who never added it finds Get in the link.
    @AppStorage(ApplePodcastsImport.gotShortcutKey) private var gotShortcut = false

    var body: some View {
        VStack(spacing: 12) {
            ScrollView {
                VStack(spacing: 12) {
                    handOff.padding(.top, 40).padding(.bottom, 10)
                    Text("Bring your shows over")
                        .font(.title.weight(.black))
                        .multilineTextAlignment(.center)
                    Text(
                        "A shortcut reads your Apple Podcasts library and hands every show to Casterr. You choose what to follow before anything changes."
                    )
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 24)
            }
            .scrollBounceBehavior(.basedOnSize)
            mainButton
            otherStepLink
            Text("Keep the shortcut’s name as it is, so Run can find it.")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .padding(.bottom, 8)
        }
    }

    /// Get the Shortcut until it's done once, then Run the Shortcut.
    private var mainButton: some View {
        Button {
            if gotShortcut { run() } else { get() }
        } label: {
            Text(gotShortcut ? "Run the Shortcut" : "Get the Shortcut")
                .font(.headline)
                .frame(maxWidth: .infinity, minHeight: 40)
        }
        .filledButton()
        .buttonBorderShape(.capsule)
        .padding(.horizontal, 24)
        .accessibilityIdentifier(gotShortcut ? "runShortcut" : "getShortcut")
    }

    /// The other step, as a link under the main button.
    private var otherStepLink: some View {
        let lead = gotShortcut ? "Need the shortcut?" : "Already have it?"
        let step = Text(gotShortcut ? "Get it" : "Run the Shortcut").bold().foregroundStyle(Color.tangerine)
        return Button {
            if gotShortcut { get() } else { run() }
        } label: {
            Text("\(lead) \(step)").font(.subheadline).foregroundStyle(.secondary)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(gotShortcut ? "getShortcut" : "runShortcut")
    }

    /// Three show tiles, a dotted line, and Cassy.
    private var handOff: some View {
        HStack(spacing: 10) {
            ZStack {
                tile(.green.mix(with: .black, by: 0.45)).rotationEffect(.degrees(-10)).offset(x: -15, y: 7)
                tile(.red.mix(with: .orange, by: 0.3)).rotationEffect(.degrees(-2))
                tile(.indigo.mix(with: .white, by: 0.1)).rotationEffect(.degrees(8)).offset(x: 15, y: -4)
            }
            .frame(width: 90)
            HStack(spacing: 6) {
                ForEach(0..<5) { index in
                    Capsule().fill(index == 2 ? Color.tangerine : Color(.tertiaryLabel)).frame(width: 9, height: 3)
                }
            }
            CassyView(job: .idle, size: 90).rotationEffect(.degrees(5))
        }
        .accessibilityHidden(true)
    }

    private func tile(_ color: Color) -> some View {
        RoundedRectangle(cornerRadius: 13).fill(color).frame(width: 54, height: 54).shadow(radius: 3, y: 2)
    }

    private func get() {
        gotShortcut = true
        openURL(ApplePodcastsImport.getLink)
    }

    /// UI tests can't run a shortcut: `APPLE_IMPORT_FIXTURE` holds what it would send.
    private func run() {
        if ProcessInfo.processInfo.arguments.contains("-uiTesting"),
            let fixture = ProcessInfo.processInfo.environment["APPLE_IMPORT_FIXTURE"]
        {
            model.receiveApplePodcastsLibrary(fixture)
        } else {
            openURL(ApplePodcastsImport.runLink)
        }
    }
}
