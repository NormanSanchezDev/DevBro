//
//  DBAnswerOptionCard.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

/// A full width card for one answer, identified by a letter.
///
/// The whole card is a button. When selected it changes its background, its border
/// and its letter badge, and reports the selected trait to assistive technologies.
/// The card does not know whether the question accepts one answer or several: the
/// owner decides what a tap does and supplies the updated model.
///
/// ## Example
///
/// ```swift
/// struct Answers: View {
///     @State private var isSelected = false
///
///     var body: some View {
///         DBAnswerOptionCard(model: .init(
///             letter: "A",
///             title: .init("answer_first", bundle: .module),
///             isSelected: isSelected,
///             action: { isSelected.toggle() }
///         ))
///     }
/// }
/// ```
public struct DBAnswerOptionCard: View {
    @Environment(\.dbTheme) private var theme
    @ScaledMetric(relativeTo: .body) private var badgeSize = DBSize.size24
    private let model: DBAnswerOptionCardModel

    /// Creates the card.
    ///
    /// - Parameter model: The letter, text, selection state and action.
    public init(model: DBAnswerOptionCardModel) {
        self.model = model
    }

    public var body: some View {
        Button(action: model.action) {
            HStack(spacing: DBSpacing.space12) {
                badge
                DBText(model: model.title)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(DBSpacing.space12)
            .frame(maxWidth: .infinity, minHeight: DBSize.minimumTouchTarget, alignment: .leading)
            .background(fill, in: shape)
            .overlay {
                shape.strokeBorder(
                    stroke,
                    lineWidth: model.isSelected ? DBSize.selectionBorder : DBSize.hairline
                )
            }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(model.isSelected ? .isSelected : [])
        .accessibilityValue(outcomeLabel)
        .accessibilityIdentifier(model.identifier ?? "")
    }

    private var fill: Color {
        switch model.outcome {
        case .correct: theme.colors.successBackground
        case .incorrect: theme.colors.warningBackground
        case nil: model.isSelected ? theme.colors.selection : theme.colors.elevatedSurface
        }
    }

    private var stroke: Color {
        switch model.outcome {
        case .correct: theme.colors.successText
        case .incorrect: theme.colors.error
        case nil: model.isSelected ? theme.colors.action : theme.colors.border
        }
    }

    private var outcomeLabel: Text {
        switch model.outcome {
        case .correct: Text("answer_correct", bundle: .module)
        case .incorrect: Text("answer_incorrect", bundle: .module)
        case nil: Text(verbatim: "")
        }
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: DBRadius.radius14, style: .continuous)
    }

    @ViewBuilder
    private var badge: some View {
        if let outcome = model.outcome {
            Image(systemName: outcome == .correct ? "checkmark" : "xmark")
                .foregroundStyle(stroke)
                .frame(width: badgeSize, height: badgeSize)
                .accessibilityHidden(true)
        } else {
            Text(verbatim: model.letter)
                .dbTypography(theme.typography.label)
                .foregroundStyle(model.isSelected ? theme.colors.onAction : theme.colors.secondaryText)
                .frame(width: badgeSize, height: badgeSize)
                .background(model.isSelected ? theme.colors.action : theme.colors.surface, in: .circle)
        }
    }
}

// MARK: - Preview
#if DEBUG
#Preview {
    VStack(spacing: DBSpacing.space8) {
        DBAnswerOptionCard(model: .init(letter: "A", title: .init("First answer"), isSelected: true) {})
        DBAnswerOptionCard(model: .init(letter: "B", title: .init("Second answer"), isSelected: false) {})
    }
    .padding(DBSpacing.medium)
}
#endif
