// AlertSystem.swift
// Newton
//
// Surfaces anomaly alerts to the user and LYRA.

import Foundation

/// Manages the presentation and lifecycle of learning alerts.
struct AlertSystem: Sendable {

    /// Format an alert for display to the user.
    func formatAlert(_ alert: LearningAlert) -> String {
        let icon: String
        switch alert.severity {
        case .info: icon = "info.circle"
        case .warning: icon = "exclamationmark.triangle"
        case .critical: icon = "exclamationmark.octagon"
        }

        return "[\(icon)] \(alert.message)\n\(alert.suggestion)"
    }

    /// Determine if an alert should interrupt the current session.
    func shouldInterrupt(_ alert: LearningAlert) -> Bool {
        switch alert.severity {
        case .critical: return true
        case .warning: return alert.type == .stuckLoop
        case .info: return false
        }
    }

    /// Create a Ledger entry for an alert event.
    func createAlertEntry(alert: LearningAlert) -> LedgerEntry {
        LedgerEntry(
            phase: .evaluate,
            type: .learnEvent,
            intent: "THIA anomaly detection",
            data: [
                "alert_type": alert.type.rawValue,
                "severity": String(alert.severity.rawValue),
                "message": alert.message
            ],
            diff: [
                "alert_count": DiffValue(before: "0", after: "1")
            ]
        )
    }
}
