// Timeline.swift
// Newton
//
// Chronological Ledger browser. Scroll through cognitive history.
// Tap any point to see full state at that moment.

import SwiftUI

/// Chronological view of all Ledger activity.
struct Timeline: View {
    @Environment(NewtonCore.self) private var core
    @State private var selectedEntry: LedgerEntry?
    @State private var filterType: EntryType?

    var body: some View {
        VStack(spacing: 0) {
            // Filter bar
            filterBar

            // Timeline entries
            List {
                let filteredEntries = filteredEntries
                if filteredEntries.isEmpty {
                    ContentUnavailableView(
                        "No Activity",
                        systemImage: "clock",
                        description: Text("Your activity history will appear here.")
                    )
                } else {
                    ForEach(groupedByDate(filteredEntries), id: \.0) { date, entries in
                        Section(header: Text(date, style: .date)) {
                            ForEach(entries) { entry in
                                timelineRow(entry)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Timeline")
        .sheet(item: $selectedEntry) { entry in
            entryDetail(entry)
        }
    }

    // MARK: - Components

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: NewtonTheme.Spacing.xs) {
                FilterChip(label: "All", isSelected: filterType == nil) {
                    filterType = nil
                }
                FilterChip(label: "Reviews", isSelected: filterType == .cardReview) {
                    filterType = .cardReview
                }
                FilterChip(label: "Cards", isSelected: filterType == .cardCreate) {
                    filterType = .cardCreate
                }
                FilterChip(label: "AI", isSelected: filterType == .queryAsk) {
                    filterType = .queryAsk
                }
                FilterChip(label: "Journal", isSelected: filterType == .journalEntry) {
                    filterType = .journalEntry
                }
                FilterChip(label: "Code", isSelected: filterType == .codeRun) {
                    filterType = .codeRun
                }
            }
            .padding(.horizontal, NewtonTheme.Spacing.md)
            .padding(.vertical, NewtonTheme.Spacing.xs)
        }
    }

    private func timelineRow(_ entry: LedgerEntry) -> some View {
        Button {
            selectedEntry = entry
        } label: {
            HStack(spacing: NewtonTheme.Spacing.sm) {
                Image(systemName: iconForType(entry.type))
                    .frame(width: 24)
                    .foregroundStyle(colorForType(entry.type))

                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.intent)
                        .font(NewtonTheme.Typography.body)
                        .lineLimit(1)
                    Text("Phase \(entry.phase.rawValue): \(entry.phase.label)")
                        .font(NewtonTheme.Typography.caption2)
                        .foregroundStyle(.tertiary)
                }

                Spacer()

                Text(entry.timestamp, style: .time)
                    .font(NewtonTheme.Typography.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .buttonStyle(.plain)
    }

    private func entryDetail(_ entry: LedgerEntry) -> some View {
        NavigationStack {
            List {
                Section("Entry") {
                    LabeledContent("Type", value: entry.type.rawValue)
                    LabeledContent("Phase", value: entry.phase.label)
                    LabeledContent("Intent", value: entry.intent)
                    LabeledContent("Time", value: entry.timestamp.formatted())
                }

                Section("Data") {
                    ForEach(Array(entry.data.sorted(by: { $0.key < $1.key })), id: \.key) { key, value in
                        LabeledContent(key, value: value)
                    }
                }

                if !entry.diff.isEmpty {
                    Section("Changes (Diff)") {
                        ForEach(Array(entry.diff.sorted(by: { $0.key < $1.key })), id: \.key) { key, diff in
                            VStack(alignment: .leading) {
                                Text(key)
                                    .font(NewtonTheme.Typography.caption)
                                    .foregroundStyle(.secondary)
                                HStack {
                                    Text(diff.before)
                                        .foregroundStyle(.red)
                                    Image(systemName: "arrow.right")
                                        .font(.caption)
                                    Text(diff.after)
                                        .foregroundStyle(.green)
                                }
                                .font(NewtonTheme.Typography.monospaced)
                            }
                        }
                    }
                }

                Section("Metadata") {
                    LabeledContent("ID", value: entry.id.uuidString.prefix(8).description)
                    LabeledContent("Reversible", value: entry.reversible ? "Yes" : "No")
                    LabeledContent("Compressed", value: entry.compressed ? "Yes" : "No")
                    if let parentId = entry.parentId {
                        LabeledContent("Parent", value: parentId.uuidString.prefix(8).description)
                    }
                }
            }
            .navigationTitle("Entry Detail")
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.large])
    }

    // MARK: - Helpers

    private var filteredEntries: [LedgerEntry] {
        if let filter = filterType {
            return core.ledger.entries(ofType: filter)
        }
        return core.ledger.entries.filter { $0.type != .stateSnapshot }
    }

    private func groupedByDate(_ entries: [LedgerEntry]) -> [(Date, [LedgerEntry])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: entries) { entry in
            calendar.startOfDay(for: entry.timestamp)
        }
        return grouped.sorted { $0.key > $1.key }
    }

    private func iconForType(_ type: EntryType) -> String {
        switch type {
        case .cardCreate: return "plus.rectangle"
        case .cardReview: return "checkmark.circle"
        case .cardEdit: return "pencil"
        case .cardDelete: return "trash"
        case .queryAsk: return "questionmark.bubble"
        case .queryResponse: return "text.bubble"
        case .codeRun: return "play"
        case .codeResult: return "terminal"
        case .learnEvent: return "brain"
        case .learnCompressed: return "arrow.down.right.and.arrow.up.left"
        case .journalEntry: return "book"
        case .connection: return "link"
        case .systemCompress: return "archivebox"
        case .stateSnapshot: return "camera"
        }
    }

    private func colorForType(_ type: EntryType) -> Color {
        switch type {
        case .cardCreate, .cardEdit: return .blue
        case .cardReview: return .green
        case .cardDelete: return .red
        case .queryAsk, .queryResponse: return .purple
        case .codeRun, .codeResult: return .mint
        case .learnEvent, .learnCompressed: return .orange
        case .journalEntry: return .indigo
        case .connection: return .cyan
        case .systemCompress, .stateSnapshot: return .secondary
        }
    }
}

/// A filter chip button.
struct FilterChip: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(NewtonTheme.Typography.caption)
                .padding(.horizontal, NewtonTheme.Spacing.sm)
                .padding(.vertical, NewtonTheme.Spacing.xxs)
                .background(isSelected ? NewtonTheme.Colors.primary : Color.secondary.opacity(0.15))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
