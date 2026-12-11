import SwiftUI

/// Text styled with the current DevBro theme.
public struct DBText: View {
    @Environment(\.dbTheme) private var theme
    private let model: DBTextModel

    public init(model: DBTextModel) {
        self.model = model
    }

    public var body: some View {
        Text(model.text)
            .bold(model.isBold == true)
            .foregroundStyle(model.customColor ?? theme.colors.primaryText)
            .dbTypography(style)
            .multilineTextAlignment(model.textAlignment)
    }

    private var style: DBTypography.Style {
        switch model.type {
        case .largeTitle: theme.typography.display
        case .title: theme.typography.title
        case .title2, .title3, .headline: theme.typography.subtitle
        case .body, .callout: theme.typography.body
        case .footnote, .caption: theme.typography.label
        case .caption2: theme.typography.data
        }
    }
}

#Preview {
    ScrollView {
        ForEach(DBTextType.allCases) { type in
            DBText(model: .init("Confidence through curiosity.", type: type))
        }
        .padding(.horizontal, DBSpacing.space24)
    }
    .frame(maxWidth: .infinity)
}
