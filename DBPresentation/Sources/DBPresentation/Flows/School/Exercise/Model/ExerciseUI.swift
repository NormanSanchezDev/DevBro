//
//  ExerciseUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDesignSystem
import SwiftUI

struct ExerciseUI {
    let orderKey: LocalizedStringKey = "school.exercise.order"
    let classifyKey: LocalizedStringKey = "school.exercise.classify"
    let choiceKey: LocalizedStringKey = "school.exercise.choice"
    let wrongKey: LocalizedStringKey = "school.exercise.wrong"
    let check = DBButtonModel(title: "school.exercise.check", bundle: .module)
    let passedPopup = DBPopupModel(
        title: "school.exercise.passed.title",
        message: "school.exercise.passed.message",
        confirmTitle: "school.exercise.passed.action",
        bundle: .module,
        showsMascot: true
    )
    let retryPopup = DBPopupModel(
        title: "school.exercise.retry.title",
        message: "school.exercise.retry.message",
        confirmTitle: "school.exercise.retry.action",
        bundle: .module,
        showsMascot: true
    )
    let failedPopup = DBPopupModel(
        title: "school.exercise.failed.title",
        message: "school.exercise.failed.message",
        confirmTitle: "school.exercise.retry.action",
        bundle: .module
    )
}
