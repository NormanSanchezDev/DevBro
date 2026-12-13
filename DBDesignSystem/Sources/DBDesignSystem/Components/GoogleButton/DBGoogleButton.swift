//
//  DBGoogleButton.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

/// The sign in with Google button, drawn with Google's branding rules.
///
/// The colors, Google Sans Medium 14/20, the unaltered "G" logo and the iOS padding
/// come from Google and do not follow the DevBro palette. The button takes the full
/// available width.
///
/// ## Example
///
/// ```swift
/// DBGoogleButton(model: .init(title: "auth_google", bundle: .module)) {
///     viewModel.signInWithGoogle()
/// }
/// ```
public struct DBGoogleButton: View {
    @Environment(\.dbTheme) private var theme

    private let model: DBGoogleButtonModel
    private let onAction: () -> Void

    /// Creates the button from a model.
    ///
    /// - Parameters:
    ///   - model: The localized label.
    ///   - onAction: Runs when the button is pressed.
    public init(model: DBGoogleButtonModel, onAction: @escaping () -> Void) {
        self.model = model
        self.onAction = onAction
    }

    public var body: some View {
        let isDark = theme.colorScheme == .dark
        Button(action: onAction) {
            HStack(spacing: DBSpacing.space12) {
                Image("google_g", bundle: .module)
                    .resizable()
                    .scaledToFit()
                    .frame(width: DBSize.size20, height: DBSize.size20)
                    .accessibilityHidden(true)
                Text(model.title, bundle: model.bundle ?? .module)
                    .dbTypography(theme.typography.providerButton)
                    .foregroundStyle(color(isDark ? 0xE3E3E3 : 0x1F1F1F))
            }
            .padding(.horizontal, DBSpacing.space16)
            .frame(maxWidth: .infinity, minHeight: DBSize.size52)
            .background(color(isDark ? 0x131314 : 0xFFFFFF), in: .capsule)
            .overlay {
                Capsule().strokeBorder(color(isDark ? 0x8E918F : 0x747775), lineWidth: DBSize.hairline)
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func color(_ hex: UInt32) -> Color {
        Color(
            red: Double(hex >> 16 & 0xFF) / 255,
            green: Double(hex >> 8 & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    DBGoogleButton(model: .init(title: "Continue with Google", bundle: .main)) {}
        .padding(DBSpacing.medium)
}
#endif
