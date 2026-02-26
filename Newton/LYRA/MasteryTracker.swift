// MasteryTracker.swift
// Newton
//
// Per-topic and per-card mastery calculation.

import Foundation

/// Tracks and calculates mastery levels for cards and topics.
struct MasteryTracker: Sendable {

    /// Update mastery based on a single review result.
    func updateMastery(current: Double, correct: Bool, streak: Int, timeMs: Int) -> Double {
        if correct {
            // Correct: mastery increases, more for fast answers and longer streaks
            let speedBonus = timeMs < 3000 ? 0.02 : 0.0
            let streakBonus = min(Double(streak) * 0.01, 0.05)
            let gain = 0.1 * (1.0 - current) + speedBonus + streakBonus
            return min(1.0, current + gain)
        } else {
            // Incorrect: mastery decreases, more for high-mastery cards (surprising errors)
            let penalty = 0.15 + current * 0.05
            return max(0.0, current - penalty)
        }
    }

    /// Calculate overall mastery across a set of cards.
    func overallMastery(cards: [Card]) -> Double {
        guard !cards.isEmpty else { return 0.0 }
        return cards.reduce(0.0) { $0 + $1.mastery } / Double(cards.count)
    }

    /// Calculate topic mastery from its cards.
    func topicMastery(cards: [Card], topic: String) -> Double {
        let topicCards = cards.filter { $0.topic == topic }
        return overallMastery(cards: topicCards)
    }

    /// Determine if a mastery level represents "learned" status.
    func isLearned(mastery: Double) -> Bool {
        mastery >= 0.85
    }

    /// Calculate study streak (consecutive days with reviews).
    func studyStreak(entries: [LedgerEntry]) -> Int {
        let calendar = Calendar.current
        let reviewDays = Set(
            entries
                .filter { $0.type == .cardReview }
                .map { calendar.startOfDay(for: $0.timestamp) }
        )

        guard !reviewDays.isEmpty else { return 0 }

        var streak = 0
        var currentDay = calendar.startOfDay(for: Date())

        while reviewDays.contains(currentDay) {
            streak += 1
            guard let previousDay = calendar.date(byAdding: .day, value: -1, to: currentDay) else { break }
            currentDay = previousDay
        }

        return streak
    }
}
