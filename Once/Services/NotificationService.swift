import UserNotifications
import os

/// The app's own nudges via UNUserNotificationCenter. Authorization is requested
/// on the first session (per CLAUDE.md). No special entitlement needed under sandbox.
final class NotificationService: NSObject, UNUserNotificationCenterDelegate {
    private let center = UNUserNotificationCenter.current()
    private let log = Logger(subsystem: "com.once.app", category: "notifications")

    override init() {
        super.init()
        center.delegate = self
    }

    /// Idempotent: asks once if undetermined, otherwise no-op.
    func requestAuthorizationIfNeeded() async {
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .notDetermined else { return }
        do {
            _ = try await center.requestAuthorization(options: [.alert, .sound])
        } catch {
            log.error("Notification authorization failed: \(error.localizedDescription)")
        }
    }

    /// Fire a drift reminder. Delivered immediately (no trigger).
    func nudge(task: String) {
        let content = UNMutableNotificationContent()
        content.title = "Back to your task"
        content.body = "You're focusing on: \(task)"
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )
        center.add(request) { [log] error in
            if let error { log.error("Failed to post nudge: \(error.localizedDescription)") }
        }
    }

    // MARK: - UNUserNotificationCenterDelegate

    /// Show the banner even if Once happens to be frontmost.
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }
}
