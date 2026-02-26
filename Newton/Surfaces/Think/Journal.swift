// Journal.swift
// Newton
//
// Freeform entries + AI responses. The thinking surface's primary view.

import SwiftUI

/// A journal entry with optional AI response.
struct JournalEntryItem: Identifiable {
    let id: UUID
    let text: String
    let aiResponse: String?
    let timestamp: Date
}

/// Freeform journal for thinking, reflecting, and AI dialogue.
struct Journal: View {
    @Environment(NewtonCore.self) private var core

    @State private var entries: [JournalEntryItem] = []
    @State private var newEntryText: String = ""
    @State private var isWriting = false

    var body: some View {
        VStack(spacing: 0) {
            // Entries list
            ScrollView {
                LazyVStack(alignment: .leading, spacing: NewtonTheme.Spacing.md) {
                    if entries.isEmpty {
                        emptyState
                    }

                    ForEach(entries) { entry in
                        journalEntryView(entry)
                    }
                }
                .padding(NewtonTheme.Spacing.md)
            }

            Divider()

            // Compose bar
            composeBar
        }
        .navigationTitle("Journal")
        .onAppear(perform: loadEntries)
    }

    // MARK: - Components

    private var emptyState: some View {
        VStack(spacing: NewtonTheme.Spacing.sm) {
            Image(systemName: "book")
                .font(.system(size: 44))
                .foregroundStyle(.secondary)
            Text("Start Writing")
                .font(NewtonTheme.Typography.title3)
            Text("Write your thoughts, ideas, and questions. Newton's AI will respond with connections to your learning history.")
                .font(NewtonTheme.Typography.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(NewtonTheme.Spacing.xl)
    }

    private func journalEntryView(_ entry: JournalEntryItem) -> some View {
        VStack(alignment: .leading, spacing: NewtonTheme.Spacing.sm) {
            // User entry
            VStack(alignment: .leading, spacing: NewtonTheme.Spacing.xxs) {
                Text(entry.timestamp, style: .date)
                    .font(NewtonTheme.Typography.caption)
                    .foregroundStyle(.tertiary)
                Text(entry.text)
                    .font(NewtonTheme.Typography.body)
            }
            .padding(NewtonTheme.Spacing.sm)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: NewtonTheme.CornerRadius.medium))

            // AI response
            if let aiResponse = entry.aiResponse {
                HStack(alignment: .top, spacing: NewtonTheme.Spacing.xs) {
                    Image(systemName: "brain")
                        .font(NewtonTheme.Typography.caption)
                        .foregroundStyle(NewtonTheme.Colors.primary)
                    Text(aiResponse)
                        .font(NewtonTheme.Typography.body)
                        .foregroundStyle(.secondary)
                }
                .padding(NewtonTheme.Spacing.sm)
                .background(NewtonTheme.Colors.primary.opacity(0.05))
                .clipShape(RoundedRectangle(cornerRadius: NewtonTheme.CornerRadius.medium))
            }
        }
    }

    private var composeBar: some View {
        HStack(spacing: NewtonTheme.Spacing.sm) {
            TextField("Write your thoughts...", text: $newEntryText, axis: .vertical)
                .lineLimit(1...6)
                .textFieldStyle(.roundedBorder)

            Button {
                submitEntry()
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.title2)
                    .foregroundStyle(
                        newEntryText.isEmpty ? .secondary : NewtonTheme.Colors.primary
                    )
            }
            .disabled(newEntryText.isEmpty || isWriting)
        }
        .padding(NewtonTheme.Spacing.sm)
        .background(.bar)
    }

    // MARK: - Actions

    private func loadEntries() {
        let journalEntries = core.ledger.entries(ofType: .journalEntry)
        entries = journalEntries.map { entry in
            JournalEntryItem(
                id: entry.id,
                text: entry.data["text"] ?? "",
                aiResponse: entry.data["ai_response"],
                timestamp: entry.timestamp
            )
        }
    }

    private func submitEntry() {
        let text = newEntryText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        isWriting = true

        Task {
            // Get AI response if available
            var aiResponse: String? = nil
            if core.bridge.isAvailable {
                let intent = NewtonIntent(
                    goal: "Respond to journal entry",
                    source: .think,
                    query: text
                )
                let response = await core.bridge.process(
                    intent: intent,
                    ledgerContext: core.ledger.buildContext()
                )
                aiResponse = response.text
            }

            // Log to Ledger
            var data = ["text": text]
            if let ai = aiResponse {
                data["ai_response"] = ai
            }

            let entry = LedgerEntry(
                phase: .execute,
                type: .journalEntry,
                intent: "journal entry",
                data: data,
                diff: [
                    "journal_entries": DiffValue(before: "0", after: "1")
                ]
            )
            core.ledger.append(entry)

            let item = JournalEntryItem(
                id: entry.id,
                text: text,
                aiResponse: aiResponse,
                timestamp: entry.timestamp
            )
            entries.append(item)
            newEntryText = ""
            isWriting = false
        }
    }
}
