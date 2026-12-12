//
//  DBButton.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI

/// A themed button with the five variants from the DevBro design system.
///
/// The button takes the full available width. To group several actions, put them in a
/// ``DBActionBar`` and leave padding and spacing to the bar.
///
/// ## Example
///
/// ```swift
/// DBButton(model: .init(title: "flow_continue", bundle: .module)) {
///     viewModel.continueFlow()
/// }
///
/// DBButton("flow_retry", type: .secondary, systemImage: "arrow.clockwise", bundle: .module) {
///     viewModel.retry()
/// }
/// ```
public struct DBButton: View {
    @Environment(\.dbTheme) private var theme

    private let model: DBButtonModel
    private let onAction: () -> Void

    /// Creates a button from a model.
    ///
    /// - Parameters:
    ///   - model: The label, variant and optional symbol.
    ///   - onAction: Runs when the button is pressed. Never runs for
    ///     ``DBButtonType/disabled``.
    public init(
        model: DBButtonModel,
        onAction: @escaping () -> Void = {}
    ) {
        self.model = model
        self.onAction = onAction
    }

    /// Creates a button without building the model at the call site.
    ///
    /// - Parameters:
    ///   - title: The localization key of the label.
    ///   - type: The visual prominence of the button.
    ///   - systemImage: An SF Symbol shown before the title.
    ///   - bundle: The bundle that owns the key. `nil` uses the design system bundle.
    ///   - action: Runs when the button is pressed.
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
        case .highlight:
            button
                .buttonStyle(.plain)
                .foregroundStyle(theme.colors.action)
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
