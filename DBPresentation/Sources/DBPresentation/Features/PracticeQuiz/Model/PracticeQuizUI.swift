//
//  PracticeQuizUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDesignSystem
import DBDomain
import SwiftUI

struct PracticeQuizUI {
    let letters = ["A", "B", "C", "D"]
    let continueButton = DBButtonModel(title: "flow_continue", bundle: .module)
    let retryButton = DBButtonModel(title: "flow_retry", bundle: .module)
    let doneButton = DBButtonModel(title: "practice_done", bundle: .module)

    func disclaimer(allowsMultipleSelection: Bool) -> DBTextModel {
        DBTextModel(allowsMultipleSelection ? "quiz_instruction_multiple" : "quiz_instruction_single", bundle: .module)
    }

    func score(of attempt: QuizAttempt) -> DBScoreCardModel {
        DBScoreCardModel(
            score: attempt.score,
            caption: attempt.isPassed ? "practice_passed" : "practice_not_passed",
            bundle: .module
        )
    }
}
