// InkApp.swift
// Ink
//
// A persistent, conversational, offline AI client for Apple Foundation Models.

import SwiftUI
import SwiftData

@main
struct InkApp: App {
    @State private var engine = InkEngine()

    var body: some Scene {
        WindowGroup {
            ContentView(engine: engine)
                .onAppear {
                    engine.prewarm()
                }
        }
        .modelContainer(for: [Conversation.self, Message.self])
    }
}

// MARK: - Root Content View

struct ContentView: View {
    var engine: InkEngine
    @State private var selectedConversation: Conversation?

    var body: some View {
        Group {
            if engine.isAvailable {
                NavigationSplitView {
                    ConversationListView(selectedConversation: $selectedConversation)
                } detail: {
                    if let conversation = selectedConversation {
                        ConversationDetailView(
                            conversation: conversation,
                            engine: engine
                        )
                    } else {
                        EmptyStateView()
                    }
                }
            } else {
                UnavailableView(reason: engine.unavailabilityReason)
            }
        }
    }
}

// MARK: - Unavailable View

private struct UnavailableView: View {
    let reason: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "brain")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)

            Text("Ink requires Apple Intelligence")
                .font(.title3)
                .fontWeight(.semibold)

            Text(reason)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}
