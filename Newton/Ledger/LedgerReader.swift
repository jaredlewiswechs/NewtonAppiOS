// LedgerReader.swift
// Newton
//
// State reconstruction from diffs. Replays the Ledger to build current state.

import Foundation

/// Reads the Ledger and reconstructs current state objects from diffs.
@MainActor
struct LedgerReader {

    let ledger: Ledger

    // MARK: - Card Reconstruction

    /// Reconstruct all current cards from Ledger diffs.
    func reconstructCards() -> [Card] {
        var cards: [UUID: Card] = [:]

        for entry in ledger.entries {
            switch entry.type {
            case .cardCreate:
                if let card = cardFromCreateEntry(entry) {
                    cards[card.id] = card
                }
            case .cardEdit:
                if let cardIdStr = entry.data["card_id"],
                   let cardId = UUID(uuidString: cardIdStr),
                   var card = cards[cardId] {
                    applyCardEdit(entry: entry, card: &card)
                    cards[cardId] = card
                }
            case .cardReview:
                if let cardIdStr = entry.data["card_id"],
                   let cardId = UUID(uuidString: cardIdStr),
                   var card = cards[cardId] {
                    applyCardReview(entry: entry, card: &card)
                    cards[cardId] = card
                }
            case .cardDelete:
                if let cardIdStr = entry.data["card_id"],
                   let cardId = UUID(uuidString: cardIdStr) {
                    cards.removeValue(forKey: cardId)
                }
            default:
                break
            }
        }

        return Array(cards.values).sorted { $0.createdAt < $1.createdAt }
    }

    /// Reconstruct all topics from current card state.
    func reconstructTopics() -> [Topic] {
        let cards = reconstructCards()
        var topicMap: [String: [Card]] = [:]

        for card in cards {
            topicMap[card.topic, default: []].append(card)
        }

        return topicMap.map { name, topicCards in
            let avgMastery = topicCards.isEmpty ? 0.0 :
                topicCards.reduce(0.0) { $0 + $1.mastery } / Double(topicCards.count)
            return Topic(
                id: UUID(uuidString: name.lowercased().replacingOccurrences(of: " ", with: "-")) ?? UUID(),
                name: name,
                color: Topic.defaultColor(for: name),
                cardCount: topicCards.count,
                mastery: avgMastery,
                isActive: true
            )
        }.sorted { $0.name < $1.name }
    }

    // MARK: - Private Helpers

    private func cardFromCreateEntry(_ entry: LedgerEntry) -> Card? {
        guard let question = entry.data["question"],
              let answer = entry.data["answer"] else { return nil }

        let topic = entry.data["topic"] ?? "General"
        let sourceStr = entry.data["source"] ?? "userCreated"
        let source = Card.CardSource(rawValue: sourceStr) ?? .userCreated

        return Card(
            id: entry.id,
            topic: topic,
            question: question,
            answer: answer,
            mastery: 0.0,
            reviewCount: 0,
            lastReviewed: nil,
            nextReview: Date(),
            streak: 0,
            averageTimeMs: 0,
            createdAt: entry.timestamp,
            source: source
        )
    }

    private func applyCardEdit(entry: LedgerEntry, card: inout Card) {
        if let newQuestion = entry.diff["question"]?.after {
            card.question = newQuestion
        }
        if let newAnswer = entry.diff["answer"]?.after {
            card.answer = newAnswer
        }
        if let newTopic = entry.diff["topic"]?.after {
            card.topic = newTopic
        }
    }

    private func applyCardReview(entry: LedgerEntry, card: inout Card) {
        let correct = entry.data["result"] == "correct"
        card.reviewCount += 1
        card.lastReviewed = entry.timestamp

        if correct {
            card.streak += 1
            card.mastery = min(1.0, card.mastery + 0.1 * (1.0 - card.mastery))
        } else {
            card.streak = 0
            card.mastery = max(0.0, card.mastery - 0.15)
        }

        if let timeStr = entry.data["time_ms"], let timeMs = Int(timeStr) {
            if card.averageTimeMs == 0 {
                card.averageTimeMs = timeMs
            } else {
                card.averageTimeMs = (card.averageTimeMs + timeMs) / 2
            }
        }
    }
}
