//
//  QuizesUI.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 13/12/26.
//

import DBDesignSystem
import DBDomain
import SwiftUI

struct QuizesUI {
    let header = DBHeaderModel(title: "quizes_title", subtitle: "quizes_summary", bundle: .module)

    func card(for summary: QuizSummary) -> DBButtonCardModel {
        let subtitle: LocalizedStringKey = if let best = summary.bestScore {
            "quizes_best \(best) \(summary.attemptCount)"
        } else {
            "quizes_not_started"
        }
        return DBButtonCardModel(title: summary.area.nameKey, subtitle: subtitle, bundle: .module)
    }
}
