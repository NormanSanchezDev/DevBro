//
//  PracticeQuiz.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

/// The questions of one practice round.
public struct PracticeQuiz: Sendable, Equatable {
    public let area: KnowledgeArea
    public let questions: [AssessmentQuestion]

    public init(area: KnowledgeArea, questions: [AssessmentQuestion]) {
        self.area = area
        self.questions = questions
    }
}
