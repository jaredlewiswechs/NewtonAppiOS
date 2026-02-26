// SQLTranspiler.swift
// Newton
//
// TinyTalk → SQL transpilation.

import Foundation

/// Transpiles TinyTalk AST to SQL queries.
struct SQLTranspiler: Sendable {

    /// Transpile a full AST to SQL.
    func transpile(_ node: ASTNode) -> String {
        var lines: [String] = []
        transpileNode(node, into: &lines)
        return lines.joined(separator: "\n")
    }

    // MARK: - Private

    private func transpileNode(_ node: ASTNode, into lines: inout [String]) {
        switch node {
        case .program(let statements):
            for stmt in statements {
                transpileNode(stmt, into: &lines)
            }

        case .letBinding(let name, let value):
            if case .stepChain(let base, let steps) = value {
                let sql = transpileStepChain(base: base, steps: steps, alias: name)
                lines.append(sql + ";")
            } else {
                lines.append("-- \(name) = \(transpileExpression(value))")
            }

        case .stepChain(let base, let steps):
            let sql = transpileStepChain(base: base, steps: steps, alias: "result")
            lines.append(sql + ";")

        case .comment(let text):
            lines.append("-- \(text)")

        case .goalDeclaration(let goal, let body):
            lines.append("-- Goal: \(goal)")
            for stmt in body {
                transpileNode(stmt, into: &lines)
            }

        default:
            lines.append("-- \(transpileExpression(node))")
        }
    }

    private func transpileStepChain(base: ASTNode, steps: [ASTNode], alias: String) -> String {
        var tableName = transpileExpression(base)
        var selectCols = "*"
        var whereClause: String?
        var groupByClause: String?
        var havingClause: String?
        var orderByClause: String?
        var limitClause: String?
        var aggregations: [String] = []

        // Remove .csv extension from table name
        if case .functionCall("load", let args) = base,
           case .stringLiteral(let filename) = args.first {
            tableName = filename.replacingOccurrences(of: ".csv", with: "")
        }

        for step in steps {
            guard case .functionCall(let name, let args) = step else { continue }

            switch name {
            case "filter":
                let condition = args.map { transpileExpression($0) }.joined(separator: " AND ")
                whereClause = condition

            case "group_by":
                let cols = args.map { transpileExpression($0) }.joined(separator: ", ")
                groupByClause = cols

            case "summarize":
                for arg in args {
                    if case .assignment(let name, let value) = arg {
                        let sqlAgg = transpileSQLAggregation(value)
                        aggregations.append("\(sqlAgg) AS \(name)")
                    }
                }

            case "sort":
                let cols = args.map { transpileSortExpression($0) }.joined(separator: ", ")
                orderByClause = cols

            case "take":
                if let arg = args.first {
                    limitClause = transpileExpression(arg)
                }

            case "select":
                selectCols = args.map { transpileExpression($0) }.joined(separator: ", ")

            default:
                break
            }
        }

        // Build SELECT clause
        if !aggregations.isEmpty {
            if let groupBy = groupByClause {
                selectCols = "\(groupBy), \(aggregations.joined(separator: ", "))"
            } else {
                selectCols = aggregations.joined(separator: ", ")
            }
        }

        // Assemble SQL
        var sql = "SELECT \(selectCols)\nFROM \(tableName)"

        if let where_ = whereClause {
            sql += "\nWHERE \(where_)"
        }
        if let groupBy = groupByClause {
            sql += "\nGROUP BY \(groupBy)"
        }
        if let having = havingClause {
            sql += "\nHAVING \(having)"
        }
        if let orderBy = orderByClause {
            sql += "\nORDER BY \(orderBy)"
        }
        if let limit = limitClause {
            sql += "\nLIMIT \(limit)"
        }

        return sql
    }

    private func transpileExpression(_ node: ASTNode) -> String {
        switch node {
        case .numberLiteral(let n):
            if n == n.rounded() { return String(format: "%.0f", n) }
            return String(n)
        case .stringLiteral(let s):
            return "'\(s)'"
        case .boolLiteral(let b):
            return b ? "TRUE" : "FALSE"
        case .identifier(let name):
            return name
        case .binaryOp(let op, let left, let right):
            return "\(transpileExpression(left)) \(op) \(transpileExpression(right))"
        case .functionCall(let name, let args):
            let sqlArgs = args.map { transpileExpression($0) }.joined(separator: ", ")
            return "\(name.uppercased())(\(sqlArgs))"
        default:
            return "?"
        }
    }

    private func transpileSQLAggregation(_ node: ASTNode) -> String {
        guard case .functionCall(let name, let args) = node else {
            return transpileExpression(node)
        }

        let sqlArgs = args.map { transpileExpression($0) }.joined(separator: ", ")

        switch name {
        case "mean", "avg": return "AVG(\(sqlArgs))"
        case "sum": return "SUM(\(sqlArgs))"
        case "count": return "COUNT(\(sqlArgs))"
        case "min": return "MIN(\(sqlArgs))"
        case "max": return "MAX(\(sqlArgs))"
        default: return "\(name.uppercased())(\(sqlArgs))"
        }
    }

    private func transpileSortExpression(_ node: ASTNode) -> String {
        if case .functionCall("desc", let args) = node,
           let arg = args.first {
            return "\(transpileExpression(arg)) DESC"
        }
        return "\(transpileExpression(node)) ASC"
    }
}
