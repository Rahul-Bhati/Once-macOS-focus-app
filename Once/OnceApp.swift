import SwiftUI

@main
struct OnceApp: App {
    @StateObject private var session: FocusSessionManager
    private let taskStore: TaskStore

    init() {
        let store = TaskStore()
        taskStore = store
        _session = StateObject(wrappedValue: FocusSessionManager(taskStore: store))
    }

    var body: some Scene {
        // Menu-bar only. The icon fills in while a session is active.
        // `.window` style gives us a proper SwiftUI popover rather than a menu.
        MenuBarExtra("Once", systemImage: session.state == .active ? "circle.inset.filled" : "circle.dashed") {
            MenuBarPopover()
                .environmentObject(session)
                .environmentObject(taskStore)
        }
        .menuBarExtraStyle(.window)
    }
}
