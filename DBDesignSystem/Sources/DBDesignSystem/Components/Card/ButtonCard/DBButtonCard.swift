//
//  DBButtonCard.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 11/12/26.
//

import SwiftUI

public struct DBButtonCard: View {
    @Environment(\.dbTheme) private var theme
    private let model: DBButtonCardModel
    private let onAction: () -> Void

    public init(model: DBButtonCardModel, onAction: @escaping () -> Void) {
        self.model = model
        self.onAction = onAction
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: DBRadius.radius24)
        Button(action: onAction) {
            HStack(alignment: .top, spacing: DBSpacing.space8) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(model.title, bundle: model.bundle ?? .module)
                        .dbTypography(theme.typography.cardTitle)
                        .foregroundStyle(isProminent ? theme.colors.onPrimary : theme.colors.primaryText)
                    Text(model.subtitle, bundle: model.bundle ?? .module)
                        .dbTypography(theme.typography.body)
                        .foregroundStyle(isProminent ? DBColor.Violet.pale : theme.colors.action)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

                if let state = model.checkState {
                    DBCheck(model: .init(state: state))
                        .foregroundStyle(isProminent ? theme.colors.onPrimary : theme.colors.action)
                }
            }
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 27)
            .padding(.vertical, 20)
            .frame(minHeight: 113)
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
