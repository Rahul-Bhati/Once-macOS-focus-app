import Foundation

/// User preferences, persisted via UserDefaults.
/// Launch-at-login and nudge toggles land here in later milestones (M6/M8).
final class SettingsStore: ObservableObject {
    /// The duration pre-selected when starting a new session.
    @Published var defaultDuration: DurationChoice {
        didSet { defaults.set(defaultDuration.storageKey, forKey: Key.defaultDuration) }
    }

    /// Whether drift nudges fire when the user switches away mid-session.
    @Published var nudgesEnabled: Bool {
        didSet { defaults.set(nudgesEnabled, forKey: Key.nudgesEnabled) }
    }

    /// Whether first-run onboarding has been completed.
    @Published var hasOnboarded: Bool {
        didSet { defaults.set(hasOnboarded, forKey: Key.hasOnboarded) }
    }

    private let defaults: UserDefaults

    private enum Key {
        static let defaultDuration = "defaultDuration"
        static let nudgesEnabled = "nudgesEnabled"
        static let hasOnboarded = "hasOnboarded"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let stored = defaults.string(forKey: Key.defaultDuration)
        self.defaultDuration = stored.flatMap(DurationChoice.init(storageKey:)) ?? .open
        // Default ON; only treat an explicitly-stored false as off.
        self.nudgesEnabled = defaults.object(forKey: Key.nudgesEnabled) as? Bool ?? true
        self.hasOnboarded = defaults.bool(forKey: Key.hasOnboarded)
    }
}
