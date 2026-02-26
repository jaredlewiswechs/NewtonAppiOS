// CardFlip3D.swift
// Newton
//
// 3D card flip animation for flashcard review.

import SwiftUI

/// 3D card flip animation modifier.
struct CardFlip3D: ViewModifier {
    let isFlipped: Bool

    func body(content: Content) -> some View {
        content
            .rotation3DEffect(
                .degrees(isFlipped ? 180 : 0),
                axis: (x: 0, y: 1, z: 0),
                perspective: 0.5
            )
            .animation(NewtonTheme.Animation.spring, value: isFlipped)
    }
}

/// A 3D flippable card view with a front and back side.
struct FlippableCard<Front: View, Back: View>: View {
    @Binding var isFlipped: Bool
    let front: Front
    let back: Back

    init(
        isFlipped: Binding<Bool>,
        @ViewBuilder front: () -> Front,
        @ViewBuilder back: () -> Back
    ) {
        self._isFlipped = isFlipped
        self.front = front()
        self.back = back()
    }

    var body: some View {
        ZStack {
            front
                .opacity(isFlipped ? 0 : 1)
                .accessibilityHidden(isFlipped)

            back
                .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
                .opacity(isFlipped ? 1 : 0)
                .accessibilityHidden(!isFlipped)
        }
        .rotation3DEffect(
            .degrees(isFlipped ? 180 : 0),
            axis: (x: 0, y: 1, z: 0),
            perspective: 0.5
        )
        .animation(NewtonTheme.Animation.spring, value: isFlipped)
        .onTapGesture {
            isFlipped.toggle()
        }
    }
}

extension View {
    func cardFlip3D(isFlipped: Bool) -> some View {
        modifier(CardFlip3D(isFlipped: isFlipped))
    }
}
