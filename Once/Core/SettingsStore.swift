import Foundation

/// User preferences, persisted via UserDefaults.
/// Launch-at-login and nudge toggles land here in later milestones (M6/M8).
final class SettingsStore: ObservableObject {
    /// The duration pre-selected when starting a new session.
    @Published var defaultDuration: DurationChoice {
        didSet { defaults.set(defaultDuration.storageKey, forKey: Key.defaultDuration) }
    }

    private let defaults: UserDefaults

    private enum Key {
        static let defaultDuration = "defaultDuration"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let stored = defaults.string(forKey: Key.defaultDuration)
        self.defaultDuration = stored.flatMap(DurationChoice.init(storageKey:)) ?? .open
    }
}
