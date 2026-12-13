//
//  SubmitQuizUseCase.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

/// Grades a practice round and stores it. An answer counts only when it matches the
/// correct options exactly.
public struct SubmitQuizUseCase: Sendable {
    private let repository: any QuizRepository

    public init(repository: any QuizRepository) {
        self.repository = repository
    }

    public func execute(
        _ quiz: PracticeQuiz,
        answers: [String: Set<String>],
        ownerID: UUID,
        date: Date = .now
    ) async throws -> QuizAttempt {
        let attempt = QuizAttempt(
            ownerID: ownerID,
            area: quiz.area,
            questionIDs: quiz.questions.map(\.id),
            correctCount: quiz.questions.count { answers[$0.id] == $0.correctOptionIDs },
            completedAt: date
        )
        try await repository.save(attempt)
        return attempt
    }
}
