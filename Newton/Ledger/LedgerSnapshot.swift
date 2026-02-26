// LedgerSnapshot.swift
// Newton
//
// Periodic full-state snapshots for fast loading.

import Foundation

/// Manages Ledger snapshots — periodic full-state captures
/// that allow fast loading by replaying only subsequent diffs.
@MainActor
struct LedgerSnapshot {

    let ledger: Ledger

    /// Find the most recent snapshot in the Ledger.
    func latestSnapshot() -> LedgerEntry? {
        ledger.entries.last { $0.type == .stateSnapshot }
    }

    /// Get all entries after the latest snapshot (for incremental replay).
    func entriesAfterLatestSnapshot() -> [LedgerEntry] {
        guard let snapshot = latestSnapshot(),
              let index = ledger.entries.firstIndex(where: { $0.id == snapshot.id }) else {
            return ledger.entries
        }
        return Array(ledger.entries.suffix(from: index + 1))
    }

    /// Create a manual snapshot of current state.
    func createSnapshot() -> LedgerEntry {
        let reader = LedgerReader(ledger: ledger)
        let cards = reader.reconstructCards()
        let topics = reader.reconstructTopics()

        return LedgerEntry(
            phase: .compress,
            type: .stateSnapshot,
            intent: "manual state snapshot",
            data: [
                "card_count": String(cards.count),
                "topic_count": String(topics.count),
                "entry_count": String(ledger.entries.count),
                "timestamp": ISO8601DateFormatter().string(from: Date())
            ],
            diff: [
                "entry_count": DiffValue(before: 0, after: ledger.entries.count)
            ]
        )
    }
}
