import SwiftUI

@main
struct OnceApp: App {
    @StateObject private var session: FocusSessionManager
    @StateObject private var settings: SettingsStore
    @StateObject private var loginItem: LoginItemService
    private let taskStore: TaskStore
    private let overlay: OverlayWindowController
    private let drift: DriftCoordinator
    private let hotkey: HotkeyService
    private let onboarding: OnboardingWindowController

    init() {
        let store = TaskStore()
        let settings = SettingsStore()
        let session = FocusSessionManager(taskStore: store)
        let notifications = NotificationService()
        let loginItem = LoginItemService()

        taskStore = store
        overlay = OverlayWindowController(session: session, taskStore: store)
        drift = DriftCoordinator(
            session: session,
            taskStore: store,
            settings: settings,
            notifications: notifications
        )
        hotkey = HotkeyService(session: session, taskStore: store, settings: settings)
        let onboarding = OnboardingWindowController(
            settings: settings,
            notifications: notifications,
            loginItem: loginItem
        )
        self.onboarding = onboarding

        _session = StateObject(wrappedValue: session)
        _settings = StateObject(wrappedValue: settings)
        _loginItem = StateObject(wrappedValue: loginItem)

        // Show onboarding after launch settles (init is too early to order a window front).
        DispatchQueue.main.async { onboarding.presentIfNeeded() }
    }

    var body: some Scene {
        // Menu-bar only. The icon fills in while a session is active.
        // `.window` style gives us a proper SwiftUI popover rather than a menu.
        MenuBarExtra("Once", systemImage: session.state == .active ? "circle.inset.filled" : "circle.dashed") {
            MenuBarPopover()
                .environmentObject(session)
                .environmentObject(taskStore)
                .environmentObject(settings)
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView()
                .environmentObject(settings)
                .environmentObject(loginItem)
        }
    }
}
