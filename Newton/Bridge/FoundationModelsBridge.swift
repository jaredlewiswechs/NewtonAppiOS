// FoundationModelsBridge.swift
// Newton
//
// Abstraction layer over Apple's Foundation Models API.
// The bridge ensures the LLM is a tool Newton uses, not a system Newton depends on.

import Foundation
import Observation

/// Bridge to Apple's Foundation Models (on-device LLM).
/// All AI interactions route through this single point.
@Observable
@MainActor
final class FoundationModelsBridge {

    /// Whether Apple Intelligence is available on this device.
    private(set) var isAvailable: Bool = false

    private let promptBuilder = PromptBuilder()
    private let responseParser = ResponseParser()
    private let fallbackEngine = FallbackEngine()

    init() {
        checkAvailability()
    }

    /// Check if Foundation Models are available on this device.
    private func checkAvailability() {
        // Foundation Models availability is determined at runtime.
        // On devices with Apple Intelligence (iOS 26+, A17 Pro or later),
        // this will be true. On all other devices, false.
        // For the package build, we default to false and check at runtime.
        isAvailable = false

        // Runtime check will be performed when FoundationModels is available:
        // if #available(iOS 26, *) {
        //     isAvailable = SystemLanguageModel.isAvailable
        // }
    }

    /// Core method: send intent, receive response.
    /// All AI interactions route through this single method.
    func process(
        intent: NewtonIntent,
        ledgerContext: LedgerContext?
    ) async -> NewtonResponse {
        guard isAvailable else {
            return fallbackEngine.process(intent: intent)
        }

        // When Foundation Models is available (iOS 26+ with Apple Intelligence),
        // this path executes the on-device LLM query.
        let prompt = promptBuilder.build(intent: intent, context: ledgerContext)

        // In the Xcode project build with FoundationModels framework linked:
        // do {
        //     let session = SystemLanguageModel.default.session()
        //     let response = try await session.respond(to: prompt)
        //     return responseParser.parse(responseText: response.content, intent: intent)
        // } catch {
        //     return fallbackEngine.process(intent: intent)
        // }

        // Fallback for builds without FoundationModels
        return fallbackEngine.process(intent: intent)
    }
}
