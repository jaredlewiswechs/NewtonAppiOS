// LYRA.swift
// Newton
//
// The learning system. Manages spaced repetition, difficulty curves,
// topic sequencing, and adaptive review.

import Foundation
import Observation

/// LYRA — Newton's learning system.
/// Reads from the Ledger and writes learning events as diffs.
@Observable
@MainActor
final class LYRA {

    private let spacedRepetition = SpacedRepetition()
    private let difficultyEngine = DifficultyEngine()
    private let topicSequencer = TopicSequencer()
    private let masteryTracker = MasteryTracker()

    /// Get the next cards to review, optimally sequenced.
    func getNextCards(from ledger: Ledger, count: Int) -> [Card] {
        let reader = LedgerReader(ledger: ledger)
        let allCards = reader.reconstructCards()

        // Filter to cards that are due for review
        let now = Date()
        let dueCards = allCards.filter { card in
            guard let nextReview = card.nextReview else { return true }
            return nextReview <= now
        }

        // Sort by priority: weakest mastery first, then longest since review
        let sorted = dueCards.sorted { a, b in
            if abs(a.mastery - b.mastery) > 0.1 {
                return a.mastery < b.mastery
            }
            let aTime = a.lastReviewed ?? Date.distantPast
            let bTime = b.lastReviewed ?? Date.distantPast
            return aTime < bTime
        }

        // Sequence topics for variety
        return topicSequencer.interleave(Array(sorted.prefix(count * 2)), count: count)
    }

    /// Process a review result and return a learning event.
    func processReview(
        card: Card,
        correct: Bool,
        timeMs: Int,
        ledger: Ledger
    ) -> LedgerEntry {
        let reader = LedgerReader(ledger: ledger)
        let allCards = reader.reconstructCards()
        let currentCard = allCards.first { $0.id == card.id } ?? card

        // Calculate new mastery
        let newMastery = masteryTracker.updateMastery(
            current: currentCard.mastery,
            correct: correct,
            streak: currentCard.streak,
            timeMs: timeMs
        )

        // Calculate next review date
        let nextReview = spacedRepetition.nextReviewDate(
            mastery: newMastery,
            streak: correct ? currentCard.streak + 1 : 0,
            reviewCount: currentCard.reviewCount + 1
        )

        // Create review entry
        let reviewEntry = LedgerEntry(
            phase: .execute,
            type: .cardReview,
            intent: "review card",
            data: [
                "card_id": card.id.uuidString,
                "result": correct ? "correct" : "incorrect",
                "time_ms": String(timeMs),
                "topic": card.topic
            ],
            diff: [
                "mastery": DiffValue(
                    before: currentCard.mastery,
                    after: newMastery
                ),
                "streak": DiffValue(
                    before: currentCard.streak,
                    after: correct ? currentCard.streak + 1 : 0
                ),
                "next_review": DiffValue(
                    before: currentCard.nextReview.map { ISO8601DateFormatter().string(from: $0) } ?? "null",
                    after: ISO8601DateFormatter().string(from: nextReview)
                )
            ],
            parentId: nil
        )

        return reviewEntry
    }

    /// Get mastery summary for all topics.
    func masterySummary(from ledger: Ledger) -> [String: Double] {
        let reader = LedgerReader(ledger: ledger)
        let topics = reader.reconstructTopics()
        var summary: [String: Double] = [:]
        for topic in topics {
            summary[topic.name] = topic.mastery
        }
        return summary
    }
}
