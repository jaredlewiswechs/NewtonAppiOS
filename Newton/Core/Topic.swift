// Topic.swift
// Newton
//
// Topic data model for organizing flashcards.

import Foundation
import SwiftUI

/// A study topic that groups related flashcards.
struct Topic: Codable, Identifiable, Sendable {
    let id: UUID
    var name: String
    var color: String            // Hex color code
    var cardCount: Int
    var mastery: Double          // Average mastery across cards
    var isActive: Bool

    init(
        id: UUID = UUID(),
        name: String,
        color: String? = nil,
        cardCount: Int = 0,
        mastery: Double = 0.0,
        isActive: Bool = true
    ) {
        self.id = id
        self.name = name
        self.color = color ?? Topic.defaultColor(for: name)
        self.cardCount = cardCount
        self.mastery = mastery
        self.isActive = isActive
    }

    /// Default color based on topic name.
    static func defaultColor(for name: String) -> String {
        let colors = [
            "#FF6B6B", "#4ECDC4", "#45B7D1", "#96CEB4",
            "#FFEAA7", "#DDA0DD", "#98D8C8", "#F7DC6F",
            "#BB8FCE", "#85C1E9", "#F0B27A", "#82E0AA"
        ]
        let index = abs(name.hashValue) % colors.count
        return colors[index]
    }

    /// SwiftUI Color from hex string.
    var swiftUIColor: Color {
        Color(hex: color)
    }
}

// MARK: - Color Extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        let scanner = Scanner(string: hex)
        var rgbValue: UInt64 = 0
        scanner.scanHexInt64(&rgbValue)

        let r = Double((rgbValue & 0xFF0000) >> 16) / 255.0
        let g = Double((rgbValue & 0x00FF00) >> 8) / 255.0
        let b = Double(rgbValue & 0x0000FF) / 255.0

        self.init(red: r, green: g, blue: b)
    }
}
