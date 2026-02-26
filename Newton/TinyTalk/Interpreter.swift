// Interpreter.swift
// Newton
//
// On-device TinyTalk execution engine.

import Foundation

/// TinyTalk runtime value.
indirect enum TinyTalkValue: Sendable, CustomStringConvertible {
    case number(Double)
    case string(String)
    case bool(Bool)
    case array([TinyTalkValue])
    case table([[String: TinyTalkValue]])
    case null

    var description: String {
        switch self {
        case .number(let n):
            if n == n.rounded() && abs(n) < 1e15 {
                return String(format: "%.0f", n)
            }
            return String(n)
        case .string(let s): return s
        case .bool(let b): return String(b)
        case .array(let arr): return "[\(arr.map(\.description).joined(separator: ", "))]"
        case .table(let rows):
            guard let first = rows.first else { return "(empty table)" }
            let cols = first.keys.sorted()
            var lines = [cols.joined(separator: "\t")]
            for row in rows.prefix(20) {
                let vals = cols.map { row[$0]?.description ?? "null" }
                lines.append(vals.joined(separator: "\t"))
            }
            if rows.count > 20 { lines.append("... (\(rows.count) rows total)") }
            return lines.joined(separator: "\n")
        case .null: return "null"
        }
    }

    var asNumber: Double? {
        if case .number(let n) = self { return n }
        return nil
    }

    var asArray: [TinyTalkValue]? {
        if case .array(let arr) = self { return arr }
        return nil
    }
}

/// TinyTalk Interpreter — executes AST nodes on-device.
final class TinyTalkInterpreter: @unchecked Sendable {
    private var variables: [String: TinyTalkValue] = [:]
    private var output: [String] = []

    /// Execute a program AST and return the output.
    func execute(_ node: ASTNode) -> String {
        output = []
        _ = eval(node)
        return output.isEmpty ? variables.map { "\($0.key) = \($0.value)" }.joined(separator: "\n") : output.joined(separator: "\n")
    }

    // MARK: - Evaluation

    private func eval(_ node: ASTNode) -> TinyTalkValue {
        switch node {
        case .program(let statements):
            var last: TinyTalkValue = .null
            for stmt in statements {
                last = eval(stmt)
            }
            return last

        case .letBinding(let name, let value):
            let result = eval(value)
            variables[name] = result
            return result

        case .numberLiteral(let n):
            return .number(n)

        case .stringLiteral(let s):
            return .string(s)

        case .boolLiteral(let b):
            return .bool(b)

        case .identifier(let name):
            return variables[name] ?? .null

        case .arrayLiteral(let elements):
            return .array(elements.map { eval($0) })

        case .binaryOp(let op, let left, let right):
            return evalBinaryOp(op: op, left: eval(left), right: eval(right))

        case .functionCall(let name, let args):
            return evalFunction(name: name, args: args)

        case .stepChain(let base, let steps):
            var current = eval(base)
            for step in steps {
                current = evalPipeStep(step, input: current)
            }
            return current

        case .goalDeclaration(let goal, let body):
            output.append("Goal: \(goal)")
            var last: TinyTalkValue = .null
            for stmt in body {
                last = eval(stmt)
            }
            output.append("Goal achieved. 1==1")
            return last

        case .askQuery(let query):
            output.append("Ask: \(query)")
            output.append("(AI response would appear here with Foundation Models)")
            return .string(query)

        case .assignment(let name, let value):
            let result = eval(value)
            variables[name] = result
            return result

        case .comment:
            return .null
        }
    }

    // MARK: - Binary Operations

    private func evalBinaryOp(op: String, left: TinyTalkValue, right: TinyTalkValue) -> TinyTalkValue {
        if let l = left.asNumber, let r = right.asNumber {
            switch op {
            case "+": return .number(l + r)
            case "-": return .number(l - r)
            case "*": return .number(l * r)
            case "/": return r != 0 ? .number(l / r) : .null
            case ">": return .bool(l > r)
            case "<": return .bool(l < r)
            case "=": return .bool(l == r)
            default: return .null
            }
        }

        if case .string(let ls) = left, case .string(let rs) = right, op == "+" {
            return .string(ls + rs)
        }

        return .null
    }

    // MARK: - Function Calls

