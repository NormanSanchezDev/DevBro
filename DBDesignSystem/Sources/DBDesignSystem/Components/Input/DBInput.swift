import SwiftUI

public struct DBInput: View {
    @Environment(\.dbTheme) private var theme
    @Binding private var value: String
    private let model: DBInputModel

    public init(model: DBInputModel, value: Binding<String>) {
        self.model = model
        _value = value
    }

    public var body: some View {
        let label = Text(model.title, bundle: model.bundle)
        VStack(alignment: .leading, spacing: DBSpacing.space8) {
            label.dbTypography(theme.typography.label)
                .accessibilityHidden(true)
            Group {
                switch model.kind {
                case .email:
                    TextField(text: $value) { label }
                        .keyboardType(.emailAddress)
                        .textContentType(.username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                case .password:
                    SecureField(text: $value) { label }.textContentType(.password)
                case .newPassword:
                    SecureField(text: $value) { label }.textContentType(.newPassword)
                }
            }
            .dbTypography(theme.typography.body)
            .frame(minHeight: DBSize.minimumTouchTarget)
            .padding(.horizontal, DBSpacing.small)
            .background(theme.colors.surface, in: RoundedRectangle(cornerRadius: DBRadius.radius12))
            .overlay {
                RoundedRectangle(cornerRadius: DBRadius.radius12).strokeBorder(theme.colors.border)
                    .allowsHitTesting(false)
            }
        }
        .foregroundStyle(theme.colors.primaryText)
    }
}
