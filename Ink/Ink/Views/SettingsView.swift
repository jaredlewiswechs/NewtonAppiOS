// SettingsView.swift
// Ink
//
// App settings: system prompt, conversation management, about.

import SwiftUI
import SwiftData

struct SettingsView: View {
    @AppStorage("ink_system_prompt") private var systemPrompt = ""
    @AppStorage("ink_response_style") private var responseStyle = 0.5
    @Environment(\.modelContext) private var context
    @Query private var conversations: [Conversation]
    @State private var showDeleteConfirmation = false
    @State private var showExportSheet = false
    @State private var exportURL: URL?

    var body: some View {
        Form {
            Section("AI Behavior") {
                VStack(alignment: .leading, spacing: 8) {
                    Text("System Prompt")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    TextField(
                        "Optional instructions for the AI...",
                        text: $systemPrompt,
                        axis: .vertical
                    )
                    .lineLimit(3...8)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Response Style")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    HStack {
                        Text("Focused")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Slider(value: $responseStyle, in: 0...1)
                        Text("Creative")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Section("Conversations") {
                HStack {
                    Text("Total Conversations")
                    Spacer()
                    Text("\(conversations.count)")
                        .foregroundStyle(.secondary)
                }

                Button("Export All Conversations") {
                    exportConversations()
                }

                Button("Delete All Conversations", role: .destructive) {
                    showDeleteConfirmation = true
                }
            }

            Section("About") {
                HStack {
                    Text("Version")
                    Spacer()
                    Text("1.0")
                        .foregroundStyle(.secondary)
                }

                Text("All conversations are stored on this device. Nothing is sent to any server, ever.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Delete All Conversations?", isPresented: $showDeleteConfirmation) {
            Button("Delete", role: .destructive) {
                deleteAllConversations()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This can't be undone. All conversations will be permanently deleted.")
        }
        .sheet(isPresented: $showExportSheet) {
            if let url = exportURL {
                ShareSheet(items: [url])
            }
        }
    }

    private func deleteAllConversations() {
        for conversation in conversations {
            context.delete(conversation)
        }
        try? context.save()
    }

    private func exportConversations() {
        let url = Exporter.export(conversations: conversations)
        if let url {
            exportURL = url
            showExportSheet = true
        }
    }
}

// MARK: - Share Sheet

private struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
