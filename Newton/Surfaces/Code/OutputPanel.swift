// OutputPanel.swift
// Newton
//
// Results display for TinyTalk code execution.

import SwiftUI

/// Output panel for displaying TinyTalk execution results.
struct OutputPanel: View {
    let output: String
    let isError: Bool

    init(output: String, isError: Bool = false) {
        self.output = output
        self.isError = isError
    }

    var body: some View {
        ScrollView {
            if output.isEmpty {
                VStack(spacing: NewtonTheme.Spacing.sm) {
                    Image(systemName: "terminal")
                        .font(.title)
                        .foregroundStyle(.secondary)
                    Text("Run your code to see output here.")
                        .font(NewtonTheme.Typography.body)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(NewtonTheme.Spacing.xl)
            } else {
                Text(output)
                    .font(.system(.body, design: .monospaced))
                    .foregroundStyle(isError ? NewtonTheme.Colors.error : .primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(NewtonTheme.Spacing.sm)
                    .textSelection(.enabled)
            }
        }
    }
}
