// BundledCardLoader.swift
// Newton
//
// Loads bundled flashcard JSON files into the Ledger.

import Foundation

/// A raw bundled card from JSON.
struct BundledCard: Codable {
    let question: String
    let answer: String
}

/// Loads bundled flashcard JSON files and creates Ledger entries.
@MainActor
struct BundledCardLoader {

    let ledger: Ledger

    /// All available bundled card topics.
    static let topics = [
        "geography", "science", "history", "mathematics",
        "programming", "literature", "music", "vocabulary"
    ]

    /// Load all bundled cards into the Ledger if not already loaded.
    func loadAllIfNeeded() {
        // Check if bundled cards are already in the Ledger
        let existingBundled = ledger.entries.filter {
            $0.type == .cardCreate && $0.data["source"] == Card.CardSource.bundled.rawValue
        }

        guard existingBundled.isEmpty else { return }

        for topic in Self.topics {
            loadCards(topic: topic)
        }
    }

    /// Load cards for a specific topic from bundled JSON.
    func loadCards(topic: String) {
        guard let url = Bundle.main.url(forResource: topic, withExtension: "json", subdirectory: "BundledCards"),
              let data = try? Data(contentsOf: url),
              let cards = try? JSONDecoder().decode([BundledCard].self, from: data) else {
            return
        }

        let topicName = topic.capitalized

        for card in cards {
            let entry = LedgerEntry(
                phase: .execute,
                type: .cardCreate,
                intent: "load bundled \(topicName) card",
                data: [
                    "topic": topicName,
                    "question": card.question,
                    "answer": card.answer,
                    "source": Card.CardSource.bundled.rawValue
                ],
                diff: [
                    "cards_total": DiffValue(before: "0", after: "1")
                ]
            )
            ledger.append(entry)
        }
    }
}
