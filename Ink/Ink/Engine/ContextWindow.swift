// ContextWindow.swift
// Ink
//
// Manages the context window for Foundation Models.
// The on-device model has a 4K token context window.

import Foundation

enum ContextWindow {
    static let maxTokenEstimate = 4096
    static let charsPerToken = 4

    /// Estimate the token count for a string.
    static func estimateTokens(for text: String) -> Int {
        max(1, text.count / charsPerToken)
    }

    /// Select the most recent messages that fit in the context window.
    static func recentMessages(
        from messages: [Message],
        systemPrompt: String? = nil
    ) -> [Message] {
        var budget = maxTokenEstimate

        // Reserve space for the system prompt
        if let prompt = systemPrompt, !prompt.isEmpty {
            budget -= estimateTokens(for: prompt)
        }

        // Reserve space for the response
        budget -= 512

        var selected: [Message] = []
        let sorted = messages.sorted { $0.timestamp < $1.timestamp }

        for message in sorted.reversed() {
            let cost = estimateTokens(for: message.content)
            if budget - cost < 0 { break }
            budget -= cost
            selected.insert(message, at: 0)
        }

        return selected
    }
}
