// IntentParser.swift
// Newton
//
// Natural language → structured intent parsing.

import Foundation

/// Parses natural language input into structured intent components.
struct IntentParser: Sendable {

    /// Parsed components from a natural language query.
    struct ParsedComponents: Sendable {
        let action: String
        let subject: String?
        let modifiers: [String]
        let topic: String?
    }

    /// Parse a query into its components.
    func parse(_ query: String) -> ParsedComponents {
        let tokens = tokenize(query)
        let action = extractAction(from: tokens)
        let subject = extractSubject(from: tokens)
        let modifiers = extractModifiers(from: tokens)
        let topic = extractTopic(from: tokens)

        return ParsedComponents(
            action: action,
            subject: subject,
            modifiers: modifiers,
            topic: topic
        )
    }

    // MARK: - Private

    private func tokenize(_ query: String) -> [String] {
        query.lowercased()
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
    }

    private func extractAction(from tokens: [String]) -> String {
        let actions = ["study", "review", "create", "add", "delete", "edit",
                       "search", "find", "ask", "explain", "run", "calculate",
                       "write", "think", "connect", "show", "list"]
        return tokens.first { actions.contains($0) } ?? "query"
    }

    private func extractSubject(from tokens: [String]) -> String? {
        let subjects = ["card", "cards", "topic", "topics", "flashcard", "flashcards",
                        "note", "notes", "entry", "code", "graph", "journal"]
        return tokens.first { subjects.contains($0) }
    }

    private func extractModifiers(from tokens: [String]) -> [String] {
        let modifiers = ["all", "new", "recent", "weak", "strong", "random",
                         "today", "difficult", "easy", "overdue"]
        return tokens.filter { modifiers.contains($0) }
    }

    private func extractTopic(from tokens: [String]) -> String? {
        // Look for "about X" or "on X" patterns
        for (i, token) in tokens.enumerated() {
            if (token == "about" || token == "on") && i + 1 < tokens.count {
                return tokens[(i + 1)...].joined(separator: " ")
            }
        }
        return nil
    }
}
