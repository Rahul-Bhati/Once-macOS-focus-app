import AppKit
import Combine
import SwiftUI

/// Manages the focus overlay `NSWindow`. SwiftUI can't set window levels, so this is AppKit.
/// Subscribes to the session state and shows the overlay only while `.active`.
/// M3 covers the main display only; multi-display arrives in M4.
final class OverlayWindowController {
    private let session: FocusSessionManager
    private let taskStore: TaskStore
    private var window: NSWindow?
    private var cancellable: AnyCancellable?

    init(session: FocusSessionManager, taskStore: TaskStore) {
        self.session = session
        self.taskStore = taskStore
        cancellable = session.$state
            .removeDuplicates()
            .sink { [weak self] state in
                self?.handle(state)
            }
    }

    private func handle(_ state: SessionState) {
        switch state {
        case .active: show()
        case .idle: hide()
        }
    }

    private func show() {
        guard window == nil, let screen = NSScreen.main else { return }

        let hosting = NSHostingController(
            rootView: OverlayView()
                .environmentObject(session)
                .environmentObject(taskStore)
        )

        let window = NSWindow(
            contentRect: screen.frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.contentViewController = hosting
        window.setFrame(screen.frame, display: true)
        // High enough to sit above normal windows; .fullScreenAuxiliary lets it
        // join full-screen spaces (exercised properly in M4).
        window.level = .screenSaver
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.isReleasedWhenClosed = false

        self.window = window
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    private func hide() {
        window?.orderOut(nil)
        window?.contentViewController = nil
        window = nil
    }
}
