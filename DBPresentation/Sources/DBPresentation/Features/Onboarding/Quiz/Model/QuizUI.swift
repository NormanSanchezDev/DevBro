//
//  QuizUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDesignSystem
import DBDomain
import SwiftUI

public struct QuizUI {
    let header: DBHeaderModel
    let continueButton = DBButtonModel(title: "flow_continue", bundle: .module)
    let retryButton = DBButtonModel(title: "flow_retry", bundle: .module)

    init(question: AssessmentQuestion?) {
        if let question {
            header = .init(
                title: LocalizedStringKey(question.title),
                subtitle: LocalizedStringKey(question.description),
                bundle: .module
            )
        } else {
            header = .init(title: "quiz_title", subtitle: "quiz_summary", bundle: .module)
        }
    }
}
