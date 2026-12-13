//
//  HowItWorksUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDesignSystem

public struct HowItWorksUI {
    let introduction = DBPopupModel(
        title: "intro_practice",
        message: "intro_practice_summary",
        confirmTitle: "tutorial_intro_confirm",
        bundle: .module,
        showsMascot: true
    )
    let questionTitle = DBTextModel(
        "intro_question_title", type: .title, isBold: true, textAlignment: .leading, bundle: .module
    )
    let questionDescription = DBTextModel("intro_question_description", textAlignment: .leading, bundle: .module)
    let code = "int completed = 2;\nint goal = 3;\nint left = goal - completed;"
    let disclaimer = DBTextModel("quiz_instruction_single", bundle: .module)
    let letters = ["A", "B", "C"]
    let answers = ["1", "2", "3"]
    let continueButton = DBButtonModel(title: "flow_continue", bundle: .module)
    var selectedAnswer: Int?

    public init() {}
}
