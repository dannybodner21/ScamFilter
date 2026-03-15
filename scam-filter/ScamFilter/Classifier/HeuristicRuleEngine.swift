import Foundation

/// Result from the heuristic rule evaluation.
struct HeuristicResult {
    let category: MessageClassification.Category
    let confidence: Double
    let matchedRules: [String]
}

/// Pattern-matching rule engine for scam/spam detection.
/// Evaluates messages against a comprehensive set of rules covering
/// common scam patterns, spam indicators, and promotional content.
final class HeuristicRuleEngine {
    private let rules: [HeuristicRule]

    init() {
        rules = Self.buildRules()
    }

    /// Evaluate a message against all heuristic rules.
    /// - Parameters:
    ///   - sender: The sender phone number or short code
    ///   - body: The lowercased message body
    ///   - originalBody: The original (non-lowercased) message body for case-sensitive checks
    func evaluate(sender: String, body: String, originalBody: String) -> HeuristicResult {
        var scamScore: Double = 0
        var spamScore: Double = 0
        var promotionScore: Double = 0
        var transactionScore: Double = 0
        var matchedRules: [String] = []

        for rule in rules {
            if rule.matches(sender: sender, body: body, originalBody: originalBody) {
                matchedRules.append(rule.name)
                switch rule.category {
                case .scam: scamScore += rule.weight
                case .spam: spamScore += rule.weight
                case .promotion: promotionScore += rule.weight
                case .transaction: transactionScore += rule.weight
                case .legitimate: break // legitimate rules reduce other scores
                }
            }
        }

        // Determine winning category
        let scores: [(MessageClassification.Category, Double)] = [
            (.scam, scamScore),
            (.spam, spamScore),
            (.promotion, promotionScore),
            (.transaction, transactionScore)
        ]

        guard let best = scores.max(by: { $0.1 < $1.1 }), best.1 > 0 else {
            return HeuristicResult(category: .legitimate, confidence: 0.3, matchedRules: matchedRules)
        }

        // Normalize confidence: 1 rule match ~0.4, 2 matches ~0.6, 3+ matches ~0.8+
        let confidence = min(1.0, 0.2 + (best.1 * 0.2))

        return HeuristicResult(category: best.0, confidence: confidence, matchedRules: matchedRules)
    }

    // MARK: - Rule Definitions

