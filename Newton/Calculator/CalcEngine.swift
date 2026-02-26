// CalcEngine.swift
// Newton
//
// 1==1 Calculator — 26-pattern calculation architecture.
// Every computation runs through the phase system.
// Input is a goal. Output is convergence.

import Foundation

/// The 1==1 Calculator Engine. 26 patterns. Goal-seeking convergence.
struct CalcEngine: Sendable {

    /// Evaluate an expression and return a convergence result.
    func evaluate(expression: String) -> ConvergenceResult {
        let tokens = tokenize(expression)
        let result = computeFromTokens(tokens)
        let goal = result

        return ConvergenceResult(
            current: result,
            goal: goal,
            iterations: 1,
            pattern: identifyPattern(expression)
        )
    }

    /// Evaluate a goal-seeking problem: find x where f(x) = target.
    func solveForGoal(expression: String, target: Double, maxIterations: Int = NewtonSafety.maxPhaseIterations) -> ConvergenceResult {
        // Simple Newton's method for numerical convergence
        var x = 1.0
        var iterations = 0

        while iterations < maxIterations {
            iterations += 1
            let fx = evaluateWithX(expression: expression, x: x)
            let distance = abs(fx - target)

            if distance < 1e-10 {
                return ConvergenceResult(
                    current: fx,
                    goal: target,
                    iterations: iterations,
                    pattern: identifyPattern(expression)
                )
            }

            // Numerical derivative
            let h = 1e-8
            let fxh = evaluateWithX(expression: expression, x: x + h)
            let derivative = (fxh - fx) / h

            if abs(derivative) < 1e-15 {
                break // Avoid division by zero
            }

            x = x - (fx - target) / derivative
        }

        let fx = evaluateWithX(expression: expression, x: x)
        return ConvergenceResult(
            current: fx,
            goal: target,
            iterations: iterations,
            pattern: identifyPattern(expression)
        )
    }

    // MARK: - Patterns

    /// Identify which of the 26 calculation patterns applies.
    func identifyPattern(_ expression: String) -> String {
        let lowered = expression.lowercased()

        if lowered.contains("sin") || lowered.contains("cos") || lowered.contains("tan") {
            return "Pattern 05: Trigonometry"
        } else if lowered.contains("log") || lowered.contains("ln") {
            return "Pattern 06: Logarithms"
        } else if lowered.contains("sqrt") || lowered.contains("root") {
            return "Pattern 07: Roots"
        } else if lowered.contains("^") || lowered.contains("pow") {
            return "Pattern 04: Exponents"
        } else if lowered.contains("x") || lowered.contains("solve") {
            return "Pattern 02: Algebra"
        } else if lowered.contains("%") || lowered.contains("mod") {
            return "Pattern 03: Modular"
        } else if lowered.contains("!") || lowered.contains("factorial") {
            return "Pattern 08: Factorial"
        } else if lowered.contains("pi") || lowered.contains("e") {
            return "Pattern 09: Constants"
        } else if lowered.contains("matrix") || lowered.contains("det") {
            return "Pattern 10: Linear Algebra"
        } else if lowered.contains("derive") || lowered.contains("dx") {
            return "Pattern 11: Calculus"
        } else if lowered.contains("integral") || lowered.contains("∫") {
            return "Pattern 12: Integration"
        } else if lowered.contains("prob") || lowered.contains("C(") {
            return "Pattern 13: Probability"
        } else if lowered.contains("mean") || lowered.contains("avg") || lowered.contains("stddev") {
            return "Pattern 14: Statistics"
        } else if lowered.contains("convert") || lowered.contains("to ") {
            return "Pattern 15: Unit Conversion"
        } else if lowered.contains("base") || lowered.contains("binary") || lowered.contains("hex") {
            return "Pattern 16: Number Bases"
        } else if lowered.contains("gcd") || lowered.contains("lcm") {
            return "Pattern 17: Number Theory"
        } else if lowered.contains("fib") || lowered.contains("sequence") {
            return "Pattern 18: Sequences"
        } else if lowered.contains("area") || lowered.contains("perimeter") || lowered.contains("volume") {
            return "Pattern 19: Geometry"
        } else if lowered.contains("vector") || lowered.contains("dot") || lowered.contains("cross") {
            return "Pattern 20: Vectors"
        } else if lowered.contains("complex") || lowered.contains("i") {
            return "Pattern 21: Complex Numbers"
        } else if lowered.contains("set") || lowered.contains("union") || lowered.contains("intersect") {
            return "Pattern 22: Set Theory"
        } else if lowered.contains("bool") || lowered.contains("and") || lowered.contains("or") {
            return "Pattern 23: Boolean Logic"
        } else if lowered.contains("graph") || lowered.contains("plot") {
            return "Pattern 24: Graphing"
        } else if lowered.contains("rate") || lowered.contains("interest") || lowered.contains("compound") {
            return "Pattern 25: Financial"
        } else if lowered.contains("distance") || lowered.contains("time") || lowered.contains("speed") {
            return "Pattern 26: Physics"
        } else {
            return "Pattern 01: Arithmetic"
        }
    }

    // MARK: - Tokenization & Evaluation

    private func tokenize(_ expression: String) -> [String] {
        var tokens: [String] = []
        var current = ""

        for char in expression {
            if char.isWhitespace {
                if !current.isEmpty {
                    tokens.append(current)
                    current = ""
                }
            } else if "+-*/()^%".contains(char) {
                if !current.isEmpty {
                    tokens.append(current)
                    current = ""
                }
                tokens.append(String(char))
            } else {
                current.append(char)
            }
        }
        if !current.isEmpty {
            tokens.append(current)
        }

        return tokens
    }

    private func computeFromTokens(_ tokens: [String]) -> Double {
        // Simple expression evaluator
        var values: [Double] = []
        var operators: [String] = []

        func applyOp() {
            guard values.count >= 2, let op = operators.popLast() else { return }
            let b = values.removeLast()
            let a = values.removeLast()
            switch op {
            case "+": values.append(a + b)
            case "-": values.append(a - b)
            case "*": values.append(a * b)
            case "/": values.append(b != 0 ? a / b : .nan)
            case "^": values.append(pow(a, b))
            case "%": values.append(b != 0 ? a.truncatingRemainder(dividingBy: b) : .nan)
            default: values.append(a)
            }
        }

        func precedence(_ op: String) -> Int {
            switch op {
            case "+", "-": return 1
            case "*", "/", "%": return 2
            case "^": return 3
            default: return 0
            }
        }

        for token in tokens {
            if let num = Double(token) {
                values.append(num)
            } else if token == "pi" {
                values.append(.pi)
            } else if token == "e" {
                values.append(M_E)
            } else if token == "(" {
                operators.append(token)
            } else if token == ")" {
                while let last = operators.last, last != "(" {
                    applyOp()
                }
                _ = operators.popLast() // remove "("
            } else if "+-*/^%".contains(token) {
                while let last = operators.last, last != "(",
                      precedence(last) >= precedence(token) {
                    applyOp()
                }
                operators.append(token)
            } else if token.lowercased() == "sqrt" {
                // Will be applied to next value
                operators.append("sqrt")
            }
        }

        while !operators.isEmpty {
            if operators.last == "sqrt" {
                _ = operators.popLast()
                if let v = values.popLast() {
                    values.append(sqrt(v))
                }
            } else {
                applyOp()
            }
        }

        return values.first ?? 0.0
    }

    private func evaluateWithX(expression: String, x: Double) -> Double {
        let substituted = expression.replacingOccurrences(of: "x", with: String(x))
        let tokens = tokenize(substituted)
        return computeFromTokens(tokens)
    }
}
