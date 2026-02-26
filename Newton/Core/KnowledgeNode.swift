// KnowledgeNode.swift
// Newton
//
// Knowledge graph node for connecting concepts across surfaces.

import Foundation

/// A node in the knowledge graph connecting concepts across surfaces.
struct KnowledgeNode: Codable, Identifiable, Sendable {
    let id: UUID
    let concept: String
    let surface: String
    var ledgerEntryIds: [UUID]
    var connections: [UUID]
    var strength: Double          // 0.0 to 1.0

    init(
        id: UUID = UUID(),
        concept: String,
        surface: String,
        ledgerEntryIds: [UUID] = [],
        connections: [UUID] = [],
        strength: Double = 0.5
    ) {
        self.id = id
        self.concept = concept
        self.surface = surface
        self.ledgerEntryIds = ledgerEntryIds
        self.connections = connections
        self.strength = strength
    }
}
