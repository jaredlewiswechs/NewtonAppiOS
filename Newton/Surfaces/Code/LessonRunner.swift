// LessonRunner.swift
// Newton
//
// Curriculum module interface for TinyTalk lessons.

import SwiftUI

/// A TinyTalk lesson definition.
struct Lesson: Identifiable, Codable {
    let id: String
    let title: String
    let description: String
    let difficulty: Int          // 1-5
    let code: String             // Starter code
    let goal: String             // What the student should accomplish
    let hints: [String]
}

/// Runs structured TinyTalk curriculum modules.
struct LessonRunner: View {
    @Environment(NewtonCore.self) private var core
    @Environment(\.dismiss) private var dismiss

    @State private var lessons: [Lesson] = LessonRunner.defaultLessons
    @State private var selectedLesson: Lesson?

    var body: some View {
        NavigationStack {
            List {
                ForEach(lessons) { lesson in
                    Button {
                        selectedLesson = lesson
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: NewtonTheme.Spacing.xxs) {
                                Text(lesson.title)
                                    .font(NewtonTheme.Typography.headline)
                                Text(lesson.description)
                                    .font(NewtonTheme.Typography.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)
                            }

                            Spacer()

                            // Difficulty indicators
                            HStack(spacing: 2) {
                                ForEach(1...5, id: \.self) { i in
                                    Circle()
                                        .fill(i <= lesson.difficulty
                                              ? NewtonTheme.Colors.primary
                                              : Color.secondary.opacity(0.2))
                                        .frame(width: 6, height: 6)
                                }
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .navigationTitle("Lessons")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(item: $selectedLesson) { lesson in
                lessonDetail(lesson)
            }
        }
    }

    private func lessonDetail(_ lesson: Lesson) -> some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: NewtonTheme.Spacing.md) {
                    Text(lesson.title)
                        .font(NewtonTheme.Typography.title)

                    Text(lesson.description)
                        .font(NewtonTheme.Typography.body)

                    Text("Goal")
                        .font(NewtonTheme.Typography.headline)
                    Text(lesson.goal)
                        .font(NewtonTheme.Typography.body)
                        .foregroundStyle(.secondary)

                    Text("Starter Code")
                        .font(NewtonTheme.Typography.headline)
                    Text(lesson.code)
                        .font(.system(.body, design: .monospaced))
                        .padding(NewtonTheme.Spacing.sm)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: NewtonTheme.CornerRadius.small))

                    if !lesson.hints.isEmpty {
                        Text("Hints")
                            .font(NewtonTheme.Typography.headline)
                        ForEach(Array(lesson.hints.enumerated()), id: \.offset) { i, hint in
                            Text("\(i + 1). \(hint)")
                                .font(NewtonTheme.Typography.body)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(NewtonTheme.Spacing.md)
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: - Default Lessons

    static let defaultLessons: [Lesson] = [
        Lesson(
            id: "S400_01",
            title: "Hello TinyTalk",
            description: "Your first TinyTalk program. Learn about variables and step chains.",
            difficulty: 1,
            code: "let greeting = \"Hello, World!\"",
            goal: "Create a variable and display its value.",
            hints: ["Use 'let' to create a variable", "Values can be strings or numbers"]
        ),
        Lesson(
            id: "S400_02",
            title: "Step Chains",
            description: "Chain transformations together with the pipe operator.",
            difficulty: 2,
            code: "let numbers = [1, 2, 3, 4, 5]\n  |> filter(x > 2)\n  |> summarize(total = sum(x))",
            goal: "Filter a list and compute a summary.",
            hints: ["The |> operator passes data forward", "filter() keeps items matching a condition"]
        ),
        Lesson(
            id: "S500_01",
            title: "Working with Data",
            description: "Load and transform data using TinyTalk verbs.",
            difficulty: 3,
            code: "let data = load(\"sample.csv\")\n  |> filter(year > 2020)\n  |> group_by(category)",
            goal: "Load a dataset, filter it, and group the results.",
            hints: ["load() reads data from a file", "group_by() organizes data by a column"]
        ),
        Lesson(
            id: "S600_01",
            title: "Data Analysis",
            description: "Summarize, sort, and extract insights from data.",
            difficulty: 4,
            code: "let analysis = load(\"economics.csv\")\n  |> filter(year > 2020)\n  |> group_by(country)\n  |> summarize(avg_gdp = mean(gdp))\n  |> sort(desc(avg_gdp))\n  |> take(10)",
            goal: "Find the top 10 countries by average GDP since 2020.",
            hints: ["summarize() creates aggregate values", "sort(desc()) sorts in descending order", "take() limits results"]
        )
    ]
}

// Lesson Hashable conformance for sheet presentation.
extension Lesson: Hashable {
    static func == (lhs: Lesson, rhs: Lesson) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}
