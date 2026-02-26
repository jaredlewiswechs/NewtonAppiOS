// PhaseEngineTests.swift
// NewtonTests
//
// Tests for the 1==1 phase lifecycle engine.

import Testing
@testable import Newton

struct PhaseEngineTests {

    // MARK: - Phase Enum

    @Test func phaseLabels() {
        #expect(Phase.ready.label == "READY")
        #expect(Phase.capture.label == "CAPTURE")
        #expect(Phase.returnComplete.label == "RETURN (1==1)")
    }

    @Test func phaseNext() {
        #expect(Phase.ready.next == .capture)
        #expect(Phase.capture.next == .resolve)
        #expect(Phase.integrate.next == .returnComplete)
        #expect(Phase.returnComplete.next == nil)
    }

    @Test func phaseAdaptiveLoop() {
        #expect(!Phase.execute.isAdaptiveLoop)
        #expect(Phase.evaluate.isAdaptiveLoop)
        #expect(Phase.adapt.isAdaptiveLoop)
        #expect(Phase.compress.isAdaptiveLoop)
        #expect(Phase.integrate.isAdaptiveLoop)
        #expect(!Phase.returnComplete.isAdaptiveLoop)
    }

    @Test func allPhasesCount() {
        #expect(Phase.allCases.count == 10)
    }

    // MARK: - Phase Engine

    @MainActor
    @Test func engineImmediateConvergence() {
        let engine = PhaseEngine()
        let intent = NewtonIntent(
            goal: "test convergence",
            source: .system,
            query: "2 + 2"
        )

        let result = engine.run(
            intent: intent,
            evaluate: { _ in 0.0 },
            adapt: { _, _ in "no adaptation needed" },
            execute: { phase, _ in "\(phase.label)" }
        )

        #expect(result.converged)
        #expect(result.iterations == 0)
        #expect(result.finalPhase == .returnComplete)
        #expect(!result.cancelled)
    }

    @MainActor
    @Test func engineConvergesAfterIterations() {
        let engine = PhaseEngine()
        let intent = NewtonIntent(
            goal: "test gradual convergence",
            source: .system,
            query: "converge test"
        )

        var callCount = 0
        let result = engine.run(
            intent: intent,
            evaluate: { _ in
                callCount += 1
                return callCount >= 3 ? 0.0 : 1.0
            },
            adapt: { distance, iteration in "adapting: \(distance)" },
            execute: { _, _ in "" }
        )

        #expect(result.converged)
        #expect(result.iterations == 3)
    }

    @MainActor
    @Test func engineRespectsMaxIterations() {
        let engine = PhaseEngine(maxIterations: 5)
        let intent = NewtonIntent(
            goal: "test boundary",
            source: .system,
            query: "never converges"
        )

        let result = engine.run(
            intent: intent,
            evaluate: { _ in 1.0 },
            adapt: { _, _ in "still trying" },
            execute: { _, _ in "" }
        )

        #expect(!result.converged)
        #expect(result.iterations == 5)
    }

    @MainActor
    @Test func engineCancellation() {
        let engine = PhaseEngine()
        let intent = NewtonIntent(
            goal: "test cancellation",
            source: .system,
            query: "cancel me"
        )

        // Cancel immediately
        engine.cancel()

        let result = engine.run(
            intent: intent,
            evaluate: { _ in 1.0 },
            adapt: { _, _ in "" },
            execute: { _, _ in "" }
        )

        #expect(result.cancelled)
    }

    // MARK: - Convergence Result

    @Test func convergenceResultConverged() {
        let result = ConvergenceResult(
            current: 42.0,
            goal: 42.0,
            iterations: 3,
            pattern: "Pattern 01: Arithmetic"
        )
        #expect(result.converged)
        #expect(result.distance < 1e-10)
    }

    @Test func convergenceResultNotConverged() {
        let result = ConvergenceResult(
            current: 41.5,
            goal: 42.0,
            iterations: 100,
            pattern: "Pattern 02: Algebra"
        )
        #expect(!result.converged)
        #expect(result.distance > 0)
    }
}
