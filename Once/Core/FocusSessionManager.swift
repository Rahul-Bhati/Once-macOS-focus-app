import Foundation

/// Single source of truth for session state. Views subscribe to this.
/// Owns the state machine and the session timer.
final class FocusSessionManager: ObservableObject {
    @Published private(set) var state: SessionState = .idle

    /// Seconds elapsed in the current session; 0 when idle.
    @Published private(set) var elapsed: TimeInterval = 0

    /// Planned length for a count-down session; `nil` means open-ended count-up.
    private(set) var plannedDuration: TimeInterval?

    let taskStore: TaskStore

    private var timer: Timer?
    private var startDate: Date?

    init(taskStore: TaskStore) {
        self.taskStore = taskStore
    }

    /// Remaining time for a count-down session, clamped at 0. `nil` for open-ended.
    var remaining: TimeInterval? {
        guard let plannedDuration else { return nil }
        return max(0, plannedDuration - elapsed)
    }

    var isCountdown: Bool { plannedDuration != nil }

    /// `mm:ss` (or `h:mm:ss`) — remaining for count-down, elapsed for count-up.
    var displayTime: String {
        let total = Int((remaining ?? elapsed).rounded())
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let seconds = total % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }

    /// Commit to a task and enter focus. `duration == nil` is an open-ended count-up.
    /// No-op if already active or the title is blank.
    func start(task: String, duration: TimeInterval?) {
        let trimmed = task.trimmingCharacters(in: .whitespacesAndNewlines)
        guard state == .idle, !trimmed.isEmpty else { return }
        taskStore.setActiveTask(trimmed)
        plannedDuration = duration
        elapsed = 0
        startDate = Date()
        state = .active
        startTimer()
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

    private func startTimer() {
        timer?.invalidate()
        let timer = Timer(timeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.tick()
        }
        // `.common` keeps it firing while the popover/menu is being interacted with.
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    /// Derive elapsed from wall-clock so the timer can't drift if a tick is delayed.
    private func tick() {
        guard let startDate else { return }
        elapsed = Date().timeIntervalSince(startDate)
        if let plannedDuration, elapsed >= plannedDuration {
            complete()
        }
    }

    private func endSession() {
        timer?.invalidate()
        timer = nil
        startDate = nil
        plannedDuration = nil
        elapsed = 0
        taskStore.clearActiveTask()
        state = .idle
    }

    deinit {
        timer?.invalidate()
    }
}
