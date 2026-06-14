import AppKit
import Combine

/// Ties session state → drift detection → nudges. While a session is active, switching
/// to another app fires a "you're focusing on: X" reminder (throttled, opt-out via settings).
final class DriftCoordinator {
    private let session: FocusSessionManager
    private let taskStore: TaskStore
    private let settings: SettingsStore
    private let notifications: NotificationService
    private let monitor = ActivityMonitor()

    private var cancellable: AnyCancellable?
    private var lastNudge: Date?

    /// Don't nudge more than once per this interval, however often the user app-hops.
    private let throttle: TimeInterval = 8

    init(session: FocusSessionManager,
         taskStore: TaskStore,
         settings: SettingsStore,
         notifications: NotificationService) {
        self.session = session
        self.taskStore = taskStore
        self.settings = settings
        self.notifications = notifications

        monitor.onDrift = { [weak self] app in self?.handleDrift(app) }
        cancellable = session.$state
            .removeDuplicates()
            .sink { [weak self] state in self?.handle(state) }
    }

    private func handle(_ state: SessionState) {
        switch state {
        case .active:
            Task { await notifications.requestAuthorizationIfNeeded() }
            lastNudge = nil
            monitor.start()
        case .idle:
            monitor.stop()
        }
    }

    private func handleDrift(_ app: NSRunningApplication) {
        guard session.state == .active, settings.nudgesEnabled else { return }
        // Ignore activations of Once itself (e.g. when the overlay comes up).
        if app.bundleIdentifier == Bundle.main.bundleIdentifier { return }

        let now = Date()
        if let lastNudge, now.timeIntervalSince(lastNudge) < throttle { return }
        lastNudge = now
        notifications.nudge(task: taskStore.activeTask)
    }
}
