import CasterrCore
import QuickLook
import SwiftUI

/// Report a Bug: says first that nothing personal is in the report, lists what is, and lets the listener read
/// the file before they share it. Casterr sends nothing by itself.
struct BugReportView: View {
    @Environment(AppModel.self) private var model
    @State private var preview: URL?

    var body: some View {
        List {
            Section {
                VStack(spacing: 10) {
                    Image(systemName: "lock.shield")
                        .font(.system(size: 52))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(Color.tangerine)
                        .accessibilityHidden(true)
                    Text("Nothing personal in it")
                        .font(.title2.bold())
                    Text("No show names, episode titles, feed addresses or anything that identifies you.")
                        .foregroundStyle(.secondary)
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.clear)
            }
            Section("Only this") {
                included("Versions and iPhone model")
                included("Your settings and counts")
                included("Recent errors and freezes")
            }
            Section {
                Button("See and Share Report", systemImage: "eye") {
                    Task { preview = await writeReport() }
                }
                .accessibilityIdentifier("seeReport")
                Link(destination: bugForm) {
                    Label("Open a Bug on GitHub", systemImage: "arrow.up.right")
                }
            } footer: {
                Text("Attach the report to the bug.")
            }
        }
        .navigationTitle("Report a Bug")
        .navigationBarTitleDisplayMode(.inline)
        .quickLookPreview($preview)
    }

    private func included(_ text: String) -> some View {
        Label {
            Text(text)
        } icon: {
            Image(systemName: "checkmark").foregroundStyle(.green)
        }
    }

    /// The machine identifier, for example iPhone18,1. The simulator reports its Mac's, so it says which iPhone it is.
    private static var model: String {
        if let simulated = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] { return simulated }
        var system = utsname()
        uname(&system)
        return withUnsafeBytes(of: system.machine) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
    }

    private static var osVersion: String { UIDevice.current.systemVersion }

    /// The repository's bug form, with the versions field filled in.
    private var bugForm: URL {
        var form = URLComponents(string: "https://github.com/oribarilan/casterr-support/issues/new")!
        form.queryItems = [
            URLQueryItem(name: "template", value: "bug.yml"),
            URLQueryItem(name: "versions", value: "\(Self.model), iOS \(Self.osVersion), Casterr \(AppModel.version)"),
        ]
        return form.url!
    }

    /// Writes the report to a temporary file for the preview. Nil if the library can't be read.
    private func writeReport() async -> URL? {
        guard let details = try? await model.library.bugReportDetails() else { return nil }
        let report = BugReport(
            appVersion: AppModel.version, build: AppModel.build, osVersion: Self.osVersion, model: Self.model,
            details: details, downloads: model.downloader.store.stems().count,
            freezeReports: Diagnostics.shared.reports.recent(), failedFollows: FollowFailures().recent,
            notifySwitch: model.notifications.switchOn,
            notifyAllowed: await model.notifications.permission() == .authorized)
        let file = URL.temporaryDirectory.appending(path: "Casterr Report.txt")
        do {
            try Data(report.text.utf8).write(to: file, options: .atomic)
            return file
        } catch {
            return nil
        }
    }
}
