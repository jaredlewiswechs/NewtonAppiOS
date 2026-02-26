// TopicBrowser.swift
// Newton
//
// Color-coded topic list with mastery bars.

import SwiftUI

/// Browse and manage study topics.
struct TopicBrowser: View {
    @Environment(NewtonCore.self) private var core
    @Environment(\.dismiss) private var dismiss
    @Binding var topics: [Topic]

    @State private var editingTopic: Topic?
    @State private var newTopicName: String = ""

    var body: some View {
        NavigationStack {
            List {
                if topics.isEmpty {
                    ContentUnavailableView(
                        "No Topics Yet",
                        systemImage: "folder",
                        description: Text("Topics are created automatically when you add flashcards.")
                    )
                } else {
                    ForEach(topics) { topic in
                        topicRow(topic)
                    }
                }
            }
            .navigationTitle("Topics")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(item: $editingTopic) { topic in
                topicEditor(topic)
            }
        }
    }

    // MARK: - Components

    private func topicRow(_ topic: Topic) -> some View {
        HStack(spacing: NewtonTheme.Spacing.sm) {
            Circle()
                .fill(topic.swiftUIColor)
                .frame(width: 16, height: 16)

            VStack(alignment: .leading, spacing: NewtonTheme.Spacing.xxs) {
                Text(topic.name)
                    .font(NewtonTheme.Typography.headline)
                Text("\(topic.cardCount) cards")
                    .font(NewtonTheme.Typography.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: NewtonTheme.Spacing.xxs) {
                Text("\(Int(topic.mastery * 100))%")
                    .font(NewtonTheme.Typography.callout)
                    .foregroundStyle(.secondary)
                ProgressView(value: topic.mastery)
                    .frame(width: 80)
                    .tint(topic.swiftUIColor)
            }
        }
        .padding(.vertical, NewtonTheme.Spacing.xxs)
        .contextMenu {
            Button("Rename", systemImage: "pencil") {
                newTopicName = topic.name
                editingTopic = topic
            }
        }
    }

    private func topicEditor(_ topic: Topic) -> some View {
        NavigationStack {
            Form {
                Section("Topic Name") {
                    TextField("Name", text: $newTopicName)
                }
            }
            .navigationTitle("Edit Topic")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { editingTopic = nil }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        editingTopic = nil
                    }
                }
            }
        }
    }
}
