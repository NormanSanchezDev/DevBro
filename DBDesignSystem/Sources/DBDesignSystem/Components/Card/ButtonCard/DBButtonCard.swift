//
//  DBButtonCard.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

/// Presents a full-width button with a title, subtitle, and optional check.
///
/// Use the action to update selection in the caller. The card reserves the same
/// space for a checked or unchecked indicator so its text stays in place.
/// A checked card exposes its selected state to assistive technologies.
///
/// ## Example
///
/// ```swift
/// DBButtonCard(model: .init(
///     title: "level_beginner",
///     subtitle: "level_beginner_detail",
///     checkState: selection == .beginner ? .checked : .unchecked,
///     bundle: .module
/// )) {
///     selection = .beginner
/// }
/// ```
public struct DBButtonCard: View {
    @Environment(\.dbTheme) private var theme
    private let model: DBButtonCardModel
    private let onAction: () -> Void

    /// Creates a button card from a model and calls the action when pressed.
    ///
    /// - Parameters:
    ///   - model: The texts, prominence and selection state.
    ///   - onAction: Runs when the card is pressed. A disabled check blocks it.
    public init(model: DBButtonCardModel, onAction: @escaping () -> Void) {
        self.model = model
        self.onAction = onAction
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: DBRadius.radius24)
        Button(action: onAction) {
            HStack(alignment: .top, spacing: DBSpacing.space8) {
                VStack(alignment: .leading, spacing: DBSpacing.space5) {
                    Text(model.title, bundle: model.bundle ?? .module)
                        .dbTypography(theme.typography.cardTitle)
                        .foregroundStyle(isProminent ? theme.colors.onPrimary : theme.colors.primaryText)
                    if let subtitle = model.subtitle {
                        Text(subtitle, bundle: model.bundle ?? .module)
                            .dbTypography(theme.typography.body)
                            .foregroundStyle(isProminent ? DBColor.Violet.pale : theme.colors.action)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

                if let state = model.checkState {
                    DBCheck(model: .init(state: state))
                        .foregroundStyle(isProminent ? theme.colors.onPrimary : theme.colors.action)
                }
            }
            .multilineTextAlignment(.leading)
            .padding(.horizontal, DBSpacing.space27)
            .padding(.vertical, model.subtitle == nil ? DBSpacing.small : DBSpacing.space20)
            .frame(minHeight: model.subtitle == nil ? DBSize.minimumTouchTarget : DBSize.size113)
            .background {
                shape.fill(
                    LinearGradient(
                        colors: [DBColor.Violet.indigo, DBColor.Violet.accent],
                        startPoint: .topLeading,
                        endPoint: UnitPoint(x: 1.65, y: 1.4)
                    )
                    .opacity(isProminent ? 0.9 : 0.19)
                )
            }
            .overlay {
                shape.strokeBorder(theme.colors.accent.opacity(0.45))
            }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .disabled(model.checkState == .disabled)
        .accessibilityAddTraits(model.checkState == .checked ? .isSelected : [])
    }

    private var isProminent: Bool { model.variant == .prominent }
}
