// CompressionTests.swift
// NewtonTests
//
// Tests for Ledger compression (Invariant 3: Compress to Learn).

import Testing
import Foundation
@testable import Newton

struct CompressionTests {

    @MainActor
    @Test func compressReviewsCreatesCompressedEntry() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("test_\(UUID().uuidString).jsonl")
        let ledger = Ledger(fileURL: url)
        let compressor = LedgerCompressor(ledger: ledger)

        let cardId = UUID()

        // Add 5 reviews for the same card
        for i in 0..<5 {
            let entry = LedgerEntry(
                phase: .execute,
                type: .cardReview,
                intent: "review card",
                data: [
                    "card_id": cardId.uuidString,
                    "result": i == 3 ? "incorrect" : "correct",
                    "time_ms": String(2000 + i * 200),
                    "topic": "Science"
                ],
                diff: ["mastery": DiffValue(before: Double(i) * 0.1, after: Double(i + 1) * 0.1)]
            )
            ledger.append(entry)
        }

        let compressed = compressor.compressReviews(forCardId: cardId)
        #expect(compressed != nil)
        #expect(compressed?.type == .learnCompressed)
        #expect(compressed?.compressed == true)
        #expect(compressed?.data["correct_count"] == "4")
        #expect(compressed?.data["total_count"] == "5")
        #expect(compressed?.data["trend"] != nil)

        try? FileManager.default.removeItem(at: url)
    }

    @MainActor
    @Test func compressTooFewReviewsReturnsNil() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("test_\(UUID().uuidString).jsonl")
        let ledger = Ledger(fileURL: url)
        let compressor = LedgerCompressor(ledger: ledger)

        let cardId = UUID()

        // Only 2 reviews — not enough to compress
        for i in 0..<2 {
            let entry = LedgerEntry(
                phase: .execute,
                type: .cardReview,
                intent: "review",
                data: ["card_id": cardId.uuidString, "result": "correct"],
                diff: ["mastery": DiffValue(before: Double(i) * 0.1, after: Double(i + 1) * 0.1)]
            )
            ledger.append(entry)
        }

        let compressed = compressor.compressReviews(forCardId: cardId)
        #expect(compressed == nil)

        try? FileManager.default.removeItem(at: url)
    }

    @MainActor
    @Test func compressAllProcessesMultipleCards() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("test_\(UUID().uuidString).jsonl")
        let ledger = Ledger(fileURL: url)
        let compressor = LedgerCompressor(ledger: ledger)

        // Add reviews for 3 different cards, enough to compress
        for cardIndex in 0..<3 {
            let cardId = UUID()
            for i in 0..<4 {
                let entry = LedgerEntry(
                    phase: .execute,
                    type: .cardReview,
                    intent: "review card \(cardIndex)",
                    data: [
                        "card_id": cardId.uuidString,
                        "result": "correct",
                        "time_ms": "2000",
                        "topic": "Topic \(cardIndex)"
                    ],
                    diff: ["mastery": DiffValue(before: Double(i) * 0.1, after: Double(i + 1) * 0.1)]
                )
                ledger.append(entry)
            }
        }

        let count = compressor.compressAll()
        #expect(count == 3)

        try? FileManager.default.removeItem(at: url)
    }
}