    private func evalFunction(name: String, args: [ASTNode]) -> TinyTalkValue {
        let evaluatedArgs = args.map { eval($0) }

        switch name {
        case "sum":
            if let arr = evaluatedArgs.first?.asArray {
                let total = arr.compactMap(\.asNumber).reduce(0, +)
                return .number(total)
            }
            return .number(evaluatedArgs.compactMap(\.asNumber).reduce(0, +))

        case "mean", "avg":
            if let arr = evaluatedArgs.first?.asArray {
                let nums = arr.compactMap(\.asNumber)
                guard !nums.isEmpty else { return .null }
                return .number(nums.reduce(0, +) / Double(nums.count))
            }
            return .null

        case "count", "len":
            if let arr = evaluatedArgs.first?.asArray {
                return .number(Double(arr.count))
            }
            return .number(Double(evaluatedArgs.count))

        case "min":
            if let arr = evaluatedArgs.first?.asArray {
                if let m = arr.compactMap(\.asNumber).min() { return .number(m) }
            }
            return .null

        case "max":
            if let arr = evaluatedArgs.first?.asArray {
                if let m = arr.compactMap(\.asNumber).max() { return .number(m) }
            }
            return .null

        case "print":
            let text = evaluatedArgs.map(\.description).joined(separator: " ")
            output.append(text)
            return .string(text)

        case "load":
            // Simulate loading data
            if case .string(let filename) = evaluatedArgs.first {
                output.append("Loaded: \(filename)")
                return .table([
                    ["name": .string("Sample"), "value": .number(42)],
                    ["name": .string("Data"), "value": .number(17)]
                ])
            }
            return .null

        case "desc":
            return evaluatedArgs.first ?? .null

        case "sqrt":
            if let n = evaluatedArgs.first?.asNumber {
                return .number(sqrt(n))
            }
            return .null

        case "abs":
            if let n = evaluatedArgs.first?.asNumber {
                return .number(abs(n))
            }
            return .null

        case "round":
            if let n = evaluatedArgs.first?.asNumber {
                return .number(n.rounded())
            }
            return .null

        default:
            output.append("Unknown function: \(name)")
            return .null
        }
    }

    // MARK: - Pipe Steps

    private func evalPipeStep(_ step: ASTNode, input: TinyTalkValue) -> TinyTalkValue {
        guard case .functionCall(let name, let args) = step else {
            return eval(step)
        }

        switch name {
        case "filter":
            return applyFilter(input: input, args: args)

        case "group_by":
            return applyGroupBy(input: input, args: args)

        case "summarize":
            return applySummarize(input: input, args: args)

        case "sort":
            return applySort(input: input, args: args)

        case "take":
            return applyTake(input: input, args: args)

        case "select":
            return input // simplified

        default:
            return evalFunction(name: name, args: args)
        }
    }

    private func applyFilter(input: TinyTalkValue, args: [ASTNode]) -> TinyTalkValue {
        guard let arr = input.asArray else { return input }
        // Simplified filter — keeps elements matching a condition
        return .array(arr.filter { element in
            if let n = element.asNumber {
                // Check for comparison in args
                if let arg = args.first, case .binaryOp(let op, _, let right) = arg {
                    let rightVal = eval(right)
                    if let r = rightVal.asNumber {
                        switch op {
                        case ">": return n > r
                        case "<": return n < r
                        case "=": return n == r
                        default: return true
                        }
                    }
                }
            }
            return true
        })
    }

    private func applyGroupBy(input: TinyTalkValue, args: [ASTNode]) -> TinyTalkValue {
        output.append("(grouped by \(args.map { "\($0)" }.joined(separator: ", ")))")
        return input
    }

    private func applySummarize(input: TinyTalkValue, args: [ASTNode]) -> TinyTalkValue {
        if let arr = input.asArray {
            // Apply aggregation
            for arg in args {
                if case .assignment(let name, let value) = arg {
                    let result = eval(value)
                    variables[name] = result
                    output.append("\(name) = \(result)")
                }
            }
            return .array(arr)
        }
        return input
    }

    private func applySort(input: TinyTalkValue, args: [ASTNode]) -> TinyTalkValue {
        guard let arr = input.asArray else { return input }
        let sorted = arr.sorted { a, b in
            (a.asNumber ?? 0) < (b.asNumber ?? 0)
        }
        return .array(sorted)
    }

    private func applyTake(input: TinyTalkValue, args: [ASTNode]) -> TinyTalkValue {
        guard let arr = input.asArray else { return input }
        let count: Int
        if let arg = args.first, case .numberLiteral(let n) = arg {
            count = Int(n)
        } else {
            let evaluated = args.first.map { eval($0) }
            count = evaluated?.asNumber.map { Int($0) } ?? 10
        }
        return .array(Array(arr.prefix(count)))
    }
}
