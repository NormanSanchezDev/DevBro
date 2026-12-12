import SwiftUI

/// Text styled with the current DevBro theme.
///
/// The model supplies the localized key, the semantic role and the optional tap
/// action. Localized strings can carry `<a href>`, `<b>`, `<strong>` and `<br>`
/// markup, which renders as links, emphasis and line breaks.
///
/// Keys resolve in the design system bundle unless the model names another one, so
/// pass `bundle: .module` for text that belongs to your feature.
///
/// ## Example
///
/// ```swift
/// DBText(model: .init("main_title", type: .title, isBold: true, bundle: .module))
///
/// DBText(model: .init("main_terms", type: .footnote, bundle: .module) {
///     showTerms = true
/// })
/// ```
public struct DBText: View {
    @Environment(\.dbTheme) private var theme
    @Environment(\.locale) private var locale
    private let model: DBTextModel

    /// Creates the text from its model.
    ///
    /// - Parameter model: The content, semantic role and behavior of the text.
    public init(model: DBTextModel) {
        self.model = model
    }

    public var body: some View {
        if let action = model.onTapClick {
            Button(action: action) {
                lineLimitedText
            }
            .buttonStyle(.plain)
        } else {
            lineLimitedText
        }
    }

    @ViewBuilder
    private var lineLimitedText: some View {
        if let isMultiline = model.isMultiline {
            styledText.lineLimit(isMultiline ? nil : 1)
        } else {
            styledText
        }
    }

    private var styledText: some View {
        text
            .bold(model.isBold == true)
            .foregroundStyle(model.customColor ?? theme.colors.primaryText)
            .dbTypography(style)
            .multilineTextAlignment(model.textAlignment)
    }

    private var text: Text {
        if var html = model.localizedHTML(locale: locale, bundle: model.bundle ?? .module) {
            if model.onTapClick != nil {
                html.link = nil
            }
            return Text(html).underline(false)
        }
        return Text(model.text, bundle: model.bundle ?? .module)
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

extension DBTextModel {
    func localizedHTML(locale: Locale) -> AttributedString? {
        localizedHTML(locale: locale, bundle: bundle ?? .module)
    }

    /// SwiftUI doesn't expose the underlying key, so it is round-tripped to keep
    /// interpolated keys on the native `Text` localization path.
    func localizedHTML(locale: Locale, bundle: Bundle) -> AttributedString? {
        guard isFromHtml != false else { return nil }
        guard let key = Mirror(reflecting: text).descendant("key") as? String,
              LocalizedStringKey(key) == text else {
            return nil
        }

        let localized = String(localized: String.LocalizationValue(key), bundle: bundle, locale: locale)
        guard isFromHtml == true ||
                localized.range(of: #"<(?:a|b|strong)(?=[\s>])"#, options: [.regularExpression, .caseInsensitive]) != nil else {
            return nil
        }
        return DBInlineMarkup.attributedString(from: localized)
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
