import SwiftUI

/// First-run welcome: explains the constraint, asks for notification permission,
/// offers launch-at-login. Shown once (tracked by SettingsStore.hasOnboarded).
struct OnboardingView: View {
    let notifications: NotificationService
    @ObservedObject var loginItem: LoginItemService
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "circle.dashed")
                .font(.system(size: 48))
                .foregroundStyle(.tint)

            Text("Welcome to Once")
                .font(.largeTitle.bold())

            Text("One task. Nothing else. Commit to a single thing and a full-screen overlay clears the rest until you mark it done.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal)

            VStack(spacing: 12) {
                Button {
                    Task { await notifications.requestAuthorizationIfNeeded() }
                } label: {
                    Label("Enable drift nudges", systemImage: "bell")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)

                Toggle("Launch Once at login", isOn: Binding(
                    get: { loginItem.isEnabled },
                    set: { loginItem.setEnabled($0) }
                ))
            }
            .padding(.horizontal, 40)

            Text("Tip: press ⌥Space anywhere to start or finish a session.")
                .font(.footnote)
                .foregroundStyle(.tertiary)

            Button(action: onDone) {
                Text("Get started")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding(.horizontal, 40)
        }
        .padding(32)
        .frame(width: 460)
    }
}
