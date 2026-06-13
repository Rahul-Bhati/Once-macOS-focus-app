import Foundation

/// Single source of truth for session state. Views subscribe to this.
/// Owns the state machine; timer logic joins it in M2.
final class FocusSessionManager: ObservableObject {
    @Published private(set) var state: SessionState = .idle

    let taskStore: TaskStore

    init(taskStore: TaskStore) {
        self.taskStore = taskStore
    }

    /// Commit to a task and enter focus. No-op if already active or the title is blank.
    func start(task: String) {
        let trimmed = task.trimmingCharacters(in: .whitespacesAndNewlines)
        guard state == .idle, !trimmed.isEmpty else { return }
        taskStore.setActiveTask(trimmed)
        state = .active
    }

    /// Mark the task done: counts toward the lifetime total, then returns to idle.
    func complete() {
        guard state == .active else { return }
        taskStore.recordCompletion()
        endSession()
    }

    /// Give up on the task without counting it. Returns to idle.
    func abandon() {
        guard state == .active else { return }
        endSession()
    }

    private func endSession() {
        taskStore.clearActiveTask()
        state = .idle
    }
}
