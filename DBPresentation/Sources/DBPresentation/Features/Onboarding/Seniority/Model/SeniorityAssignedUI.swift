//
//  SeniorityAssignedUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 12/12/26.
//

import DBDesignSystem
import DBDomain
import SwiftUI

public struct SeniorityAssignedUI {
    let header: DBHeaderModel
    let button: DBButtonModel
    let score: DBScoreCardModel?
    let insight: DBTextModel?
    let lists: [DBInsightListModel]

    init(result: AssessmentResult?) {
        guard let result else {
            header = .init(title: "quiz_title", subtitle: "flow_result_unavailable", bundle: .module)
            button = .init(title: "flow_retry", bundle: .module)
            score = nil
            insight = nil
            lists = []
            return
        }
        header = .init(
            title: "assessment_result_title",
            subtitle: result.estimatedLevel.alignmentKey,
            bundle: .module
        )
        button = .init(title: "flow_continue", bundle: .module)
        score = .init(score: result.overallScore, caption: result.estimatedLevel.nameKey, bundle: .module)
        insight = result.insight.map { DBTextModel("\($0)", isMultiline: true) }
        lists = [
            Self.list("assessment_strengths", "checkmark.circle", result.strengths),
            Self.list("assessment_improvements", "arrow.up.circle", result.improvementAreas),
            Self.list("assessment_unevaluated", "minus.circle", result.unevaluatedAreas)
        ]
    }

    private static func list(
        _ title: LocalizedStringKey,
        _ systemImage: String,
        _ areas: [KnowledgeArea]
    ) -> DBInsightListModel {
        .init(title: title, systemImage: systemImage, items: areas.map(\.nameKey), bundle: .module)
    }
}
