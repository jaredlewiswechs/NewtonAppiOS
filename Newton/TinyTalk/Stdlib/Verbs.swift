// Verbs.swift
// Newton
//
// TinyTalk standard library — dplyr-style data transformation verbs.
// filter, group_by, summarize, sort, take, select, mutate, etc.

import Foundation

/// TinyTalk standard library verb definitions.
enum TinyTalkVerbs {

    /// All available verb names.
    static let allVerbs: [String] = [
        "filter", "group_by", "summarize", "sort", "take",
        "select", "mutate", "rename", "distinct", "count",
        "arrange", "slice", "pull", "transmute", "ungroup",
        "pivot_longer", "pivot_wider", "join", "bind_rows", "bind_cols"
    ]

    /// Verb documentation for help/autocomplete.
    static let documentation: [String: String] = [
        "filter": "Keep rows that match a condition.\n  Usage: |> filter(column > value)",
        "group_by": "Group data by one or more columns.\n  Usage: |> group_by(column)",
        "summarize": "Create summary statistics.\n  Usage: |> summarize(name = mean(column))",
        "sort": "Sort rows by a column.\n  Usage: |> sort(column) or |> sort(desc(column))",
        "take": "Keep the first N rows.\n  Usage: |> take(10)",
        "select": "Choose specific columns.\n  Usage: |> select(col1, col2)",
        "mutate": "Create or modify a column.\n  Usage: |> mutate(new_col = col1 + col2)",
        "rename": "Rename a column.\n  Usage: |> rename(new_name = old_name)",
        "distinct": "Keep unique rows.\n  Usage: |> distinct(column)",
        "count": "Count rows, optionally by group.\n  Usage: |> count(column)"
    ]

    /// Check if a name is a valid verb.
    static func isVerb(_ name: String) -> Bool {
        allVerbs.contains(name)
    }
}
