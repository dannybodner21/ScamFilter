import Foundation

final class StatsViewModel: ObservableObject {
    @Published var scamCount: Int = 0
    @Published var spamCount: Int = 0
    @Published var promotionCount: Int = 0
    @Published var transactionCount: Int = 0
    @Published var allowedCount: Int = 0

    var totalFiltered: Int {
        scamCount + spamCount + promotionCount + transactionCount
    }

    init() {
        refresh()
    }

    func refresh() {
        guard let defaults = SharedDefaults.store else { return }
        scamCount = defaults.integer(forKey: SharedDefaults.Key.scamCount)
        spamCount = defaults.integer(forKey: SharedDefaults.Key.spamCount)
        promotionCount = defaults.integer(forKey: SharedDefaults.Key.promotionCount)
        transactionCount = defaults.integer(forKey: SharedDefaults.Key.transactionCount)
        allowedCount = defaults.integer(forKey: SharedDefaults.Key.allowedCount)
    }

    func resetStats() {
        SharedDefaults.resetAllStats()
        refresh()
    }
}
