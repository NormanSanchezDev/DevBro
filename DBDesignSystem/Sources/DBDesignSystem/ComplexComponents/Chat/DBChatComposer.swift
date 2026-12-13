//
//  DBChatComposer.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI

/// A multiline message field with a send button, for the bottom of a conversation.
///
/// The button is disabled while the text is blank or while a message is being sent.
/// The caller clears the text after sending it.
///
/// ## Example
///
/// ```swift
/// struct Composer: View {
///     @State private var draft = ""
///
///     var body: some View {
///         DBChatComposer(
///             model: .init(placeholder: "chat_placeholder", sendLabel: "chat_send", bundle: .module),
///             text: $draft
///         ) {
///             print(draft)
///             draft = ""
///         }
///     }
/// }
/// ```
public struct DBChatComposer: View {
    private static let maximumLines = 5

    @Environment(\.dbTheme) private var theme
    @Binding private var text: String
    private let model: DBChatComposerModel
    private let isSending: Bool
    private let onSend: () -> Void

    /// Creates a composer bound to the draft.
    ///
    /// - Parameters:
    ///   - model: The placeholder and the label of the send button.
    ///   - text: The draft the field edits.
    ///   - isSending: Whether a message is in flight, which disables the button.
    ///   - onSend: Runs when the button is pressed.
    public init(
        model: DBChatComposerModel,
        text: Binding<String>,
        isSending: Bool = false,
        onSend: @escaping () -> Void
    ) {
        self.model = model
        self._text = text
        self.isSending = isSending
        self.onSend = onSend
    }

    private var canSend: Bool {
        !isSending && !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    public var body: some View {
        HStack(alignment: .bottom, spacing: DBSpacing.space8) {
            field
            sendButton
        }
        .padding(.horizontal, DBSpacing.medium)
        .padding(.vertical, DBSpacing.space8)
        .background(.ultraThinMaterial)
    }

    private var field: some View {
        TextField(text: $text, axis: .vertical) {
            Text(model.placeholder, bundle: model.bundle)
        }
        .lineLimit(1...Self.maximumLines)
        .dbTypography(theme.typography.body)
        .foregroundStyle(theme.colors.primaryText)
        .padding(.horizontal, DBSpacing.space16)
        .padding(.vertical, DBSpacing.space12)
        .frame(minHeight: DBSize.minimumTouchTarget)
        .background(theme.colors.surface, in: RoundedRectangle(cornerRadius: DBRadius.radius24))
        .overlay {
            RoundedRectangle(cornerRadius: DBRadius.radius24)
                .strokeBorder(theme.colors.border)
                .allowsHitTesting(false)
        }
        .accessibilityIdentifier("chat_field")
    }

    private var sendButton: some View {
        Button(action: onSend) {
            Image(systemName: "arrow.up")
                .frame(width: DBSize.minimumTouchTarget, height: DBSize.minimumTouchTarget)
                .contentShape(Circle())
        }
        .buttonStyle(.glassProminent)
        .buttonBorderShape(.circle)
        .tint(theme.colors.primary)
        .disabled(!canSend)
        .accessibilityLabel(Text(model.sendLabel, bundle: model.bundle))
        .accessibilityIdentifier("chat_send")
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    @Previewable @State var draft = "How do actors work?"

    DBChatComposer(
        model: .init(placeholder: "Message", sendLabel: "Send", bundle: .module),
        text: $draft
    ) {
        draft = ""
    }
}
#endif
