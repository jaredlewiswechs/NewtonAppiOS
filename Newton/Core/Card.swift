// Card.swift
// Newton
//
// Flashcard data model.

import Foundation

/// A flashcard in Newton.
struct Card: Codable, Identifiable, Sendable {
    let id: UUID
    var topic: String
    var question: String
    var answer: String
    var mastery: Double          // 0.0 to 1.0
    var reviewCount: Int
    var lastReviewed: Date?
    var nextReview: Date?        // Calculated by LYRA
    var streak: Int
    var averageTimeMs: Int
    let createdAt: Date
    var source: CardSource

    enum CardSource: String, Codable, Sendable {
        case bundled
        case userCreated
        case aiGenerated
        case imported
    }

    init(
        id: UUID = UUID(),
        topic: String,
        question: String,
        answer: String,
        mastery: Double = 0.0,
        reviewCount: Int = 0,
        lastReviewed: Date? = nil,
        nextReview: Date? = nil,
        streak: Int = 0,
        averageTimeMs: Int = 0,
        createdAt: Date = Date(),
        source: CardSource = .userCreated
    ) {
        self.id = id
        self.topic = topic
        self.question = question
        self.answer = answer
        self.mastery = mastery
        self.reviewCount = reviewCount
        self.lastReviewed = lastReviewed
        self.nextReview = nextReview ?? Date()
        self.streak = streak
        self.averageTimeMs = averageTimeMs
        self.createdAt = createdAt
        self.source = source
    }
}
