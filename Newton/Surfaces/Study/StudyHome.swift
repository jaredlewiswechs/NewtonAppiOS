// StudyHome.swift
// Newton
//
// Main study dashboard — total cards, active topics, mastery percentages,
// streak counter, "Start Studying" button.

import SwiftUI

/// The Study surface home dashboard.
struct StudyHome: View {
    @Environment(NewtonCore.self) private var core
    @State private var cards: [Card] = []
    @State private var topics: [Topic] = []
    @State private var studyStreak: Int = 0
    @State private var isStudying = false
    @State private var isCreatingCard = false
    @State private var isBrowsingTopics = false
    @State private var isAITutorOpen = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: NewtonTheme.Spacing.lg) {
                    // Stats overview
                    statsSection

                    // Quick actions
                    actionButtons

                    // Topic mastery
                    if !topics.isEmpty {
                        topicMasterySection
                    }

                    // Recent activity
                    recentActivitySection
                }
                .padding(NewtonTheme.Spacing.md)
            }
            .navigationTitle("Study")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button("Create Card", systemImage: "plus.rectangle") {
                            isCreatingCard = true
                        }
                        Button("Browse Topics", systemImage: "folder") {
                            isBrowsingTopics = true
                        }
                        Button("AI Tutor", systemImage: "brain") {
                            isAITutorOpen = true
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .fullScreenCover(isPresented: $isStudying) {
                CardReview(cards: cards)
                    .environment(core)
            }
            .sheet(isPresented: $isCreatingCard) {
                CardCreate()
                    .environment(core)
            }
            .sheet(isPresented: $isBrowsingTopics) {
                TopicBrowser(topics: $topics)
                    .environment(core)
            }
            .sheet(isPresented: $isAITutorOpen) {
                AITutor()
                    .environment(core)
            }
            .onAppear(perform: loadData)
        }
    }

    // MARK: - Sections

    private var statsSection: some View {
        HStack(spacing: NewtonTheme.Spacing.sm) {
            StatCard(
                title: "Cards",
                value: "\(cards.count)",
                icon: "rectangle.stack",
                color: .blue
            )
            StatCard(
                title: "Mastery",
                value: "\(overallMastery)%",
                icon: "chart.line.uptrend.xyaxis",
                color: .green
            )
            StatCard(
                title: "Streak",
                value: "\(studyStreak)d",
                icon: "flame",
                color: .orange
            )
        }
    }

    private var actionButtons: some View {
        VStack(spacing: NewtonTheme.Spacing.sm) {
            Button {
                loadStudyCards()
                isStudying = true
            } label: {
                HStack {
                    Image(systemName: "play.fill")
                    Text("Start Studying")
                        .font(NewtonTheme.Typography.headline)
                }
                .frame(maxWidth: .infinity)
                .padding(NewtonTheme.Spacing.md)
                .background(NewtonTheme.Colors.primary)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: NewtonTheme.CornerRadius.medium))
            }
            .disabled(cards.isEmpty)

            HStack(spacing: NewtonTheme.Spacing.sm) {
                Button {
                    isCreatingCard = true
                } label: {
                    Label("Add Card", systemImage: "plus")
                        .frame(maxWidth: .infinity)
                        .padding(NewtonTheme.Spacing.sm)
                }
                .buttonStyle(.bordered)

                Button {
                    isAITutorOpen = true
                } label: {
                    Label("AI Tutor", systemImage: "brain")
                        .frame(maxWidth: .infinity)
                        .padding(NewtonTheme.Spacing.sm)
                }
                .buttonStyle(.bordered)
            }
        }
    }

    private var topicMasterySection: some View {
        VStack(alignment: .leading, spacing: NewtonTheme.Spacing.sm) {
            Text("Topics")
                .font(NewtonTheme.Typography.title3)

            ForEach(topics) { topic in
                HStack {
                    Circle()
                        .fill(topic.swiftUIColor)
                        .frame(width: 12, height: 12)
                    Text(topic.name)
                        .font(NewtonTheme.Typography.body)
                    Spacer()
                    Text("\(Int(topic.mastery * 100))%")
                        .font(NewtonTheme.Typography.caption)
                        .foregroundStyle(.secondary)
                    ProgressView(value: topic.mastery)
                        .frame(width: 80)
                        .tint(topic.swiftUIColor)
                }
                .padding(.vertical, NewtonTheme.Spacing.xxs)
            }
        }
        .glassCard()
    }

    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: NewtonTheme.Spacing.sm) {
            Text("Recent Activity")
                .font(NewtonTheme.Typography.title3)

            let recentEntries = core.ledger.recentEntries(count: 5)
            if recentEntries.isEmpty {
                Text("No activity yet. Start studying to track your progress.")
                    .font(NewtonTheme.Typography.body)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(recentEntries) { entry in
                    HStack {
                        Image(systemName: iconForEntryType(entry.type))
                            .foregroundStyle(.secondary)
                        Text(entry.intent)
                            .font(NewtonTheme.Typography.callout)
                            .lineLimit(1)
                        Spacer()
                        Text(entry.timestamp, style: .relative)
                            .font(NewtonTheme.Typography.caption2)
                            .foregroundStyle(.tertiary)
                    }
                }
            }
        }
        .glassCard()
    }

    // MARK: - Computed

    private var overallMastery: Int {
        guard !cards.isEmpty else { return 0 }
        let avg = cards.reduce(0.0) { $0 + $1.mastery } / Double(cards.count)
        return Int(avg * 100)
    }

    // MARK: - Data Loading

    private func loadData() {
        let reader = LedgerReader(ledger: core.ledger)
        cards = reader.reconstructCards()
        topics = reader.reconstructTopics()
        studyStreak = MasteryTracker().studyStreak(entries: core.ledger.entries)
    }

    private func loadStudyCards() {
        cards = core.lyra.getNextCards(from: core.ledger, count: 20)
    }

    private func iconForEntryType(_ type: EntryType) -> String {
        switch type {
        case .cardCreate: return "plus.rectangle"
        case .cardReview: return "checkmark.circle"
        case .cardEdit: return "pencil"
        case .cardDelete: return "trash"
        case .queryAsk: return "questionmark.bubble"
        case .queryResponse: return "text.bubble"
        case .codeRun: return "play"
        case .codeResult: return "terminal"
        case .learnEvent: return "brain"
        case .learnCompressed: return "arrow.down.right.and.arrow.up.left"
        case .journalEntry: return "book"
        case .connection: return "link"
        case .systemCompress: return "archivebox"
        case .stateSnapshot: return "camera"
        }
    }
}

/// A small stat card for the dashboard.
struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: NewtonTheme.Spacing.xxs) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            Text(value)
                .font(NewtonTheme.Typography.title2)
            Text(title)
                .font(NewtonTheme.Typography.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .glassCard()
    }
}
