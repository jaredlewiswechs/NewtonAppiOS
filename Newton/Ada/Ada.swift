// Ada.swift
// Newton
//
// Intent-to-transform compiler. Receives natural language or TinyTalk input,
// parses it into a structured intent, and routes to the appropriate system.
// Ada does not execute — she translates.

import Foundation

/// The route destination for a parsed intent.
enum IntentRoute: Sendable {
    case study
    case code
    case think
    case calculator
    case ai
}

/// Ada — the intent-to-transform compiler.
/// Receives input, parses it, and routes to the correct subsystem.
struct Ada: Sendable {

    /// Resolve an intent to a route destination.
    func resolve(intent: NewtonIntent) -> IntentRoute {
        // Route based on explicit source first
        switch intent.source {
        case .study:
            return .study
        case .code:
            return .code
        case .think:
            return .think
        case .calculator:
            return .calculator
        case .system:
            return classifyQuery(intent.query)
        }
    }

    /// Parse a raw user query into a structured NewtonIntent.
    func parse(
        query: String,
        source: IntentSource = .system
    ) -> NewtonIntent {
        let goal = extractGoal(from: query)

        return NewtonIntent(
            goal: goal,
            source: source,
            query: query
        )
    }

    // MARK: - Private

    /// Classify a query to determine which subsystem should handle it.
    private func classifyQuery(_ query: String) -> IntentRoute {
        let lowered = query.lowercased()

        // Calculator patterns
        let calcPatterns = ["calculate", "compute", "solve", "what is", "evaluate", "=", "+", "-", "*", "/", "^"]
        if calcPatterns.contains(where: { lowered.contains($0) }) {
            return .calculator
        }

        // Code patterns
        let codePatterns = ["run", "code", "tinytalk", "program", "script", "let ", "goal:", "|>"]
        if codePatterns.contains(where: { lowered.contains($0) }) {
            return .code
        }

        // Study patterns
        let studyPatterns = ["study", "review", "flashcard", "card", "quiz", "test", "mastery", "learn"]
        if studyPatterns.contains(where: { lowered.contains($0) }) {
            return .study
        }

        // Think/journal patterns
        let thinkPatterns = ["think", "journal", "note", "reflect", "connect", "idea", "wonder"]
        if thinkPatterns.contains(where: { lowered.contains($0) }) {
            return .think
        }

        // Default to AI for open-ended queries
        return .ai
    }

    /// Extract a goal statement from a raw query.
    private func extractGoal(from query: String) -> String {
        // If query starts with common intent phrases, extract the goal
        let prefixes = ["I want to ", "I need to ", "Help me ", "Can you ", "Please "]
        for prefix in prefixes {
            if query.lowercased().hasPrefix(prefix.lowercased()) {
                return String(query.dropFirst(prefix.count))
            }
        }
        return query
    }
}
