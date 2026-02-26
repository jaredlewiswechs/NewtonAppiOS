// ConvergenceTests.swift
// NewtonTests
//
// Tests for the 1==1 Calculator convergence.

import Testing
@testable import Newton

struct ConvergenceTests {

    // MARK: - CalcEngine

    @Test func basicArithmetic() {
        let engine = CalcEngine()
        let result = engine.evaluate(expression: "2 + 3")
        #expect(result.current == 5.0)
        #expect(result.converged)
    }

    @Test func multiplication() {
        let engine = CalcEngine()
        let result = engine.evaluate(expression: "6 * 7")
        #expect(result.current == 42.0)
    }

    @Test func division() {
        let engine = CalcEngine()
        let result = engine.evaluate(expression: "10 / 4")
        #expect(result.current == 2.5)
    }

    @Test func exponentiation() {
        let engine = CalcEngine()
        let result = engine.evaluate(expression: "2 ^ 10")
        #expect(result.current == 1024.0)
    }

    @Test func orderOfOperations() {
        let engine = CalcEngine()
        let result = engine.evaluate(expression: "2 + 3 * 4")
        #expect(result.current == 14.0)
    }

    @Test func parentheses() {
        let engine = CalcEngine()
        let result = engine.evaluate(expression: "( 2 + 3 ) * 4")
        #expect(result.current == 20.0)
    }

    @Test func piConstant() {
        let engine = CalcEngine()
        let result = engine.evaluate(expression: "pi")
        #expect(abs(result.current - Double.pi) < 1e-10)
    }

    // MARK: - Pattern Identification

    @Test func identifyArithmeticPattern() {
        let engine = CalcEngine()
        #expect(engine.identifyPattern("2 + 3").contains("Arithmetic"))
    }

    @Test func identifyAlgebraPattern() {
        let engine = CalcEngine()
        #expect(engine.identifyPattern("solve x + 5 = 10").contains("Algebra"))
    }

    @Test func identifyTrigPattern() {
        let engine = CalcEngine()
        #expect(engine.identifyPattern("sin(30)").contains("Trigonometry"))
    }

    @Test func identifyExponentPattern() {
        let engine = CalcEngine()
        #expect(engine.identifyPattern("2^10").contains("Exponents"))
    }

    // MARK: - Goal-Seeking Convergence

    @Test func solveLinearEquation() {
        let engine = CalcEngine()
        // Find x where x + 5 = target
        // We're actually solving f(x) = x for target (simple identity)
        let result = engine.solveForGoal(expression: "x", target: 42.0)
        #expect(abs(result.current - 42.0) < 1e-6)
        #expect(result.converged)
    }

    // MARK: - Convergence Tracker

    @Test func convergenceTrackerRecordsSteps() {
        var tracker = ConvergenceTracker()

        tracker.record(iteration: 1, current: 10.0, goal: 42.0, phase: .evaluate)
        tracker.record(iteration: 2, current: 30.0, goal: 42.0, phase: .adapt)
        tracker.record(iteration: 3, current: 42.0, goal: 42.0, phase: .returnComplete)

        #expect(tracker.steps.count == 3)
        #expect(tracker.converged)
    }

    @Test func convergenceTrackerSummary() {
        var tracker = ConvergenceTracker()
        tracker.record(iteration: 1, current: 42.0, goal: 42.0, phase: .returnComplete)

        let summary = tracker.summary()
        #expect(summary.contains("1==1"))
    }

    @Test func convergenceTrackerNotConverged() {
        var tracker = ConvergenceTracker()
        tracker.record(iteration: 1, current: 10.0, goal: 42.0, phase: .evaluate)

        #expect(!tracker.converged)
        let summary = tracker.summary()
        #expect(summary.contains("Did not converge"))
    }

    @Test func convergenceTrackerReset() {
        var tracker = ConvergenceTracker()
        tracker.record(iteration: 1, current: 10.0, goal: 42.0, phase: .evaluate)
        tracker.reset()
        #expect(tracker.steps.isEmpty)
    }
}
