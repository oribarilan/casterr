import CasterrCore
import Foundation
import UserNotifications

/// Notifications for new episodes of starred shows. They're posted only after a background refresh, never with a
/// badge, and only while the listener's switch is on and iOS allows them. The switch stays on this device, because
/// iOS asks each device for permission.
@MainActor
final class Notifications: NSObject {
    static let switchKey = "notifyStarred"
    static let tipID = "notifyStarred"
    /// Opens a show's page, for a tapped notification.
    var open: (ShowKey) -> Void = { _ in }
    /// Opens Settings at the switch, when iOS has notifications off for Casterr.
    var openSettings: () -> Void = {}
    private let center = UNUserNotificationCenter.current()

    /// The listener's switch, apart from what iOS allows.
    var switchOn: Bool {
        get { UserDefaults.standard.bool(forKey: Self.switchKey) }
        set { UserDefaults.standard.set(newValue, forKey: Self.switchKey) }
    }

    override init() {
        super.init()
        // Set at launch, so a tap that launches Casterr still arrives.
        center.delegate = self
    }

    func permission() async -> UNAuthorizationStatus {
        await center.notificationSettings().authorizationStatus
    }

    /// Asks iOS if it hasn't asked yet, then sets the switch from the answer. True when notifications are on.
    @discardableResult
    func turnOn() async -> Bool {
        let allowed = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        switchOn = allowed
        return allowed
    }

    /// Cassy's question on the first star after this version, while the switch is off. Nil for an unstar and after
    /// the first time. Notify Me asks iOS; if iOS already has notifications off, it opens the switch in Settings.
    func tip(starring: Bool, show: String, target: String) -> CassyTip? {
        guard starring, !switchOn else { return nil }
        return CassyTip.once(
            Self.tipID, target: target,
            text:
                "When Casterr finds a new episode of a starred show, it can let you know. Turn it off anytime in Settings.",
            title: "Want a heads-up for \(show)?",
            buttons: CassyTip.Buttons(yes: "Notify Me", no: "Not Now") { [weak self] yes in
                guard yes, let self else { return }
                Task {
                    if await !self.turnOn(), await self.permission() == .denied { self.openSettings() }
                }
            })
    }

    /// Posts one notification for each new episode of a starred show that a background refresh placed.
    func post(for placed: [EpisodeKey], from library: Library) async {
        guard switchOn, !placed.isEmpty, await permission() == .authorized,
            let alerts = try? await library.newEpisodeAlerts(for: placed)
        else { return }
        for alert in alerts {
            let content = UNMutableNotificationContent()
            content.title = alert.title
            content.body = alert.body
            content.sound = .default
            content.threadIdentifier = alert.show.rawValue
            content.userInfo = ["show": alert.show.rawValue]
            try? await center.add(
                UNNotificationRequest(identifier: alert.episode.rawValue, content: content, trigger: nil))
        }
    }
}

// Main-actor isolated, so iOS's completion for the tap runs on the main thread, as UIKit requires.
extension Notifications: @MainActor UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        guard let show = response.notification.request.content.userInfo["show"] as? String else { return }
        open(ShowKey(rawValue: show))
    }
}
