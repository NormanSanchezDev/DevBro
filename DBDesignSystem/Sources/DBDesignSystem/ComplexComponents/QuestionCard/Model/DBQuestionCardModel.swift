//
//  DBQuestionCardModel.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 12/12/26.
//

import SwiftUI

/// The content of a ``DBQuestionCard``.
///
/// ## Example
///
/// ```swift
/// let model = DBQuestionCardModel(
///     questionTitle: .init("question_title", type: .title, bundle: .module),
///     disclaimer: .init("question_disclaimer", bundle: .module),
///     answers: []
/// )
/// ```
public struct DBQuestionCardModel {
    let caption: DBTextModel?
    let questionTitle: DBTextModel
    let questionDescription: DBTextModel?
    let questionCode: String?
    let disclaimer: DBTextModel
    let answers: [DBAnswerOptionCardModel]

    /// Creates the card content.
    ///
    /// - Parameters:
    ///   - caption: A line above the title, such as the question number.
    ///   - questionTitle: The question.
    ///   - questionDescription: Supporting context. `nil` hides it.
    ///   - questionCode: A snippet shown in a code viewer. `nil` hides it.
    ///   - disclaimer: The instruction above the answers.
    ///   - answers: One card per answer, in display order.
    public init(
        caption: DBTextModel? = nil,
        questionTitle: DBTextModel,
        questionDescription: DBTextModel? = nil,
        questionCode: String? = nil,
        disclaimer: DBTextModel,
        answers: [DBAnswerOptionCardModel]
    ) {
        self.caption = caption
        self.questionTitle = questionTitle
        self.questionDescription = questionDescription
        self.questionCode = questionCode
        self.disclaimer = disclaimer
        self.answers = answers
    }
}
