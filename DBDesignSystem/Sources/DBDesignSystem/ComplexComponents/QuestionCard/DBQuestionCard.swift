//
//  DBQuestionCard.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

/// Presents a question with its code, instruction and answers on a single surface.
///
/// The question title uses the accent color unless its model sets a color.
///
/// Every block is a spotlight target named by ``DBQuestionCardPart``.
///
/// ## Example
///
/// ```swift
/// DBQuestionCard(model: .init(
///     questionTitle: .init("question_title", type: .title, bundle: .module),
///     questionDescription: .init("question_description", bundle: .module),
///     questionCode: "print(\"Hello\")",
///     disclaimer: .init("question_disclaimer", bundle: .module),
///     answers: []
/// ))
/// ```
public struct DBQuestionCard: View {
    @Environment(\.dbTheme) private var theme
    private let model: DBQuestionCardModel

    /// Creates the card.
    ///
    /// - Parameter model: The texts, code and answers.
    public init(model: DBQuestionCardModel) {
        self.model = model
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DBSpacing.space16) {
            if let caption = model.caption {
                DBText(model: caption)
            }
            DBText(model: model.questionTitle.tinted(theme.colors.accent))
                .dbSpotlightTarget(DBQuestionCardPart.title)
            if let description = model.questionDescription {
                DBText(model: description)
                    .dbSpotlightTarget(DBQuestionCardPart.description)
            }

            if let code = model.questionCode {
                DBCodeVisualizer(code: code)
                    .dbSpotlightTarget(DBQuestionCardPart.code)
            }

            DBText(model: model.disclaimer)
                .dbSpotlightTarget(DBQuestionCardPart.disclaimer)

            VStack(alignment: .leading, spacing: DBSpacing.space8) {
                ForEach(model.answers.indices, id: \.self) { index in
                    DBAnswerOptionCard(model: model.answers[index])
                }
            }
            .dbSpotlightTarget(DBQuestionCardPart.answers)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            RoundedRectangle(cornerRadius: DBRadius.radius24)
                .fill(theme.colors.surface)
        }
    }
}
