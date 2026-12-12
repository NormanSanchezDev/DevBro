//
//  SeniorityAssignedUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDesignSystem
import DBDomain

public struct SeniorityAssignedUI {
    let header: DBHeaderModel
    let button: DBButtonModel

    init(level: LearningLevel?) {
        switch level {
        case .start:
            header = .init(title: "level_start", subtitle: "level_start_summary", bundle: .module)
        case .foundations:
            header = .init(title: "level_foundations", subtitle: "level_foundations_summary", bundle: .module)
        case .appliedPractice:
            header = .init(title: "level_applied", subtitle: "level_applied_summary", bundle: .module)
        case nil:
            header = .init(title: "quiz_title", subtitle: "flow_quiz_failed", bundle: .module)
        }
        button = .init(title: level == nil ? "flow_retry" : "flow_continue", bundle: .module)
    }
}
