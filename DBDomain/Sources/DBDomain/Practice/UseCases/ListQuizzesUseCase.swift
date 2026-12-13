//
//  ListQuizzesUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

/// Summarizes the practice of every knowledge area.
public struct ListQuizzesUseCase: Sendable {
    private let repository: any QuizRepository

    public init(repository: any QuizRepository) {
        self.repository = repository
    }

    public func execute(ownerID: UUID) async throws -> [QuizSummary] {
        let attempts = Dictionary(grouping: try await repository.attempts(ownerID: ownerID), by: \.area)
        return KnowledgeArea.allCases.map { area in
            let ofArea = attempts[area] ?? []
            return QuizSummary(area: area, attemptCount: ofArea.count, bestScore: ofArea.map(\.score).max())
        }
    }
}
