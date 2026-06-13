import Foundation

/// Owns the single task and the lifetime completion count.
/// In-memory for M1; UserDefaults persistence arrives in M5.
final class TaskStore: ObservableObject {
    /// The task the user is currently committed to. Empty when idle.
    @Published private(set) var activeTask: String = ""

    /// Lifetime count of completed focus sessions — the marketing/vanity metric.
    @Published private(set) var completionCount: Int = 0

    func setActiveTask(_ title: String) {
        activeTask = title
    }

    func clearActiveTask() {
        activeTask = ""
    }

    func recordCompletion() {
        completionCount += 1
    }
}
