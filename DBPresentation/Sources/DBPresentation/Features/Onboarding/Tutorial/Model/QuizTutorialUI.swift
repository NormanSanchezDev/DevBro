//
//  QuizTutorialUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDesignSystem
import SwiftUI

public struct QuizTutorialUI {
    let introduction = DBPopupModel(
        title: "tutorial_intro_title",
        message: "tutorial_intro_message",
        confirmTitle: "tutorial_intro_confirm",
        bundle: .module
    )
    let disclaimer = DBTextModel("quiz_instruction_single", bundle: .module)
    let letters = ["A", "B", "C", "D"]
    let buttonTitle: LocalizedStringKey = "flow_continue"
    let progress = DBTextModel("assessment_progress \(1) \(1) \(8)", type: .caption, customColor: .secondary, bundle: .module)
    var question = Question(
        title: "quiz.question.title",
        description: "quiz.question.description",
        code: "static void exampleFunc() {\n    System.out.println(\"Hi!\");\n}",
        options: [
            .init(isChecked: false, text: "quiz.answer.1"),
            .init(isChecked: false, text: "quiz.answer.2"),
            .init(isChecked: false, text: "quiz.answer.3"),
        ]
    )

    public init() {}
}
