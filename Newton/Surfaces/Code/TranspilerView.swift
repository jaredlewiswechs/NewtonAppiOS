// TranspilerView.swift
// Newton
//
// Side-by-side TinyTalk ↔ Python/SQL view.
// Students see what their code becomes in industry tools.

import SwiftUI

/// Split pane showing TinyTalk alongside transpiled Python/SQL.
struct TranspilerView: View {
    let tinyTalkSource: String
    let pythonOutput: String
    let sqlOutput: String

    @State private var selectedLanguage = TranspileLanguage.python

    enum TranspileLanguage: String, CaseIterable {
        case python = "Python"
        case sql = "SQL"
    }

    var body: some View {
        VStack(spacing: 0) {
            // Language picker
            Picker("Language", selection: $selectedLanguage) {
                ForEach(TranspileLanguage.allCases, id: \.self) { lang in
                    Text(lang.rawValue).tag(lang)
                }
            }
            .pickerStyle(.segmented)
            .padding(NewtonTheme.Spacing.sm)

            // Split view
            HStack(spacing: 0) {
                // TinyTalk side
                VStack(alignment: .leading, spacing: NewtonTheme.Spacing.xxs) {
                    Text("TinyTalk")
                        .font(NewtonTheme.Typography.caption)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, NewtonTheme.Spacing.sm)

                    ScrollView {
                        Text(tinyTalkSource)
                            .font(.system(.body, design: .monospaced))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(NewtonTheme.Spacing.sm)
                    }
                    .background(Color(.systemBackground))
                }

                Divider()

                // Transpiled side
                VStack(alignment: .leading, spacing: NewtonTheme.Spacing.xxs) {
                    Text(selectedLanguage.rawValue)
                        .font(NewtonTheme.Typography.caption)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, NewtonTheme.Spacing.sm)

                    ScrollView {
                        Text(selectedLanguage == .python ? pythonOutput : sqlOutput)
                            .font(.system(.body, design: .monospaced))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(NewtonTheme.Spacing.sm)
                    }
                    .background(Color(.secondarySystemBackground))
                }
            }
        }
    }
}
