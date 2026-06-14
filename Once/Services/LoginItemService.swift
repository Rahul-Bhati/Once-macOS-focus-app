import ServiceManagement
import os

/// Launch-at-login via SMAppService (macOS 13+). Observable so toggles reflect real status.
final class LoginItemService: ObservableObject {
    @Published private(set) var isEnabled: Bool

    private let log = Logger(subsystem: "com.once.app", category: "loginitem")

    init() {
        isEnabled = SMAppService.mainApp.status == .enabled
    }

    func setEnabled(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            log.error("Login item \(enabled ? "register" : "unregister") failed: \(error.localizedDescription)")
        }
        // Re-read the real status rather than assuming the call took effect.
        isEnabled = SMAppService.mainApp.status == .enabled
    }
}
