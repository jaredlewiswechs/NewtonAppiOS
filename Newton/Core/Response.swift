// Response.swift
// Newton
//
// Every Intent resolves to a Response.

import Foundation

/// Convergence result from the 1==1 engine.
struct ConvergenceResult: Codable, Sendable, CustomStringConvertible {
    let current: Double
    let goal: Double
    let distance: Double
    let converged: Bool
    let iterations: Int
    let pattern: String

    init(current: Double, goal: Double, iterations: Int, pattern: String) {
        self.current = current
        self.goal = goal
        self.distance = abs(current - goal)
        self.converged = abs(current - goal) < 1e-10
        self.iterations = iterations
        self.pattern = pattern
    }

    var description: String {
        if converged {
            return "\(pattern): \(current) → \(goal) (converged in \(iterations) steps)"
        } else {
            return "\(pattern): \(current) (distance: \(String(format: "%.6f", distance)))"
        }
    }
}

/// Every Intent resolves to a Response.
struct NewtonResponse: Codable, Sendable {
    let text: String
    let phase: Phase
    let ledgerDiff: LedgerEntry?
    let convergence: ConvergenceResult?

    init(
        text: String,
        phase: Phase,
        ledgerDiff: LedgerEntry? = nil,
        convergence: ConvergenceResult? = nil
    ) {
        self.text = text
        self.phase = phase
        self.ledgerDiff = ledgerDiff
        self.convergence = convergence
    }

    static func unavailable(reason: String) -> NewtonResponse {
        NewtonResponse(text: reason, phase: .ready, ledgerDiff: nil, convergence: nil)
    }
}
