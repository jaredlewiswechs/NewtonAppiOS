// CalculatorView.swift
// Newton
//
// 1==1 Calculator UI. Input a problem, watch the phase system converge.
// A pedagogical tool showing students how computation works as goal-seeking.

import SwiftUI

/// The 1==1 Calculator — shows phase convergence visually.
struct CalculatorView: View {
    @Environment(NewtonCore.self) private var core

    @State private var expression: String = ""
    @State private var result: ConvergenceResult?
    @State private var pattern: String = ""
    @State private var showingPhases = false
    @State private var history: [(String, ConvergenceResult)] = []

    var body: some View {
        VStack(spacing: NewtonTheme.Spacing.md) {
            // Display
            display

            // Pattern indicator
            if !pattern.isEmpty {
                patternBadge
            }

            // Result & convergence
            if let result = result {
                convergenceView(result)
            }

            // Keypad
            keypad

            // History
            if !history.isEmpty {
                historyView
            }
        }
        .padding(NewtonTheme.Spacing.md)
        .navigationTitle("Calculator")
    }

    // MARK: - Components

    private var display: some View {
        VStack(alignment: .trailing, spacing: NewtonTheme.Spacing.xxs) {
            Text(expression.isEmpty ? "0" : expression)
                .font(.system(size: 36, weight: .light, design: .monospaced))
                .lineLimit(2)
                .minimumScaleFactor(0.5)

            if let result = result {
                Text(formatResult(result.current))
                    .font(.system(size: 24, weight: .regular, design: .monospaced))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
        .padding(NewtonTheme.Spacing.lg)
        .glassCard()
    }

    private var patternBadge: some View {
        Text(pattern)
            .font(NewtonTheme.Typography.caption)
            .padding(.horizontal, NewtonTheme.Spacing.sm)
            .padding(.vertical, NewtonTheme.Spacing.xxs)
            .background(NewtonTheme.Colors.primary.opacity(0.1))
            .clipShape(Capsule())
    }

    private func convergenceView(_ result: ConvergenceResult) -> some View {
        VStack(spacing: NewtonTheme.Spacing.xs) {
            HStack {
                Text(result.converged ? "1==1" : "Converging...")
                    .font(NewtonTheme.Typography.headline)
                    .foregroundStyle(result.converged ? NewtonTheme.Colors.success : NewtonTheme.Colors.warning)

                Spacer()

                Button {
                    showingPhases.toggle()
                } label: {
                    Label("Phases", systemImage: "chevron.down")
                        .font(NewtonTheme.Typography.caption)
                }
            }

            if showingPhases {
                VStack(alignment: .leading, spacing: NewtonTheme.Spacing.xxs) {
                    ForEach(Phase.allCases, id: \.rawValue) { phase in
                        HStack {
                            Image(systemName: phase == .returnComplete && result.converged
                                  ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(
                                    phase.rawValue <= Phase.returnComplete.rawValue
                                    ? NewtonTheme.Colors.success : .secondary
                                )
                                .font(.caption)
                            Text(phase.label)
                                .font(NewtonTheme.Typography.caption)
                            Spacer()
                        }
                    }
                }
                .padding(NewtonTheme.Spacing.sm)
                .transition(.opacity)
            }
        }
        .glassCard()
    }

    private var keypad: some View {
        let buttons: [[String]] = [
            ["C", "(", ")", "÷"],
            ["7", "8", "9", "×"],
            ["4", "5", "6", "-"],
            ["1", "2", "3", "+"],
            ["0", ".", "^", "="]
        ]

        return VStack(spacing: NewtonTheme.Spacing.xs) {
            ForEach(buttons, id: \.self) { row in
                HStack(spacing: NewtonTheme.Spacing.xs) {
                    ForEach(row, id: \.self) { button in
                        CalcButton(label: button) {
                            handleButton(button)
                        }
                    }
                }
            }
        }
    }

    private var historyView: some View {
        VStack(alignment: .leading, spacing: NewtonTheme.Spacing.xs) {
            Text("History")
                .font(NewtonTheme.Typography.caption)
                .foregroundStyle(.secondary)

            ForEach(history.suffix(5).reversed(), id: \.0) { expr, res in
                HStack {
                    Text(expr)
                        .font(NewtonTheme.Typography.monospaced)
                    Spacer()
                    Text("= \(formatResult(res.current))")
                        .font(NewtonTheme.Typography.monospaced)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .glassCard()
    }

    // MARK: - Actions

    private func handleButton(_ button: String) {
        Haptics.light()

        switch button {
        case "C":
            expression = ""
            result = nil
            pattern = ""
            showingPhases = false
        case "=":
            calculate()
        case "×":
            expression += "*"
        case "÷":
            expression += "/"
        default:
            expression += button
        }

        // Update pattern preview
        if !expression.isEmpty && button != "=" {
            pattern = core.calcEngine.identifyPattern(expression)
        }
    }

    private func calculate() {
        guard !expression.isEmpty else { return }

        let calcResult = core.calcEngine.evaluate(expression: expression)
        result = calcResult
        pattern = calcResult.pattern

        if calcResult.converged {
            Haptics.convergence()
        }

        history.append((expression, calcResult))

        // Log to Ledger
        let entry = LedgerEntry(
            phase: .returnComplete,
            type: .calcResult,
            intent: "calculate: \(expression)",
            data: [
                "expression": expression,
                "result": String(calcResult.current),
                "pattern": calcResult.pattern,
                "converged": String(calcResult.converged)
            ],
            diff: [
                "calculations": DiffValue(before: "0", after: "1")
            ]
        )
        core.ledger.append(entry)
    }

    private func formatResult(_ value: Double) -> String {
        if value == value.rounded() && abs(value) < 1e15 {
            return String(format: "%.0f", value)
        }
        return String(format: "%.6g", value)
    }
}

/// A calculator button.
struct CalcButton: View {
    let label: String
    let action: () -> Void

    private var isOperator: Bool {
        ["+", "-", "×", "÷", "^", "=", "C", "(", ")"].contains(label)
    }

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 24, weight: isOperator ? .medium : .regular, design: .monospaced))
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    label == "="
                        ? AnyShapeStyle(NewtonTheme.Colors.primary)
                        : isOperator
                            ? AnyShapeStyle(Color.secondary.opacity(0.2))
                            : AnyShapeStyle(Color(.secondarySystemGroupedBackground))
                )
                .foregroundStyle(label == "=" ? .white : .primary)
                .clipShape(RoundedRectangle(cornerRadius: NewtonTheme.CornerRadius.small))
        }
    }
}
