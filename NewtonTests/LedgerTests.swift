// LedgerTests.swift
// NewtonTests
//
// Tests for the Ledger — the sacred, append-only state store.

import Testing
import Foundation
@testable import Newton

struct LedgerTests {

    // MARK: - Ledger Entry

    @Test func entryCreation() {
        let entry = LedgerEntry(
            phase: .capture,
            type: .cardCreate,
            intent: "learn photosynthesis",
            data: [
                "topic": "Science",
                "question": "What is photosynthesis?",
                "answer": "The process by which plants convert light energy to chemical energy."
            ],
            diff: ["cards_total": DiffValue(before: 0, after: 1)]
        )

        #expect(entry.type == .cardCreate)
        #expect(entry.intent == "learn photosynthesis")
        #expect(entry.reversible == true)
        #expect(entry.compressed == false)
        #expect(entry.data["topic"] == "Science")
        #expect(entry.diff["cards_total"]?.after == "1")
    }

    @Test func diffValueTypes() {
        let stringDiff = DiffValue(before: "old", after: "new")
        #expect(stringDiff.before == "old")
        #expect(stringDiff.after == "new")

        let intDiff = DiffValue(before: 5, after: 10)
        #expect(intDiff.before == "5")
        #expect(intDiff.after == "10")

        let doubleDiff = DiffValue(before: 0.5, after: 0.8)
        #expect(doubleDiff.before == "0.5")
        #expect(doubleDiff.after == "0.8")
    }

    // MARK: - Ledger Append

    @MainActor
    @Test func ledgerAppend() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("test_\(UUID().uuidString).jsonl")
        let ledger = Ledger(fileURL: url)

        let entry = LedgerEntry(
            phase: .execute,
            type: .cardCreate,
            intent: "create test card",
            data: ["question": "Test?", "answer": "Yes"],
            diff: ["cards": DiffValue(before: 0, after: 1)]
        )

        ledger.append(entry)
        #expect(ledger.entries.count == 1)
        #expect(ledger.entries.first?.id == entry.id)

        try? FileManager.default.removeItem(at: url)
    }

    @MainActor
    @Test func ledgerAppendOnly() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("test_\(UUID().uuidString).jsonl")
        let ledger = Ledger(fileURL: url)

        for i in 0..<5 {
            let entry = LedgerEntry(
                phase: .execute,
                type: .cardCreate,
                intent: "create card \(i)",
                diff: ["cards": DiffValue(before: i, after: i + 1)]
            )
            ledger.append(entry)
        }

        #expect(ledger.entries.count == 5)

        try? FileManager.default.removeItem(at: url)
    }

    // MARK: - Ledger Query

    @MainActor
    @Test func ledgerFilterByType() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("test_\(UUID().uuidString).jsonl")
        let ledger = Ledger(fileURL: url)

        ledger.append(LedgerEntry(phase: .execute, type: .cardCreate, intent: "create", diff: ["a": DiffValue(before: 0, after: 1)]))
        ledger.append(LedgerEntry(phase: .execute, type: .cardReview, intent: "review", diff: ["b": DiffValue(before: 0, after: 1)]))
        ledger.append(LedgerEntry(phase: .execute, type: .cardCreate, intent: "create 2", diff: ["c": DiffValue(before: 0, after: 1)]))

        let creates = ledger.entries(ofType: .cardCreate)
        #expect(creates.count == 2)

        let reviews = ledger.entries(ofType: .cardReview)
        #expect(reviews.count == 1)

        try? FileManager.default.removeItem(at: url)
    }

    @MainActor
    @Test func ledgerRecentEntries() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("test_\(UUID().uuidString).jsonl")
        let ledger = Ledger(fileURL: url)

        for i in 0..<10 {
            ledger.append(LedgerEntry(phase: .execute, type: .cardCreate, intent: "card \(i)", diff: ["n": DiffValue(before: i, after: i + 1)]))
        }

        let recent = ledger.recentEntries(count: 3)
        #expect(recent.count == 3)
        #expect(recent.first?.intent == "card 7")

        try? FileManager.default.removeItem(at: url)
    }

    // MARK: - Reversible State

    @MainActor
    @Test func ledgerUndoLast() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("test_\(UUID().uuidString).jsonl")
        let ledger = Ledger(fileURL: url)

        let entry = LedgerEntry(
            phase: .execute,
            type: .cardCreate,
            intent: "create card",
            diff: ["mastery": DiffValue(before: 0.5, after: 0.6)]
        )
        ledger.append(entry)

        let undoEntry = ledger.undoLast()
        #expect(undoEntry != nil)
        #expect(undoEntry?.intent.hasPrefix("undo:") == true)
        #expect(undoEntry?.diff["mastery"]?.before == "0.6")
        #expect(undoEntry?.diff["mastery"]?.after == "0.5")
        #expect(ledger.entries.count == 2)

        try? FileManager.default.removeItem(at: url)
    }

    // MARK: - State Reconstruction

    @MainActor
    @Test func stateAtEntryId() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("test_\(UUID().uuidString).jsonl")
        let ledger = Ledger(fileURL: url)

        var ids: [UUID] = []
        for i in 0..<5 {
            let entry = LedgerEntry(phase: .execute, type: .cardCreate, intent: "card \(i)", diff: ["n": DiffValue(before: i, after: i + 1)])
            ledger.append(entry)
            ids.append(entry.id)
        }

        let stateAt2 = ledger.stateAt(entryId: ids[2])
        #expect(stateAt2.count == 3)

        try? FileManager.default.removeItem(at: url)
    }

    // MARK: - Export/Import

    @MainActor
    @Test func exportImportRoundTrip() {
        let url1 = FileManager.default.temporaryDirectory.appendingPathComponent("test_\(UUID().uuidString).jsonl")
        let ledger1 = Ledger(fileURL: url1)

        ledger1.append(LedgerEntry(phase: .execute, type: .cardCreate, intent: "card 1", data: ["q": "test"], diff: ["n": DiffValue(before: 0, after: 1)]))
        ledger1.append(LedgerEntry(phase: .execute, type: .cardCreate, intent: "card 2", data: ["q": "test2"], diff: ["n": DiffValue(before: 1, after: 2)]))

        let exported = ledger1.exportData()
        #expect(exported != nil)

        let url2 = FileManager.default.temporaryDirectory.appendingPathComponent("test_\(UUID().uuidString).jsonl")
        let ledger2 = Ledger(fileURL: url2)
        let imported = ledger2.importData(exported!)
        #expect(imported == 2)
        #expect(ledger2.entries.count == 2)

        try? FileManager.default.removeItem(at: url1)
        try? FileManager.default.removeItem(at: url2)
    }

    // MARK: - Context Building

    @MainActor
    @Test func buildContext() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("test_\(UUID().uuidString).jsonl")
        let ledger = Ledger(fileURL: url)

        ledger.append(LedgerEntry(
            phase: .execute, type: .cardReview, intent: "review",
            data: ["card_id": "abc", "result": "correct", "topic": "Science"],
            diff: ["mastery": DiffValue(before: 0.5, after: 0.6)]
        ))

        let context = ledger.buildContext()
        #expect(context.totalEntries == 1)
        #expect(context.summary.contains("1 ledger entries"))

        try? FileManager.default.removeItem(at: url)
    }
}
