import Foundation

/// Owns the single task and the lifetime completion count.
/// Completion count and last task persist via UserDefaults; `activeTask` is session-only.
final class TaskStore: ObservableObject {
    /// The task the user is currently committed to. Empty when idle.
    @Published private(set) var activeTask: String = ""

    /// The most recently committed task — used to pre-fill the input on next launch.
    @Published private(set) var lastTask: String

    /// Lifetime count of completed focus sessions — the marketing/vanity metric.
    @Published private(set) var completionCount: Int

    private let defaults: UserDefaults

    private enum Key {
        static let lastTask = "lastTask"
        static let completionCount = "completionCount"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.lastTask = defaults.string(forKey: Key.lastTask) ?? ""
        self.completionCount = defaults.integer(forKey: Key.completionCount)
    }

    func setActiveTask(_ title: String) {
        activeTask = title
        lastTask = title
        defaults.set(title, forKey: Key.lastTask)
    }

    func clearActiveTask() {
        activeTask = ""
    }

    func recordCompletion() {
        completionCount += 1
        defaults.set(completionCount, forKey: Key.completionCount)
    }
}
