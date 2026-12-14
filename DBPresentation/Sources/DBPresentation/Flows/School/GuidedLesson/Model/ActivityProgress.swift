//
//  ActivityProgress.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDomain

/// What the person has done so far in one activity.
struct ActivityProgress: Hashable {
    var choiceID: String?
    var placements: [String: String] = [:]
    var selectedBlockID: String?
    var result: ActivityResult?
    var showsHint = false

    var isSolved: Bool { result?.isCorrect == true }

    /// The answer as it can be corrected, or `nil` while something is missing.
    func response(to activity: LessonActivity) -> ActivityResponse? {
        switch activity.interaction {
        case .choice:
            choiceID.map(ActivityResponse.choice)
        case .arrange(_, let slots, _):
            slots.allSatisfy { placements[$0.id] != nil } ? .arrange(placements) : nil
        }
    }
}
