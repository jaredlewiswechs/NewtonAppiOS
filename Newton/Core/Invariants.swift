// Invariants.swift
// Newton
//
// PARCRI invariant enforcement. Every component must satisfy these rules.

import Foundation

/// PARCRI Invariant violations.
enum InvariantViolation: Error, Sendable {
    case diffsOnly(detail: String)
    case intentFirst(detail: String)
    case compressToLearn(detail: String)
    case boundaryOnRecursion(detail: String)
    case reversibleState(detail: String)
}

/// PARCRI Invariant checker. Enforces the five non-negotiable rules.
enum Invariants {

    // MARK: - Invariant 1: Diffs Only

    /// Validates that a ledger entry stores a diff, not full state.
    static func validateDiffsOnly(entry: LedgerEntry) throws {
        // Snapshots are exempt — they are periodic full-state captures
        if entry.type == .stateSnapshot { return }
        // Compressed entries may carry aggregated data
        if entry.compressed { return }

        // All other entries must have a non-empty diff
        guard !entry.diff.isEmpty else {
            throw InvariantViolation.diffsOnly(
                detail: "Entry \(entry.id) has no diff. Every mutation must be a delta."
            )
        }
    }

    // MARK: - Invariant 2: Intent First

    /// Validates that an action was preceded by an intent.
    static func validateIntentFirst(entry: LedgerEntry) throws {
        guard !entry.intent.isEmpty else {
            throw InvariantViolation.intentFirst(
                detail: "Entry \(entry.id) has no intent. Every action begins with a goal."
            )
        }
    }

    // MARK: - Invariant 3: Compress to Learn

    /// Validates that compression reduces entry count without losing meaning.
    static func validateCompression(
        originalCount: Int,
        compressedCount: Int,
        originalMeaning: Set<String>,
        compressedMeaning: Set<String>
    ) throws {
        guard compressedCount <= originalCount else {
            throw InvariantViolation.compressToLearn(
                detail: "Compression increased entries from \(originalCount) to \(compressedCount). System must get smaller."
            )
        }
        guard originalMeaning.isSubset(of: compressedMeaning) || compressedMeaning == originalMeaning else {
            throw InvariantViolation.compressToLearn(
                detail: "Compression lost meaning. Original topics not preserved in compressed result."
            )
        }
    }

    // MARK: - Invariant 4: Boundary on Recursion

    /// Validates that iteration count is within bounds.
    static func validateRecursionBoundary(iterations: Int, max: Int = NewtonSafety.maxPhaseIterations) throws {
        guard iterations <= max else {
            throw InvariantViolation.boundaryOnRecursion(
                detail: "Iteration count \(iterations) exceeds maximum \(max). Every loop must close."
            )
        }
    }

    // MARK: - Invariant 5: Reversible State

    /// Validates that an entry is marked as reversible.
    static func validateReversible(entry: LedgerEntry) throws {
        guard entry.reversible else {
            throw InvariantViolation.reversibleState(
                detail: "Entry \(entry.id) is not reversible. Undo is the architecture."
            )
        }
    }

    // MARK: - Full Validation

    /// Runs all invariant checks on a ledger entry.
    static func validateAll(entry: LedgerEntry) throws {
        try validateDiffsOnly(entry: entry)
        try validateIntentFirst(entry: entry)
        try validateReversible(entry: entry)
    }
}
