import AppKit
import SwiftUI

/// Hosts OnboardingView in a standalone window. Shown once on first launch.
final class OnboardingWindowController {
    private let settings: SettingsStore
    private let notifications: NotificationService
    private let loginItem: LoginItemService
    private var window: NSWindow?

    init(settings: SettingsStore, notifications: NotificationService, loginItem: LoginItemService) {
        self.settings = settings
        self.notifications = notifications
        self.loginItem = loginItem
    }

    func presentIfNeeded() {
        guard !settings.hasOnboarded else { return }
        present()
    }

    func present() {
        if let window {
            NSApp.activate(ignoringOtherApps: true)
            window.makeKeyAndOrderFront(nil)
            return
        }

        let view = OnboardingView(notifications: notifications, loginItem: loginItem) { [weak self] in
            self?.finish()
        }
        let window = NSWindow(contentViewController: NSHostingController(rootView: view))
        window.title = "Welcome to Once"
        window.styleMask = [.titled, .closable]
        window.isReleasedWhenClosed = false
        window.center()

        self.window = window
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    private func finish() {
        settings.hasOnboarded = true
        window?.close()
        window = nil
    }
}
