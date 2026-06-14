import SwiftUI

/// Full-screen focus surface shown while a session is active.
/// Task front and centre, timer below, a single way out: complete (or quietly abandon).
struct OverlayView: View {
    @EnvironmentObject private var session: FocusSessionManager
    @EnvironmentObject private var taskStore: TaskStore

    var body: some View {
        ZStack {
            Color.black.opacity(0.92)
                .ignoresSafeArea()

            VStack(spacing: 28) {
                Text("Focusing on")
                    .font(.title3)
                    .foregroundStyle(.white.opacity(0.6))

                Text(taskStore.activeTask)
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 80)

                Text(session.displayTime)
                    .font(.system(size: 64, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.white.opacity(0.85))

                Button {
                    session.complete()
                } label: {
                    Text("Mark Complete")
                        .font(.headline)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(.top, 8)

                Button("Abandon") {
                    session.abandon()
                }
                .buttonStyle(.plain)
                .font(.callout)
                .foregroundStyle(.white.opacity(0.45))
            }
        }
    }
}
