import SwiftUI

/// The menu-bar popover. M0 placeholder — task input + Start arrive in M1.
struct MenuBarPopover: View {
    var body: some View {
        VStack(spacing: 12) {
            Text("Once")
                .font(.headline)
            Text("One task. Nothing else.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Divider()

            Text("Scaffold ready — task input lands in M1.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(16)
        .frame(width: 260)
    }
}

#Preview {
    MenuBarPopover()
}
