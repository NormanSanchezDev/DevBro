//
//  QuizTutorialUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDesignSystem
import SwiftUI

public struct QuizTutorialUI {
    let title = DBTextModel("quiz.title", type: .title, isBold: true, textAlignment: .leading, bundle: .module)
    let description = DBTextModel("quiz.description", type: .title2, textAlignment: .leading, bundle: .module)
    let disclaimer = DBTextModel("quiz.disclaimer", bundle: .module)
    let buttonTitle: LocalizedStringKey = "flow_continue"
    let progress = DBTextModel("assessment_progress \(1) \(1)", type: .caption, customColor: .secondary, bundle: .module)
    var question = Question(
        title: "quiz.question.title",
        description: "quiz.question.description",
        code: "func exampleFunc() {\n    print(\"Hello, World!\")\n}",
        options: [
            .init(isChecked: false, text: "quiz.answer.1"),
            .init(isChecked: false, text: "quiz.answer.2"),
            .init(isChecked: false, text: "quiz.answer.3"),
        ]
    )

    public init() {}
}
