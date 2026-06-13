import SwiftUI

/// The menu-bar popover. Shows the task input when idle, the active session when focusing.
struct MenuBarPopover: View {
    @EnvironmentObject private var session: FocusSessionManager
    @EnvironmentObject private var taskStore: TaskStore

    var body: some View {
        VStack(spacing: 12) {
            switch session.state {
            case .idle:
                idleView
            case .active:
                activeView
            }
        }
        .padding(16)
        .frame(width: 280)
    }

    // MARK: - Idle

    @State private var draft: String = ""
    @State private var duration: DurationChoice = .open

    private var idleView: some View {
        VStack(spacing: 12) {
            Text("Once")
                .font(.headline)
            Text("Commit to one task.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            TextField("What's the one thing?", text: $draft)
                .textFieldStyle(.roundedBorder)
                .onSubmit(start)

            Picker("Duration", selection: $duration) {
                ForEach(DurationChoice.available) { choice in
                    Text(choice.rawValue).tag(choice)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            Button(action: start) {
                Text("Start")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

            if taskStore.completionCount > 0 {
                Text("\(taskStore.completionCount) completed")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
    }

    private func start() {
        session.start(task: draft, duration: duration.seconds)
        draft = ""
    }

    // MARK: - Active

    private var activeView: some View {
        VStack(spacing: 12) {
            Text("Focusing on")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(taskStore.activeTask)
                .font(.headline)
                .multilineTextAlignment(.center)

            Text(session.displayTime)
                .font(.system(size: 32, weight: .semibold, design: .rounded))
                .monospacedDigit()
            Text(session.isCountdown ? "remaining" : "elapsed")
                .font(.caption2)
                .foregroundStyle(.tertiary)

            Divider()

            HStack(spacing: 8) {
                Button("Abandon", role: .destructive) {
                    session.abandon()
                }
                .frame(maxWidth: .infinity)

                Button("Complete") {
                    session.complete()
                }
                .buttonStyle(.borderedProminent)
                .frame(maxWidth: .infinity)
            }
        }
    }
}

/// Session-length options shown in the idle picker.
private enum DurationChoice: String, CaseIterable, Identifiable {
    case open = "Open"
    case test10s = "10s"
    case m25 = "25m"
    case m50 = "50m"
    case m90 = "90m"

    var id: String { rawValue }

    var seconds: TimeInterval? {
        switch self {
        case .open: return nil
        case .test10s: return 10
        case .m25: return 25 * 60
        case .m50: return 50 * 60
        case .m90: return 90 * 60
        }
    }

    /// The 10s option exists only in debug builds for fast count-down testing.
    static var available: [DurationChoice] {
        #if DEBUG
        return [.open, .test10s, .m25, .m50, .m90]
        #else
        return [.open, .m25, .m50, .m90]
        #endif
    }
}
