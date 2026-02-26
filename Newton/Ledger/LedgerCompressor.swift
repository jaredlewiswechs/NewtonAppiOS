// LedgerCompressor.swift
// Newton
//
// Compression engine (Invariant 3: Compress to Learn).
// The system gets smaller as it gets smarter.

import Foundation

/// Compresses Ledger entries without losing meaning.
/// Multiple review diffs for the same card become a single learning summary.
@MainActor
struct LedgerCompressor {

    let ledger: Ledger

    /// Compress card review entries for a specific card into a single learning event.
    func compressReviews(forCardId cardId: UUID) -> LedgerEntry? {
        let reviews = ledger.entries.filter {
            $0.type == .cardReview && $0.data["card_id"] == cardId.uuidString
        }

        guard reviews.count >= 3 else { return nil }

        let correctCount = reviews.filter { $0.data["result"] == "correct" }.count
        let totalCount = reviews.count
        let accuracy = Double(correctCount) / Double(totalCount)

        let times = reviews.compactMap { entry -> Int? in
            guard let timeStr = entry.data["time_ms"] else { return nil }
            return Int(timeStr)
        }
        let avgTime = times.isEmpty ? 0 : times.reduce(0, +) / times.count

        // Determine trend
        let recentReviews = reviews.suffix(3)
        let recentCorrect = recentReviews.filter { $0.data["result"] == "correct" }.count
        let trend: String
        if recentCorrect == 3 { trend = "improving" }
        else if recentCorrect == 0 { trend = "declining" }
        else { trend = "stable" }

        let topic = reviews.first?.data["topic"] ?? "unknown"

        let compressed = LedgerEntry(
            phase: .compress,
            type: .learnCompressed,
            intent: "compress reviews for card \(cardId.uuidString.prefix(8))",
            data: [
                "card_id": cardId.uuidString,
                "topic": topic,
                "correct_count": String(correctCount),
                "total_count": String(totalCount),
                "accuracy": String(format: "%.2f", accuracy),
                "avg_time_ms": String(avgTime),
                "trend": trend
            ],
            diff: [
                "mastery": DiffValue(before: 0.0, after: accuracy),
                "review_count": DiffValue(before: 0, after: totalCount)
            ],
            parentId: reviews.last?.id,
            compressed: true
        )

        return compressed
    }

    /// Compress all eligible entries in the Ledger.
    /// Returns the number of entries that were compressed.
    func compressAll() -> Int {
        // Find all unique card IDs with enough reviews
        var cardIds = Set<UUID>()
        for entry in ledger.entries where entry.type == .cardReview {
            if let idStr = entry.data["card_id"], let id = UUID(uuidString: idStr) {
                cardIds.insert(id)
            }
        }

        var compressedCount = 0
        for cardId in cardIds {
            if let compressed = compressReviews(forCardId: cardId) {
                ledger.append(compressed)
                compressedCount += 1
            }
        }

        return compressedCount
    }
}
