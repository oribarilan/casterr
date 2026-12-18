import AppIntents

/// The action the Casterr shortcut ends with: it hands over the shows from Apple Podcasts and opens Casterr on them.
/// App Store Connect rejects an intent whose title, description or parameters contain the word "apple".
struct ImportShowsIntent: AppIntent {
    static let title: LocalizedStringResource = "Import Shows"
    static let description = IntentDescription(
        "Opens Casterr with the shows the Casterr shortcut sends, to choose which to follow.")
    static let supportedModes: IntentModes = .foreground

    @Parameter(title: "Shows") var shows: String

    @MainActor func perform() async throws -> some IntentResult {
        AppModel.shared.receiveApplePodcastsLibrary(shows)
        return .result()
    }
}
