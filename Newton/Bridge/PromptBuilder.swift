// PromptBuilder.swift
// Newton
//
// Context-aware prompt construction for Foundation Models.
// Builds prompts that include the user's learning context from the Ledger.

import Foundation

/// Builds prompts for Foundation Models that include Ledger context.
struct PromptBuilder: Sendable {

    /// Build a context-aware prompt for an intent.
    func build(intent: NewtonIntent, context: LedgerContext?) -> String {
        var parts: [String] = []

        // System context
        parts.append("You are Newton, a personal AI tutor running entirely on-device. Be concise, helpful, and encouraging.")

        // Add learning context if available
        if let context = context {
            parts.append("Student context: \(context.summary)")

            if !context.masteryMap.isEmpty {
                let masteryDesc = context.masteryMap.map { "\($0.key): \(Int($0.value * 100))%" }
                parts.append("Mastery levels: \(masteryDesc.joined(separator: ", "))")
            }

            if !context.recentErrors.isEmpty {
                parts.append("Recent struggles: \(context.recentErrors.joined(separator: ", "))")
            }
        }

        // Intent-specific instructions
        switch intent.source {
        case .study:
            parts.append("Help the student study effectively. If they're struggling with a concept, try explaining it differently.")
        case .code:
            parts.append("Help the student with their TinyTalk code. Explain concepts clearly and suggest improvements.")
        case .think:
            parts.append("Engage with the student's thinking. Ask probing questions. Connect ideas to their existing knowledge.")
        case .calculator:
            parts.append("Explain the mathematical concept clearly. Show work step by step.")
        case .system:
            break
        }

        // The actual query
        parts.append("User: \(intent.query)")

        return parts.joined(separator: "\n\n")
    }

    /// Build a prompt for flashcard generation from a topic.
    func buildCardGenerationPrompt(topic: String, count: Int, existingCards: [String]) -> String {
        var prompt = """
        Generate \(count) flashcard(s) about "\(topic)".

        Format each card as:
        Q: [question]
        A: [answer]

        Make questions specific and testable. Keep answers concise (1-2 sentences).
        """

        if !existingCards.isEmpty {
            prompt += "\n\nExisting cards (avoid duplicates):\n"
            for card in existingCards.prefix(10) {
                prompt += "- \(card)\n"
            }
        }

        return prompt
    }
}
