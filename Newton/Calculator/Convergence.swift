// Convergence.swift
// Newton
//
// Goal-seeking convergence logic. The visible proof that Newton works.

import Foundation

/// Tracks convergence progress for display in the UI.
struct ConvergenceTracker: Sendable {

    /// A single step in the convergence process.
    struct Step: Identifiable, Sendable {
        let id: UUID
        let iteration: Int
        let current: Double
        let goal: Double
        let distance: Double
        let phase: Phase

        init(iteration: Int, current: Double, goal: Double, phase: Phase) {
            self.id = UUID()
            self.iteration = iteration
            self.current = current
            self.goal = goal
            self.distance = abs(current - goal)
            self.phase = phase
        }
    }

    /// All steps recorded during convergence.
    private(set) var steps: [Step] = []

    /// Whether convergence was achieved.
    var converged: Bool {
        guard let last = steps.last else { return false }
        return last.distance < 1e-10
    }

    /// Record a convergence step.
    mutating func record(iteration: Int, current: Double, goal: Double, phase: Phase) {
        let step = Step(iteration: iteration, current: current, goal: goal, phase: phase)
        steps.append(step)
    }

    /// Reset the tracker.
    mutating func reset() {
        steps.removeAll()
    }

    /// Get a summary string of the convergence process.
    func summary() -> String {
        guard let first = steps.first, let last = steps.last else {
            return "No convergence data"
        }

        if converged {
            return "Converged in \(steps.count) steps: \(first.current) → \(last.current) = \(last.goal) (1==1)"
        } else {
            return "Did not converge after \(steps.count) steps. Distance: \(String(format: "%.6f", last.distance))"
        }
    }
}
