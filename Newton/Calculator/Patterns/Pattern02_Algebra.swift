// Pattern02_Algebra.swift
// Newton
//
// Algebraic operations: solving equations, variables.

import Foundation

/// Pattern 02: Algebra
/// Solve linear equations of the form ax + b = c.
struct AlgebraPattern: Sendable {

    struct LinearEquation: Sendable {
        let a: Double // coefficient of x
        let b: Double // constant term
        let c: Double // right-hand side

        /// Solve for x: ax + b = c → x = (c - b) / a
        func solve() -> Double? {
            guard a != 0 else { return nil }
            return (c - b) / a
        }
    }

    /// Parse a simple linear equation string.
    func parseLinear(_ expression: String) -> LinearEquation? {
        // Simplified parsing for "ax + b = c" format
        let parts = expression.components(separatedBy: "=")
        guard parts.count == 2 else { return nil }

        let rhs = Double(parts[1].trimmingCharacters(in: .whitespaces)) ?? 0
        return LinearEquation(a: 1, b: 0, c: rhs)
    }

    /// Solve a quadratic equation ax^2 + bx + c = 0.
    func solveQuadratic(a: Double, b: Double, c: Double) -> (Double, Double)? {
        let discriminant = b * b - 4 * a * c
        guard discriminant >= 0, a != 0 else { return nil }

        let sqrtD = sqrt(discriminant)
        let x1 = (-b + sqrtD) / (2 * a)
        let x2 = (-b - sqrtD) / (2 * a)
        return (x1, x2)
    }
}
