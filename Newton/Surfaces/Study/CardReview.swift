// CardReview.swift
// Newton
//
// 3D card flip interface. Swipe right = correct, swipe left = incorrect.
// AI hint button. Progress bar showing session completion.

import SwiftUI

/// The card review session view with 3D flip and swipe gestures.
struct CardReview: View {
    @Environment(NewtonCore.self) private var core
    @Environment(\.dismiss) private var dismiss

    let cards: [Card]

    @State private var currentIndex = 0
    @State private var isFlipped = false
    @State private var offset: CGFloat = 0
    @State private var sessionResults: [(Card, Bool)] = []
    @State private var reviewStartTime: Date = Date()
    @State private var showHint = false
    @State private var hintText: String = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: NewtonTheme.Spacing.lg) {
                // Progress bar
                progressBar

                if currentIndex < cards.count {
                    // Card
                    cardView

                    // Action buttons
                    actionButtons

                    // AI Hint
                    if showHint {
                        hintView
                    }
                } else {
                    // Session complete
                    sessionSummary
                }
            }
            .padding(NewtonTheme.Spacing.md)
            .navigationTitle("Review")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Text("\(currentIndex + 1)/\(cards.count)")
                        .font(NewtonTheme.Typography.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    // MARK: - Components

    private var progressBar: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.secondary.opacity(0.2))
                    .frame(height: 8)

                RoundedRectangle(cornerRadius: 4)
                    .fill(NewtonTheme.Colors.primary)
                    .frame(
                        width: geometry.size.width * progress,
                        height: 8
                    )
                    .animation(NewtonTheme.Animation.standard, value: progress)
            }
        }
        .frame(height: 8)
    }

    private var cardView: some View {
        let card = cards[currentIndex]

        return FlippableCard(isFlipped: $isFlipped) {
            // Front: Question
            VStack(spacing: NewtonTheme.Spacing.md) {
                Text(card.topic)
                    .font(NewtonTheme.Typography.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, NewtonTheme.Spacing.sm)
                    .padding(.vertical, NewtonTheme.Spacing.xxs)
                    .background(Color(hex: card.topic.isEmpty ? "#4ECDC4" : Topic.defaultColor(for: card.topic)).opacity(0.2))
                    .clipShape(Capsule())

                Spacer()

                Text(card.question)
                    .font(NewtonTheme.Typography.title2)
                    .multilineTextAlignment(.center)

                Spacer()

                Text("Tap to reveal answer")
                    .font(NewtonTheme.Typography.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding(NewtonTheme.Spacing.xl)
            .frame(maxWidth: .infinity, maxHeight: 400)
            .glassCard()
        } back: {
            // Back: Answer
            VStack(spacing: NewtonTheme.Spacing.md) {
                Text("Answer")
                    .font(NewtonTheme.Typography.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                Text(card.answer)
                    .font(NewtonTheme.Typography.title3)
                    .multilineTextAlignment(.center)

                Spacer()
            }
            .padding(NewtonTheme.Spacing.xl)
            .frame(maxWidth: .infinity, maxHeight: 400)
            .glassCard()
        }
        .offset(x: offset)
        .gesture(
            DragGesture()
                .onChanged { gesture in
                    offset = gesture.translation.width
                }
                .onEnded { gesture in
                    if gesture.translation.width > 100 {
                        markAnswer(correct: true)
                    } else if gesture.translation.width < -100 {
                        markAnswer(correct: false)
                    }
                    withAnimation(NewtonTheme.Animation.spring) {
                        offset = 0
                    }
                }
        )
    }

    private var actionButtons: some View {
        HStack(spacing: NewtonTheme.Spacing.xl) {
            // Incorrect
            Button {
                markAnswer(correct: false)
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(NewtonTheme.Colors.error)
            }
            .accessibilityLabel("Incorrect")

            // Hint
            Button {
                requestHint()
            } label: {
                Image(systemName: "lightbulb.circle.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(NewtonTheme.Colors.warning)
            }
            .accessibilityLabel("Get hint")

            // Correct
            Button {
                markAnswer(correct: true)
            } label: {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(NewtonTheme.Colors.success)
            }
            .accessibilityLabel("Correct")
        }
        .padding(.vertical, NewtonTheme.Spacing.md)
    }

    private var hintView: some View {
        VStack(alignment: .leading, spacing: NewtonTheme.Spacing.xs) {
            Label("Hint", systemImage: "lightbulb")
                .font(NewtonTheme.Typography.caption)
                .foregroundStyle(.secondary)
            Text(hintText)
                .font(NewtonTheme.Typography.body)
        }
        .glassCard()
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    private var sessionSummary: some View {
        VStack(spacing: NewtonTheme.Spacing.lg) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 64))
                .foregroundStyle(NewtonTheme.Colors.success)

            Text("Session Complete")
                .font(NewtonTheme.Typography.title)

            let correct = sessionResults.filter(\.1).count
            let total = sessionResults.count
            let accuracy = total > 0 ? Int(Double(correct) / Double(total) * 100) : 0

            VStack(spacing: NewtonTheme.Spacing.xs) {
                Text("\(correct)/\(total) correct (\(accuracy)%)")
                    .font(NewtonTheme.Typography.title3)
            }

            Button("Done") {
                dismiss()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(NewtonTheme.Spacing.xl)
    }

    // MARK: - Computed

    private var progress: Double {
        guard !cards.isEmpty else { return 0 }
        return Double(currentIndex) / Double(cards.count)
    }

    // MARK: - Actions

    private func markAnswer(correct: Bool) {
        guard currentIndex < cards.count else { return }

        let card = cards[currentIndex]
        let timeMs = Int(Date().timeIntervalSince(reviewStartTime) * 1000)

        if correct {
            Haptics.success()
        } else {
            Haptics.error()
        }

        // Log to Ledger via LYRA
        let entry = core.lyra.processReview(
            card: card,
            correct: correct,
            timeMs: timeMs,
            ledger: core.ledger
        )
        core.ledger.append(entry)

        sessionResults.append((card, correct))

        withAnimation(NewtonTheme.Animation.standard) {
            isFlipped = false
            showHint = false
            currentIndex += 1
            reviewStartTime = Date()
        }
    }

    private func requestHint() {
        guard currentIndex < cards.count else { return }
        let card = cards[currentIndex]

        if core.bridge.isAvailable {
            Task {
                let intent = NewtonIntent(
                    goal: "Get a hint for this flashcard",
                    source: .study,
                    query: "Give a brief hint for: \(card.question)"
                )
                let response = await core.bridge.process(
                    intent: intent,
                    ledgerContext: core.ledger.buildContext()
                )
                withAnimation {
                    hintText = response.text
                    showHint = true
                }
            }
        } else {
            withAnimation {
                hintText = "Think about the key concept related to \(card.topic)."
                showHint = true
            }
        }
    }
}
