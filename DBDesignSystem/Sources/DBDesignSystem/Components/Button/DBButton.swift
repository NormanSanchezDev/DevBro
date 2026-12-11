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
            model: DBButtonModel(title: title, type: type, systemImage: systemImage, bundle: bundle),
            onAction: action
        )
    }

    @ViewBuilder
    public var body: some View {
        switch model.type {
        case .primary:
            button
                .buttonStyle(.glassProminent)
                .tint(DBColor.Violet.indigo)
        case .secondary:
            button
                .buttonStyle(.glass)
                .tint(DBColor.Violet.indigo)
        case .tertiary:
            button
                .buttonStyle(.plain)
                .tint(DBColor.Violet.indigo)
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
                .frame(minWidth: 164, minHeight: 50)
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
        VStack(spacing: 16) {
            DBButton(model: .init(title: "Primary")) {}
            DBButton(model: .init(title: "Secondary", type: .secondary)) {}
            DBButton(model: .init(title: "Tertiary", type: .tertiary)) {}
            DBButton(model: .init(title: "Disabled", type: .disabled)) {}
        }
        .padding(24)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
}
#endif
