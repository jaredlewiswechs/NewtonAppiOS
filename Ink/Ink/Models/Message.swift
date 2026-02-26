// Message.swift
// Ink
//
// SwiftData model for a single message in a conversation.

import Foundation
import SwiftData

@Model
final class Message {
    var id: UUID
    var content: String
    var role: String
    var timestamp: Date
    var conversation: Conversation?

    init(content: String, role: MessageRole) {
        self.id = UUID()
        self.content = content
        self.role = role.rawValue
        self.timestamp = Date()
    }

    var messageRole: MessageRole {
        MessageRole(rawValue: role) ?? .user
    }

    var isUser: Bool {
        messageRole == .user
    }
}

enum MessageRole: String, Codable, Sendable {
    case user
    case assistant
    case system
}
