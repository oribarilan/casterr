import CasterrCore
import SwiftUI

/// A line from Cassy, with an optional action. One at a time; a new one replaces the old.
struct CassyMessage: Identifiable {
    let id = UUID()
    let job: CassyJob
    let text: String
    var actionTitle: String?
    var action: (@MainActor () async -> Void)?
}

extension View {
    /// Shows `AppModel.cassyToast` at the top for 5 seconds. Tapping it runs its action.
    func cassyToast() -> some View {
        overlay(alignment: .top) { CassyToast() }
    }
}

private struct CassyToast: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Slides down from the top and back, or only fades with Reduce Motion.
    var body: some View {
        VStack { toast }
            .animation(reduceMotion ? .default : .snappy, value: model.cassyToast?.id)
    }

    @ViewBuilder private var toast: some View {
        if let message = model.cassyToast {
            Button {
                model.cassyToast = nil
                if let action = message.action { Task { await action() } }
            } label: {
                HStack(spacing: 10) {
                    CassyView(job: message.job, size: 44)
                    Text(message.text)
                        .font(.subheadline.weight(.semibold))
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if let title = message.actionTitle {
                        Text(title).font(.subheadline.weight(.bold)).foregroundStyle(.tint)
                    }
                }
                .padding(12)
                .glassEffect(in: .rect(cornerRadius: 18))
            }
            .buttonStyle(.plain)
            .padding(.horizontal)
            .accessibilityIdentifier("cassyToast")
            .transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
            .task(id: message.id) {
                // UI tests can ask for more time with `-toastSeconds`.
                let longer = UserDefaults.standard.double(forKey: "toastSeconds")
                try? await Task.sleep(for: .seconds(longer > 0 ? longer : 5))
                if model.cassyToast?.id == message.id { model.cassyToast = nil }
            }
        }
    }
}

#if DEBUG
    /// Tap a button to send a message; a second tap replaces it, as a new message does in the app.
    #Preview("Cassy's toasts") {
        let model = PreviewData.model
        VStack(spacing: 12) {
            Button("Success") { model.cassyToast = CassyMessage(job: .success, text: "I learned some new tricks.") }
            Button("With an action") {
                model.cassyToast = CassyMessage(
                    job: .asleep, text: "That's the lot. Want me to check for new episodes?", actionTitle: "Check Now")
            }
            Button("Error") {
                model.cassyToast = CassyMessage(
                    job: .error, text: "The connection dropped before the audio came. Press play to try again.")
            }
            Button("Long, with an action") {
                model.cassyToast = CassyMessage(
                    job: .loading,
                    text: "Downloading on cellular. This one takes about 48 MB, so I'll let you know when it's done.",
                    actionTitle: "Stop")
            }
            Button("Close") { model.cassyToast = nil }
        }
        .buttonStyle(.bordered)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .cassyToast()
        .previewEnvironment()
    }
#endif
