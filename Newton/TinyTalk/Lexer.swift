// Lexer.swift
// Newton
//
// TinyTalk tokenizer. Converts source code into tokens.

import Foundation

/// Token types for TinyTalk.
enum TokenType: Sendable, Equatable {
    case keyword(String)     // let, goal, ask, solve, verify, done
    case identifier(String)  // variable names
    case number(Double)      // numeric literals
    case string(String)      // string literals
    case pipe                // |>
    case equals              // =
    case leftParen           // (
    case rightParen          // )
    case leftBracket         // [
    case rightBracket        // ]
    case comma               // ,
    case dot                 // .
    case colon               // :
    case greaterThan         // >
    case lessThan            // <
    case plus                // +
    case minus               // -
    case star                // *
    case slash               // /
    case newline
    case comment(String)     // // comment
    case eof
}

/// A single token with position info.
struct Token: Sendable {
    let type: TokenType
    let line: Int
    let column: Int
}

/// TinyTalk Lexer — tokenizes source code.
struct TinyTalkLexer: Sendable {
    let source: String
    private var tokens: [Token] = []

    init(source: String) {
        self.source = source
    }

    /// Tokenize the source into a list of tokens.
    mutating func tokenize() -> [Token] {
        tokens = []
        let chars = Array(source)
        var i = 0
        var line = 1
        var col = 1

        while i < chars.count {
            let char = chars[i]

            // Skip whitespace (not newlines)
            if char == " " || char == "\t" || char == "\r" {
                i += 1
                col += 1
                continue
            }

            // Newlines
            if char == "\n" {
                tokens.append(Token(type: .newline, line: line, column: col))
                line += 1
                col = 1
                i += 1
                continue
            }

            // Comments
            if char == "/" && i + 1 < chars.count && chars[i + 1] == "/" {
                var comment = ""
                i += 2
                while i < chars.count && chars[i] != "\n" {
                    comment.append(chars[i])
                    i += 1
                }
                tokens.append(Token(type: .comment(comment.trimmingCharacters(in: .whitespaces)), line: line, column: col))
                continue
            }

            // Pipe operator |>
            if char == "|" && i + 1 < chars.count && chars[i + 1] == ">" {
                tokens.append(Token(type: .pipe, line: line, column: col))
                i += 2
                col += 2
                continue
            }

            // String literals
            if char == "\"" {
                var str = ""
                i += 1
                col += 1
                while i < chars.count && chars[i] != "\"" {
                    str.append(chars[i])
                    i += 1
                    col += 1
                }
                i += 1 // closing quote
                col += 1
                tokens.append(Token(type: .string(str), line: line, column: col))
                continue
            }

            // Numbers
            if char.isNumber || (char == "." && i + 1 < chars.count && chars[i + 1].isNumber) {
                var numStr = ""
                while i < chars.count && (chars[i].isNumber || chars[i] == ".") {
                    numStr.append(chars[i])
                    i += 1
                    col += 1
                }
                if let num = Double(numStr) {
                    tokens.append(Token(type: .number(num), line: line, column: col))
                }
                continue
            }

            // Identifiers and keywords
            if char.isLetter || char == "_" {
                var ident = ""
                while i < chars.count && (chars[i].isLetter || chars[i].isNumber || chars[i] == "_") {
                    ident.append(chars[i])
                    i += 1
                    col += 1
                }

                let keywords = ["let", "goal", "ask", "solve", "verify", "done", "with", "load", "true", "false"]
                if keywords.contains(ident) {
                    tokens.append(Token(type: .keyword(ident), line: line, column: col))
                } else {
                    tokens.append(Token(type: .identifier(ident), line: line, column: col))
                }
                continue
            }

            // Single character tokens
            let tokenType: TokenType
            switch char {
            case "=": tokenType = .equals
            case "(": tokenType = .leftParen
            case ")": tokenType = .rightParen
            case "[": tokenType = .leftBracket
            case "]": tokenType = .rightBracket
            case ",": tokenType = .comma
            case ".": tokenType = .dot
            case ":": tokenType = .colon
            case ">": tokenType = .greaterThan
            case "<": tokenType = .lessThan
            case "+": tokenType = .plus
            case "-": tokenType = .minus
            case "*": tokenType = .star
            case "/": tokenType = .slash
            default:
                i += 1
                col += 1
                continue
            }

            tokens.append(Token(type: tokenType, line: line, column: col))
            i += 1
            col += 1
        }

        tokens.append(Token(type: .eof, line: line, column: col))
        return tokens
    }
}
