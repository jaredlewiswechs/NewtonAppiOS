// ConversationDetailView.swift
// Ink
//
// The chat thread view showing messages and the input bar.

import SwiftUI
import SwiftData

struct ConversationDetailView: View {
    @Environment(\.modelContext) private var context
    var conversation: Conversation
    var engine: InkEngine
    @State private var inputText = ""
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 4) {
                        ForEach(conversation.sortedMessages) { message in
                            MessageBubble(message: message)
                                .id(message.id)
                        }

                        // Streaming response
                        if engine.isGenerating {
                            if engine.currentStreamText.isEmpty {
                                TypingIndicator()
                                    .id("typing")
                            } else {
                                StreamingBubble(text: engine.currentStreamText)
                                    .id("streaming")
                            }
                        }

                        // Error message
                        if let error = errorMessage {
                            Text(error)
                                .font(.caption)
                                .foregroundStyle(.red)
                                .padding()
                                .id("error")
                        }
                    }
                    .padding(.vertical, 8)
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: conversation.messages.count) {
                    scrollToBottom(proxy: proxy)
                }
                .onChange(of: engine.currentStreamText) {
                    scrollToBottom(proxy: proxy)
                }
                .onChange(of: engine.isGenerating) {
                    scrollToBottom(proxy: proxy)
                }
            }

            Divider()

            InputBar(
                text: $inputText,
                isGenerating: engine.isGenerating,
                onSend: sendMessage
            )
        }
        .navigationTitle(conversation.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func scrollToBottom(proxy: ScrollViewProxy) {
        withAnimation(.easeOut(duration: 0.2)) {
            if engine.isGenerating {
                if engine.currentStreamText.isEmpty {
                    proxy.scrollTo("typing", anchor: .bottom)
                } else {
                    proxy.scrollTo("streaming", anchor: .bottom)
                }
            } else if let lastMessage = conversation.sortedMessages.last {
                proxy.scrollTo(lastMessage.id, anchor: .bottom)
            }
        }
    }

    private func sendMessage() {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        inputText = ""
        errorMessage = nil

        Task {
            do {
                try await engine.send(message: text, in: conversation, context: context)
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}

// MARK: - Streaming Bubble

private struct StreamingBubble: View {
    let text: String

    var body: some View {
        HStack {
            Text(LocalizedStringKey(text))
                .font(.body)
                .foregroundStyle(.primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .textSelection(.enabled)

            Spacer(minLength: 40)
        }
        .padding(.horizontal)
        .padding(.vertical, 2)
    }
}
