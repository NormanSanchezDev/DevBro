//
//  KnowledgeAreaScore.swift
//  DBDomain
//
//  Created by Norman Sánchez on 12/12/26.
//

import Foundation

/// The evidence gathered for one knowledge area.
public struct KnowledgeAreaScore: Codable, Sendable, Equatable {
    public let area: KnowledgeArea
    public let answered: Int
    public let correct: Int
    public let score: Int?

    public init(area: KnowledgeArea, answered: Int, correct: Int, score: Int?) {
        self.area = area
        self.answered = answered
        self.correct = correct
        self.score = score
    }
}
