// Ledger.swift
// Newton
//
// Append-only, diff-based, single-file state store.
// The Ledger IS the user's cognitive history.

import Foundation
import Observation

/// Context summary built from the Ledger for AI prompts.
struct LedgerContext: Sendable {
    let summary: String
    let masteryMap: [String: Double]
    let recentErrors: [String]
    let totalEntries: Int
}

/// The Ledger — Newton's single-file, append-only, diff-based state store.
///
/// Design principles:
/// - No files, no folders, no databases. One `.newton` file per user.
/// - Append-only. New data is appended as diffs. Nothing is overwritten.
/// - Replayable. Can be replayed from line 0 to reconstruct any historical state.
/// - Human-readable. JSON Lines format.
/// - Portable. Export, import, AirDrop. It's one file.
@Observable
@MainActor
final class Ledger {

    /// All entries in chronological order.
    private(set) var entries: [LedgerEntry] = []

    /// File URL for persistent storage.
    private let fileURL: URL

    /// Snapshot interval — write a full snapshot every N entries.
    let snapshotInterval: Int

    init(
        filename: String = "newton.jsonl",
        snapshotInterval: Int = 100
    ) {
        let documentsDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        self.fileURL = documentsDir.appendingPathComponent(filename)
        self.snapshotInterval = snapshotInterval
        loadFromDisk()
    }

    /// For testing — create a Ledger with a specific URL.
    init(fileURL: URL, snapshotInterval: Int = 100) {
        self.fileURL = fileURL
        self.snapshotInterval = snapshotInterval
        loadFromDisk()
    }

    // MARK: - Append (Invariant 1: Diffs Only)

    /// Append a new entry to the Ledger. Never mutates existing entries.
    func append(_ entry: LedgerEntry) {
        // Validate invariants before appending
        do {
            try Invariants.validateAll(entry: entry)
        } catch {
            // Log violation but still append — user intent trumps (Safety Rule)
            print("[LEDGER] Invariant warning: \(error)")
        }

        entries.append(entry)
        appendToDisk(entry)

        // Check if we need a snapshot
        if entries.count % snapshotInterval == 0 {
            writeSnapshot()
        }
    }

    // MARK: - Read State

    /// Get all entries of a specific type.
    func entries(ofType type: EntryType) -> [LedgerEntry] {
        entries.filter { $0.type == type }
    }

    /// Get all entries for a specific parent chain.
    func chain(from parentId: UUID) -> [LedgerEntry] {
        var chain: [LedgerEntry] = []
        var currentId: UUID? = parentId
        while let id = currentId {
            if let entry = entries.first(where: { $0.id == id }) {
                chain.append(entry)
                currentId = entry.parentId
            } else {
                break
            }
        }
        return chain.reversed()
    }

    /// Get entries within a date range.
    func entries(from start: Date, to end: Date) -> [LedgerEntry] {
        entries.filter { $0.timestamp >= start && $0.timestamp <= end }
    }

    /// Get the most recent N entries.
    func recentEntries(count: Int) -> [LedgerEntry] {
        Array(entries.suffix(count))
    }

    // MARK: - State Reconstruction (Invariant 5: Reversible State)

    /// Reconstruct state at a specific point in time by replaying diffs.
    func stateAt(timestamp: Date) -> [LedgerEntry] {
        entries.filter { $0.timestamp <= timestamp }
    }

    /// Reconstruct state at a specific entry by replaying all diffs up to that point.
    func stateAt(entryId: UUID) -> [LedgerEntry] {
        guard let index = entries.firstIndex(where: { $0.id == entryId }) else {
            return []
        }
        return Array(entries.prefix(through: index))
    }

