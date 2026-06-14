import Foundation

/// Session-length options offered in the idle picker.
/// `storageKey` is a stable identifier for persistence, independent of the display label.
enum DurationChoice: CaseIterable, Identifiable, Hashable {
    case open
    case test10s
    case m25
    case m50
    case m90

    var id: String { storageKey }

    /// Shown in the picker.
    var label: String {
        switch self {
        case .open: return "Open"
        case .test10s: return "10s"
        case .m25: return "25m"
        case .m50: return "50m"
        case .m90: return "90m"
        }
    }

    /// Stable key written to UserDefaults — don't change these once shipped.
    var storageKey: String {
        switch self {
        case .open: return "open"
        case .test10s: return "test10s"
        case .m25: return "m25"
        case .m50: return "m50"
        case .m90: return "m90"
        }
    }

    /// `nil` means open-ended count-up.
    var seconds: TimeInterval? {
        switch self {
        case .open: return nil
        case .test10s: return 10
        case .m25: return 25 * 60
        case .m50: return 50 * 60
        case .m90: return 90 * 60
        }
    }

    init?(storageKey: String) {
        guard let match = Self.allCases.first(where: { $0.storageKey == storageKey }) else { return nil }
        self = match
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
