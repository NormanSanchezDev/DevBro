//
//  DBButton.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI

/// A themed button with the four variants from the DevBro design system.
public struct DBButton: View {
    @Environment(\.dbTheme) private var theme

    private let model: DBButtonModel
    private let onAction: () -> Void

    public init(
        model: DBButtonModel,
        onAction: @escaping () -> Void = {}
    ) {
        self.model = model
        self.onAction = onAction
    }

    public init(
        _ title: LocalizedStringKey,
        type: DBButtonType = .primary,
        systemImage: String? = nil,
        bundle: Bundle? = nil,
        action: @escaping () -> Void
    ) {
        self.init(
            model: DBButtonModel(
                title: title,
                type: type,
                systemImage: systemImage,
                bundle: bundle
            ),
            onAction: action
        )
    }

    @ViewBuilder
    public var body: some View {
        switch model.type {
        case .primary:
            button
                .buttonStyle(.glassProminent)
                .tint(theme.colors.primary)
        case .secondary:
            button
                .buttonStyle(.glass)
        case .tertiary:
            button
                .buttonStyle(.plain)
                .tint(theme.colors.tertiary)
        case .disabled:
            button
                .buttonStyle(.glass)
                .tint(.gray)
                .disabled(true)
        }
    }

    private var button: some View {
        Button(action: onAction) {
            label
                .dbTypography(theme.typography.subtitle)
                .frame(maxWidth: .infinity, minHeight: DBSize.size40)
                .contentShape(Capsule())
        }
        .buttonBorderShape(.capsule)
        .disabled(model.type == .disabled)
    }

    @ViewBuilder
    private var label: some View {
        if let systemImage = model.systemImage {
            Label {
                Text(model.title, bundle: model.bundle ?? .module)
            } icon: {
                Image(systemName: systemImage)
            }
        } else {
            Text(model.title, bundle: model.bundle ?? .module)
        }
    }
}

#if DEBUG
#Preview("DBButton · Variants") {
    DBBackground {
        VStack(spacing: DBSpacing.space16) {
            ForEach(DBButtonType.allCases) { type in
                DBButton(
                    model: .init(
                        title: LocalizedStringKey(type.rawValue),
                        type: type
                    )
                ).frame(maxWidth: .infinity)
            }
        }.frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
}
#endif
