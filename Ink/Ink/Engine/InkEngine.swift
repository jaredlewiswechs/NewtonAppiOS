// InkEngine.swift
// Ink
//
// Bridge to Apple's Foundation Models. All AI interactions route through here.

import Foundation
import SwiftData
import Observation
import FoundationModels

@Observable
@MainActor
final class InkEngine {

    private(set) var isGenerating = false
    private(set) var currentStreamText = ""
    private var sessions: [UUID: LanguageModelSession] = [:]

    var isAvailable: Bool {
        SystemLanguageModel.default.availability == .available
    }

    /// Send a user message and stream the AI response.
    func send(
        message: String,
        in conversation: Conversation,
        context: ModelContext
    ) async throws {
        // Save user message
        let userMessage = Message(content: message, role: .user)
        userMessage.conversation = conversation
        conversation.messages.append(userMessage)
        conversation.updatedAt = Date()
        try context.save()

        let session = getOrCreateSession(for: conversation)

        isGenerating = true
        currentStreamText = ""
        defer {
            isGenerating = false
        }

        // Stream the response for real-time display
        var fullResponse = ""
        let stream = session.streamResponse(to: message)
        for try await partial in stream {
            fullResponse = partial.content
            currentStreamText = fullResponse
        }

        // Save the complete assistant message
        let assistantMessage = Message(content: fullResponse, role: .assistant)
        assistantMessage.conversation = conversation
        conversation.messages.append(assistantMessage)
        conversation.updatedAt = Date()

        // Auto-generate title from first exchange
        let userMessages = conversation.messages.filter { $0.role == MessageRole.user.rawValue }
        if userMessages.count == 1 && conversation.title == "New Conversation" {
            await autoGenerateTitle(for: conversation, from: message)
        }

        try context.save()
        currentStreamText = ""
    }

    /// Prewarm the model for faster first response.
    func prewarm() {
        guard isAvailable else { return }
        let session = LanguageModelSession()
        session.prewarm()
    }

    /// Detailed availability information for UI display.
    var unavailabilityReason: String {
        switch SystemLanguageModel.default.availability {
        case .available:
            return ""
        case .unavailable(.deviceNotEligible):
            return "This device doesn't support Apple Intelligence."
        case .unavailable(.appleIntelligenceNotEnabled):
            return "Enable Apple Intelligence in Settings > Apple Intelligence & Siri."
        case .unavailable(.modelNotReady):
            return "The language model is still downloading. Please try again later."
        @unknown default:
            return "Apple Intelligence is not available."
        }
    }

    /// Remove the cached session for a conversation.
    func clearSession(for conversationId: UUID) {
        sessions.removeValue(forKey: conversationId)
    }

    // MARK: - Private

    private func getOrCreateSession(for conversation: Conversation) -> LanguageModelSession {
        if let existing = sessions[conversation.id] {
            return existing
        }

        let instructions: String
        if let prompt = conversation.systemPrompt, !prompt.isEmpty {
            instructions = prompt
        } else {
            instructions = """
                You are a helpful, thoughtful assistant. Be concise but thorough. \
                When explaining concepts, use clear language. When asked for opinions, \
                be balanced. When uncertain, say so. Format responses with markdown \
                when it aids readability.
                """
        }

        let session = LanguageModelSession(instructions: instructions)
        sessions[conversation.id] = session
        return session
    }

    private func autoGenerateTitle(for conversation: Conversation, from question: String) async {
        do {
            let titleSession = LanguageModelSession(instructions: "Generate a 2-5 word title for conversations. Reply with only the title, nothing else. No quotes.")
            let response = try await titleSession.respond(to: question)
            let title = response.content
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .replacingOccurrences(of: "\"", with: "")
            if !title.isEmpty {
                conversation.title = String(title.prefix(50))
            }
        } catch {
            // Fallback: use the first words of the question
            let words = question.split(separator: " ").prefix(5)
            conversation.title = words.joined(separator: " ")
        }
    }
}
