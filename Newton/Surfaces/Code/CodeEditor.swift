// CodeEditor.swift
// Newton
//
// TinyTalk editor with syntax highlighting and output panel.

import SwiftUI

/// The TinyTalk code editor surface.
struct CodeEditor: View {
    @Environment(NewtonCore.self) private var core

    @State private var sourceCode: String = """
    // Welcome to TinyTalk!
    // Write your first step chain:

    let numbers = [1, 2, 3, 4, 5]
      |> filter(x > 2)
      |> summarize(total = sum(x))

    """
    @State private var output: String = ""
    @State private var transpiled: String = ""
    @State private var isRunning = false
    @State private var showTranspiler = false
    @State private var showLessons = false
    @State private var editorHeight: CGFloat = 300

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Editor
                editorSection

                // Resize handle
                resizeHandle

                // Output / Transpiler
                outputSection
            }
            .navigationTitle("Code")
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button("Transpile", systemImage: "arrow.left.arrow.right") {
                        transpileCode()
                        showTranspiler.toggle()
                    }

                    Button("Run", systemImage: "play.fill") {
                        runCode()
                    }
                    .disabled(isRunning)

                    Menu {
                        Button("Lessons", systemImage: "book") {
                            showLessons = true
                        }
                        Button("Clear Output", systemImage: "trash") {
                            output = ""
                            transpiled = ""
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $showLessons) {
                LessonRunner()
                    .environment(core)
            }
        }
    }

    // MARK: - Components

    private var editorSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Line numbers + editor
            HStack(alignment: .top, spacing: 0) {
                // Line numbers
                lineNumbers

                Divider()

                // Code editor
                TextEditor(text: $sourceCode)
                    .font(.system(.body, design: .monospaced))
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                    .scrollContentBackground(.hidden)
            }
        }
        .frame(height: editorHeight)
        .background(Color(.systemBackground))
    }

    private var lineNumbers: some View {
        let lines = sourceCode.components(separatedBy: "\n")
        return ScrollView {
            VStack(alignment: .trailing, spacing: 0) {
                ForEach(Array(lines.enumerated()), id: \.offset) { index, _ in
                    Text("\(index + 1)")
                        .font(.system(.caption, design: .monospaced))
                        .foregroundStyle(.tertiary)
                        .frame(height: 20)
                }
            }
            .padding(.horizontal, NewtonTheme.Spacing.xs)
            .padding(.top, NewtonTheme.Spacing.xs)
        }
        .frame(width: 36)
        .background(Color(.secondarySystemBackground))
    }

    private var resizeHandle: some View {
        Rectangle()
            .fill(Color.secondary.opacity(0.3))
            .frame(height: 8)
            .overlay {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.secondary.opacity(0.5))
                    .frame(width: 40, height: 4)
            }
            .gesture(
                DragGesture()
                    .onChanged { value in
                        editorHeight = max(150, min(500, editorHeight + value.translation.height))
                    }
            )
    }

    private var outputSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Tab bar
            HStack {
                Button {
                    showTranspiler = false
                } label: {
                    Text("Output")
                        .font(NewtonTheme.Typography.caption)
                        .padding(.horizontal, NewtonTheme.Spacing.sm)
                        .padding(.vertical, NewtonTheme.Spacing.xxs)
                        .background(!showTranspiler ? NewtonTheme.Colors.primary.opacity(0.1) : .clear)
                        .clipShape(Capsule())
                }

                Button {
                    showTranspiler = true
                } label: {
                    Text("Python")
                        .font(NewtonTheme.Typography.caption)
                        .padding(.horizontal, NewtonTheme.Spacing.sm)
                        .padding(.vertical, NewtonTheme.Spacing.xxs)
                        .background(showTranspiler ? NewtonTheme.Colors.primary.opacity(0.1) : .clear)
                        .clipShape(Capsule())
                }

                Spacer()

                if isRunning {
                    ProgressView()
                        .controlSize(.small)
                }
            }
            .padding(.horizontal, NewtonTheme.Spacing.sm)
            .padding(.vertical, NewtonTheme.Spacing.xxs)
            .background(Color(.secondarySystemBackground))

            // Content
            ScrollView {
                Text(showTranspiler ? transpiled : output)
                    .font(.system(.body, design: .monospaced))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(NewtonTheme.Spacing.sm)
            }
            .background(Color(.systemBackground))
        }
    }

    // MARK: - Actions

    private func runCode() {
        isRunning = true
        Haptics.light()

        // Run through TinyTalk interpreter
        let lexer = TinyTalkLexer(source: sourceCode)
        let tokens = lexer.tokenize()
        let parser = TinyTalkParser(tokens: tokens)

        do {
            let ast = try parser.parse()
            let interpreter = TinyTalkInterpreter()
            let result = interpreter.execute(ast)
            output = result

            // Log to Ledger
            let entry = LedgerEntry(
                phase: .execute,
                type: .codeRun,
                intent: "run TinyTalk code",
                data: [
                    "source": sourceCode,
                    "output": result
                ],
                diff: [
                    "code_runs": DiffValue(before: "0", after: "1")
                ]
            )
            core.ledger.append(entry)
        } catch {
            output = "Error: \(error)"
        }

        isRunning = false
    }

    private func transpileCode() {
        let lexer = TinyTalkLexer(source: sourceCode)
        let tokens = lexer.tokenize()
        let parser = TinyTalkParser(tokens: tokens)

        do {
            let ast = try parser.parse()
            let pythonTranspiler = PythonTranspiler()
            transpiled = pythonTranspiler.transpile(ast)
        } catch {
            transpiled = "# Transpilation error: \(error)"
        }
    }
}
