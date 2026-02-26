// PhaseEngine.swift
// Newton
//
// 1==1 phase lifecycle engine. Drives every process through the 10-phase system.

import Foundation
import Observation

/// Result of a single phase cycle execution.
struct PhaseCycleResult: Sendable {
    let finalPhase: Phase
    let iterations: Int
    let converged: Bool
    let output: String
    let cancelled: Bool
}

/// The Phase Engine drives every Newton process through the 10-phase lifecycle.
/// Enforces Invariant 4 (Boundary on Recursion) and Invariant 2 (Intent First).
@Observable
@MainActor
final class PhaseEngine {

    private(set) var currentPhase: Phase = .ready
    private(set) var iterationCount: Int = 0
    private(set) var isRunning: Bool = false

    /// Maximum iterations before forced return (Invariant 4: Boundary on Recursion).
    let maxIterations: Int

    /// Human override flag — any process can be cancelled immediately.
    private var cancelRequested: Bool = false

    init(maxIterations: Int = NewtonSafety.maxPhaseIterations) {
        self.maxIterations = maxIterations
    }

    /// Request cancellation of the current cycle (Human Override).
    func cancel() {
        cancelRequested = true
    }

    /// Run a full phase cycle from READY to RETURN.
    ///
    /// - Parameters:
    ///   - intent: The user's intent (Invariant 2: Intent First).
    ///   - evaluate: Closure that evaluates current state against goal. Returns distance (0 = converged).
    ///   - adapt: Closure that adjusts approach when distance > 0.
    ///   - execute: Closure that performs the action for the current phase.
    /// - Returns: The result of the phase cycle.
    func run(
        intent: NewtonIntent,
        evaluate: @Sendable (Phase) -> Double,
        adapt: @Sendable (Double, Int) -> String,
        execute: @Sendable (Phase, NewtonIntent) -> String
    ) -> PhaseCycleResult {
        cancelRequested = false
        isRunning = true
        iterationCount = 0
        currentPhase = .ready

        var output = ""

        // Phases 0-4: Linear progression
        for phase in [Phase.ready, .capture, .resolve, .transform, .execute] {
            guard !cancelRequested else {
                isRunning = false
                return PhaseCycleResult(
                    finalPhase: currentPhase,
                    iterations: iterationCount,
                    converged: false,
                    output: output,
                    cancelled: true
                )
            }
            currentPhase = phase
            let result = execute(phase, intent)
            if !result.isEmpty {
                output += "[\(phase.label)] \(result)\n"
            }
        }

        // Phases 5-8: Adaptive loop until convergence or boundary
        var converged = false
        while !converged && iterationCount < maxIterations && !cancelRequested {
            iterationCount += 1

            // Phase 5: Evaluate
            currentPhase = .evaluate
            let distance = evaluate(.evaluate)

            if distance < 1e-10 {
                converged = true
                break
            }

            // Phase 6: Adapt
            currentPhase = .adapt
            let adaptation = adapt(distance, iterationCount)
            output += "[ADAPT #\(iterationCount)] distance=\(String(format: "%.4f", distance)) \(adaptation)\n"

            // Phase 7: Compress
            currentPhase = .compress

            // Phase 8: Integrate
            currentPhase = .integrate
        }

        // Phase 9: Return
        currentPhase = .returnComplete
        isRunning = false

        return PhaseCycleResult(
            finalPhase: .returnComplete,
            iterations: iterationCount,
            converged: converged,
            output: output,
            cancelled: cancelRequested
        )
    }
}
