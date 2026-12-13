//
//  QuizRepository.swift
//  DBDomain
//
//  Created by Norman Sánchez on 13/12/26.
//

import Foundation

/// Local storage of finished practice quizzes.
public protocol QuizRepository: Sendable {
    func attempts(ownerID: UUID) async throws -> [QuizAttempt]
    func save(_ attempt: QuizAttempt) async throws
}
