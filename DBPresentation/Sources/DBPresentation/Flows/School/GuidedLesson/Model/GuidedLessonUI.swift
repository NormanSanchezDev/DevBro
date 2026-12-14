//
//  GuidedLessonUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDesignSystem

struct GuidedLessonUI {
    let next = DBButtonModel(title: "school.guided.continue", bundle: .module)
    let check = DBButtonModel(title: "school.exercise.check", bundle: .module)
    let back = DBButtonModel(title: "school.guided.back", type: .tertiary, bundle: .module)
    let finish = DBButtonModel(title: "school.exercise.passed.action", bundle: .module)
    let retrySave = DBButtonModel(title: "school.guided.retry_save", bundle: .module)
    let explain = DBButtonModel(
        title: "school.guided.explain", type: .secondary, systemImage: "sparkles", bundle: .module
    )
    let hint = DBButtonModel(
        title: "school.guided.hint_show", type: .tertiary, systemImage: "lightbulb", bundle: .module
    )
}
