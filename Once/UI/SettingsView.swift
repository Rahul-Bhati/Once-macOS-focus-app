import SwiftUI
import KeyboardShortcuts

/// The settings window (⌘, or "Settings…" in the popover).
struct SettingsView: View {
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var loginItem: LoginItemService

    var body: some View {
        Form {
            Section("Focus") {
                Picker("Default duration", selection: $settings.defaultDuration) {
                    ForEach(DurationChoice.available) { choice in
                        Text(choice.label).tag(choice)
                    }
                }
                Toggle("Nudge me when I drift away", isOn: $settings.nudgesEnabled)
            }

            Section("Shortcut") {
                KeyboardShortcuts.Recorder("Start / finish focus:", name: .toggleFocus)
            }

            Section("General") {
                Toggle("Launch Once at login", isOn: Binding(
                    get: { loginItem.isEnabled },
                    set: { loginItem.setEnabled($0) }
                ))
            }
        }
        .formStyle(.grouped)
        .frame(width: 400)
        .frame(minHeight: 340)
    }
}
