// Parser.swift
// Newton
//
// TinyTalk AST construction from tokens.

import Foundation

/// AST node types for TinyTalk.
indirect enum ASTNode: Sendable {
    case program([ASTNode])
    case letBinding(name: String, value: ASTNode)
    case stepChain(base: ASTNode, steps: [ASTNode])
    case functionCall(name: String, args: [ASTNode])
    case identifier(String)
    case numberLiteral(Double)
    case stringLiteral(String)
    case boolLiteral(Bool)
    case arrayLiteral([ASTNode])
    case binaryOp(op: String, left: ASTNode, right: ASTNode)
    case assignment(name: String, value: ASTNode)
    case goalDeclaration(goal: String, body: [ASTNode])
    case askQuery(query: String)
    case comment(String)
}

/// Parser errors.
enum ParseError: Error, Sendable {
    case unexpectedToken(String)
    case unexpectedEOF
    case expectedToken(String)
}

/// TinyTalk Parser — builds an AST from tokens.
struct TinyTalkParser {
    let tokens: [Token]
    private var current = 0

    init(tokens: [Token]) {
        self.tokens = tokens
    }

    /// Parse all tokens into a program AST.
    mutating func parse() throws -> ASTNode {
        var statements: [ASTNode] = []

        while !isAtEnd {
            skipNewlines()
            if isAtEnd { break }

            let statement = try parseStatement()
            statements.append(statement)
        }

        return .program(statements)
    }

    // MARK: - Statement Parsing

    private mutating func parseStatement() throws -> ASTNode {
        // Skip comments
        if case .comment(let text) = peek().type {
            advance()
            return .comment(text)
        }

        // Let binding
        if case .keyword("let") = peek().type {
            return try parseLetBinding()
        }

        // Goal declaration
        if case .keyword("goal") = peek().type {
            return try parseGoalDeclaration()
        }

        // Ask query
        if case .keyword("ask") = peek().type {
            return try parseAskQuery()
        }

        return try parseExpression()
    }

    private mutating func parseLetBinding() throws -> ASTNode {
        advance() // consume 'let'
        guard case .identifier(let name) = peek().type else {
            throw ParseError.expectedToken("identifier after 'let'")
        }
        advance()

        guard case .equals = peek().type else {
            throw ParseError.expectedToken("'=' after variable name")
        }
        advance()

        let value = try parseExpression()

        // Check for pipe chain
        skipNewlines()
        if case .pipe = peek().type {
            let chain = try parsePipeChain(base: value)
            return .letBinding(name: name, value: chain)
        }

        return .letBinding(name: name, value: value)
    }

    private mutating func parseGoalDeclaration() throws -> ASTNode {
        advance() // consume 'goal'
        guard case .colon = peek().type else {
            throw ParseError.expectedToken("':' after 'goal'")
        }
        advance()

        guard case .string(let goal) = peek().type else {
            throw ParseError.expectedToken("goal string")
        }
        advance()

        var body: [ASTNode] = []
        skipNewlines()
        while !isAtEnd {
            if case .keyword("done") = peek().type {
                advance()
                break
            }
            let stmt = try parseStatement()
            body.append(stmt)
            skipNewlines()
        }

        return .goalDeclaration(goal: goal, body: body)
    }

    private mutating func parseAskQuery() throws -> ASTNode {
        advance() // consume 'ask'
        guard case .colon = peek().type else {
            throw ParseError.expectedToken("':' after 'ask'")
        }
        advance()

        guard case .string(let query) = peek().type else {
            throw ParseError.expectedToken("query string")
        }
        advance()
        return .askQuery(query: query)
    }

    // MARK: - Expression Parsing

