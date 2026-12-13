//
//  QuizAttempt.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

/// A finished practice quiz of one knowledge area.
public struct QuizAttempt: Codable, Sendable, Equatable, Identifiable {
    public let id: UUID
    public let ownerID: UUID
    public let area: KnowledgeArea
    public let questionIDs: [String]
    public let correctCount: Int
    public let completedAt: Date

    public init(
        id: UUID = UUID(),
        ownerID: UUID,
        area: KnowledgeArea,
        questionIDs: [String],
        correctCount: Int,
        completedAt: Date
    ) {
        self.id = id
        self.ownerID = ownerID
        self.area = area
        self.questionIDs = questionIDs
        self.correctCount = correctCount
        self.completedAt = completedAt
    }

    /// The share of correct answers, from 0 to 100.
    public var score: Int {
        questionIDs.isEmpty ? 0 : correctCount * 100 / questionIDs.count
    }

    public var isPassed: Bool { score >= PracticeRules.passingScore }
}
