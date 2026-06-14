import AppKit

/// Wraps NSWorkspace app-activation notifications and emits "user drifted" events.
/// No special entitlement required.
final class ActivityMonitor {
    /// Called on the main queue when a different app becomes active.
    var onDrift: ((NSRunningApplication) -> Void)?

    private var observer: NSObjectProtocol?

    func start() {
        guard observer == nil else { return }
        observer = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] note in
            guard let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication else { return }
            self?.onDrift?(app)
        }
    }

    func stop() {
        if let observer {
            NSWorkspace.shared.notificationCenter.removeObserver(observer)
            self.observer = nil
        }
    }

    deinit {
        stop()
    }
}
