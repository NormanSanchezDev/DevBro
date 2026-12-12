//
//  AssessmentAnswer.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// A graded answer. It keeps what scoring needs, so results do not depend on the bank later.
public struct AssessmentAnswer: Codable, Sendable, Equatable {
    public let questionID: String
    public let optionID: String
    public let area: KnowledgeArea
    public let difficulty: QuestionDifficulty
    public let topic: String
    public let isCorrect: Bool

    public init(
        questionID: String,
        optionID: String,
        area: KnowledgeArea,
        difficulty: QuestionDifficulty,
        topic: String,
        isCorrect: Bool
    ) {
        self.questionID = questionID
        self.optionID = optionID
        self.area = area
        self.difficulty = difficulty
        self.topic = topic
        self.isCorrect = isCorrect
    }
}
