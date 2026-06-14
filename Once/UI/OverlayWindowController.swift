import AppKit
import Combine
import SwiftUI

/// Manages the focus overlay windows. SwiftUI can't set window levels, so this is AppKit.
/// One borderless window per `NSScreen` at `.screenSaver` level, joining all spaces and
/// full-screen auxiliaries. Rebuilds on display hot-plug. Shown only while `.active`.
final class OverlayWindowController {
    private let session: FocusSessionManager
    private let taskStore: TaskStore
    private var windows: [NSWindow] = []
    private var stateCancellable: AnyCancellable?
    private var screenObserver: NSObjectProtocol?

    init(session: FocusSessionManager, taskStore: TaskStore) {
        self.session = session
        self.taskStore = taskStore

        stateCancellable = session.$state
            .removeDuplicates()
            .sink { [weak self] state in
                self?.handle(state)
            }

        // Rebuild when monitors are added/removed or resolution changes mid-session.
        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.screensChanged()
        }
    }

    deinit {
        if let screenObserver {
            NotificationCenter.default.removeObserver(screenObserver)
        }
    }

    private func handle(_ state: SessionState) {
        switch state {
        case .active: show()
        case .idle: hide()
        }
    }

    private func screensChanged() {
        guard session.state == .active else { return }
        // Simplest correct approach: tear down and recreate windows for the new layout.
        hide()
        show()
    }

    private func show() {
        guard windows.isEmpty else { return }
        windows = NSScreen.screens.map(makeWindow(for:))
        NSApp.activate(ignoringOtherApps: true)
        windows.forEach { $0.makeKeyAndOrderFront(nil) }
    }

    private func makeWindow(for screen: NSScreen) -> NSWindow {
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
        window.level = .screenSaver
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.isReleasedWhenClosed = false
        return window
    }

    private func hide() {
        for window in windows {
            window.orderOut(nil)
            window.contentViewController = nil
        }
        windows.removeAll()
    }
}
