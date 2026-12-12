//
//  HowItWorksUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDesignSystem

public struct HowItWorksUI {
    static let stepCount = 3

    let step: Int
    let header: DBHeaderModel
    let code: String?
    let example: DBTextModel?
    let continueButton = DBButtonModel(title: "flow_continue", bundle: .module)
    let previousButton = DBButtonModel(title: "flow_previous", type: .tertiary, bundle: .module)

    var isFirstStep: Bool { step == 0 }
    var isLastStep: Bool { step == Self.stepCount - 1 }

    init(step: Int = 0) {
        self.step = step
        switch step {
        case 0:
            header = .init(title: "intro_practice", subtitle: "intro_practice_summary", bundle: .module)
            code = "let completed = 2\nlet goal = 3\nlet remaining = goal - completed"
            example = nil
        case 1:
            header = .init(title: "intro_progress", subtitle: "intro_progress_summary", bundle: .module)
            code = nil
            example = .init("intro_progress_example", isMultiline: true, bundle: .module)
        default:
            header = .init(title: "intro_explore", subtitle: "intro_explore_summary", bundle: .module)
            code = nil
            example = .init("intro_explore_example", isMultiline: true, bundle: .module)
        }
    }
}
