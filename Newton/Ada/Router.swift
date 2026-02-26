// Router.swift
// Newton
//
// Routes parsed intents to the appropriate subsystem.

import Foundation

/// Routes intents to the correct Newton subsystem.
struct IntentRouter: Sendable {

    /// A routed intent with its destination and parsed components.
    struct RoutedIntent: Sendable {
        let intent: NewtonIntent
        let route: IntentRoute
        let components: IntentParser.ParsedComponents
    }

    private let ada = Ada()
    private let parser = IntentParser()

    /// Route a raw query string into a fully parsed and routed intent.
    func route(query: String, source: IntentSource = .system) -> RoutedIntent {
        let intent = ada.parse(query: query, source: source)
        let route = ada.resolve(intent: intent)
        let components = parser.parse(query)

        return RoutedIntent(
            intent: intent,
            route: route,
            components: components
        )
    }
}
