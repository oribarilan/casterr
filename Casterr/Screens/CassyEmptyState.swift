import CasterrCore
import SwiftUI

/// An empty state with Cassy above a heavy title, a line of copy, and optional actions.
struct CassyEmptyState<Actions: View>: View {
    let job: CassyJob
    let title: String
    let message: String
    @ViewBuilder let actions: () -> Actions

    var body: some View {
        VStack(spacing: 10) {
            CassyView(job: job, size: 150)
            Text(title)
                .font(.title2.weight(.black))
                .multilineTextAlignment(.center)
            Text(message)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            actions().padding(.top, 6)
        }
        .padding(.horizontal, 32)
    }
}

extension InboxExpiry {
    var title: String {
        switch self {
        case .days(let days): days == 1 ? "1 day" : "\(days) days"
        case .never: "Never"
        }
    }
}

#if DEBUG
    #Preview("Empty Queue") {
        CassyEmptyState(
            job: .idle, title: "Your Queue is empty, but 3 new episodes are waiting.",
            message: "Silence. Lovely, but let's fix that."
        ) {
            Button("Open Inbox") {}.filledButton()
        }
        .previewEnvironment()
    }

    #Preview("Error, long copy, largest text") {
        CassyEmptyState(
            job: .error, title: "Something went wrong while I looked for shows.",
            message: "Check your connection, then pull down to try again. I'll keep your place."
        ) {
            Button("Try Again") {}.filledButton()
        }
        .dynamicTypeSize(.accessibility3)
        .previewEnvironment()
    }
#endif
