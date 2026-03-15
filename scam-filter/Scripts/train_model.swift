#!/usr/bin/env swift
// train_model.swift
//
// Run on macOS to train the ScamFilter text classification model using CreateML.
// Usage: swift train_model.swift <training_data.json> <output_path>
//
// Training data format (JSON array):
// [
//   {"text": "You won a prize!", "label": "scam"},
//   {"text": "Your order ships today", "label": "transaction"},
//   {"text": "50% off sale!", "label": "promotion"},
//   {"text": "Hey, are we still on for dinner?", "label": "legitimate"}
// ]
//
// Labels: scam, spam, promotion, transaction, legitimate
//
// After training, add the .mlmodel file to both the ScamFilter and
// ScamFilterExtension targets in Xcode, then uncomment the model loading
// code in ScamClassifier.swift.

#if canImport(CreateML)
import CreateML
import Foundation

guard CommandLine.arguments.count >= 3 else {
    print("Usage: swift train_model.swift <training_data.json> <output_path>")
    print("Example: swift train_model.swift training_data.json ScamTextClassifier.mlmodel")
    exit(1)
}

let inputPath = CommandLine.arguments[1]
let outputPath = CommandLine.arguments[2]

let inputURL = URL(fileURLWithPath: inputPath)
let outputURL = URL(fileURLWithPath: outputPath)

print("Loading training data from: \(inputPath)")
let data = try MLDataTable(contentsOf: inputURL)

print("Training text classifier...")
print("  Rows: \(data.rows.count)")

let classifier = try MLTextClassifier(
    trainingData: data,
    textColumn: "text",
    labelColumn: "label"
)

// Print training metrics
let trainingAccuracy = (1.0 - classifier.trainingMetrics.classificationError) * 100
let validationAccuracy = (1.0 - classifier.validationMetrics.classificationError) * 100
print("  Training accuracy: \(String(format: "%.1f", trainingAccuracy))%")
print("  Validation accuracy: \(String(format: "%.1f", validationAccuracy))%")

// Save model
let metadata = MLModelMetadata(
    author: "ScamFilter",
    shortDescription: "SMS scam/spam text classifier for on-device filtering",
    version: "1.0"
)

try classifier.write(to: outputURL, metadata: metadata)
print("Model saved to: \(outputPath)")
print("Add this .mlmodel file to your Xcode project targets.")

#else
print("Error: CreateML is only available on macOS. Run this script on a Mac.")
#endif
