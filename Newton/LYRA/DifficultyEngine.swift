// DifficultyEngine.swift
// Newton
//
// Adaptive difficulty curves. Adjusts challenge level based on performance.

import Foundation

/// Manages adaptive difficulty for card presentation and learning paths.
struct DifficultyEngine: Sendable {

    /// Difficulty levels.
    enum Difficulty: Int, Sendable, Comparable {
        case novice = 0
        case beginner = 1
        case intermediate = 2
        case advanced = 3
        case expert = 4

        var label: String {
            switch self {
            case .novice: return "Novice"
            case .beginner: return "Beginner"
            case .intermediate: return "Intermediate"
            case .advanced: return "Advanced"
            case .expert: return "Expert"
            }
        }

        static func < (lhs: Difficulty, rhs: Difficulty) -> Bool {
            lhs.rawValue < rhs.rawValue
        }
    }

    /// Assess difficulty level based on mastery.
    func assessDifficulty(mastery: Double) -> Difficulty {
        switch mastery {
        case 0.0..<0.2: return .novice
        case 0.2..<0.4: return .beginner
        case 0.4..<0.6: return .intermediate
        case 0.6..<0.8: return .advanced
        default: return .expert
        }
    }

    /// Calculate target difficulty for the next card.
    /// Aim just above current level for optimal learning (zone of proximal development).
    func targetDifficulty(currentMastery: Double, recentAccuracy: Double) -> Difficulty {
        let current = assessDifficulty(mastery: currentMastery)

        if recentAccuracy > 0.85 && current != .expert {
            // Doing well — push slightly harder
            return Difficulty(rawValue: current.rawValue + 1) ?? .expert
        } else if recentAccuracy < 0.5 && current != .novice {
            // Struggling — ease back
            return Difficulty(rawValue: current.rawValue - 1) ?? .novice
        }

        return current
    }

    /// Score a card's difficulty based on historical performance.
    func cardDifficulty(reviewCount: Int, accuracy: Double, avgTimeMs: Int) -> Double {
        // Combine factors: low accuracy, high time, few reviews = harder
        let accuracyFactor = 1.0 - accuracy
        let timeFactor = min(Double(avgTimeMs) / 10000.0, 1.0)
        let experienceFactor = max(1.0 - Double(reviewCount) / 20.0, 0.0)

        return (accuracyFactor * 0.5 + timeFactor * 0.3 + experienceFactor * 0.2)
    }
}
