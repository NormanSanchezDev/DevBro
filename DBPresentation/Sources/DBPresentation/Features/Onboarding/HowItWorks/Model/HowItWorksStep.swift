//
//  HowItWorksStep.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDesignSystem
import SwiftUI

/// The elements the beginner tour explains, in presentation order.
enum HowItWorksStep: CaseIterable {
    case title
    case description
    case code
    case copy
    case answers
    case progress

    /// The last step highlights the continue button, which is marked with ``progress``.
    var target: AnyHashable {
        switch self {
        case .title: DBQuestionCardPart.title
        case .description: DBQuestionCardPart.description
        case .code: DBQuestionCardPart.code
        case .copy: DBCodeVisualizerPart.copyButton
        case .answers: DBQuestionCardPart.answers
        case .progress: HowItWorksStep.progress
        }
    }

    var tip: DBSpotlightTipModel {
        switch self {
        case .title: tip("intro_tip_title", "intro_tip_title_description")
        case .description: tip("intro_tip_description", "intro_tip_description_description")
        case .code: tip("intro_tip_code", "intro_tip_code_description")
        case .copy: tip("intro_tip_copy", "intro_tip_copy_description")
        case .answers: tip("intro_tip_answers", "intro_tip_answers_description")
        case .progress: tip("intro_progress", "intro_progress_summary")
        }
    }

    var next: HowItWorksStep? {
        Self.allCases.drop { $0 != self }.dropFirst().first
    }

    private func tip(_ title: LocalizedStringKey, _ description: LocalizedStringKey) -> DBSpotlightTipModel {
        .init(
            title: title,
            description: description,
            buttonTitle: self == .progress ? "flow_finish" : "flow_continue",
            bundle: .module
        )
    }
}
