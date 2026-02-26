// DataTypes.swift
// Newton
//
// TinyTalk data types: DataFrame, Series, Scalar.

import Foundation

/// A TinyTalk DataFrame — a table of named columns.
struct TinyTalkDataFrame: Sendable {
    var columns: [String: [TinyTalkValue]]
    var rowCount: Int {
        columns.values.first?.count ?? 0
    }
    var columnNames: [String] {
        Array(columns.keys.sorted())
    }

    init(_ columns: [String: [TinyTalkValue]] = [:]) {
        self.columns = columns
    }

    /// Get a column by name.
    func column(_ name: String) -> [TinyTalkValue]? {
        columns[name]
    }

    /// Get a row by index.
    func row(_ index: Int) -> [String: TinyTalkValue]? {
        guard index >= 0 && index < rowCount else { return nil }
        var result: [String: TinyTalkValue] = [:]
        for (name, values) in columns {
            result[name] = values[index]
        }
        return result
    }

    /// Add a column.
    mutating func addColumn(_ name: String, values: [TinyTalkValue]) {
        columns[name] = values
    }

    /// Filter rows.
    func filter(_ predicate: ([String: TinyTalkValue]) -> Bool) -> TinyTalkDataFrame {
        var result: [String: [TinyTalkValue]] = [:]
        for name in columnNames {
            result[name] = []
        }

        for i in 0..<rowCount {
            guard let row = row(i), predicate(row) else { continue }
            for (name, value) in row {
                result[name, default: []].append(value)
            }
        }

        return TinyTalkDataFrame(result)
    }

    /// Sort by a column.
    func sorted(by columnName: String, ascending: Bool = true) -> TinyTalkDataFrame {
        guard let sortColumn = columns[columnName] else { return self }

        let indices = sortColumn.enumerated().sorted { a, b in
            let aNum = a.element.asNumber ?? 0
            let bNum = b.element.asNumber ?? 0
            return ascending ? aNum < bNum : aNum > bNum
        }.map(\.offset)

        var result: [String: [TinyTalkValue]] = [:]
        for (name, values) in columns {
            result[name] = indices.map { values[$0] }
        }

        return TinyTalkDataFrame(result)
    }

    /// Take first N rows.
    func take(_ n: Int) -> TinyTalkDataFrame {
        var result: [String: [TinyTalkValue]] = [:]
        for (name, values) in columns {
            result[name] = Array(values.prefix(n))
        }
        return TinyTalkDataFrame(result)
    }
}

/// A TinyTalk Series — a single named column.
struct TinyTalkSeries: Sendable {
    let name: String
    let values: [TinyTalkValue]

    var count: Int { values.count }

    func sum() -> Double {
        values.compactMap(\.asNumber).reduce(0, +)
    }

    func mean() -> Double? {
        let nums = values.compactMap(\.asNumber)
        guard !nums.isEmpty else { return nil }
        return nums.reduce(0, +) / Double(nums.count)
    }

    func min() -> Double? {
        values.compactMap(\.asNumber).min()
    }

    func max() -> Double? {
        values.compactMap(\.asNumber).max()
    }
}
