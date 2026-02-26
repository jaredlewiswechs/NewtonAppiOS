// LedgerExporter.swift
// Newton
//
// .newton file export/import/AirDrop support.

import Foundation
import SwiftUI
import UniformTypeIdentifiers

/// UTType for .newton files.
extension UTType {
    static let newton = UTType(exportedAs: "com.parcri.newton.ledger")
}

/// A transferable .newton file for sharing via AirDrop, Files, etc.
struct NewtonDocument: FileDocument {

    static var readableContentTypes: [UTType] { [.newton, .json] }

    var data: Data

    init(data: Data) {
        self.data = data
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        self.data = data
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}

/// Handles exporting and importing Ledger data as .newton files.
@MainActor
struct LedgerExporter {

    let ledger: Ledger

    /// Export the full Ledger as a NewtonDocument for sharing.
    func exportDocument() -> NewtonDocument? {
        guard let data = ledger.exportData() else { return nil }
        return NewtonDocument(data: data)
    }

    /// Import a NewtonDocument into the Ledger.
    /// Returns the number of new entries imported.
    func importDocument(_ document: NewtonDocument) -> Int {
        ledger.importData(document.data)
    }

    /// Generate a summary of what's in the Ledger for export preview.
    func exportSummary() -> String {
        let reader = LedgerReader(ledger: ledger)
        let cards = reader.reconstructCards()
        let topics = reader.reconstructTopics()
        return """
        Newton Export Summary
        Cards: \(cards.count)
        Topics: \(topics.map(\.name).joined(separator: ", "))
        Total entries: \(ledger.entries.count)
        """
    }
}
