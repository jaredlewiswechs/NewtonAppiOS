// Phase.swift
// Newton
//
// The 10-phase lifecycle of the 1==1 system.

import Foundation

/// The 10 phases of the Newton lifecycle.
/// When current == goal, the phase returns 1==1 and the loop closes.
enum Phase: Int, Codable, Sendable, CaseIterable {
    case ready = 0
    case capture = 1
    case resolve = 2
    case transform = 3
    case execute = 4
    case evaluate = 5
    case adapt = 6
    case compress = 7
    case integrate = 8
    case returnComplete = 9

    var label: String {
        switch self {
        case .ready: return "READY"
        case .capture: return "CAPTURE"
        case .resolve: return "RESOLVE"
        case .transform: return "TRANSFORM"
        case .execute: return "EXECUTE"
        case .evaluate: return "EVALUATE"
        case .adapt: return "ADAPT"
        case .compress: return "COMPRESS"
        case .integrate: return "INTEGRATE"
        case .returnComplete: return "RETURN (1==1)"
        }
    }

    /// The next phase in sequence. Returns nil at returnComplete.
    var next: Phase? {
        Phase(rawValue: rawValue + 1)
    }

    /// Whether this phase is in the adaptive loop (5-8).
    var isAdaptiveLoop: Bool {
        rawValue >= 5 && rawValue <= 8
    }
}
