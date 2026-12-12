//
//  DBSpotlightTip.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

/// A tip card with a title, a description, a divider and a continue button.
///
/// `dbSpotlight(target:tip:onContinue:)` places it next to the highlighted element,
/// so features rarely create it directly.
///
/// ## Example
///
/// ```swift
/// DBSpotlightTip(model: .init(
///     title: "tip_title",
///     description: "tip_description",
///     buttonTitle: "flow_continue",
///     bundle: .module
/// )) {
///     viewModel.showNextTip()
/// }
/// ```
public struct DBSpotlightTip: View {
    @Environment(\.dbTheme) private var theme
    private let model: DBSpotlightTipModel
    private let onContinue: () -> Void

    /// Creates the card.
    ///
    /// - Parameters:
    ///   - model: The localized texts.
    ///   - onContinue: Runs when the button is pressed.
    public init(model: DBSpotlightTipModel, onContinue: @escaping () -> Void) {
        self.model = model
        self.onContinue = onContinue
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DBSpacing.space4) {
            Text(model.title, bundle: model.bundle ?? .module)
                .dbTypography(theme.typography.subtitle)
                .foregroundStyle(theme.colors.primaryText)
                .accessibilityAddTraits(.isHeader)
            Text(model.description, bundle: model.bundle ?? .module)
                .dbTypography(theme.typography.label)
                .foregroundStyle(theme.colors.secondaryText)
            Divider()
                .padding(.top, DBSpacing.space4)
            DBButton(model: .init(title: model.buttonTitle, type: .highlight, bundle: model.bundle), onAction: onContinue)
                .accessibilityIdentifier("spotlight_continue")
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, DBSpacing.space16)
        .padding(.top, DBSpacing.space12)
        .padding(.bottom, DBSpacing.space4)
        .frame(maxWidth: DBSize.size280, alignment: .leading)
        .background(theme.colors.elevatedSurface, in: .rect(cornerRadius: DBRadius.radius14))
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    DBSpotlightTip(model: .init(title: "Title", description: "Description", buttonTitle: "Continue")) {}
        .padding(DBSpacing.medium)
}
#endif
