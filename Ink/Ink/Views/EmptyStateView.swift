// EmptyStateView.swift
// Ink
//
// Shown when no conversation is selected (iPad split view detail pane).

import SwiftUI

struct EmptyStateView: View {
    var body: some View {
        ContentUnavailableView(
            "Start a Conversation",
            systemImage: "text.bubble",
            description: Text("Select a conversation or create a new one.")
        )
    }
}
