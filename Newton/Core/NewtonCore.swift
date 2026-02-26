// NewtonCore.swift
// Newton
//
// Central orchestrator. Single entry point for all operations.
// Hosts all components. Manages the phase system. Enforces invariants.

import Foundation
import Observation

/// Newton Core — the central orchestrator that hosts all subsystems
/// and routes intents through the phase system.
@Observable
@MainActor
final class NewtonCore {

    let ledger: Ledger
    let phaseEngine: PhaseEngine
    let ada: Ada
    let lyra: LYRA
    let thia: THIA
    let calcEngine: CalcEngine
    let bridge: FoundationModelsBridge

    /// Current active surface.
    var activeSurface: SurfaceType = .study

    enum SurfaceType: String, CaseIterable, Sendable {
        case study
        case code
        case think
        case worlds
    }

    init() {
        self.ledger = Ledger()
        self.phaseEngine = PhaseEngine()
        self.ada = Ada()
        self.lyra = LYRA()
        self.thia = THIA()
        self.calcEngine = CalcEngine()
        self.bridge = FoundationModelsBridge()
    }

    /// Process a user intent through the full phase system.
    func process(intent: NewtonIntent) async -> NewtonResponse {
        // Phase 1: Capture — intent already captured

        // Phase 2: Resolve — route through Ada
        let route = ada.resolve(intent: intent)

        // Phase 3-4: Transform & Execute
        let response: NewtonResponse
        switch route {
        case .study:
            response = await processStudyIntent(intent)
        case .code:
            response = processCodeIntent(intent)
        case .think:
            response = await processThinkIntent(intent)
        case .calculator:
            response = processCalcIntent(intent)
        case .ai:
            response = await processAIIntent(intent)
        }

        // Log to ledger
        if let diff = response.ledgerDiff {
            ledger.append(diff)
        }

        return response
    }

    // MARK: - Intent Processing

    private func processStudyIntent(_ intent: NewtonIntent) async -> NewtonResponse {
        // Delegate to LYRA for learning-related operations
        let nextCards = lyra.getNextCards(from: ledger, count: 10)
        let cardList = nextCards.map { $0.question }.joined(separator: ", ")
        return NewtonResponse(
            text: "Ready to study. \(nextCards.count) cards queued: \(cardList)",
            phase: .execute
        )
    }

    private func processCodeIntent(_ intent: NewtonIntent) -> NewtonResponse {
        return NewtonResponse(
            text: "TinyTalk sandbox ready.",
            phase: .execute
        )
    }

    private func processThinkIntent(_ intent: NewtonIntent) async -> NewtonResponse {
        // Check if AI is available for enhanced thinking
        if bridge.isAvailable {
            let aiResponse = await bridge.process(
                intent: intent,
                ledgerContext: ledger.buildContext()
            )
            return aiResponse
        }
        return NewtonResponse(
            text: "Journal entry recorded.",
            phase: .execute
        )
    }

    private func processCalcIntent(_ intent: NewtonIntent) -> NewtonResponse {
        // Route to calculator engine
        let result = calcEngine.evaluate(expression: intent.query)
        return NewtonResponse(
            text: result.description,
            phase: .returnComplete,
            convergence: result
        )
    }

    private func processAIIntent(_ intent: NewtonIntent) async -> NewtonResponse {
        guard bridge.isAvailable else {
            return .unavailable(reason: "Apple Intelligence is not available on this device. Newton still works — just without AI responses.")
        }
        return await bridge.process(intent: intent, ledgerContext: ledger.buildContext())
    }
}
