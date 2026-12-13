//
//  DBInput.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI

/// A labeled text field for the email and password steps of authentication.
///
/// The kind in the model selects the keyboard, the autofill content type and whether
/// the text is hidden. Password fields have a button that reveals the text. A model
/// with an error marks the border and writes the message under the field.
///
/// ## Example
///
/// ```swift
/// struct Credentials: View {
///     @State private var email = ""
///     @State private var password = ""
///
///     var body: some View {
///         DBInput(model: .init(title: "email", kind: .email, bundle: .module), value: $email) { isEditing in
///             print(isEditing ? "Typing the email" : "Left the email field")
///         }
///         DBInput(model: .init(title: "password", kind: .password, bundle: .module), value: $password)
///     }
/// }
/// ```
public struct DBInput: View {
    private enum Field {
        case plain
        case secure
    }

    @Environment(\.dbTheme) private var theme
    @FocusState private var focus: Field?
    @State private var revealsText = false
    @Binding private var value: String
    private let model: DBInputModel
    private let onEditingChange: (Bool) -> Void

    /// Creates a field bound to a value.
    ///
    /// - Parameters:
    ///   - model: The label, the kind of field and its error.
    ///   - value: The text the field edits.
    ///   - onEditingChange: Receives `true` when the field gets the keyboard focus and `false` when it loses it.
    public init(model: DBInputModel, value: Binding<String>, onEditingChange: @escaping (Bool) -> Void = { _ in }) {
        self.model = model
        _value = value
        self.onEditingChange = onEditingChange
    }

    public var body: some View {
        let label = Text(model.title, bundle: model.bundle)
        VStack(alignment: .leading, spacing: DBSpacing.space8) {
            label.dbTypography(theme.typography.label)
                .accessibilityHidden(true)
            box(label: label)
            if let errorMessage = model.errorMessage {
                Text(errorMessage, bundle: model.bundle)
                    .dbTypography(theme.typography.label)
                    .foregroundStyle(theme.colors.error)
                    .accessibilityIdentifier("input_error")
            }
        }
        .foregroundStyle(theme.colors.primaryText)
        .animation(.snappy, value: model.errorMessage)
        .onChange(of: focus) { previous, current in
            guard (previous == nil) != (current == nil) else { return }
            onEditingChange(current != nil)
        }
    }

    private func box(label: Text) -> some View {
        HStack(spacing: DBSpacing.none) {
            field(label: label)
                .dbTypography(theme.typography.body)
                .frame(minHeight: DBSize.minimumTouchTarget)
            if isPassword {
                revealButton
            }
        }
        .padding(.leading, DBSpacing.small)
        .padding(.trailing, isPassword ? DBSpacing.none : DBSpacing.small)
        .background(theme.colors.surface, in: RoundedRectangle(cornerRadius: DBRadius.radius12))
        .overlay {
            RoundedRectangle(cornerRadius: DBRadius.radius12)
                .strokeBorder(model.errorMessage == nil ? theme.colors.border : theme.colors.error)
                .allowsHitTesting(false)
        }
    }

    @ViewBuilder
    private func field(label: Text) -> some View {
        switch model.kind {
        case .email:
            TextField(text: $value) { label }
                .keyboardType(.emailAddress)
                .textContentType(.username)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .focused($focus, equals: .plain)
        case .password:
            passwordFields(label: label).textContentType(.password)
        case .newPassword:
            passwordFields(label: label).textContentType(.newPassword)
        }
    }

    private func passwordFields(label: Text) -> some View {
        ZStack {
            TextField(text: $value) { label }
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .focused($focus, equals: .plain)
                .opacity(revealsText ? 1 : 0)
                .accessibilityHidden(!revealsText)
            SecureField(text: $value) { label }
                .focused($focus, equals: .secure)
                .opacity(revealsText ? 0 : 1)
                .accessibilityHidden(revealsText)
        }
    }

    private var revealButton: some View {
        Button {
            let keepsFocus = focus != nil
            revealsText.toggle()
            if keepsFocus { focus = revealsText ? .plain : .secure }
        } label: {
            Image(systemName: revealsText ? "eye.slash" : "eye")
                .foregroundStyle(theme.colors.secondaryText)
                .contentTransition(.symbolEffect(.replace))
                .frame(width: DBSize.minimumTouchTarget, height: DBSize.minimumTouchTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(revealsText ? "input_hide_password" : "input_show_password", bundle: .module))
        .accessibilityIdentifier("input_reveal")
    }

    private var isPassword: Bool {
        model.kind != .email
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    VStack(spacing: DBSpacing.small) {
        DBInput(model: .init(title: "Email", kind: .email, errorMessage: "The @ is missing."), value: .constant("dev"))
        DBInput(model: .init(title: "Password", kind: .newPassword), value: .constant("secret"))
    }
    .padding(DBSpacing.medium)
}
#endif
