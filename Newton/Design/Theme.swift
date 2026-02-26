// Theme.swift
// Newton
//
// Color system and typography for Newton.
// Follows Apple HIG with Liquid Glass visual language.

import SwiftUI

/// Newton's design system — colors, typography, and spacing.
enum NewtonTheme {

    // MARK: - Colors

    /// Primary brand colors.
    enum Colors {
        /// Newton's primary blue — used for interactive elements.
        static let primary = Color.blue
        /// Secondary tint for accents.
        static let secondary = Color.indigo
        /// Success / correct state.
        static let success = Color.green
        /// Error / incorrect state.
        static let error = Color.red
        /// Warning state.
        static let warning = Color.orange
        /// Neutral text.
        static let text = Color.primary
        /// Secondary text.
        static let secondaryText = Color.secondary
        /// Background — adapts to light/dark mode.
        static let background = Color(.systemBackground)
        /// Grouped background.
        static let groupedBackground = Color(.systemGroupedBackground)
        /// Card surface.
        static let cardSurface = Color(.secondarySystemGroupedBackground)
    }

    // MARK: - Typography

    /// Font styles following Apple HIG typography scale.
    enum Typography {
        static let largeTitle = Font.largeTitle.weight(.bold)
        static let title = Font.title.weight(.semibold)
        static let title2 = Font.title2.weight(.semibold)
        static let title3 = Font.title3.weight(.medium)
        static let headline = Font.headline
        static let body = Font.body
        static let callout = Font.callout
        static let caption = Font.caption
        static let caption2 = Font.caption2
        static let monospaced = Font.system(.body, design: .monospaced)
    }

    // MARK: - Spacing (following Apple HIG 8pt grid)

    enum Spacing {
        /// 4pt — minimum spacing.
        static let xxs: CGFloat = 4
        /// 8pt — tight spacing.
        static let xs: CGFloat = 8
        /// 12pt — compact spacing.
        static let sm: CGFloat = 12
        /// 16pt — standard spacing.
        static let md: CGFloat = 16
        /// 20pt — comfortable spacing.
        static let lg: CGFloat = 20
        /// 24pt — generous spacing.
        static let xl: CGFloat = 24
        /// 32pt — section spacing.
        static let xxl: CGFloat = 32
    }

    // MARK: - Corner Radius

    enum CornerRadius {
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 16
        static let xlarge: CGFloat = 20
        static let card: CGFloat = 16
    }

    // MARK: - Shadows

    enum Shadows {
        static let small = ShadowStyle(
            color: .black.opacity(0.08), radius: 4, x: 0, y: 2
        )
        static let medium = ShadowStyle(
            color: .black.opacity(0.12), radius: 8, x: 0, y: 4
        )
        static let large = ShadowStyle(
            color: .black.opacity(0.16), radius: 16, x: 0, y: 8
        )
    }

    // MARK: - Animation

    enum Animation {
        static let quick = SwiftUI.Animation.easeInOut(duration: 0.2)
        static let standard = SwiftUI.Animation.easeInOut(duration: 0.35)
        static let slow = SwiftUI.Animation.easeInOut(duration: 0.5)
        static let spring = SwiftUI.Animation.spring(response: 0.4, dampingFraction: 0.75)
        static let bouncy = SwiftUI.Animation.spring(response: 0.5, dampingFraction: 0.6)
    }
}

/// Shadow style wrapper.
struct ShadowStyle {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
}

/// View modifier for applying Newton shadows.
struct NewtonShadow: ViewModifier {
    let style: ShadowStyle

    func body(content: Content) -> some View {
        content.shadow(
            color: style.color,
            radius: style.radius,
            x: style.x,
            y: style.y
        )
    }
}

extension View {
    func newtonShadow(_ style: ShadowStyle) -> some View {
        modifier(NewtonShadow(style: style))
    }
}