    /// Undo the last entry by creating a reverse diff.
    func undoLast() -> LedgerEntry? {
        guard let last = entries.last, last.reversible else { return nil }

        // Create a reverse diff
        var reverseDiff: [String: DiffValue] = [:]
        for (key, value) in last.diff {
            reverseDiff[key] = DiffValue(before: value.after, after: value.before)
        }

        let undoEntry = LedgerEntry(
            phase: .returnComplete,
            type: last.type,
            intent: "undo: \(last.intent)",
            data: ["undone_entry_id": last.id.uuidString],
            diff: reverseDiff,
            parentId: last.id,
            reversible: true
        )

        append(undoEntry)
        return undoEntry
    }

    // MARK: - Context Building (for AI Bridge)

    /// Build a context summary for Foundation Models prompts.
    func buildContext() -> LedgerContext {
        let cardReviews = entries(ofType: .cardReview)
        let recentErrors = cardReviews.suffix(20).filter {
            $0.data["result"] == "incorrect"
        }.compactMap { $0.data["topic"] }

        var masteryMap: [String: Double] = [:]
        let learnEvents = entries(ofType: .learnEvent)
        for event in learnEvents {
            if let topic = event.data["topic"],
               let masteryStr = event.diff["mastery"]?.after,
               let mastery = Double(masteryStr) {
                masteryMap[topic] = mastery
            }
        }

        return LedgerContext(
            summary: "Student has \(entries.count) ledger entries, \(cardReviews.count) reviews completed.",
            masteryMap: masteryMap,
            recentErrors: recentErrors,
            totalEntries: entries.count
        )
    }

    // MARK: - Persistence

    private func loadFromDisk() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return }

        do {
            let data = try Data(contentsOf: fileURL)
            let lines = String(data: data, encoding: .utf8)?.components(separatedBy: "\n") ?? []
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601

            for line in lines where !line.isEmpty {
                if let lineData = line.data(using: .utf8),
                   let entry = try? decoder.decode(LedgerEntry.self, from: lineData) {
                    entries.append(entry)
                }
            }
        } catch {
            print("[LEDGER] Failed to load from disk: \(error)")
        }
    }

    private func appendToDisk(_ entry: LedgerEntry) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        do {
            let data = try encoder.encode(entry)
            if let line = String(data: data, encoding: .utf8) {
                let appendData = (line + "\n").data(using: .utf8)!
                if FileManager.default.fileExists(atPath: fileURL.path) {
                    let handle = try FileHandle(forWritingTo: fileURL)
                    handle.seekToEndOfFile()
                    handle.write(appendData)
                    handle.closeFile()
                } else {
                    try appendData.write(to: fileURL, options: .atomic)
                }
            }
        } catch {
            print("[LEDGER] Failed to write to disk: \(error)")
        }
    }

    private func writeSnapshot() {
        let snapshot = LedgerEntry(
            phase: .compress,
            type: .stateSnapshot,
            intent: "periodic state snapshot",
            data: [
                "entry_count": String(entries.count),
                "timestamp": ISO8601DateFormatter().string(from: Date())
            ],
            diff: ["entry_count": DiffValue(
                before: entries.count - snapshotInterval,
                after: entries.count
            )]
        )
        entries.append(snapshot)
        appendToDisk(snapshot)
    }

    // MARK: - Export/Import

    /// Export the entire Ledger as Data (for AirDrop / file sharing).
    func exportData() -> Data? {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let lines = entries.compactMap { entry -> String? in
            guard let data = try? encoder.encode(entry) else { return nil }
            return String(data: data, encoding: .utf8)
        }
        return lines.joined(separator: "\n").data(using: .utf8)
    }

    /// Import entries from Data.
    func importData(_ data: Data) -> Int {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let lines = String(data: data, encoding: .utf8)?.components(separatedBy: "\n") ?? []
        var imported = 0
        for line in lines where !line.isEmpty {
            if let lineData = line.data(using: .utf8),
               let entry = try? decoder.decode(LedgerEntry.self, from: lineData) {
                // Don't duplicate existing entries
                if !entries.contains(where: { $0.id == entry.id }) {
                    append(entry)
                    imported += 1
                }
            }
        }
        return imported
    }
}
