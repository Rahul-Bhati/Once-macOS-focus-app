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
        session.start(task: draft)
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
