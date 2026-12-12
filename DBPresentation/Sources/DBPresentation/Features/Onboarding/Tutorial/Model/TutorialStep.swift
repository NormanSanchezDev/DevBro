//
//  TutorialStep.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDesignSystem
import SwiftUI

/// The elements the tutorial explains, in presentation order.
enum TutorialStep: CaseIterable {
    case title
    case description
    case code
    case disclaimer
    case answers
    case continueButton

    var target: AnyHashable {
        switch self {
        case .title: DBQuestionCardPart.title
        case .description: DBQuestionCardPart.description
        case .code: DBQuestionCardPart.code
        case .disclaimer: DBQuestionCardPart.disclaimer
        case .answers: DBQuestionCardPart.answers
        case .continueButton: self
        }
    }

    var tip: DBSpotlightTipModel {
        switch self {
        case .title: tip("quiz.tip.title.title", "quiz.tip.title.description")
        case .description: tip("quiz.tip.description.title", "quiz.tip.description.description")
        case .code: tip("quiz.tip.code.title", "quiz.tip.code.description")
        case .disclaimer: tip("quiz.tip.disclaimer.title", "quiz.tip.disclaimer.description")
        case .answers: tip("quiz.tip.answers.title", "quiz.tip.answers.description")
        case .continueButton: tip("quiz.tip.continue.title", "quiz.tip.continue.description")
        }
    }

    var next: TutorialStep? {
        Self.allCases.drop { $0 != self }.dropFirst().first
    }

    private func tip(_ title: LocalizedStringKey, _ description: LocalizedStringKey) -> DBSpotlightTipModel {
        .init(title: title, description: description, buttonTitle: self == .continueButton ? "flow_finish" : "flow_continue", bundle: .module)
    }
}
