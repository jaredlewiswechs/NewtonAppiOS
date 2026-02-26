// InkError.swift
// Ink
//
// Error types for the Ink engine.

import Foundation

enum InkError: LocalizedError {
    case modelUnavailable
    case generationFailed(underlying: Error)
    case contextLimitExceeded

    var errorDescription: String? {
        switch self {
        case .modelUnavailable:
            return "Apple Intelligence is not available on this device."
        case .generationFailed(let error):
            return "Generation failed: \(error.localizedDescription)"
        case .contextLimitExceeded:
            return "The conversation has exceeded the context limit. Start a new conversation to continue."
        }
    }
}
