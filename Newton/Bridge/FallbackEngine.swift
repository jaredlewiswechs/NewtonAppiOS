// FallbackEngine.swift
// Newton
//
// Non-AI fallback behaviors. Newton MUST work without Foundation Models.
// The AI is an enhancement, not a dependency.

import Foundation

/// Provides fallback responses when Foundation Models are unavailable.
struct FallbackEngine: Sendable {

    /// Process an intent without AI.
    func process(intent: NewtonIntent) -> NewtonResponse {
        let message: String

        switch intent.source {
        case .study:
            message = studyFallback(query: intent.query)
        case .code:
            message = codeFallback(query: intent.query)
        case .think:
            message = thinkFallback(query: intent.query)
        case .calculator:
            message = "Use the calculator to solve this step by step."
        case .system:
            message = "Apple Intelligence is not available on this device. Newton still works — flashcards, spaced repetition, TinyTalk, and the knowledge graph all function without AI."
        }

        return NewtonResponse(
            text: message,
            phase: .execute
        )
    }

    // MARK: - Fallback Messages

    private func studyFallback(query: String) -> String {
        """
        AI tutor is not available on this device, but you can still:
        • Review flashcards with spaced repetition
        • Create new cards manually
        • Track your mastery progress
        • Study by topic
        """
    }

    private func codeFallback(query: String) -> String {
        """
        AI code help is not available on this device, but you can still:
        • Write and run TinyTalk code
        • View transpiled Python and SQL
        • Follow the curriculum lessons
        """
    }

    private func thinkFallback(query: String) -> String {
        """
        AI thinking partner is not available on this device, but you can still:
        • Write journal entries
        • Browse your knowledge graph
        • Explore the timeline
        • Use the 1==1 Calculator
        """
    }
}
