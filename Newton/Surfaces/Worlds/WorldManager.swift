// WorldManager.swift
// Newton
//
// World creation, switching, and management.
// Each world is a Ledger namespace.

import Foundation
import Observation

/// A Newton World — a self-contained application running inside the cognitive substrate.
struct World: Identifiable, Codable, Sendable {
    let id: String
    let name: String
    let description: String
    let icon: String
    let surface: String
    var isDefault: Bool
    var isActive: Bool

    init(
        id: String,
        name: String,
        description: String,
        icon: String,
        surface: String,
        isDefault: Bool = false,
        isActive: Bool = true
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.icon = icon
        self.surface = surface
        self.isDefault = isDefault
        self.isActive = isActive
    }
}

/// Manages Newton worlds.
@Observable
@MainActor
final class WorldManager {

    private(set) var worlds: [World] = DefaultWorlds.all
    private(set) var activeWorld: World?

    init() {
        activeWorld = worlds.first
    }

    /// Switch to a world by ID.
    func switchTo(worldId: String) {
        activeWorld = worlds.first { $0.id == worldId }
    }

    /// Add a custom world.
    func addWorld(_ world: World) {
        worlds.append(world)
    }

    /// Remove a non-default world.
    func removeWorld(id: String) {
        worlds.removeAll { $0.id == id && !$0.isDefault }
    }
}