    private static func buildRules() -> [HeuristicRule] {
        var rules: [HeuristicRule] = []

        // ─── URL Pattern Rules ───────────────────────────────────────────

        rules.append(HeuristicRule(
            name: "suspicious_short_url",
            category: .scam,
            weight: 1.5,
            matcher: .bodyRegex(#"(?:bit\.ly|tinyurl\.com|t\.co|goo\.gl|rb\.gy|shorturl\.at|cutt\.ly|ow\.ly)/\S+"#)
        ))

        rules.append(HeuristicRule(
            name: "suspicious_tld",
            category: .scam,
            weight: 1.0,
            matcher: .bodyRegex(#"https?://[^\s]+\.(?:xyz|top|club|work|buzz|surf|monster|icu|cam|rest|quest|cfd|sbs)\b"#)
        ))

        rules.append(HeuristicRule(
            name: "lookalike_domain",
            category: .scam,
            weight: 2.0,
            matcher: .bodyRegex(#"(?:amaz[0o]n|app[l1]e|g[0o]{2}g[l1]e|paypa[l1]|netf[l1]ix|we[l1]{2}sfarg[0o]|chas[3e]|bank[0o]f|c[i1]t[i1]bank|ver[i1]zon|att-|tmob[i1]le|usps|fedex|ups)\S*\.\S+"#)
        ))

        rules.append(HeuristicRule(
            name: "ip_address_url",
            category: .scam,
            weight: 1.5,
            matcher: .bodyRegex(#"https?://\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}"#)
        ))

        rules.append(HeuristicRule(
            name: "unknown_sender_with_link",
            category: .spam,
            weight: 0.5,
            matcher: .bodyRegex(#"https?://\S+"#)
        ))

        // ─── Urgency Language Rules ──────────────────────────────────────

        rules.append(HeuristicRule(
            name: "urgency_act_now",
            category: .scam,
            weight: 1.0,
            matcher: .bodyContainsAny([
                "act now", "act immediately", "immediate action required",
                "urgent action", "time sensitive", "expires today",
                "last chance", "final warning", "final notice",
                "respond immediately", "don't delay", "limited time"
            ])
        ))

        rules.append(HeuristicRule(
            name: "account_threat",
            category: .scam,
            weight: 1.5,
            matcher: .bodyContainsAny([
                "your account has been", "account suspended",
                "account will be closed", "account compromised",
                "unauthorized access", "unusual activity",
                "verify your account", "confirm your identity",
                "update your payment", "account locked",
                "security alert", "suspicious login"
            ])
        ))

        rules.append(HeuristicRule(
            name: "verify_immediately",
            category: .scam,
            weight: 1.5,
            matcher: .bodyContainsAny([
                "verify immediately", "verify now", "confirm now",
                "click here to verify", "tap to verify",
                "verify your information", "update immediately"
            ])
        ))

        // ─── Prize / Lottery Scam Rules ──────────────────────────────────

        rules.append(HeuristicRule(
            name: "prize_scam",
            category: .scam,
            weight: 2.0,
            matcher: .bodyContainsAny([
                "you have won", "you've won", "you are a winner",
                "congratulations! you", "you've been selected",
                "claim your prize", "claim your reward",
                "winner of", "lottery winner", "sweepstakes",
                "free gift card", "you have been chosen"
            ])
        ))

        rules.append(HeuristicRule(
            name: "free_money",
            category: .scam,
            weight: 1.5,
            matcher: .bodyRegex(#"(?:free|win|claim|get)\s+\$\d+"#)
        ))

        // ─── Package Delivery Scam Rules ─────────────────────────────────

        rules.append(HeuristicRule(
            name: "delivery_scam",
            category: .scam,
            weight: 1.5,
            matcher: .bodyContainsAny([
                "package could not be delivered",
                "delivery attempt failed",
                "reschedule your delivery",
                "update delivery preferences",
                "your package is waiting",
                "customs fee required",
                "pay delivery fee",
                "parcel is on hold",
                "shipment has been stopped"
            ])
        ))

        rules.append(HeuristicRule(
            name: "fake_tracking",
            category: .scam,
            weight: 1.0,
            matcher: .bodyRegex(#"(?:usps|fedex|ups|dhl).*(?:track|deliver|package).*(?:https?://(?!usps\.com|fedex\.com|ups\.com|dhl\.com)\S+)"#)
        ))

        // ─── Bank / Financial Scam Rules ─────────────────────────────────

        rules.append(HeuristicRule(
            name: "bank_impersonation",
            category: .scam,
            weight: 2.0,
            matcher: .compound([
                .bodyContainsAny([
                    "bank of america", "wells fargo", "chase bank",
                    "citibank", "capital one", "td bank",
                    "us bank", "pnc bank", "truist"
                ]),
                .bodyContainsAny([
                    "click", "tap", "verify", "confirm", "update",
                    "suspended", "locked", "unauthorized"
                ])
            ])
        ))

        rules.append(HeuristicRule(
            name: "financial_phishing",
            category: .scam,
            weight: 1.5,
            matcher: .bodyContainsAny([
                "your credit card", "your debit card",
                "transaction of $", "purchase of $",
                "wire transfer", "zelle payment",
                "venmo payment", "cashapp",
                "if you did not make this"
            ])
        ))

        // ─── Government Impersonation Rules ──────────────────────────────

        rules.append(HeuristicRule(
            name: "irs_scam",
            category: .scam,
            weight: 2.0,
            matcher: .compound([
                .bodyContainsAny(["irs", "internal revenue", "tax refund", "tax return"]),
                .bodyContainsAny(["click", "call", "verify", "claim", "immediately", "arrest", "warrant"])
            ])
        ))

        rules.append(HeuristicRule(
            name: "government_impersonation",
            category: .scam,
            weight: 1.5,
            matcher: .compound([
                .bodyContainsAny([
                    "social security", "ssa", "medicare",
                    "department of", "federal agency",
                    "law enforcement", "dmv"
                ]),
                .bodyContainsAny([
                    "suspended", "revoked", "expired",
                    "verify", "call immediately", "legal action",
                    "arrest warrant"
                ])
            ])
        ))

        // ─── Job / Employment Scam Rules ─────────────────────────────────

        rules.append(HeuristicRule(
            name: "job_scam",
            category: .scam,
            weight: 1.5,
            matcher: .bodyContainsAny([
                "work from home", "earn $", "make money fast",
                "easy money", "income opportunity",
                "no experience needed", "hiring immediately",
                "get paid daily", "cash daily",
                "part time job offer"
            ])
        ))

        // ─── Romance / Social Engineering Rules ──────────────────────────

        rules.append(HeuristicRule(
            name: "wrong_number_scam",
            category: .scam,
            weight: 1.0,
            matcher: .bodyContainsAny([
                "is this", "wrong number", "sorry wrong person",
                "who is this", "i think i have the wrong"
            ])
        ))

        // ─── Crypto Scam Rules ───────────────────────────────────────────

        rules.append(HeuristicRule(
            name: "crypto_scam",
            category: .scam,
            weight: 1.5,
            matcher: .bodyContainsAny([
                "bitcoin investment", "crypto opportunity",
                "guaranteed returns", "double your bitcoin",
                "nft airdrop", "free crypto",
                "wallet verification", "blockchain confirm"
            ])
        ))

        // ─── Generic Spam Rules ──────────────────────────────────────────

        rules.append(HeuristicRule(
            name: "unsubscribe_spam",
            category: .spam,
            weight: 1.0,
            matcher: .bodyContainsAny([
                "reply stop", "text stop to", "opt out",
                "unsubscribe", "msg & data rates"
            ])
        ))

        rules.append(HeuristicRule(
            name: "marketing_spam",
            category: .spam,
            weight: 1.0,
            matcher: .bodyContainsAny([
                "exclusive deal", "limited offer",
                "buy now", "order now", "shop now",
                "use code", "promo code", "discount code",
                "flash sale", "clearance sale"
            ])
        ))

        rules.append(HeuristicRule(
            name: "excessive_caps",
            category: .spam,
            weight: 0.5,
            matcher: .custom { _, _, originalBody in
                let uppercaseCount = originalBody.filter { $0.isUppercase }.count
                let letterCount = originalBody.filter { $0.isLetter }.count
                guard letterCount > 10 else { return false }
                return Double(uppercaseCount) / Double(letterCount) > 0.6
            }
        ))

        rules.append(HeuristicRule(
            name: "excessive_special_chars",
            category: .spam,
            weight: 0.5,
            matcher: .custom { _, body, _ in
                let specialCount = body.filter { "!$💰🔥⚡️🎉🎁💵✅❌🚨".contains($0) }.count
                return specialCount >= 3
            }
        ))

        // ─── Promotion Detection Rules ───────────────────────────────────

        rules.append(HeuristicRule(
            name: "promotion_coupon",
            category: .promotion,
            weight: 1.5,
            matcher: .bodyContainsAny([
                "% off", "percent off", "save $",
                "coupon", "voucher", "rewards points",
                "loyalty program", "member exclusive"
            ])
        ))

        rules.append(HeuristicRule(
            name: "promotion_sale",
            category: .promotion,
            weight: 1.0,
            matcher: .bodyContainsAny([
                "sale ends", "deal of the day", "today only",
                "free shipping", "bogo", "buy one get"
            ])
        ))

        // ─── Transaction Detection Rules ─────────────────────────────────

        rules.append(HeuristicRule(
            name: "transaction_otp",
            category: .transaction,
            weight: 2.5,
            matcher: .bodyRegex(#"(?:verification|security|login|one.time|otp|auth)\s*(?:code|pin|number)\s*(?:is|:)?\s*\d{4,8}"#)
        ))

        rules.append(HeuristicRule(
            name: "transaction_confirmation",
            category: .transaction,
            weight: 1.5,
            matcher: .bodyContainsAny([
                "your order has been", "order confirmed",
                "appointment confirmed", "booking confirmed",
                "reservation confirmed", "payment received",
                "payment successful", "receipt for your"
            ])
        ))

        rules.append(HeuristicRule(
            name: "transaction_alert",
            category: .transaction,
            weight: 1.5,
            matcher: .bodyContainsAny([
                "your balance is", "account balance",
                "direct deposit", "payment due",
                "bill is due", "statement ready",
                "autopay scheduled"
            ])
        ))

        rules.append(HeuristicRule(
            name: "two_factor_auth",
            category: .transaction,
            weight: 2.5,
            matcher: .bodyRegex(#"(?:your|the)\s+(?:code|pin|token)\s+(?:is|:)\s*\d{4,8}"#)
        ))

        // ─── Short Code Sender Rules ─────────────────────────────────────

        rules.append(HeuristicRule(
            name: "short_code_sender",
            category: .transaction,
            weight: 0.5,
            matcher: .custom { sender, _, _ in
                // Short codes (5-6 digits) are typically used by legitimate businesses
                let digits = sender.filter { $0.isNumber }
                return digits.count >= 5 && digits.count <= 6
            }
        ))

        return rules
    }
}
