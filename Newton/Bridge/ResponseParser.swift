// ResponseParser.swift
// Newton
//
// Parses LLM responses into structured Newton data.

import Foundation

/// Parses Foundation Models responses into NewtonResponse objects.
struct ResponseParser: Sendable {

    /// Parse a raw text response into a NewtonResponse.
    func parse(responseText: String, intent: NewtonIntent) -> NewtonResponse {
        let diff = LedgerEntry(
            phase: .execute,
            type: .queryResponse,
            intent: intent.goal,
            data: [
                "query": intent.query,
                "response": responseText,
                "source": intent.source.rawValue
            ],
            diff: [
                "ai_interactions": DiffValue(before: "0", after: "1")
            ]
        )

        return NewtonResponse(
            text: responseText,
            phase: .execute,
            ledgerDiff: diff
        )
    }

    /// Parse a card generation response into Card objects.
    func parseCards(responseText: String, topic: String) -> [(question: String, answer: String)] {
        var cards: [(String, String)] = []
        let lines = responseText.components(separatedBy: "\n")

        var currentQuestion: String?
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)

            if trimmed.hasPrefix("Q:") || trimmed.hasPrefix("Question:") {
                let q = trimmed
                    .replacingOccurrences(of: "^Q:\\s*", with: "", options: .regularExpression)
                    .replacingOccurrences(of: "^Question:\\s*", with: "", options: .regularExpression)
                currentQuestion = q
            } else if (trimmed.hasPrefix("A:") || trimmed.hasPrefix("Answer:")) && currentQuestion != nil {
                let a = trimmed
                    .replacingOccurrences(of: "^A:\\s*", with: "", options: .regularExpression)
                    .replacingOccurrences(of: "^Answer:\\s*", with: "", options: .regularExpression)
                cards.append((currentQuestion!, a))
                currentQuestion = nil
            }
        }

        return cards
    }
}
