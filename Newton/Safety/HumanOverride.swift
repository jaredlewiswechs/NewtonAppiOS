// HumanOverride.swift
// Newton
//
// Manual override for any process. The user can stop anything at any time.
// Human override is not a feature, it is the foundation.

import Foundation
import Observation

/// Manages human override state across all Newton subsystems.
/// Any while loop, any async task, any phase cycle must be cancellable
/// by the user immediately.
@Observable
@MainActor
final class HumanOverride {

    /// Whether an override has been requested.
    private(set) var isOverrideActive: Bool = false

    /// Track active cancellable tasks.
    private var activeTasks: [UUID: String] = [:]

    /// Request override — stops all active processes.
    func requestOverride() {
        isOverrideActive = true
        activeTasks.removeAll()
    }

    /// Reset override state.
    func reset() {
        isOverrideActive = false
    }

    /// Register a cancellable task.
    func registerTask(id: UUID, description: String) {
        activeTasks[id] = description
    }

    /// Unregister a completed task.
    func unregisterTask(id: UUID) {
        activeTasks.removeValue(forKey: id)
    }

    /// Check if a task should continue (returns false if override is active).
    func shouldContinue() -> Bool {
        !isOverrideActive
    }

    /// Number of active tasks.
    var activeTaskCount: Int {
        activeTasks.count
    }
}
