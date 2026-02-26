// PythonTranspiler.swift
// Newton
//
// TinyTalk → Python transpilation.

import Foundation

/// Transpiles TinyTalk AST to Python code.
struct PythonTranspiler: Sendable {

    /// Transpile a full AST to Python.
    func transpile(_ node: ASTNode) -> String {
        var lines: [String] = ["import pandas as pd", ""]
        transpileNode(node, into: &lines, indent: 0)
        return lines.joined(separator: "\n")
    }

    // MARK: - Private

    private func transpileNode(_ node: ASTNode, into lines: inout [String], indent: Int) {
        let prefix = String(repeating: "    ", count: indent)

        switch node {
        case .program(let statements):
            for stmt in statements {
                transpileNode(stmt, into: &lines, indent: indent)
            }

        case .letBinding(let name, let value):
            let rhs = transpileExpression(value)
            lines.append("\(prefix)\(name) = \(rhs)")

        case .stepChain(let base, let steps):
            var current = transpileExpression(base)
            for step in steps {
                current = transpilePipeStep(step, input: current)
            }
            lines.append("\(prefix)\(current)")

        case .goalDeclaration(let goal, let body):
            lines.append("\(prefix)# Goal: \(goal)")
            for stmt in body {
                transpileNode(stmt, into: &lines, indent: indent)
            }
            lines.append("\(prefix)# Goal achieved (1==1)")

        case .askQuery(let query):
            lines.append("\(prefix)# Ask: \(query)")
            lines.append("\(prefix)# (AI-assisted query)")

        case .comment(let text):
            lines.append("\(prefix)# \(text)")

        default:
            lines.append("\(prefix)\(transpileExpression(node))")
        }
    }

    private func transpileExpression(_ node: ASTNode) -> String {
        switch node {
        case .numberLiteral(let n):
            if n == n.rounded() { return String(format: "%.0f", n) }
            return String(n)

        case .stringLiteral(let s):
            return "\"\(s)\""

        case .boolLiteral(let b):
            return b ? "True" : "False"

        case .identifier(let name):
            return name

        case .arrayLiteral(let elements):
            return "[\(elements.map { transpileExpression($0) }.joined(separator: ", "))]"

        case .binaryOp(let op, let left, let right):
            let l = transpileExpression(left)
            let r = transpileExpression(right)
            let pyOp = op == "=" ? "==" : op
            return "\(l) \(pyOp) \(r)"

        case .functionCall(let name, let args):
            return transpileFunctionCall(name: name, args: args)

        case .stepChain(let base, let steps):
            var current = transpileExpression(base)
            for step in steps {
                current = transpilePipeStep(step, input: current)
            }
            return current

        case .assignment(let name, let value):
            return "\(name)=\(transpileExpression(value))"

        default:
            return "# ..."
        }
    }

    private func transpileFunctionCall(name: String, args: [ASTNode]) -> String {
        let pyArgs = args.map { transpileExpression($0) }.joined(separator: ", ")

        switch name {
        case "load": return "pd.read_csv(\(pyArgs))"
        case "sum": return "sum(\(pyArgs))"
        case "mean", "avg": return "statistics.mean(\(pyArgs))"
        case "count", "len": return "len(\(pyArgs))"
        case "min": return "min(\(pyArgs))"
        case "max": return "max(\(pyArgs))"
        case "sqrt": return "math.sqrt(\(pyArgs))"
        case "abs": return "abs(\(pyArgs))"
        case "round": return "round(\(pyArgs))"
        case "print": return "print(\(pyArgs))"
        case "desc": return "ascending=False"
        default: return "\(name)(\(pyArgs))"
        }
    }

    private func transpilePipeStep(_ step: ASTNode, input: String) -> String {
        guard case .functionCall(let name, let args) = step else {
            return "\(input).\(transpileExpression(step))"
        }

        let pyArgs = args.map { transpileExpression($0) }

        switch name {
        case "filter":
            let condition = pyArgs.first ?? "True"
            return "\(input)[\(input)\(condition)]"

        case "group_by":
            let cols = pyArgs.joined(separator: ", ")
            return "\(input).groupby([\(cols)])"

        case "summarize":
            let aggs = pyArgs.joined(separator: ", ")
            return "\(input).agg(\(aggs)).reset_index()"

        case "sort":
            let cols = pyArgs.joined(separator: ", ")
            return "\(input).sort_values(\(cols))"

        case "take":
            let n = pyArgs.first ?? "10"
            return "\(input).head(\(n))"

        case "select":
            let cols = pyArgs.joined(separator: ", ")
            return "\(input)[[\(cols)]]"

        default:
            return "\(input).\(name)(\(pyArgs.joined(separator: ", ")))"
        }
    }
}
