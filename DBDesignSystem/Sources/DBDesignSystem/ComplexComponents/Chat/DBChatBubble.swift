//
//  DBChatBubble.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

/// Displays a user or assistant message with inline Markdown and optional actions.
///
/// Only inline Markdown is rendered; block syntax such as headings or code fences
/// appears as written. The text can be selected.
///
/// ## Example
///
/// ```swift
/// DBChatBubble(
///     text: "Mark your class with `@Observable`.",
///     role: .assistant,
///     actions: [
///         DBChatBubbleAction(id: "code", title: "Show code", systemImage: "curlybraces") {
///             viewModel.showCode()
///         }
///     ]
/// )
/// ```
public struct DBChatBubble: View {

    @Environment(\.dbTheme)
    private var theme

    private let text: String
    private let role: DBChatRole
    private let actions: [DBChatBubbleAction]

    /// Creates a bubble.
    ///
    /// - Parameters:
    ///   - text: The message, with optional inline Markdown.
    ///   - role: The sender.
    ///   - actions: Buttons shown below the message.
    public init(
        text: String,
        role: DBChatRole,
        actions: [DBChatBubbleAction] = []
    ) {
        self.text = text
        self.role = role
        self.actions = actions
    }

    private var isUser: Bool { role == .user }

    private var bubbleColor: Color { isUser ? theme.colors.primary : theme.colors.elevatedSurface }

    private var textColor: Color {
        isUser ? theme.colors.onPrimary : theme.colors.primaryText
    }

    private var bubbleShape: UnevenRoundedRectangle {
        let large = DBRadius.radius24
        let small = DBRadius.radius8
        return UnevenRoundedRectangle(
            topLeadingRadius: large,
            bottomLeadingRadius: isUser ? large : small,
            bottomTrailingRadius: isUser ? small : large,
            topTrailingRadius: large
        )
    }

    private var renderedText: AttributedString {
        let options = AttributedString.MarkdownParsingOptions(
            interpretedSyntax: .inlineOnlyPreservingWhitespace
        )
        return (try? AttributedString(markdown: text, options: options))
            ?? AttributedString(text)
    }

    public var body: some View {
        HStack {
            if isUser { Spacer(minLength: DBSpacing.space48) }

            VStack(alignment: .leading, spacing: DBSpacing.space12) {
                Text(renderedText)
                    .dbTypography(theme.typography.body)
                    .foregroundStyle(textColor)
                    .tint(textColor)
                    .multilineTextAlignment(.leading)
                    .textSelection(.enabled)

                ForEach(actions) { action in
                    Button(action: action.handler) {
                        Label(action.title, systemImage: action.systemImage)
                            .dbTypography(theme.typography.label)
                    }
                    .buttonStyle(.bordered)
                    .tint(theme.colors.tertiary)
                }
            }
            .padding(.horizontal, DBSpacing.space16)
            .padding(.vertical, DBSpacing.space12)
            .background(bubbleColor, in: bubbleShape)

            if !isUser { Spacer(minLength: DBSpacing.space48) }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(isUser ? "Tú: \(text)" : "SwiftBro: \(text)")
    }
}

#if DEBUG
#Preview {
    VStack(spacing: DBSpacing.space12) {
        DBChatBubble(text: "¿Cómo uso `@Observable`?", role: .user)
        DBChatBubble(
            text: "Marca tu clase con `@Observable` y SwiftUI rastrea solo las propiedades que lee cada vista.",
            role: .assistant,
            actions: [
                DBChatBubbleAction(id: "code", title: "Ver código", systemImage: "chevron.left.forwardslash.chevron.right") {}
            ]
        )
        DBChatTypingIndicator()
    }
    .padding()
}
#endif
