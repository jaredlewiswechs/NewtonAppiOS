// DefaultWorlds.swift
// Newton
//
// Bundled world definitions.

import Foundation

/// Default worlds that ship with Newton.
enum DefaultWorlds {

    static let study = World(
        id: "world.study",
        name: "Study",
        description: "Flashcards, spaced repetition, and AI tutoring",
        icon: "book.fill",
        surface: "study",
        isDefault: true
    )

    static let code = World(
        id: "world.code",
        name: "Code",
        description: "TinyTalk editor, transpiler, and curriculum",
        icon: "terminal.fill",
        surface: "code",
        isDefault: true
    )

    static let think = World(
        id: "world.think",
        name: "Think",
        description: "Journal, knowledge graph, timeline, and calculator",
        icon: "brain",
        surface: "think",
        isDefault: true
    )

    static let dictionary = World(
        id: "world.dictionary",
        name: "Dictionary",
        description: "Newton Dictionary — word definitions and etymology",
        icon: "character.book.closed.fill",
        surface: "study",
        isDefault: true
    )

    static let thia = World(
        id: "world.thia",
        name: "THIA",
        description: "Anomaly detection dashboard — learning pattern analysis",
        icon: "waveform.path.ecg",
        surface: "think",
        isDefault: true
    )

    /// All default worlds.
    static let all: [World] = [study, code, think, dictionary, thia]
}
