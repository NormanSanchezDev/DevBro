//
//  DBCard.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//

import SwiftUI

/// A themed card that renders the content described by a ``DBCardModel``.
///
/// The card takes the full width and adds its own horizontal margin. For custom
/// content use ``DBCardView``.
///
/// ## Example
///
/// ```swift
/// DBCard(
///     model: .init(
///         title: .init("card_title", type: .title, bundle: .module),
///         description: .init("card_detail", bundle: .module)
///     ),
///     type: .highlighted
/// )
/// ```
public struct DBCard: View {
    @Environment(\.dbTheme) private var theme
    private let model: DBCardModel
    private let type: DBCardType

    /// Creates a card.
    ///
    /// - Parameters:
    ///   - model: The texts and optional background.
    ///   - type: The color treatment. Text without a custom color follows it.
    public init(model: DBCardModel, type: DBCardType = .simple) {
        self.model = model
        self.type = type
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DBSpacing.space12) {
            text(model.title)
            if let subtitle = model.subtitle {
                text(subtitle)
            }
            if let description = model.description {
                text(description)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DBSpacing.space20)
        .background {
            ZStack {
                backgroundColor
                if let image = model.imageBackground {
                    image
                        .resizable()
                        .scaledToFill()
                }
                if let gradient = model.backgroundGradient {
                    LinearGradient(
                        gradient: gradient,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: DBRadius.radius24, style: .continuous))
        }
        .overlay {
            RoundedRectangle(cornerRadius: DBRadius.radius24, style: .continuous)
                .stroke(borderColor, lineWidth: DBSize.hairline)
        }
        .padding(.horizontal, DBSpacing.space20)
    }

    private var backgroundColor: Color {
        switch type {
        case .simple: theme.card.background
        case .inverted: theme.colors.primaryText
        case .highlighted: theme.colors.action
        }
    }

    private var foregroundColor: Color {
        switch type {
        case .simple: theme.colors.primaryText
        case .inverted: theme.colors.background
        case .highlighted: theme.colors.onAction
        }
    }

    private var borderColor: Color {
        type == .simple ? theme.card.border : .clear
    }

    private func text(_ model: DBTextModel) -> some View {
        DBText(
            model: DBTextModel(
                model.text,
                type: model.type,
                isBold: model.isBold,
                isMultiline: model.isMultiline,
                isFromHtml: model.isFromHtml,
                customColor: model.customColor ?? foregroundColor,
                textAlignment: model.textAlignment,
                bundle: model.bundle,
                onTapClick: model.onTapClick
            )
        )
    }
}

#if DEBUG
#Preview("DBCard") {
    DBBackground {
        DBCard(
            model: DBCardModel(
                title: .init("Title", type: .title),
                subtitle: .init("Subtitle", type: .headline),
                description: .init("Card description.")
            )
        )
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
}
#endif
