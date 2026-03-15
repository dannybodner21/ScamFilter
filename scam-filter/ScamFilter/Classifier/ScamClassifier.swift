import Foundation
import NaturalLanguage

/// Combined heuristic + ML classifier for SMS scam/spam detection.
/// All processing is on-device. No network calls, no data persistence.
final class ScamClassifier {
    private let heuristicEngine = HeuristicRuleEngine()
    private var mlModel: NLModel?

    init() {
        loadMLModel()
    }

    /// Classify a message using the hybrid heuristic + ML approach.
    func classify(sender: String, messageBody: String) -> MessageClassification {
        let body = messageBody.lowercased()

        // Layer 1: Heuristic rules (fast, deterministic)
        let heuristicResult = heuristicEngine.evaluate(sender: sender, body: body, originalBody: messageBody)

        // Layer 2: ML model prediction (if available)
        let mlResult = mlPredict(body: messageBody)

        // Layer 3: Aggregate scores
        return aggregate(heuristic: heuristicResult, ml: mlResult)
    }

    // MARK: - ML Model

    private func loadMLModel() {
        // In production, load a trained Core ML model bundled with the extension.
        // The model would be trained with CreateML using the UCI SMS Spam dataset
        // and custom scam examples. For now, the heuristic engine handles classification.
        //
        // To integrate a trained model:
        // 1. Train with CreateML (MLTextClassifier)
        // 2. Export as .mlmodel
        // 3. Add to Xcode project
        // 4. Load here:
        //
        // if let modelURL = Bundle.main.url(forResource: "ScamTextClassifier", withExtension: "mlmodelc"),
        //    let compiledModel = try? MLModel(contentsOf: modelURL),
        //    let nlModel = try? NLModel(mlModel: compiledModel) {
        //     self.mlModel = nlModel
        // }
    }

    private func mlPredict(body: String) -> MLPrediction? {
        guard let model = mlModel else { return nil }
        guard let label = model.predictedLabel(for: body) else { return nil }

        let hypotheses = model.predictedLabelHypotheses(for: body, maximumCount: 3)
        let confidence = hypotheses[label] ?? 0.0

        return MLPrediction(label: label, confidence: confidence)
    }

    // MARK: - Score Aggregation

    private func aggregate(heuristic: HeuristicResult, ml: MLPrediction?) -> MessageClassification {
        // If heuristic is very confident (>= 0.8), trust it directly
        if heuristic.confidence >= 0.8 {
            return MessageClassification(
                category: heuristic.category,
                confidence: heuristic.confidence,
                matchedRules: heuristic.matchedRules
            )
        }

        // If ML model is available and confident, weight it heavily
        if let ml = ml, ml.confidence >= 0.7 {
            let mlCategory = categoryFromMLLabel(ml.label)

            // If both agree, boost confidence
            if mlCategory == heuristic.category {
                return MessageClassification(
                    category: mlCategory,
                    confidence: min(1.0, (heuristic.confidence + ml.confidence) / 1.5),
                    matchedRules: heuristic.matchedRules
                )
            }

            // If they disagree, prefer the one with higher confidence
            if ml.confidence > heuristic.confidence {
                return MessageClassification(
                    category: mlCategory,
                    confidence: ml.confidence,
                    matchedRules: heuristic.matchedRules
                )
            }
        }

        // Default to heuristic result
        return MessageClassification(
            category: heuristic.category,
            confidence: heuristic.confidence,
            matchedRules: heuristic.matchedRules
        )
    }

    private func categoryFromMLLabel(_ label: String) -> MessageClassification.Category {
        switch label.lowercased() {
        case "scam": return .scam
        case "spam": return .spam
        case "promotion", "promo": return .promotion
        case "transaction", "transactional": return .transaction
        default: return .legitimate
        }
    }
}

// MARK: - ML Prediction

struct MLPrediction {
    let label: String
    let confidence: Double
}
