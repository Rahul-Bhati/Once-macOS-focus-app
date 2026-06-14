import SwiftUI

@main
struct OnceApp: App {
    @StateObject private var session: FocusSessionManager
    @StateObject private var settings: SettingsStore
    private let taskStore: TaskStore
    private let overlay: OverlayWindowController
    private let drift: DriftCoordinator
    private let hotkey: HotkeyService

    init() {
        let store = TaskStore()
        let settings = SettingsStore()
        let session = FocusSessionManager(taskStore: store)
        taskStore = store
        overlay = OverlayWindowController(session: session, taskStore: store)
        drift = DriftCoordinator(
            session: session,
            taskStore: store,
            settings: settings,
            notifications: NotificationService()
        )
        hotkey = HotkeyService(session: session, taskStore: store, settings: settings)
        _session = StateObject(wrappedValue: session)
        _settings = StateObject(wrappedValue: settings)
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
    }
}
