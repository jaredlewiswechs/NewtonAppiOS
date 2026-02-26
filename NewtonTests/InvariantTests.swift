// InvariantTests.swift
// NewtonTests
//
// Tests for PARCRI invariant enforcement.
// Every invariant gets a test FIRST.

import Testing
@testable import Newton

struct InvariantTests {

    // MARK: - Invariant 1: Diffs Only

    @Test func diffsOnlyValid() throws {
        let entry = LedgerEntry(
            phase: .execute,
            type: .cardReview,
            intent: "review card",
            data: ["card_id": "test"],
            diff: ["mastery": DiffValue(before: 0.5, after: 0.6)]
        )
        try Invariants.validateDiffsOnly(entry: entry)
    }

    @Test func diffsOnlyViolationThrows() {
        let entry = LedgerEntry(
            phase: .execute,
            type: .cardReview,
            intent: "review card",
            data: ["card_id": "test"],
            diff: [:]
        )
        #expect(throws: InvariantViolation.self) {
            try Invariants.validateDiffsOnly(entry: entry)
        }
    }

    @Test func snapshotsExemptFromDiffsOnly() throws {
        let snapshot = LedgerEntry(
            phase: .compress,
            type: .stateSnapshot,
            intent: "periodic snapshot",
            diff: [:]
        )
        try Invariants.validateDiffsOnly(entry: snapshot)
    }

    @Test func compressedEntriesExemptFromDiffsOnly() throws {
        let compressed = LedgerEntry(
            phase: .compress,
            type: .learnCompressed,
            intent: "compress reviews",
            diff: [:],
            compressed: true
        )
        try Invariants.validateDiffsOnly(entry: compressed)
    }

    // MARK: - Invariant 2: Intent First

    @Test func intentFirstValid() throws {
        let entry = LedgerEntry(
            phase: .execute,
            type: .cardCreate,
            intent: "learn about photosynthesis",
            diff: ["cards": DiffValue(before: 0, after: 1)]
        )
        try Invariants.validateIntentFirst(entry: entry)
    }

    @Test func intentFirstViolationThrows() {
        let entry = LedgerEntry(
            phase: .execute,
            type: .cardCreate,
            intent: "",
            diff: ["cards": DiffValue(before: 0, after: 1)]
        )
        #expect(throws: InvariantViolation.self) {
            try Invariants.validateIntentFirst(entry: entry)
        }
    }

    // MARK: - Invariant 3: Compress to Learn

    @Test func compressionReducesEntryCount() throws {
        try Invariants.validateCompression(
            originalCount: 5,
            compressedCount: 1,
            originalMeaning: Set(["photosynthesis"]),
            compressedMeaning: Set(["photosynthesis"])
        )
    }

    @Test func compressionIncreasesCountThrows() {
        #expect(throws: InvariantViolation.self) {
            try Invariants.validateCompression(
                originalCount: 5,
                compressedCount: 10,
                originalMeaning: Set(["photosynthesis"]),
                compressedMeaning: Set(["photosynthesis"])
            )
        }
    }

    // MARK: - Invariant 4: Boundary on Recursion

    @Test func recursionWithinBoundary() throws {
        try Invariants.validateRecursionBoundary(iterations: 50, max: 100)
    }

    @Test func recursionExceedsBoundaryThrows() {
        #expect(throws: InvariantViolation.self) {
            try Invariants.validateRecursionBoundary(iterations: 101, max: 100)
        }
    }

    // MARK: - Invariant 5: Reversible State

    @Test func reversibleStateValid() throws {
        let entry = LedgerEntry(
            phase: .execute,
            type: .cardReview,
            intent: "review",
            diff: ["mastery": DiffValue(before: 0.5, after: 0.6)],
            reversible: true
        )
        try Invariants.validateReversible(entry: entry)
    }

    @Test func nonReversibleThrows() {
        let entry = LedgerEntry(
            phase: .execute,
            type: .cardReview,
            intent: "review",
            diff: ["mastery": DiffValue(before: 0.5, after: 0.6)],
            reversible: false
        )
        #expect(throws: InvariantViolation.self) {
            try Invariants.validateReversible(entry: entry)
        }
    }

    // MARK: - Full Validation

    @Test func fullValidationPasses() throws {
        let entry = LedgerEntry(
            phase: .execute,
            type: .cardCreate,
            intent: "create card",
            data: ["topic": "Science"],
            diff: ["cards_total": DiffValue(before: 0, after: 1)],
            reversible: true
        )
        try Invariants.validateAll(entry: entry)
    }

    // MARK: - Safety Rules

    @Test func safetyRulesActive() {
        #expect(NewtonSafety.verify())
        #expect(NewtonSafety.digitalDomainOnly)
        #expect(NewtonSafety.humanOverrideAlways)
        #expect(NewtonSafety.userTrumpsLedger)
        #expect(NewtonSafety.maxPhaseIterations == 100)
    }
}
