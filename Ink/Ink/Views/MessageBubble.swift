// MessageBubble.swift
// Ink
//
// Individual message cell matching iMessage bubble style.

import SwiftUI

struct MessageBubble: View {
    let message: Message

    var body: some View {
        HStack {
            if message.isUser { Spacer(minLength: 60) }

            Text(LocalizedStringKey(message.content))
                .font(.body)
                .foregroundStyle(message.isUser ? .white : .primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    message.isUser
                        ? AnyShapeStyle(.tint)
                        : AnyShapeStyle(Color(.secondarySystemBackground))
                )
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .textSelection(.enabled)

            if !message.isUser { Spacer(minLength: 40) }
        }
        .padding(.horizontal)
        .padding(.vertical, 2)
    }
}
