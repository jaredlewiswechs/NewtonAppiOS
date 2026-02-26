// Pattern01_Arithmetic.swift
// Newton
//
// Basic arithmetic operations: +, -, *, /

import Foundation

/// Pattern 01: Basic Arithmetic
/// Addition, subtraction, multiplication, division.
struct ArithmeticPattern: Sendable {

    func add(_ a: Double, _ b: Double) -> Double { a + b }
    func subtract(_ a: Double, _ b: Double) -> Double { a - b }
    func multiply(_ a: Double, _ b: Double) -> Double { a * b }

    func divide(_ a: Double, _ b: Double) -> Double? {
        guard b != 0 else { return nil }
        return a / b
    }

    func evaluate(op: String, a: Double, b: Double) -> Double? {
        switch op {
        case "+": return add(a, b)
        case "-": return subtract(a, b)
        case "*", "×": return multiply(a, b)
        case "/", "÷": return divide(a, b)
        default: return nil
        }
    }
}
