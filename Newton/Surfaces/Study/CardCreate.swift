// CardCreate.swift
// Newton
//
// Manual + AI card creation interface.

import SwiftUI

/// Card creation view — manual entry or AI-generated cards.
struct CardCreate: View {
    @Environment(NewtonCore.self) private var core
    @Environment(\.dismiss) private var dismiss

    @State private var topic: String = ""
    @State private var question: String = ""
    @State private var answer: String = ""
    @State private var aiTopic: String = ""
    @State private var aiCount: Int = 5
    @State private var isGenerating = false
    @State private var generatedCards: [(question: String, answer: String)] = []
    @State private var selectedTab = 0

    var body: some View {
        NavigationStack {
            TabView(selection: $selectedTab) {
                manualCreateView
                    .tabItem {
                        Label("Manual", systemImage: "pencil")
                    }
                    .tag(0)

                aiGenerateView
                    .tabItem {
                        Label("AI Generate", systemImage: "brain")
                    }
                    .tag(1)
            }
            .navigationTitle("Create Cards")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    // MARK: - Manual Create

    private var manualCreateView: some View {
        Form {
            Section("Topic") {
                TextField("Topic (e.g., Science, History)", text: $topic)
            }

            Section("Card Content") {
                TextField("Question", text: $question, axis: .vertical)
                    .lineLimit(3...6)
                TextField("Answer", text: $answer, axis: .vertical)
                    .lineLimit(3...6)
            }

            Section {
                Button("Create Card") {
                    createCard()
                }
                .disabled(question.isEmpty || answer.isEmpty)
            }
        }
    }

    // MARK: - AI Generate

    private var aiGenerateView: some View {
        Form {
            Section("Topic") {
                TextField("What topic should the cards cover?", text: $aiTopic)
            }

            Section("Settings") {
                Stepper("Number of cards: \(aiCount)", value: $aiCount, in: 1...20)
            }

            Section {
                Button {
                    generateCards()
                } label: {
                    if isGenerating {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                    } else {
                        Text("Generate with AI")
                            .frame(maxWidth: .infinity)
                    }
                }
                .disabled(aiTopic.isEmpty || isGenerating || !core.bridge.isAvailable)

                if !core.bridge.isAvailable {
                    Text("AI generation requires Apple Intelligence.")
                        .font(NewtonTheme.Typography.caption)
                        .foregroundStyle(.secondary)
                }
            }

            if !generatedCards.isEmpty {
                Section("Generated Cards") {
                    ForEach(Array(generatedCards.enumerated()), id: \.offset) { index, card in
                        VStack(alignment: .leading, spacing: NewtonTheme.Spacing.xxs) {
                            Text("Q: \(card.question)")
                                .font(NewtonTheme.Typography.body)
                            Text("A: \(card.answer)")
                                .font(NewtonTheme.Typography.callout)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, NewtonTheme.Spacing.xxs)
                    }

                    Button("Add All to Deck") {
                        addGeneratedCards()
                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
    }

    // MARK: - Actions

    private func createCard() {
        let entry = LedgerEntry(
            phase: .execute,
            type: .cardCreate,
            intent: "create flashcard about \(topic)",
            data: [
                "topic": topic.isEmpty ? "General" : topic,
                "question": question,
                "answer": answer,
                "source": Card.CardSource.userCreated.rawValue
            ],
            diff: [
                "cards_total": DiffValue(before: "0", after: "1")
            ]
        )
        core.ledger.append(entry)
        Haptics.success()

        // Reset fields
        question = ""
        answer = ""
    }

    private func generateCards() {
        guard core.bridge.isAvailable else { return }
        isGenerating = true

        Task {
            let intent = NewtonIntent(
                goal: "Generate flashcards about \(aiTopic)",
                source: .study,
                query: PromptBuilder().buildCardGenerationPrompt(
                    topic: aiTopic,
                    count: aiCount,
                    existingCards: []
                )
            )
            let response = await core.bridge.process(
                intent: intent,
                ledgerContext: core.ledger.buildContext()
            )

            let parser = ResponseParser()
            generatedCards = parser.parseCards(responseText: response.text, topic: aiTopic)
            isGenerating = false
        }
    }

    private func addGeneratedCards() {
        let topicName = aiTopic.isEmpty ? "General" : aiTopic
        for card in generatedCards {
            let entry = LedgerEntry(
                phase: .execute,
                type: .cardCreate,
                intent: "AI-generated card about \(topicName)",
                data: [
                    "topic": topicName,
                    "question": card.question,
                    "answer": card.answer,
                    "source": Card.CardSource.aiGenerated.rawValue
                ],
                diff: [
                    "cards_total": DiffValue(before: "0", after: "1")
                ]
            )
            core.ledger.append(entry)
        }
        Haptics.success()
    }
}
