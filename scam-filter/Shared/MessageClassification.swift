import Foundation

/// The result of classifying an SMS message.
struct MessageClassification {
    let category: Category
    let confidence: Double // 0.0 to 1.0
    let matchedRules: [String] // names of heuristic rules that matched

    enum Category: String {
        case scam
        case spam
        case promotion
        case transaction
        case legitimate
    }
}
