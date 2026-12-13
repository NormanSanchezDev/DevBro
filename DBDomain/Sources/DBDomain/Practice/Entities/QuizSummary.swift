//
//  QuizSummary.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

/// What a person has done in the practice quiz of one area.
public struct QuizSummary: Sendable, Equatable, Identifiable {
    public let area: KnowledgeArea
    public let attemptCount: Int
    public let bestScore: Int?

    public init(area: KnowledgeArea, attemptCount: Int, bestScore: Int?) {
        self.area = area
        self.attemptCount = attemptCount
        self.bestScore = bestScore
    }

    public var id: KnowledgeArea { area }
    public var isPassed: Bool { (bestScore ?? 0) >= PracticeRules.passingScore }
}
