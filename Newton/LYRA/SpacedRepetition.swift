// SpacedRepetition.swift
// Newton
//
// SM-2 inspired spaced repetition algorithm.
// Calculates optimal review intervals.

import Foundation

/// Spaced repetition scheduling based on SM-2 algorithm principles.
struct SpacedRepetition: Sendable {

    /// Base intervals in days for each streak level.
    private let baseIntervals: [Double] = [
        0.0,    // streak 0: review immediately
        0.5,    // streak 1: 12 hours
        1.0,    // streak 2: 1 day
        3.0,    // streak 3: 3 days
        7.0,    // streak 4: 1 week
        14.0,   // streak 5: 2 weeks
        30.0,   // streak 6: 1 month
        60.0,   // streak 7: 2 months
        120.0,  // streak 8+: 4 months
    ]

    /// Calculate the next review date based on current mastery and streak.
    func nextReviewDate(mastery: Double, streak: Int, reviewCount: Int) -> Date {
        let interval = nextInterval(mastery: mastery, streak: streak, reviewCount: reviewCount)
        return Date().addingTimeInterval(interval * 86400) // days to seconds
    }

    /// Calculate the interval in days until next review.
    func nextInterval(mastery: Double, streak: Int, reviewCount: Int) -> Double {
        // Get base interval for streak level
        let idx = min(streak, baseIntervals.count - 1)
        let base = baseIntervals[idx]

        // Adjust by mastery — higher mastery = longer intervals
        let masteryMultiplier = 0.5 + mastery * 1.5 // 0.5x to 2.0x

        // Adjust for review count — well-studied cards can space out more
        let reviewMultiplier = 1.0 + min(Double(reviewCount) / 50.0, 0.5) // up to 1.5x

        return base * masteryMultiplier * reviewMultiplier
    }

    /// Calculate urgency score (higher = more urgent to review).
    func urgency(card: Card) -> Double {
        guard let nextReview = card.nextReview else { return 1.0 }

        let now = Date()
        let overdue = now.timeIntervalSince(nextReview)

        if overdue > 0 {
            // Overdue — urgency increases with time overdue
            let days = overdue / 86400
            return 1.0 + min(days / 7.0, 2.0) // Max 3.0 urgency
        } else {
            // Not yet due — low urgency
            return max(0.0, 1.0 - abs(overdue) / 86400)
        }
    }
}
