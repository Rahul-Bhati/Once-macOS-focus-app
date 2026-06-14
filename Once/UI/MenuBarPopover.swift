import SwiftUI
import AppKit

/// The menu-bar popover. Shows the task input when idle, the active session when focusing.
struct MenuBarPopover: View {
    @EnvironmentObject private var session: FocusSessionManager
    @EnvironmentObject private var taskStore: TaskStore
    @EnvironmentObject private var settings: SettingsStore

    var body: some View {
        VStack(spacing: 12) {
            switch session.state {
            case .idle:
                idleView
            case .active:
                activeView
            }

            Divider()
            footer
        }
        .padding(16)
        .frame(width: 280)
    }

    private var footer: some View {
        HStack {
            Button("Settings…") { openSettings() }
            Spacer()
            Button("Quit") { NSApplication.shared.terminate(nil) }
        }
        .buttonStyle(.borderless)
        .font(.caption)
        .foregroundStyle(.secondary)
    }

    private func openSettings() {
        NSApp.activate(ignoringOtherApps: true)
        if #available(macOS 14, *) {
            NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
        } else {
            NSApp.sendAction(Selector(("showPreferencesWindow:")), to: nil, from: nil)
        }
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

            Picker("Duration", selection: $settings.defaultDuration) {
                ForEach(DurationChoice.available) { choice in
                    Text(choice.label).tag(choice)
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
        .onAppear {
            // Pre-fill with the last task so a relaunch picks up where you left off.
            if draft.isEmpty { draft = taskStore.lastTask }
        }
    }

    private func start() {
        session.start(task: draft, duration: settings.defaultDuration.seconds)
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
