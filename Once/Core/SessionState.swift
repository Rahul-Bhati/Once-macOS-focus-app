import Foundation

/// The focus-session state machine: `idle → active → (completed | abandoned) → idle`.
/// `completed` and `abandoned` are momentary transitions handled by `FocusSessionManager`;
/// they collapse back to `idle`, so views only ever observe `.idle` or `.active`.
/// `active` is the only state where the overlay shows and nudges fire (added in later milestones).
enum SessionState: Equatable {
    case idle
    case active
}
