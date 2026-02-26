// ConversationListView.swift
// Ink
//
// Main sidebar showing all conversations grouped by date.

import SwiftUI
import SwiftData

struct ConversationListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Conversation.updatedAt, order: .reverse)
    private var conversations: [Conversation]
    @Binding var selectedConversation: Conversation?
    @State private var searchText = ""

    var body: some View {
        List(selection: $selectedConversation) {
            if filteredConversations.isEmpty {
                ContentUnavailableView(
                    "No Conversations",
                    systemImage: "bubble.left.and.bubble.right",
                    description: Text("Start a new conversation to get going.")
                )
            } else {
                ForEach(groupedSections, id: \.title) { section in
                    Section(section.title) {
                        ForEach(section.conversations) { conversation in
                            NavigationLink(value: conversation) {
                                ConversationCell(conversation: conversation)
                            }
                        }
                        .onDelete { indexSet in
                            deleteConversations(indexSet, in: section.conversations)
                        }
                    }
                }
            }
        }
        .navigationTitle("Ink")
        .searchable(text: $searchText, prompt: "Search conversations")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: newConversation) {
                    Image(systemName: "square.and.pencil")
                }
            }
            ToolbarItem(placement: .navigationBarLeading) {
                NavigationLink(destination: SettingsView()) {
                    Image(systemName: "gear")
                }
            }
        }
    }

    // MARK: - Computed

    private var filteredConversations: [Conversation] {
        if searchText.isEmpty {
            return conversations
        }
        let query = searchText.lowercased()
        return conversations.filter { conversation in
            conversation.title.lowercased().contains(query) ||
            conversation.messages.contains { $0.content.lowercased().contains(query) }
        }
    }

    private var groupedSections: [ConversationSection] {
        DateGrouping.group(filteredConversations)
    }

    // MARK: - Actions

    private func newConversation() {
        let conversation = Conversation()
        context.insert(conversation)
        try? context.save()
        selectedConversation = conversation
    }

    private func deleteConversations(_ indexSet: IndexSet, in sectionConversations: [Conversation]) {
        for index in indexSet {
            let conversation = sectionConversations[index]
            if selectedConversation?.id == conversation.id {
                selectedConversation = nil
            }
            context.delete(conversation)
        }
        try? context.save()
    }
}

// MARK: - Conversation Cell

private struct ConversationCell: View {
    let conversation: Conversation

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(conversation.title)
                    .font(.headline)
                    .lineLimit(1)
                Spacer()
                Text(conversation.updatedAt, style: .relative)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if !conversation.preview.isEmpty {
                Text(conversation.preview)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 2)
        .contextMenu {
            Button(role: .destructive) {
                // Deletion handled by swipe
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}
