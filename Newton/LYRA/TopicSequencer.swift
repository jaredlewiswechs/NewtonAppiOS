// TopicSequencer.swift
// Newton
//
// Optimal topic ordering for interleaved practice.

import Foundation

/// Sequences topics and cards for optimal interleaved study.
/// Interleaving improves long-term retention compared to blocked practice.
struct TopicSequencer: Sendable {

    /// Interleave cards from different topics for optimal retention.
    /// Takes a sorted list of cards and reorders for topic variety.
    func interleave(_ cards: [Card], count: Int) -> [Card] {
        guard cards.count > 1 else { return Array(cards.prefix(count)) }

        // Group by topic
        var byTopic: [String: [Card]] = [:]
        for card in cards {
            byTopic[card.topic, default: []].append(card)
        }

        // Round-robin through topics
        var result: [Card] = []
        var topicQueues = byTopic.values.map { ArraySlice($0) }

        while result.count < count && !topicQueues.isEmpty {
            var exhausted: [Int] = []
            for (i, queue) in topicQueues.enumerated() {
                guard result.count < count else { break }
                if let card = queue.first {
                    result.append(card)
                    topicQueues[i] = queue.dropFirst()
                } else {
                    exhausted.append(i)
                }
            }
            // Remove exhausted queues
            for i in exhausted.reversed() {
                topicQueues.remove(at: i)
            }
        }

        return result
    }

    /// Suggest the next topic to study based on mastery gaps.
    func suggestNextTopic(topics: [Topic]) -> Topic? {
        // Prioritize active topics with lowest mastery
        topics
            .filter { $0.isActive && $0.cardCount > 0 }
            .min { $0.mastery < $1.mastery }
    }
}
