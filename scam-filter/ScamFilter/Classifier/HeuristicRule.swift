import Foundation

/// A single heuristic rule for message classification.
struct HeuristicRule {
    let name: String
    let category: MessageClassification.Category
    let weight: Double // How strongly this rule contributes to its category score
    let matcher: Matcher

    /// Check if this rule matches the given message.
    func matches(sender: String, body: String, originalBody: String) -> Bool {
        return matcher.evaluate(sender: sender, body: body, originalBody: originalBody)
    }
}

// MARK: - Matcher

/// Defines how a rule matches against message content.
enum Matcher {
    /// Matches if the lowercased body contains any of the given phrases.
    case bodyContainsAny([String])

    /// Matches if the body matches the given regex pattern.
    case bodyRegex(String)

    /// Matches if ALL sub-matchers match (AND logic).
    case compound([Matcher])

    /// Custom matching logic.
    case custom((String, String, String) -> Bool) // (sender, body, originalBody)

    func evaluate(sender: String, body: String, originalBody: String) -> Bool {
        switch self {
        case .bodyContainsAny(let phrases):
            return phrases.contains { body.contains($0) }

        case .bodyRegex(let pattern):
            guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) else {
                return false
            }
            let range = NSRange(body.startIndex..., in: body)
            return regex.firstMatch(in: body, range: range) != nil

        case .compound(let matchers):
            return matchers.allSatisfy { $0.evaluate(sender: sender, body: body, originalBody: originalBody) }

        case .custom(let closure):
            return closure(sender, body, originalBody)
        }
    }
}
