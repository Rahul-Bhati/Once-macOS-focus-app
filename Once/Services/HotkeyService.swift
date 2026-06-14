import KeyboardShortcuts

extension KeyboardShortcuts.Name {
    /// Default: ⌥Space. User-customizable from Settings (recorder UI in M8).
    static let toggleFocus = Self("toggleFocus", default: .init(.space, modifiers: [.option]))
}

/// Registers the global hotkey and toggles the session.
/// Idle → start the last task; active → mark complete.
final class HotkeyService {
    private let session: FocusSessionManager
    private let taskStore: TaskStore
    private let settings: SettingsStore

    init(session: FocusSessionManager, taskStore: TaskStore, settings: SettingsStore) {
        self.session = session
        self.taskStore = taskStore
        self.settings = settings

        KeyboardShortcuts.onKeyUp(for: .toggleFocus) { [weak self] in
            self?.toggle()
        }
    }

    private func toggle() {
        switch session.state {
        case .active:
            session.complete()
        case .idle:
            // Needs a task to start; reuse the last one. No-op if there isn't one.
            let task = taskStore.lastTask.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !task.isEmpty else { return }
            session.start(task: task, duration: settings.defaultDuration.seconds)
        }
    }
}
