// AITutor.swift
// Newton
//
// Open prompt AI interface. Ask anything. Response generated on-device.
// Conversation context maintained within session.

import SwiftUI

/// A single message in the AI tutor conversation.
struct TutorMessage: Identifiable {
    let id = UUID()
    let text: String
    let isUser: Bool
    let timestamp: Date = Date()
}

/// The AI Tutor — open prompt interface for asking questions.
struct AITutor: View {
    @Environment(NewtonCore.self) private var core
    @Environment(\.dismiss) private var dismiss

    @State private var messages: [TutorMessage] = []
    @State private var inputText: String = ""
    @State private var isThinking = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Message list
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: NewtonTheme.Spacing.sm) {
                            if messages.isEmpty {
                                welcomeMessage
                            }

                            ForEach(messages) { message in
                                MessageBubble(message: message)
                                    .id(message.id)
                            }

                            if isThinking {
                                thinkingIndicator
                            }
                        }
                        .padding(NewtonTheme.Spacing.md)
                    }
                    .onChange(of: messages.count) {
                        if let last = messages.last {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                }

                Divider()

                // Input bar
                inputBar
            }
            .navigationTitle("AI Tutor")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    // MARK: - Components

    private var welcomeMessage: some View {
        VStack(spacing: NewtonTheme.Spacing.sm) {
            Image(systemName: "brain")
                .font(.system(size: 44))
                .foregroundStyle(NewtonTheme.Colors.primary)

            Text("Ask me anything")
                .font(NewtonTheme.Typography.title3)

            if core.bridge.isAvailable {
                Text("I'm your personal AI tutor, running entirely on your device. Ask about any topic you're studying.")
                    .font(NewtonTheme.Typography.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            } else {
                Text("AI tutor requires Apple Intelligence. Your device doesn't support it, but you can still use all other Newton features.")
                    .font(NewtonTheme.Typography.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(NewtonTheme.Spacing.xl)
    }

    private var thinkingIndicator: some View {
        HStack(spacing: NewtonTheme.Spacing.xs) {
            ProgressView()
            Text("Thinking...")
                .font(NewtonTheme.Typography.caption)
                .foregroundStyle(.secondary)
        }
        .padding(NewtonTheme.Spacing.sm)
    }

    private var inputBar: some View {
        HStack(spacing: NewtonTheme.Spacing.sm) {
            TextField("Ask a question...", text: $inputText, axis: .vertical)
                .lineLimit(1...4)
                .textFieldStyle(.roundedBorder)

            Button {
                sendMessage()
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.title2)
                    .foregroundStyle(
                        inputText.isEmpty ? .secondary : NewtonTheme.Colors.primary
                    )
            }
            .disabled(inputText.isEmpty || isThinking)
        }
        .padding(NewtonTheme.Spacing.sm)
        .background(.bar)
    }

    // MARK: - Actions

    private func sendMessage() {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        let userMessage = TutorMessage(text: text, isUser: true)
        messages.append(userMessage)
        inputText = ""

        // Log query to Ledger
        let queryEntry = LedgerEntry(
            phase: .capture,
            type: .queryAsk,
            intent: "AI tutor question",
            data: ["query": text],
            diff: ["queries": DiffValue(before: "0", after: "1")]
        )
        core.ledger.append(queryEntry)

        // Get AI response
        isThinking = true
        Task {
            let intent = NewtonIntent(
                goal: "Answer student question",
                source: .study,
                query: text
            )
            let response = await core.bridge.process(
                intent: intent,
                ledgerContext: core.ledger.buildContext()
            )

            let aiMessage = TutorMessage(text: response.text, isUser: false)
            messages.append(aiMessage)
            isThinking = false

            // Log response to Ledger
            if let diff = response.ledgerDiff {
                core.ledger.append(diff)
            }
        }
    }
}

/// A chat message bubble.
struct MessageBubble: View {
    let message: TutorMessage

    var body: some View {
        HStack {
            if message.isUser { Spacer() }

            Text(message.text)
                .font(NewtonTheme.Typography.body)
                .padding(NewtonTheme.Spacing.sm)
                .background(
                    message.isUser
                        ? NewtonTheme.Colors.primary.opacity(0.15)
                        : Color(.secondarySystemGroupedBackground)
                )
                .clipShape(RoundedRectangle(cornerRadius: NewtonTheme.CornerRadius.medium))

            if !message.isUser { Spacer() }
        }
    }
}
