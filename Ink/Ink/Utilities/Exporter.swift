// Exporter.swift
// Ink
//
// Exports conversations as JSON to a temporary file for sharing.

import Foundation

enum Exporter {
    static func export(conversations: [Conversation]) -> URL? {
        let export = ExportData(
            app: "Ink",
            version: "1.0",
            exportedAt: ISO8601DateFormatter().string(from: Date()),
            device: "iPhone",
            conversations: conversations.map { conversation in
                ExportConversation(
                    id: conversation.id.uuidString,
                    title: conversation.title,
                    createdAt: ISO8601DateFormatter().string(from: conversation.createdAt),
                    updatedAt: ISO8601DateFormatter().string(from: conversation.updatedAt),
                    systemPrompt: conversation.systemPrompt,
                    messages: conversation.sortedMessages.map { message in
                        ExportMessage(
                            role: message.role,
                            content: message.content,
                            timestamp: ISO8601DateFormatter().string(from: message.timestamp)
                        )
                    }
                )
            }
        )

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

        guard let data = try? encoder.encode(export) else { return nil }

        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("ink-export-\(Date().timeIntervalSince1970).json")

        do {
            try data.write(to: url)
            return url
        } catch {
            return nil
        }
    }
}

// MARK: - Export Types

private struct ExportData: Codable {
    let app: String
    let version: String
    let exportedAt: String
    let device: String
    let conversations: [ExportConversation]
}

private struct ExportConversation: Codable {
    let id: String
    let title: String
    let createdAt: String
    let updatedAt: String
    let systemPrompt: String?
    let messages: [ExportMessage]
}

private struct ExportMessage: Codable {
    let role: String
    let content: String
    let timestamp: String
}
