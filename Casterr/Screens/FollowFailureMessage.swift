import CasterrCore
import SwiftUI

/// Why a follow failed, and Report a Bug in place when the cause isn't the listener's connection or a typed address.
/// A List or Form section, so the message and the link are rows of their own.
struct FollowFailureMessage: View {
    let error: any Error

    var body: some View {
        Section {
            Text(error.localizedDescription).foregroundStyle(.red)
            // Any other error is unexpected, so it's worth a report too.
            if (error as? SubscribeError)?.offersReport ?? true {
                NavigationLink {
                    BugReportView()
                } label: {
                    Label("Report a Bug", systemImage: "ladybug")
                }
                .accessibilityIdentifier("reportFollowFailure")
            }
        }
    }
}
