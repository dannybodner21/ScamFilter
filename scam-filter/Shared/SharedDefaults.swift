import Foundation

/// Shared UserDefaults for communication between the main app and the message filter extension.
/// Only aggregate statistics are stored — never message content or sender information.
enum SharedDefaults {
    static let appGroupID = "group.com.scamfilter.shared"
    static let store = UserDefaults(suiteName: appGroupID)

    enum Key {
        static let scamCount = "stats.scamCount"
        static let spamCount = "stats.spamCount"
        static let promotionCount = "stats.promotionCount"
        static let transactionCount = "stats.transactionCount"
        static let allowedCount = "stats.allowedCount"
        static let hasCompletedOnboarding = "hasCompletedOnboarding"
    }

    static func incrementStat(for key: String) {
        guard let defaults = store else { return }
        let current = defaults.integer(forKey: key)
        defaults.set(current + 1, forKey: key)
    }

    static func resetAllStats() {
        guard let defaults = store else { return }
        defaults.set(0, forKey: Key.scamCount)
        defaults.set(0, forKey: Key.spamCount)
        defaults.set(0, forKey: Key.promotionCount)
        defaults.set(0, forKey: Key.transactionCount)
        defaults.set(0, forKey: Key.allowedCount)
    }
}
