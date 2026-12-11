import SwiftUI
import UIKit

/// Text styled with the current DevBro theme.
public struct DBText: View {
    @Environment(\.dbTheme) private var theme
    @Environment(\.locale) private var locale
    private let model: DBTextModel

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
    @MainActor
    func localizedHTML(locale: Locale) -> AttributedString? {
        localizedHTML(locale: locale, bundle: bundle ?? .module)
    }

    @MainActor
    func localizedHTML(locale: Locale, bundle: Bundle) -> AttributedString? {
        guard isFromHtml != false else { return nil }
        // SwiftUI doesn't expose the underlying key. Round-trip it to keep
        // interpolated keys on the native Text localization path.
        guard let key = Mirror(reflecting: text).descendant("key") as? String,
              LocalizedStringKey(key) == text else {
            return nil
        }

        let localized = String(localized: String.LocalizationValue(key), bundle: bundle, locale: locale)
        guard isFromHtml == true ||
                localized.range(of: #"<(?:a|b|strong)(?=[\s>])"#, options: [.regularExpression, .caseInsensitive]) != nil,
              let html = try? NSAttributedString(
                  data: Data(localized.utf8),
                  options: [.documentType: NSAttributedString.DocumentType.html, .characterEncoding: String.Encoding.utf8.rawValue],
                  documentAttributes: nil
              ) else {
            return nil
        }

        // Copy only the semantic attributes so DBText controls typography and decoration.
        var result = AttributedString(html.string)
        let fullRange = NSRange(location: 0, length: html.length)
        html.enumerateAttribute(.font, in: fullRange) { value, range, _ in
            if let font = value as? UIFont,
               font.fontDescriptor.symbolicTraits.contains(.traitBold),
               let range = Range(range, in: result) {
                result[range].inlinePresentationIntent = .stronglyEmphasized
            }
        }
        html.enumerateAttribute(.link, in: fullRange) { value, range, _ in
            if let url = value as? URL,
               let range = Range(range, in: result),
               let label = nonWhitespaceRange(in: result[range].characters) {
                result[label].link = url
            }
        }
        guard let visibleText = nonWhitespaceRange(in: result.characters) else {
            return AttributedString()
        }
        return AttributedString(result[visibleText])
    }

    private func nonWhitespaceRange(
        in characters: AttributedString.CharacterView
    ) -> Range<AttributedString.Index>? {
        guard let start = characters.firstIndex(where: { !$0.isWhitespace }),
              let end = characters.lastIndex(where: { !$0.isWhitespace }) else {
            return nil
        }
        return start..<characters.index(after: end)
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
