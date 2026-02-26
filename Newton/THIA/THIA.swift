// THIA.swift
// Newton
//
// Anomaly detection engine. Monitors learning patterns for irregularities.
// Flags when a student is stuck in a loop, regressing, or exhibiting
// inconsistent performance. THIA triggers LYRA to adapt.

import Foundation
import Observation

/// THIA — Anomaly detection engine for learning patterns.
@Observable
@MainActor
final class THIA {

    private let monitor = PatternMonitor()
    private let alertSystem = AlertSystem()

    /// Active alerts.
    private(set) var activeAlerts: [LearningAlert] = []

    /// Analyze the Ledger for learning anomalies.
    func analyze(ledger: Ledger) -> [LearningAlert] {
        let entries = ledger.entries
        var alerts: [LearningAlert] = []

        // Check for stuck loops
        if let stuckAlert = monitor.detectStuckLoop(entries: entries) {
            alerts.append(stuckAlert)
        }

        // Check for regression
        if let regressionAlert = monitor.detectRegression(entries: entries) {
            alerts.append(regressionAlert)
        }

        // Check for inconsistent performance
        if let inconsistentAlert = monitor.detectInconsistency(entries: entries) {
            alerts.append(inconsistentAlert)
        }

        // Check for fatigue pattern
        if let fatigueAlert = monitor.detectFatigue(entries: entries) {
            alerts.append(fatigueAlert)
        }

        activeAlerts = alerts
        return alerts
    }

    /// Clear resolved alerts.
    func clearAlert(id: UUID) {
        activeAlerts.removeAll { $0.id == id }
    }
}
