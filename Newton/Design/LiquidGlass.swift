// LiquidGlass.swift
// Newton
//
// Liquid Glass visual system — iOS 26+ glassmorphism effects.
// Uses Apple's native material system for blur, transparency, and vibrancy.

import SwiftUI

/// Liquid Glass visual effects for Newton's UI.
/// Leverages iOS 26+ materials and glassmorphism design language.
enum LiquidGlass {

    /// A glass-effect card container.
    struct Card<Content: View>: View {
        let content: Content

        init(@ViewBuilder content: () -> Content) {
            self.content = content()
        }

        var body: some View {
            content
                .padding(NewtonTheme.Spacing.md)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: NewtonTheme.CornerRadius.card))
                .newtonShadow(NewtonTheme.Shadows.medium)
        }
    }

    /// A frosted glass background panel.
    struct Panel<Content: View>: View {
        let content: Content

        init(@ViewBuilder content: () -> Content) {
            self.content = content()
        }

        var body: some View {
            content
                .padding(NewtonTheme.Spacing.lg)
                .background(.thinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: NewtonTheme.CornerRadius.large))
        }
    }

    /// A subtle glass button style.
    struct ButtonStyle: SwiftUI.ButtonStyle {
        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .padding(.horizontal, NewtonTheme.Spacing.md)
                .padding(.vertical, NewtonTheme.Spacing.xs)
                .background(
                    configuration.isPressed
                        ? AnyShapeStyle(.ultraThinMaterial)
                        : AnyShapeStyle(.thinMaterial)
                )
                .clipShape(RoundedRectangle(cornerRadius: NewtonTheme.CornerRadius.small))
                .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
                .animation(NewtonTheme.Animation.quick, value: configuration.isPressed)
        }
    }
}

/// View modifier for glass card effect.
struct GlassCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(NewtonTheme.Spacing.md)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: NewtonTheme.CornerRadius.card))
            .newtonShadow(NewtonTheme.Shadows.medium)
    }
}

extension View {
    /// Apply Liquid Glass card styling.
    func glassCard() -> some View {
        modifier(GlassCardModifier())
    }
}
