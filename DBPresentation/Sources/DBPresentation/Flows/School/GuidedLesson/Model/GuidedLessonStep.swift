//
//  GuidedLessonStep.swift
//  DBPresentation
//
//  Created by Norman Sánchez on 14/12/26.
//

import DBDomain

/// One short section of a guided lesson, in the order it is learned.
enum GuidedLessonStep: Hashable {
    case definition
    case concepts
    case example(CodeExample)
    case check(LessonActivity)
    case challenge(LessonActivity, number: Int)
    case summary

    /// The sections a guide has content for.
    static func steps(of guide: LessonGuide) -> [GuidedLessonStep] {
        var steps: [GuidedLessonStep] = [.definition]
        if !guide.concepts.isEmpty { steps.append(.concepts) }
        steps += guide.examples.map(GuidedLessonStep.example)
        if let check = guide.check { steps.append(.check(check)) }
        steps += guide.challenges.enumerated().map { .challenge($1, number: $0 + 1) }
        steps.append(.summary)
        return steps
    }
}
