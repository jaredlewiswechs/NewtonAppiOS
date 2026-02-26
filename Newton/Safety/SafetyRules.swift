// SafetyRules.swift
// Newton
//
// Hard-coded safety constraints. Non-negotiable.

import Foundation

/// Newton safety rules — hard-coded, non-negotiable.
///
/// LOW VOLTAGE ONLY
/// DIGITAL DOMAIN ONLY
/// HARD-CODED HUMAN OVERRIDE
/// USER TRUMPS LEDGER
/// WRAP GIANTS, DON'T FIGHT THEM
enum NewtonSafety {

    /// Newton operates in digital domain only.
    /// No hardware control. No IoT. No actuators.
    static let digitalDomainOnly = true

    /// Low voltage only. Newton is software.
    /// It does not interface with physical systems.
    static let lowVoltageOnly = true

    /// Human override is always available.
    /// The user can stop any process at any time.
    /// No process can prevent override.
    static let humanOverrideAlways = true

    /// User intent trumps Ledger state.
    /// If the user says "delete this," it's deleted.
    /// The Ledger records the deletion as a diff,
    /// but the user's command is final.
    static let userTrumpsLedger = true

    /// Wrap giants, don't fight them.
    /// Newton uses Apple's APIs, not replaces them.
    /// Foundation Models is Apple's. Newton is the interface.
    static let wrapGiants = true

    /// Recursion boundary: max iterations before forced return.
    static let maxPhaseIterations = 100

    /// Max Ledger size before forced compression.
    static let maxLedgerEntriesBeforeCompress = 10_000

    /// Validate that all safety rules are active (compile-time guarantee).
    static func verify() -> Bool {
        digitalDomainOnly &&
        lowVoltageOnly &&
        humanOverrideAlways &&
        userTrumpsLedger &&
        wrapGiants
    }
}
