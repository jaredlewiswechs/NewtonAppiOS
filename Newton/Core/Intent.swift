// Intent.swift
// Newton
//
// Every interaction in Newton begins as an Intent.

import Foundation

/// The source surface that originated an intent.
enum IntentSource: String, Codable, Sendable {
    case study
    case code
    case think
    case calculator
    case system
}

/// Every interaction in Newton begins as an Intent.
/// Captures what the user wants to accomplish before execution begins (Invariant 2: Intent First).
struct NewtonIntent: Codable, Identifiable, Sendable {
    let id: UUID
    let timestamp: Date
    let goal: String
    let source: IntentSource
    let query: String
    let context: [String: String]?

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        goal: String,
        source: IntentSource,
        query: String,
        context: [String: String]? = nil
    ) {
        self.id = id
        self.timestamp = timestamp
        self.goal = goal
        self.source = source
        self.query = query
        self.context = context
    }
}
