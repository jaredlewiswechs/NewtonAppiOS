// LedgerEntry.swift
// Newton
//
// Single Ledger entry schema — one diff in the append-only store.

import Foundation

/// The type of Ledger entry.
enum EntryType: String, Codable, Sendable {
    case cardCreate = "card.create"
    case cardReview = "card.review"
    case cardEdit = "card.edit"
    case cardDelete = "card.delete"
    case queryAsk = "query.ask"
    case queryResponse = "query.response"
    case codeRun = "code.run"
    case codeResult = "code.result"
    case learnEvent = "learn.event"
    case learnCompressed = "learn.compressed"
    case journalEntry = "journal.entry"
    case connection = "graph.connection"
    case systemCompress = "system.compress"
    case stateSnapshot = "state.snapshot"
}

/// A single diff value capturing before/after state.
struct DiffValue: Codable, Sendable, Equatable {
    let before: String
    let after: String

    init(before: String, after: String) {
        self.before = before
        self.after = after
    }

    init(before: Int, after: Int) {
        self.before = String(before)
        self.after = String(after)
    }

    init(before: Double, after: Double) {
        self.before = String(before)
        self.after = String(after)
    }
}

/// A single Ledger entry. Every entry is a diff — it records what changed, not full state.
/// Satisfies Invariant 1 (Diffs Only) and Invariant 5 (Reversible State).
struct LedgerEntry: Codable, Identifiable, Sendable {
    let id: UUID
    let timestamp: Date
    let phase: Phase
    let type: EntryType
    let intent: String
    let data: [String: String]
    let diff: [String: DiffValue]
    let parentId: UUID?
    let reversible: Bool
    var compressed: Bool

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        phase: Phase,
        type: EntryType,
        intent: String,
        data: [String: String] = [:],
        diff: [String: DiffValue] = [:],
        parentId: UUID? = nil,
        reversible: Bool = true,
        compressed: Bool = false
    ) {
        self.id = id
        self.timestamp = timestamp
        self.phase = phase
        self.type = type
        self.intent = intent
        self.data = data
        self.diff = diff
        self.parentId = parentId
        self.reversible = reversible
        self.compressed = compressed
    }
}

// Hashable conformance for sheet presentation in SwiftUI.
extension LedgerEntry: Hashable {
    static func == (lhs: LedgerEntry, rhs: LedgerEntry) -> Bool {
        lhs.id == rhs.id
    }
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
