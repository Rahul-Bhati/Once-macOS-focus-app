import SwiftUI

@main
struct OnceApp: App {
    @StateObject private var session: FocusSessionManager
    @StateObject private var settings: SettingsStore
    private let taskStore: TaskStore
    private let overlay: OverlayWindowController

    init() {
        let store = TaskStore()
        let session = FocusSessionManager(taskStore: store)
        taskStore = store
        overlay = OverlayWindowController(session: session, taskStore: store)
        _session = StateObject(wrappedValue: session)
        _settings = StateObject(wrappedValue: SettingsStore())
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
