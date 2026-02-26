// NewtonApp.swift
// Newton
//
// App entry point. Newton — Your Personal Cognitive Computer.
// All offline. All private. All yours.

import SwiftUI

/// Newton — the personal cognitive computer.
@main
struct NewtonApp: App {

    @State private var core = NewtonCore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(core)
        }
    }
}

/// Main content view with tab-based surface navigation.
struct ContentView: View {
    @Environment(NewtonCore.self) private var core
    @State private var selectedTab: NewtonCore.SurfaceType = .study

    var body: some View {
        @Bindable var core = core

        TabView(selection: $selectedTab) {
            Tab("Study", systemImage: "book.fill", value: .study) {
                StudyHome()
            }

            Tab("Code", systemImage: "terminal.fill", value: .code) {
                CodeEditor()
            }

            Tab("Think", systemImage: "brain", value: .think) {
                ThinkHome()
            }

            Tab("Worlds", systemImage: "globe", value: .worlds) {
                WorldView()
            }
        }
        .onChange(of: selectedTab) { _, newValue in
            core.activeSurface = newValue
            Haptics.selection()
        }
    }
}

/// Think surface home — contains Journal, Knowledge Graph, Timeline, and Calculator.
struct ThinkHome: View {
    @Environment(NewtonCore.self) private var core

    var body: some View {
        NavigationStack {
            List {
                NavigationLink {
                    Journal()
                        .environment(core)
                } label: {
                    Label("Journal", systemImage: "book")
                }

                NavigationLink {
                    KnowledgeGraph()
                        .environment(core)
                } label: {
                    Label("Knowledge Graph", systemImage: "point.3.connected.trianglepath.dotted")
                }

                NavigationLink {
                    Timeline()
                        .environment(core)
                } label: {
                    Label("Timeline", systemImage: "clock")
                }

                NavigationLink {
                    CalculatorView()
                        .environment(core)
                } label: {
                    Label("Calculator", systemImage: "function")
                }

                NavigationLink {
                    THIADashboard()
                        .environment(core)
                } label: {
                    Label("THIA Insights", systemImage: "waveform.path.ecg")
                }
            }
            .navigationTitle("Think")
        }
    }
}

/// THIA anomaly detection dashboard.
struct THIADashboard: View {
    @Environment(NewtonCore.self) private var core
    @State private var alerts: [LearningAlert] = []

    var body: some View {
        List {
            if alerts.isEmpty {
                ContentUnavailableView(
                    "No Alerts",
                    systemImage: "checkmark.shield",
                    description: Text("THIA is monitoring your learning patterns. Everything looks good.")
                )
            } else {
                ForEach(alerts) { alert in
                    VStack(alignment: .leading, spacing: NewtonTheme.Spacing.xs) {
                        HStack {
                            Image(systemName: iconForSeverity(alert.severity))
                                .foregroundStyle(colorForSeverity(alert.severity))
                            Text(alert.type.rawValue.capitalized)
                                .font(NewtonTheme.Typography.headline)
                        }

                        Text(alert.message)
                            .font(NewtonTheme.Typography.body)

                        Text(alert.suggestion)
                            .font(NewtonTheme.Typography.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, NewtonTheme.Spacing.xxs)
                }
            }
        }
        .navigationTitle("THIA Insights")
        .onAppear {
            alerts = core.thia.analyze(ledger: core.ledger)
        }
    }

    private func iconForSeverity(_ severity: LearningAlert.Severity) -> String {
        switch severity {
        case .info: return "info.circle"
        case .warning: return "exclamationmark.triangle"
        case .critical: return "exclamationmark.octagon"
        }
    }

    private func colorForSeverity(_ severity: LearningAlert.Severity) -> Color {
        switch severity {
        case .info: return NewtonTheme.Colors.primary
        case .warning: return NewtonTheme.Colors.warning
        case .critical: return NewtonTheme.Colors.error
        }
    }
}
