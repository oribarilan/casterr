import SwiftUI

/// Settings' switch for new episodes of starred shows. It shows off while iOS doesn't allow notifications, and then
/// the footer links to Casterr's page in iOS Settings.
struct NotificationsSection: View {
    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase
    let background: Color
    @State private var on = false
    @State private var denied = false

    var body: some View {
        Section {
            Toggle(
                "New episodes from starred shows",
                isOn: Binding(
                    get: { on },
                    set: { value in
                        on = value
                        Task {
                            if value {
                                await model.notifications.turnOn()
                            } else {
                                model.notifications.switchOn = false
                            }
                            await read()
                        }
                    })
            )
            .accessibilityIdentifier("notifyStarred")
            .listRowBackground(background)
        } header: {
            Text("Notifications")
        } footer: {
            if denied {
                Text("Notifications are off for Casterr in iOS Settings. [Open iOS Settings](app-settings:)")
                    .accessibilityIdentifier("notificationsDenied")
            } else {
                Text(
                    "When Casterr finds a new episode of a starred show, it lets you know. iOS decides how often Casterr checks."
                )
            }
        }
        // Again when Casterr comes back, in case the listener changed it in iOS Settings.
        .task(id: scenePhase) { await read() }
    }

    private func read() async {
        let permission = await model.notifications.permission()
        denied = permission == .denied
        on = model.notifications.switchOn && permission == .authorized
    }
}
