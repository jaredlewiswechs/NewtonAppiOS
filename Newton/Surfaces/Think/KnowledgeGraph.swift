// KnowledgeGraph.swift
// Newton
//
// Visual knowledge graph showing connections between concepts across all surfaces.

import SwiftUI

/// Visual concept connection graph.
struct KnowledgeGraph: View {
    @Environment(NewtonCore.self) private var core
    @State private var nodes: [KnowledgeNode] = []
    @State private var selectedNode: KnowledgeNode?

    var body: some View {
        VStack {
            if nodes.isEmpty {
                emptyState
            } else {
                graphView
            }
        }
        .navigationTitle("Knowledge Graph")
        .onAppear(perform: buildGraph)
        .sheet(item: $selectedNode) { node in
            nodeDetail(node)
        }
    }

    // MARK: - Components

    private var emptyState: some View {
        ContentUnavailableView(
            "No Connections Yet",
            systemImage: "point.3.connected.trianglepath.dotted",
            description: Text("As you study, write, and code, Newton builds connections between your concepts automatically.")
        )
    }

    private var graphView: some View {
        ScrollView([.horizontal, .vertical]) {
            ZStack {
                // Draw connections
                ForEach(nodes) { node in
                    ForEach(node.connections, id: \.self) { connectionId in
                        if let target = nodes.first(where: { $0.id == connectionId }) {
                            connectionLine(from: node, to: target)
                        }
                    }
                }

                // Draw nodes
                ForEach(nodes) { node in
                    nodeView(node)
                        .position(positionForNode(node))
                }
            }
            .frame(width: 800, height: 600)
        }
    }

    private func nodeView(_ node: KnowledgeNode) -> some View {
        Button {
            selectedNode = node
        } label: {
            VStack(spacing: NewtonTheme.Spacing.xxs) {
                Circle()
                    .fill(colorForSurface(node.surface).opacity(node.strength))
                    .frame(width: 44, height: 44)
                    .overlay {
                        Image(systemName: iconForSurface(node.surface))
                            .foregroundStyle(.white)
                    }

                Text(node.concept)
                    .font(NewtonTheme.Typography.caption2)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 80)
            }
        }
        .buttonStyle(.plain)
    }

    private func connectionLine(from: KnowledgeNode, to: KnowledgeNode) -> some View {
        let start = positionForNode(from)
        let end = positionForNode(to)

        return Path { path in
            path.move(to: start)
            path.addLine(to: end)
        }
        .stroke(Color.secondary.opacity(0.3), lineWidth: 1)
    }

    private func nodeDetail(_ node: KnowledgeNode) -> some View {
        NavigationStack {
            List {
                Section("Concept") {
                    Text(node.concept)
                        .font(NewtonTheme.Typography.headline)
                }

                Section("Source") {
                    Label(node.surface.capitalized, systemImage: iconForSurface(node.surface))
                }

                Section("Strength") {
                    ProgressView(value: node.strength)
                    Text("\(Int(node.strength * 100))% connection strength")
                        .font(NewtonTheme.Typography.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Connected Concepts") {
                    ForEach(node.connections, id: \.self) { connectionId in
                        if let connected = nodes.first(where: { $0.id == connectionId }) {
                            Text(connected.concept)
                        }
                    }
                }

                Section("Related Entries") {
                    Text("\(node.ledgerEntryIds.count) ledger entries")
                        .font(NewtonTheme.Typography.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Connection")
            .navigationBarTitleDisplayMode(.inline)
        }
        .presentationDetents([.medium])
    }

    // MARK: - Helpers

    private func buildGraph() {
        let reader = LedgerReader(ledger: core.ledger)
        let cards = reader.reconstructCards()
        let topics = reader.reconstructTopics()

        // Create nodes from topics
        var graphNodes: [KnowledgeNode] = []
        for topic in topics {
            let relatedEntries = core.ledger.entries.filter { entry in
                entry.data["topic"] == topic.name
            }.map(\.id)

            let node = KnowledgeNode(
                concept: topic.name,
                surface: "study",
                ledgerEntryIds: relatedEntries,
                strength: topic.mastery
            )
            graphNodes.append(node)
        }

        // Add connections between topics that share cards or journal entries
        for i in graphNodes.indices {
            for j in (i + 1)..<graphNodes.count {
                let shared = Set(graphNodes[i].ledgerEntryIds)
                    .intersection(Set(graphNodes[j].ledgerEntryIds))
                if !shared.isEmpty {
                    graphNodes[i].connections.append(graphNodes[j].id)
                    graphNodes[j].connections.append(graphNodes[i].id)
                }
            }
        }

        nodes = graphNodes
    }

    private func positionForNode(_ node: KnowledgeNode) -> CGPoint {
        guard let index = nodes.firstIndex(where: { $0.id == node.id }) else {
            return .zero
        }
        let angle = (2 * .pi / Double(max(nodes.count, 1))) * Double(index)
        let radius = 200.0
        return CGPoint(
            x: 400 + radius * cos(angle),
            y: 300 + radius * sin(angle)
        )
    }

    private func colorForSurface(_ surface: String) -> Color {
        switch surface {
        case "study": return .blue
        case "code": return .green
        case "think": return .purple
        default: return .secondary
        }
    }

    private func iconForSurface(_ surface: String) -> String {
        switch surface {
        case "study": return "book"
        case "code": return "terminal"
        case "think": return "brain"
        default: return "circle"
        }
    }
}

// KnowledgeNode Hashable conformance for sheet presentation.
extension KnowledgeNode: Hashable {
    static func == (lhs: KnowledgeNode, rhs: KnowledgeNode) -> Bool {
        lhs.id == rhs.id
    }
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
