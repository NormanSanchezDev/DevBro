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
    let letters = ["A", "B", "C", "D"]
    let continueButton = DBButtonModel(title: "flow_continue", bundle: .module)
    let retryButton = DBButtonModel(title: "flow_retry", bundle: .module)

    func disclaimer(allowsMultipleSelection: Bool) -> DBTextModel {
        DBTextModel(allowsMultipleSelection ? "quiz_instruction_multiple" : "quiz_instruction_single", bundle: .module)
    }

    /// The mascot popup that opens a phase. Only the first one offers a way out.
    func introduction(to phase: AssessmentPhase) -> DBPopupModel {
        switch phase {
        case .foundations:
            popup(title: "quiz_phase1_title", message: "quiz_phase1_message", cancelTitle: "flow_cancel")
        case .softwareDesign:
            popup(title: "quiz_phase2_title", message: "quiz_phase2_message")
        case .advancedEngineering:
            popup(title: "quiz_phase3_title", message: "quiz_phase3_message")
        case .engineeringJudgment:
            popup(title: "quiz_phase4_title", message: "quiz_phase4_message")
        }
    }

    private func popup(
        title: LocalizedStringKey,
        message: LocalizedStringKey,
        cancelTitle: LocalizedStringKey? = nil
    ) -> DBPopupModel {
        DBPopupModel(
            title: title,
            message: message,
            confirmTitle: "quiz_phase_start",
            cancelTitle: cancelTitle,
            bundle: .module,
            showsMascot: true
        )
    }
}