    private mutating func parseExpression() throws -> ASTNode {
        var left = try parsePrimary()

        // Binary operators
        while !isAtEnd {
            let op: String
            switch peek().type {
            case .plus: op = "+"
            case .minus: op = "-"
            case .star: op = "*"
            case .slash: op = "/"
            case .greaterThan: op = ">"
            case .lessThan: op = "<"
            case .equals: op = "="
            default: break
            }

            if case .plus = peek().type { } else if case .minus = peek().type { }
            else if case .star = peek().type { } else if case .slash = peek().type { }
            else if case .greaterThan = peek().type { } else if case .lessThan = peek().type { }
            else { break }

            let opToken = peek()
            let opStr: String
            switch opToken.type {
            case .plus: opStr = "+"
            case .minus: opStr = "-"
            case .star: opStr = "*"
            case .slash: opStr = "/"
            case .greaterThan: opStr = ">"
            case .lessThan: opStr = "<"
            default: break; opStr = "?"
            }

            advance()
            let right = try parsePrimary()
            left = .binaryOp(op: opStr, left: left, right: right)
        }

        // Pipe chain
        skipNewlines()
        if !isAtEnd, case .pipe = peek().type {
            return try parsePipeChain(base: left)
        }

        return left
    }

    private mutating func parsePrimary() throws -> ASTNode {
        let token = peek()

        switch token.type {
        case .number(let n):
            advance()
            return .numberLiteral(n)

        case .string(let s):
            advance()
            return .stringLiteral(s)

        case .keyword("true"):
            advance()
            return .boolLiteral(true)

        case .keyword("false"):
            advance()
            return .boolLiteral(false)

        case .identifier(let name):
            advance()
            // Check for function call
            if !isAtEnd, case .leftParen = peek().type {
                return try parseFunctionCall(name: name)
            }
            return .identifier(name)

        case .keyword(let kw):
            // Keywords that can be used as function names (load, etc.)
            advance()
            if !isAtEnd, case .leftParen = peek().type {
                return try parseFunctionCall(name: kw)
            }
            return .identifier(kw)

        case .leftBracket:
            return try parseArrayLiteral()

        case .leftParen:
            advance()
            let expr = try parseExpression()
            if !isAtEnd, case .rightParen = peek().type {
                advance()
            }
            return expr

        case .minus:
            advance()
            let expr = try parsePrimary()
            return .binaryOp(op: "-", left: .numberLiteral(0), right: expr)

        default:
            advance()
            return .identifier("_")
        }
    }

    private mutating func parseFunctionCall(name: String) throws -> ASTNode {
        advance() // consume '('
        var args: [ASTNode] = []

        while !isAtEnd {
            if case .rightParen = peek().type {
                advance()
                break
            }

            if !args.isEmpty {
                if case .comma = peek().type {
                    advance()
                }
            }

            // Handle named arguments: name = expr
            if case .identifier(let argName) = peek().type {
                let saved = current
                advance()
                if !isAtEnd, case .equals = peek().type {
                    advance()
                    let value = try parseExpression()
                    args.append(.assignment(name: argName, value: value))
                    continue
                }
                current = saved
            }

            let arg = try parseExpression()
            args.append(arg)
        }

        return .functionCall(name: name, args: args)
    }

    private mutating func parseArrayLiteral() throws -> ASTNode {
        advance() // consume '['
        var elements: [ASTNode] = []

        while !isAtEnd {
            if case .rightBracket = peek().type {
                advance()
                break
            }

            if !elements.isEmpty {
                if case .comma = peek().type {
                    advance()
                }
            }

            let element = try parseExpression()
            elements.append(element)
        }

        return .arrayLiteral(elements)
    }

    private mutating func parsePipeChain(base: ASTNode) throws -> ASTNode {
        var steps: [ASTNode] = []

        while !isAtEnd {
            skipNewlines()
            guard case .pipe = peek().type else { break }
            advance() // consume |>

            skipNewlines()
            let step = try parseExpression()
            steps.append(step)
        }

        return steps.isEmpty ? base : .stepChain(base: base, steps: steps)
    }

    // MARK: - Helpers

    private func peek() -> Token {
        guard current < tokens.count else {
            return Token(type: .eof, line: 0, column: 0)
        }
        return tokens[current]
    }

    @discardableResult
    private mutating func advance() -> Token {
        let token = peek()
        current += 1
        return token
    }

    private var isAtEnd: Bool {
        current >= tokens.count || tokens[current].type == .eof
    }

    private mutating func skipNewlines() {
        while !isAtEnd, case .newline = peek().type {
            advance()
        }
    }
}
