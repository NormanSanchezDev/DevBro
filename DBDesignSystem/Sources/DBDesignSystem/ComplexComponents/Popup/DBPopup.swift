//
//  DBPopup.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

/// A card with a title, a message, a main action and an optional way out.
///
/// A model with the mascot draws the DevBro bird speaking the title and message.
///
/// `dbPopup(_:onConfirm:onCancel:)` centers it over a darkened screen, so features
/// rarely create it directly.
///
/// ## Example
///
/// ```swift
/// DBPopup(model: .init(
///     title: "popup_title",
///     message: "popup_message",
///     confirmTitle: "flow_continue",
///     cancelTitle: "flow_cancel",
///     bundle: .module
/// )) {
///     viewModel.confirm()
/// } onCancel: {
///     viewModel.cancel()
/// }
/// ```
public struct DBPopup: View {
    @Environment(\.dbTheme) private var theme
    private let model: DBPopupModel
    private let onConfirm: () -> Void
    private let onCancel: () -> Void

    /// Creates the card.
    ///
    /// - Parameters:
    ///   - model: The localized texts.
    ///   - onConfirm: Runs when the main action is pressed.
    ///   - onCancel: Runs when the user gives up. Never runs if the model has no cancel title.
    public init(model: DBPopupModel, onConfirm: @escaping () -> Void, onCancel: @escaping () -> Void = {}) {
        self.model = model
        self.onConfirm = onConfirm
        self.onCancel = onCancel
    }

    public var body: some View {
        VStack(spacing: DBSpacing.space8) {
            if model.showsMascot {
                mascot
                message
                    .frame(maxWidth: .infinity)
                    .padding(DBSpacing.space12)
                    .background(theme.colors.selection, in: .rect(cornerRadius: DBRadius.radius14))
                    .overlay(alignment: .top) {
                        speechTail
                    }
            } else {
                message
            }
            VStack(spacing: DBSpacing.space4) {
                DBButton(model: .init(title: model.confirmTitle, bundle: model.bundle), onAction: onConfirm)
                    .accessibilityIdentifier("popup_confirm")
                if let cancelTitle = model.cancelTitle {
                    DBButton(model: .init(title: cancelTitle, type: .tertiary, bundle: model.bundle), onAction: onCancel)
                        .accessibilityIdentifier("popup_cancel")
                }
            }
            .padding(.top, DBSpacing.space8)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .padding(DBSpacing.space16)
        .frame(maxWidth: DBSize.size280)
        .background(theme.colors.elevatedSurface, in: .rect(cornerRadius: DBRadius.radius24))
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
    }

    private var message: some View {
        VStack(spacing: DBSpacing.space8) {
            Text(model.title, bundle: model.bundle ?? .module)
                .dbTypography(theme.typography.subtitle)
                .foregroundStyle(theme.colors.primaryText)
                .accessibilityAddTraits(.isHeader)
            Text(model.message, bundle: model.bundle ?? .module)
                .dbTypography(theme.typography.body)
                .foregroundStyle(theme.colors.secondaryText)
        }
    }

    private var mascot: some View {
        DBImage(model: .init(imageName: "devbro_bird"))
            .frame(width: DBSize.size105, height: DBSize.size105)
            .padding(.bottom, DBSpacing.space8)
            .accessibilityHidden(true)
    }

    private var speechTail: some View {
        Rectangle()
            .fill(theme.colors.selection)
            .frame(width: DBSize.size16, height: DBSize.size16)
            .rotationEffect(.degrees(45))
            .offset(y: -DBSize.size8)
            .accessibilityHidden(true)
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    DBPopup(model: .init(title: "Title", message: "Message", confirmTitle: "Continue", cancelTitle: "Cancel")) {
    } onCancel: {
    }
    .padding(DBSpacing.medium)
}
#endif
