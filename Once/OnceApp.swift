import SwiftUI

@main
struct OnceApp: App {
    var body: some Scene {
        // Menu-bar only: the popover is the entire UI surface for now.
        // `.window` style gives us a proper SwiftUI popover rather than a menu.
        MenuBarExtra("Once", systemImage: "circle.dashed") {
            MenuBarPopover()
        }
        .menuBarExtraStyle(.window)
    }
}
