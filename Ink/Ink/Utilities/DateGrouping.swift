// DateGrouping.swift
// Ink
//
// Groups conversations by relative date: Today, Yesterday, This Week, etc.

import Foundation

struct ConversationSection {
    let title: String
    let conversations: [Conversation]
}

enum DateGrouping {
    static func group(_ conversations: [Conversation]) -> [ConversationSection] {
        let calendar = Calendar.current
        let now = Date()

        var today: [Conversation] = []
        var yesterday: [Conversation] = []
        var thisWeek: [Conversation] = []
        var thisMonth: [Conversation] = []
        var earlier: [Conversation] = []

        for conversation in conversations {
            let date = conversation.updatedAt
            if calendar.isDateInToday(date) {
                today.append(conversation)
            } else if calendar.isDateInYesterday(date) {
                yesterday.append(conversation)
            } else if let weekAgo = calendar.date(byAdding: .day, value: -7, to: now),
                      date > weekAgo {
                thisWeek.append(conversation)
            } else if let monthAgo = calendar.date(byAdding: .month, value: -1, to: now),
                      date > monthAgo {
                thisMonth.append(conversation)
            } else {
                earlier.append(conversation)
            }
        }

        var sections: [ConversationSection] = []
        if !today.isEmpty { sections.append(ConversationSection(title: "Today", conversations: today)) }
        if !yesterday.isEmpty { sections.append(ConversationSection(title: "Yesterday", conversations: yesterday)) }
        if !thisWeek.isEmpty { sections.append(ConversationSection(title: "This Week", conversations: thisWeek)) }
        if !thisMonth.isEmpty { sections.append(ConversationSection(title: "This Month", conversations: thisMonth)) }
        if !earlier.isEmpty { sections.append(ConversationSection(title: "Earlier", conversations: earlier)) }

        return sections
    }
}
