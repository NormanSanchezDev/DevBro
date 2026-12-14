//
//  DBComplexCard.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 13/12/26.
//

import SwiftUI

/// A card that introduces a topic with a symbol, texts and up to three optional buttons.
///
/// A card without buttons that receives an action is pressable as a whole. The card
/// takes the full available width and adds no outer margin. On a filled background
/// (``DBBackgroundStyle/plane`` and ``DBBackgroundStyle/gradient``) texts and buttons
/// switch to their light-on-color treatment.
///
/// ## Example
///
/// ```swift
/// DBComplexCard(model: .init(
///     title: "main_title",
///     body: "main_detail",
///     systemImage: "sparkles",
///     bundle: .module
/// )) { _ in
///     viewModel.continueFlow()
/// }
/// ```
public struct DBComplexCard: View {
    @Environment(\.dbTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme

    private let model: DBComplexCardModel
    private let onAction: ((DBComplexCardAction) -> Void)?

    /// Creates a card from a model and reports what was pressed.
    ///
    /// - Parameters:
    ///   - model: The texts, symbol, buttons and background.
    ///   - onAction: Runs with the pressed button, or with ``DBComplexCardAction/card``
    ///     when a card without buttons is pressed. `nil` leaves such a card static.
    public init(model: DBComplexCardModel, onAction: ((DBComplexCardAction) -> Void)? = nil) {
        self.model = model
        self.onAction = onAction
    }

    public var body: some View {
        card
            .overlay(alignment: .topTrailing) {
                if let onClose = model.onClose {
                    closeButton(onClose)
                        .padding(DBSpacing.space20)
                }
            }
    }

    // MARK: - Card

    @ViewBuilder
    private var card: some View {
        if model.actions == nil, let onAction {
            Button {
                onAction(.card)
            } label: {
                surface
                    .contentShape(shape)
            }
            .buttonStyle(.plain)
        } else {
            surface
        }
    }

    private var surface: some View {
        VStack(alignment: .leading, spacing: DBSpacing.space12) {
            header
            texts
            if let actions = model.actions {
                buttons(actions)
                    .padding(.top, DBSpacing.space4)
                    .environment(\.colorScheme, isFilled ? .dark : colorScheme)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DBSpacing.space20)
        .background {
            if let artwork = model.artwork {
                DBArtworkBackground(artwork: artwork)
            }
        }
        .dbBackgroundStyle(model.artwork == nil ? model.backgroundStyle : .surface)
        .clipShape(shape)
        .overlay {
            shape
                .strokeBorder(borderColor, lineWidth: DBSize.hairline)
                .allowsHitTesting(false)
        }
        .shadow(color: .black.opacity(0.1), radius: DBShadow.cardRadius, y: DBShadow.cardOffset)
    }

    // MARK: - Header

    @ViewBuilder
    private var header: some View {
        if model.systemImage != nil || model.onClose != nil {
            HStack(alignment: .top) {
                if let systemImage = model.systemImage {
                    badge(systemImage)
                }
                Spacer()
            }
            .frame(minHeight: DBSize.minimumTouchTarget)
        }
    }

    private func badge(_ systemImage: String) -> some View {
        Image(systemName: systemImage)
            .dbTypography(theme.typography.subtitle)
            .foregroundStyle(accentColor)
            .frame(width: DBSize.minimumTouchTarget, height: DBSize.minimumTouchTarget)
            .background(accentColor.opacity(0.16), in: .rect(cornerRadius: DBRadius.radius14))
            .accessibilityHidden(true)
    }

    private func closeButton(_ onClose: @escaping VoidClosure) -> some View {
        Button(action: onClose) {
            Image(systemName: "xmark")
                .foregroundStyle(detailColor)
                .frame(width: DBSize.minimumTouchTarget, height: DBSize.minimumTouchTarget)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("complex_card_close", bundle: .module))
    }

    // MARK: - Texts

    private var texts: some View {
        VStack(alignment: .leading, spacing: DBSpacing.space8) {
            text(model.title, type: .title2, color: titleColor)
                .accessibilityAddTraits(.isHeader)
            if let subtitle = model.subtitle {
                text(subtitle, type: .headline, color: accentColor)
            }
            if let body = model.body {
                text(body, type: .body, color: detailColor)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func text(_ key: LocalizedStringKey, type: DBTextType, color: Color) -> some View {
        DBText(model: .init(key, type: type, isMultiline: true, customColor: color, bundle: model.bundle))
    }

    // MARK: - Actions

    @ViewBuilder
    private func buttons(_ actions: DBButtonActions) -> some View {
        if actions.secondary != nil && actions.tertiary != nil {
            VStack(spacing: DBSpacing.space8) {
                buttonList(actions)
            }
        } else {
            HStack(spacing: DBSpacing.space8) {
                buttonList(actions)
            }
        }
    }

    @ViewBuilder
    private func buttonList(_ actions: DBButtonActions) -> some View {
        button(actions.primary, action: .primary)
        if let secondary = actions.secondary {
            button(secondary, action: .secondary)
        }
        if let tertiary = actions.tertiary {
            button(tertiary, action: .tertiary)
        }
    }

    private func button(_ button: DBButtonModel, action: DBComplexCardAction) -> some View {
        DBButton(model: button) {
            onAction?(action)
        }
    }

    // MARK: - Shape

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: DBRadius.radius24, style: .continuous)
    }

    // MARK: - Colors

    private var isFilled: Bool { model.artwork != nil || model.backgroundStyle != .surface }
    private var titleColor: Color { isFilled ? theme.colors.onPrimary : theme.colors.primaryText }
    private var accentColor: Color { isFilled ? theme.colors.onPrimary : theme.colors.accent }
    private var detailColor: Color { isFilled ? theme.colors.onPrimary.opacity(0.85) : theme.colors.secondaryText }
    private var borderColor: Color { isFilled ? theme.colors.onPrimary.opacity(0.18) : theme.colors.border }
}

// MARK: - Preview
#if DEBUG
#Preview("DBComplexCard · Styles") {
    DBBackground {
        ScrollView {
            VStack(spacing: DBSpacing.small) {
                ForEach(DBBackgroundStyle.allCases, id: \.self) { style in
                    DBComplexCard(model: .init(
                        title: "Lorem ipsum",
                        subtitle: "Lorem ipsum dolor sit amet.",
                        body: "Consectetur adipiscing elit. Donec vehicula, ipsum vitae vehicula viverra.",
                        systemImage: "sparkles",
                        actions: (primary: .init(title: "Example", bundle: .main), secondary: nil, tertiary: nil),
                        backgroundStyle: style,
                        bundle: .main,
                        onClose: {}
                    ))
                }
            }
            .padding(DBSpacing.medium)
        }
    }
}
#endif
