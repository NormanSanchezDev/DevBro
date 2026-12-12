//
//  QuizUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDesignSystem
import SwiftUI

public struct QuizUI {
    let disclaimer = DBTextModel("quiz.disclaimer", bundle: .module)
    let continueButton = DBButtonModel(title: "flow_continue", bundle: .module)
    let retryButton = DBButtonModel(title: "flow_retry", bundle: .module)
    let readyPopup = DBPopupModel(
        title: "quiz_ready_title",
        message: "quiz_ready_message",
        confirmTitle: "flow_continue",
        cancelTitle: "flow_cancel",
        bundle: .module
    )
}
